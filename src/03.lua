			tl(string.upper(title), 8, 18, 13, Enum.Font.GothamBlack, WHITE)
			tl(text, 28, 38, 14, Enum.Font.GothamMedium, WHITE)
			local done = false
			local function close(fn)
				if done then return end
				done = true
				if fn then pcall(fn) end
				local o = game:GetService("TweenService"):Create(f, TweenInfo.new(0.3), { Position = UDim2.new(1.5, 0, 0, 18) })
				o:Play()
				o.Completed:Wait()
				if promptGui == g then promptGui = nil end
				g:Destroy()
			end
			local function btn(txt, x, col, tcol, fn)
				local b = Instance.new("TextButton")
				b.Size, b.Position, b.BackgroundColor3, b.AutoButtonColor = UDim2.new(0.5, -20, 0, 30), UDim2.new(x, x == 0 and 14 or 6, 1, -40), col, false
				b.Text, b.Font, b.TextSize, b.TextColor3 = txt, Enum.Font.GothamBold, 13, tcol
				b.Parent = f
				Instance.new("UICorner", b).CornerRadius = UDim.new(0, 9)
				b.MouseButton1Click:Connect(function() close(fn) end)
			end
			btn("Yes", 0, C3(240, 240, 244), C3(10, 10, 12), onYes)
			btn("No", 0.5, C3(48, 48, 54), WHITE, onNo)
			local bar = Instance.new("Frame")
			bar.AnchorPoint, bar.Position, bar.Size, bar.BackgroundColor3, bar.BorderSizePixel = Vector2.new(0, 1), UDim2.fromScale(0, 1), UDim2.new(1, 0, 0, 3), WHITE, 0
			bar.Parent = f
			local ts = game:GetService("TweenService")
			ts:Create(f, TweenInfo.new(0.4, Enum.EasingStyle.Quint), { Position = UDim2.new(1, -18, 0, 18) }):Play()
			ts:Create(bar, TweenInfo.new(secs, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 3) }):Play()
			task.delay(secs, function() if not done and g.Parent then close(nil) end end)
		end)
	end

	-- ---------- copy avatar (client side) ----------
	local myDesc
	local function myHum()
		local _, ch = myRoot()
		return ch and ch:FindFirstChildOfClass("Humanoid")
	end
	function __rvT1_2.loadObjs(id)
		local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. id) end)
		if ok and type(objs) == "table" and #objs > 0 then return objs end
		local ok2, m = pcall(function() return game:GetService("InsertService"):LoadAsset(id) end)
		if ok2 and m then return m:GetChildren() end
	end
	-- manual way (client-side): change accessories / clothes / face / skin color one by one
	function __rvT1_2.avatarManual(uid, hum)
		local ch = hum.Parent
		local assets, colors
		local ok, info = pcall(function() return Players:GetCharacterAppearanceInfoAsync(uid) end)
		if ok and type(info) == "table" and type(info.assets) == "table" then
			assets, colors = info.assets, info.bodyColors
		else
			local d = apiJson("GET", "https://avatar.roblox.com/v1/users/" .. uid .. "/avatar")
			if type(d) == "table" and type(d.assets) == "table" then
				assets = d.assets
				colors = d.bodyColors and {
					headColorId = d.bodyColors.headColorId, torsoColorId = d.bodyColors.torsoColorId,
					leftArmColorId = d.bodyColors.leftArmColorId, rightArmColorId = d.bodyColors.rightArmColorId,
					leftLegColorId = d.bodyColors.leftLegColorId, rightLegColorId = d.bodyColors.rightLegColorId,
				}
			end
		end
		if not assets then return false, "avatar data unreadable (API blocked / private profile)" end
		-- clear the old ones
		for _, o in ipairs(ch:GetChildren()) do
			if o:IsA("Accessory") or o:IsA("Shirt") or o:IsA("Pants") or o:IsA("ShirtGraphic") then o:Destroy() end
		end
		-- load all assets concurrently
		local loaded, pend = {}, 0
		for i, a in ipairs(assets) do
			local id = a.id
			pend = pend + 1
			task.spawn(function()
				local ok3, objs = pcall(__rvT1_2.loadObjs, id)
				loaded[i] = ok3 and objs or false
				pend = pend - 1
			end)
		end
		local t0 = os.clock()
		while pend > 0 and os.clock() - t0 < 12 do task.wait(0.1) end
		local n = 0
		for i = 1, #assets do
			local objs = loaded[i]
			if objs then
				for _, o in ipairs(objs) do
					if o:IsA("Accessory") then
						if pcall(function() hum:AddAccessory(o) end) then n = n + 1 end
					elseif o:IsA("Shirt") or o:IsA("Pants") or o:IsA("ShirtGraphic") then
						o.Parent = ch
						n = n + 1
					elseif o:IsA("Decal") then
						local head = ch:FindFirstChild("Head")
						local face = head and head:FindFirstChildOfClass("Decal")
						if face then face.Texture = o.Texture n = n + 1 end
					end
				end
			end
		end
		if type(colors) == "table" then
			pcall(function()
				local bc = ch:FindFirstChildOfClass("BodyColors") or Instance.new("BodyColors", ch)
				local function bk(id, def) return BrickColor.new(tonumber(id) or def) end
				bc.HeadColor, bc.TorsoColor = bk(colors.headColorId, 1), bk(colors.torsoColorId, 1)
				bc.LeftArmColor, bc.RightArmColor = bk(colors.leftArmColorId, 1), bk(colors.rightArmColorId, 1)
				bc.LeftLegColor, bc.RightLegColor = bk(colors.leftLegColorId, 1), bk(colors.rightLegColorId, 1)
				-- R15: color follows body part
				for _, p in ipairs(ch:GetChildren()) do
					if p:IsA("BasePart") then
						local nm = p.Name
						if nm:find("Head") then p.BrickColor = bc.HeadColor
						elseif nm:find("Torso") then p.BrickColor = bc.TorsoColor
						elseif nm:find("LeftHand") or nm:find("LeftLowerArm") or nm:find("LeftUpperArm") or nm == "Left Arm" then p.BrickColor = bc.LeftArmColor
						elseif nm:find("RightHand") or nm:find("RightLowerArm") or nm:find("RightUpperArm") or nm == "Right Arm" then p.BrickColor = bc.RightArmColor
						elseif nm:find("LeftFoot") or nm:find("LeftLowerLeg") or nm:find("LeftUpperLeg") or nm == "Left Leg" then p.BrickColor = bc.LeftLegColor
						elseif nm:find("RightFoot") or nm:find("RightLowerLeg") or nm:find("RightUpperLeg") or nm == "Right Leg" then p.BrickColor = bc.RightLegColor
						end
					end
				end
			end)
		end
		return n > 0, n > 0 and nil or "no equippable items (GetObjects/LoadAsset blocked by executor)"
	end
	function U.avatarApply(uid)
		local hum = myHum()
		if not hum then return false, "character not found yet" end
		if not myDesc then pcall(function() myDesc = Players:GetHumanoidDescriptionFromUserId(player.UserId) end) end
		-- method 1: HumanoidDescription (fast). The result is checked; if unchanged, use the manual method.
		local ok, desc = pcall(function() return Players:GetHumanoidDescriptionFromUserId(uid) end)
		if ok and desc then
			local ok2 = pcall(function() hum:ApplyDescription(desc) end)
			if ok2 then
				task.wait(0.4)
				local okc, applied = pcall(function() return hum:GetAppliedDescription() end)
				if okc and applied and applied.Shirt == desc.Shirt and applied.Pants == desc.Pants and applied.HairAccessory == desc.HairAccessory and applied.HatAccessory == desc.HatAccessory and applied.FaceAccessory == desc.FaceAccessory then
					return true
				end
			end
		end
		-- cara 2: manual
		return __rvT1_2.avatarManual(uid, hum)
	end
	__rvT1_1.U = U
	function U.avatarRestore()
		local hum = myHum()
		if not hum or not myDesc then return false, "no avatar changed yet" end
		local ok, err = pcall(function() hum:ApplyDescription(myDesc) end)
		return ok, ok and nil or tostring(err)
	end

	-- ========== CLIENT CATALOG v2 (visual, client-only) ==========
	-- Catalog ala Roblox: sidebar kategori, grid kartu + harga, halaman detail, preview avatar,
	-- live catalog (AvatarEditorService) + rarity-tiered Aura like Sol's RNG. All only on your client.
	U.ccat = U.ccat or { on = {}, folder = nil, panel = nil, auraStyle = nil, effectSub = "Kill Effect" }
	do
	local MarketplaceService = game:GetService("MarketplaceService")
	local AvatarEditorService = nil
	pcall(function() AvatarEditorService = game:GetService("AvatarEditorService") end)
	local rgb, V3, UD2 = Color3.fromRGB, Vector3.new, UDim2.new
	local cfn, cfa = CFrame.new, CFrame.Angles
	local rad, sin, cos, floor, clamp = math.rad, math.sin, math.cos, math.floor, math.clamp
	local ccat = U.ccat
	ccat.on = ccat.on or {}
	ccat._auraJunk = ccat._auraJunk or {}

	__rvT1_2.CCAT_PRESETS = {
		{ id = 451220849, name = "Domino Crown", cat = "Head" },
		{ id = 63690008, name = "Red Baseball Cap", cat = "Head" },
		{ id = 130214306, name = "Black Iron Horns", cat = "Head" },
		{ id = 253155274, name = "Antlers", cat = "Head" },
		{ id = 62724852, name = "Shaggy", cat = "Hair" },
		{ id = 376528237, name = "Beautiful Hair", cat = "Hair" },
		{ id = 107708464, name = "Pink Sparkle Time", cat = "Head" },
		{ id = 31158101, name = "Ninja Mask of Shadow", cat = "Face" },
		{ id = 1031429, name = "Classic ROBLOX Fedora", cat = "Head" },
		{ id = 113326633, name = "White Sparkle Time Fedora", cat = "Head" },
		{ id = 1744155190, name = "Golden Crown", cat = "Head" },
		{ id = 4934782678, name = "Kawaii Cat", cat = "Shoulder" },
		{ id = 4390891540, name = "Cat Tail", cat = "Waist" },
		{ id = 607702162, name = "Butterfly Wings", cat = "Back" },
		{ id = 2222670031, name = "Demon Wings", cat = "Back" },
	}

	function __rvT1_2.ccatIsMobile()
		local ok, r = pcall(function()
			return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
		end)
		return ok and r
	end
	function __rvT1_2.ccatGuiRoot()
		if gui and gui.Parent then return gui end
		local ok, h = pcall(function() return gethui and gethui() end)
		if ok and h then return h end
		local lp = Players.LocalPlayer
		if lp then
			local pg = lp:FindFirstChild("PlayerGui") or lp:FindFirstChildOfClass("PlayerGui")
			if pg then return pg end
		end
		return nil
	end
	local function ccatFolder()
		local ch = player.Character
		if not ch then return nil end
		local f = ch:FindFirstChild(".ccat_cb20")
		if not f then
			f = Instance.new("Folder")
			f.Name = ".ccat_cb20"
			f:SetAttribute("_cb20ce54", true)
			f.Parent = ch
		end
		ccat.folder = f
		return f
	end
	local function ccatClearOne(key)
		key = tostring(key)
		local ch = player.Character
		if not ch then return end
		local f = ch:FindFirstChild(".ccat_cb20")
		if f then
			for _, c in ipairs(f:GetChildren()) do
				if c.Name == "ccat_" .. key or c:GetAttribute("ccatKey") == key then
					pcall(function() c:Destroy() end)
				end
			end
		end
		for _, a in ipairs(ch:GetChildren()) do
			if (a:IsA("Accessory") or a:IsA("Hat") or a:IsA("BasePart") or a:IsA("Folder")) and (a:GetAttribute("ccatKey") == key or a.Name == "ccat_" .. key) then
				pcall(function() a:Destroy() end)
			end
			if (a:IsA("Clothing") or a:IsA("ShirtGraphic") or a:IsA("BodyColors") or a:IsA("CharacterMesh")) and a:GetAttribute("ccatKey") == key then
				pcall(function() a:Destroy() end)
			end
		end
		local headI = ch:FindFirstChild("Head")
		if headI then
			for _, a in ipairs(headI:GetChildren()) do
				if a:IsA("Decal") and a:GetAttribute("ccatKey") == key then pcall(function() a:Destroy() end) end
			end
		end
		local oldI = ccat._old and ccat._old[key]
		if oldI then
			ccat._old[key] = nil
			for _, rec in ipairs(oldI) do
				pcall(function() rec.inst.Parent = (rec.where == "head") and ch:FindFirstChild("Head") or ch end)
			end
		end
		pcall(function()
			local bp = player:FindFirstChildOfClass("Backpack")
			for _, root in ipairs({ bp, ch }) do
				if root then
					for _, t in ipairs(root:GetChildren()) do
						if t:IsA("Tool") and t:GetAttribute("ccatKey") == key then t:Destroy() end
					end
				end
			end
		end)
		if ccat._accB and ccat._accB[key] then
			local rec = ccat._accB[key]
			ccat._accB[key] = nil
			local hum1 = ch:FindFirstChildOfClass("Humanoid")
			if hum1 then
				task.spawn(function()
					pcall(function()
						local d = hum1:GetAppliedDescription()
						local keep = {}
						for _, a2 in ipairs(d:GetAccessories(true)) do
							if not (a2.AssetId == rec.id) then keep[#keep + 1] = a2 end
						end
						d:SetAccessories(keep, true)
						hum1:ApplyDescription(d)
					end)
				end)
			end
		end
		if ccat._full and ccat._full[key] then
			local hum0 = ch:FindFirstChildOfClass("Humanoid")
			local full = ccat._full[key]
			ccat._full[key] = nil
			if hum0 then pcall(function() hum0:ApplyDescription(full) end) end
		end
		local snap = ccat._descSnap
		if snap and snap[key] then
			local hum = ch:FindFirstChildOfClass("Humanoid")
			if hum then
				pcall(function()
					local d = hum:GetAppliedDescription()
					for field, val in pairs(snap[key]) do pcall(function() d[field] = val end) end
					hum:ApplyDescription(d)
				end)
			end
			snap[key] = nil
		end
	end
	function U.ccatUnequip(key)
		ccatClearOne(key)
		ccat.on[tostring(key)] = nil
	end
	function U.ccatUnequipAll()
		local keys = {}
		for k in pairs(ccat.on) do keys[#keys + 1] = k end
		for _, k in ipairs(keys) do U.ccatUnequip(k) end
		ccat.on = {}
		ccat._descSnap = {}
		U.ccatStopAura()
		local ch = player.Character
		local f = ch and ch:FindFirstChild(".ccat_cb20")
		if f then pcall(function() f:Destroy() end) end
	end

	local function loadAssetObjs(assetId)
		local methods = {
			function() return game:GetObjects("rbxassetid://" .. assetId) end,
			function()
				local m = game:GetService("InsertService"):LoadAsset(assetId)
				return m and m:GetChildren()
			end,
			function() return game:GetObjects(tostring(assetId)) end,
			-- download .rbxm via assetdelivery then load from the local file
			function()
				if not (writefile and getcustomasset) then return nil end
				local req = httpReq()
				if not req then return nil end
				local ok, r = pcall(req, { Url = "https://assetdelivery.roblox.com/v2/assetId/" .. assetId, Method = "GET", Headers = { ["Accept"] = "application/json" } })
				local d = ok and type(r) == "table" and type(r.Body) == "string" and jdecode(r.Body)
				local url = d and d.locations and d.locations[1] and d.locations[1].location
				if not url then return nil end
				local ok2, r2 = pcall(req, { Url = url, Method = "GET" })
				if not (ok2 and type(r2) == "table" and type(r2.Body) == "string" and #r2.Body > 20) then return nil end
				local fn = "ccat_" .. tostring(assetId) .. ".rbxm"
				if not pcall(writefile, fn, r2.Body) then return nil end
				local ok3, objs = pcall(function() return game:GetObjects(getcustomasset(fn)) end)
				pcall(function() if delfile then delfile(fn) end end)
				if ok3 and type(objs) == "table" and #objs > 0 then return objs end
			end,
		}
		for _, fn in ipairs(methods) do
			local ok, objs = pcall(fn)
			if ok and type(objs) == "table" and #objs > 0 then return objs end
			if ok and typeof(objs) == "Instance" then return { objs } end
		end
		return nil
	end

	local function weldPart(char, part, offset)
		local head = char:FindFirstChild("Head")
		local hrp = char:FindFirstChild("HumanoidRootPart")
		local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
		local anchor = head or hrp or torso
		if not anchor or not part then return false end
		part.Anchored = false
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.Massless = true
		part.CastShadow = false
		local w = Instance.new("WeldConstraint")
		w.Part0 = anchor
		w.Part1 = part
		w.Parent = part
		part.CFrame = anchor.CFrame * (offset or cfn(0, 1.4, 0))
		return true
	end

	function __rvT1_2.countAcc(ch)
		local n = 0
		for _, c in ipairs(ch:GetChildren()) do
			if c:IsA("Accessory") then n = n + 1 end
		end
		return n
	end

	-- if the item can't be loaded as a model: shown as a small tag floating above the head
	function __rvT1_2.placeFallbackTag(char, key, name)
		local fold = ccatFolder()
		if not fold then return false end
		local holder = Instance.new("Part")
		holder.Name = "ccat_" .. key
		holder:SetAttribute("ccatKey", key)
		holder:SetAttribute("_cb20ce54", true)
		holder.Size = Vector3.new(0.2, 0.2, 0.2)
		holder.Transparency = 1
		holder.CanCollide = false
		holder.Massless = true
		holder.Parent = fold
		weldPart(char, holder, cfn(0, 2.3, 0))
		local bb = Instance.new("BillboardGui")
		bb.Size = UDim2.fromOffset(130, 24)
		bb.AlwaysOnTop = false
		bb.MaxDistance = 90
		bb.LightInfluence = 0
		bb.Parent = holder
		local chip = Instance.new("Frame")
		chip.Size = UDim2.fromScale(1, 1)
		chip.BackgroundColor3 = rgb(18, 22, 30)
		chip.BackgroundTransparency = 0.12
		chip.Parent = bb
		local cr = Instance.new("UICorner")
		cr.CornerRadius = UDim.new(0.5, 0)
		cr.Parent = chip
		local st = Instance.new("UIStroke")
		st.Color = rgb(46, 214, 190)
		st.Thickness = 1.4
		st.Parent = chip
		local tl = Instance.new("TextLabel")
		tl.Size = UDim2.fromScale(1, 1)
		tl.BackgroundTransparency = 1
		tl.Text = tostring(name or "Item"):sub(1, 18)
		tl.TextColor3 = rgb(236, 240, 250)
		tl.Font = Enum.Font.GothamBold
		tl.TextSize = 11
		tl.Parent = chip
		local pe = Instance.new("ParticleEmitter")
		pe.Texture = TEX_SPARK
		pe.Rate = 6
		pe.Lifetime = NumberRange.new(0.7, 1.2)
		pe.Speed = NumberRange.new(0.3, 1)
		pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.28), NumberSequenceKeypoint.new(1, 0) })
		pe.Color = ColorSequence.new(rgb(46, 214, 190), rgb(255, 230, 140))
		pe.LightEmission = 0.8
		pe.Parent = holder
		return true
	end

	-- on the client AddAccessory doesn't create AccessoryWeld -> attach it yourself (matching attachment / classic AttachmentPoint)
	local function attachAcc(ch, hum, acc)
		local handle = acc:FindFirstChild("Handle")
		if not (handle and handle:IsA("BasePart")) then return false end
		if handle:FindFirstChildWhichIsA("WrapLayer") then return false end -- layered: only possible via HumanoidDescription
		pcall(function() hum:AddAccessory(acc) end)
		if acc.Parent ~= ch then acc.Parent = ch end
		handle.Anchored, handle.CanCollide, handle.CanQuery, handle.CanTouch, handle.Massless = false, false, false, false, true
		local old = handle:FindFirstChild("AccessoryWeld")
		if old and old.Part0 and old.Part1 and old.Part0:IsDescendantOf(ch) and old.Part1 == handle then return true end
		if old then old:Destroy() end
		local part0, c0, c1
		local att = nil
		for _, c in ipairs(handle:GetChildren()) do
			if c:IsA("Attachment") then att = c break end
		end
		if att then
			for _, d in ipairs(ch:GetDescendants()) do
				if d:IsA("Attachment") and d.Name == att.Name and d.Parent:IsA("BasePart") and not d:IsDescendantOf(acc) then
					part0, c0, c1 = d.Parent, d.CFrame, att.CFrame
					break
				end
			end
		end
		if not part0 then
			local head = ch:FindFirstChild("Head")
			if not head then return false end
			local ap = acc.AttachmentPoint
			part0, c0, c1 = head, CFrame.new(0, head.Size.Y / 2, 0), ap -- accessory klasik: handle = head * C0 * AttachmentPoint^-1
		end
		local w = Instance.new("Weld")
		w.Name = "AccessoryWeld"
		w.Part0, w.Part1, w.C0, w.C1 = part0, handle, c0, c1
		w.Parent = handle
		return true
	end

	function U.ccatEquip(assetId, key, name, it)
		key = tostring(key or assetId)
		assetId = tonumber(assetId)
		if not assetId then return false, "Invalid ID" end
		local ch = player.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		if not hum or not ch then return false, "character not found yet" end
		ccatClearOne(key)

		local real = 0
		local fold = ccatFolder()

		-- A) GetObjects / InsertService -> accessory asli
		local objs = (U.ccatObjs and U.ccatObjs(assetId)) or loadAssetObjs(assetId)
		local sawLayered = false
		if objs then
			for _, o in ipairs(objs) do
				pcall(function()
					if o:IsA("Accessory") or o:IsA("Hat") then
						local hd0 = o:FindFirstChild("Handle")
						if hd0 and hd0:FindFirstChildWhichIsA("WrapLayer") then sawLayered = true end
						o.Name = "ccat_" .. key
						o:SetAttribute("ccatKey", key)
						o:SetAttribute("_cb20ce54", true)
						if attachAcc(ch, hum, o) then
							real = real + 1
						else
							o.Parent = nil
							pcall(function() o:Destroy() end)
						end
					elseif o:IsA("Shirt") or o:IsA("Pants") or o:IsA("ShirtGraphic") then
						-- clothes / pants / T-shirt: apply directly to the character (client), the old ones are saved for restoring
						ccat._old = ccat._old or {}
						ccat._old[key] = ccat._old[key] or {}
						for _, x in ipairs(ch:GetChildren()) do
							if x.ClassName == o.ClassName and not x:GetAttribute("ccatKey") then
								table.insert(ccat._old[key], { inst = x, where = "char" })
								x.Parent = nil
							end
						end
						o.Name = "ccat_" .. key
						o:SetAttribute("ccatKey", key)
						o.Parent = ch
						real = real + 1
					elseif o:IsA("Tool") then
						-- gear: masuk Backpack (client)
						o:SetAttribute("ccatKey", key)
						o:SetAttribute("_cb20ce54", true)
						local bp = player:FindFirstChildOfClass("Backpack")
						if bp then o.Parent = bp real = real + 1 end
					elseif o:IsA("Decal") and ch:FindFirstChild("Head") then
						-- wajah
						local head = ch.Head
						ccat._old = ccat._old or {}
						ccat._old[key] = ccat._old[key] or {}
						for _, x in ipairs(head:GetChildren()) do
							if x:IsA("Decal") and x.Name == "face" and not x:GetAttribute("ccatKey") then
								table.insert(ccat._old[key], { inst = x, where = "head" })
								x.Parent = nil
							end
						end
						o.Name = "face"
						o:SetAttribute("ccatKey", key)
						o.Parent = head
						real = real + 1
					elseif o:IsA("BasePart") then
						o.Name = "ccat_" .. key
						o:SetAttribute("ccatKey", key)
						o.Parent = fold or ch
						if weldPart(ch, o) then real = real + 1 end
					elseif o:IsA("Model") then
						o.Name = "ccat_" .. key
						o:SetAttribute("ccatKey", key)
						o.Parent = fold or ch
						local p0 = o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart")
						if p0 and weldPart(ch, p0) then real = real + 1 end
					elseif o:IsA("Folder") or o:IsA("Configuration") then
						for _, c in ipairs(o:GetChildren()) do
							if c:IsA("Accessory") or c:IsA("Hat") then
								c.Name = "ccat_" .. key
								c:SetAttribute("ccatKey", key)
								c.Name = "ccat_" .. key
								if attachAcc(ch, hum, c) then real = real + 1 end
							end
						end
					end
				end)
			end
		end

		if real == 0 and sawLayered and hum.RigType == Enum.HumanoidRigType.R6 then
			return false, "Layered accessory: R15 only"
		end
		-- B) HumanoidDescription (if A fails: paid items can't be LoadAsset'd). Same method as the catalog server: SetAccessories + AccessoryType
		if real == 0 then
			local ACC_BY_TYPEID = { [8] = "Hat", [41] = "Hair", [42] = "Face", [43] = "Neck", [44] = "Shoulder", [45] = "Front", [46] = "Back", [47] = "Waist", [57] = "Eyebrow", [58] = "Eyelash" }
			local accName = it and it.accType
			if not accName then
				local okI, info = pcall(function() return MarketplaceService:GetProductInfo(assetId, Enum.InfoType.Asset) end)
				if okI and type(info) == "table" then accName = ACC_BY_TYPEID[tonumber(info.AssetTypeId)] end
			end
			accName = accName or "Hat"
			local okE, accType = pcall(function() return Enum.AccessoryType[accName] end)
			if okE and accType then
				local okA = pcall(function()
					local d = hum:GetAppliedDescription()
					local list = d:GetAccessories(true)
					for _, a2 in ipairs(list) do
						if a2.AssetId == assetId then return end
					end
					list[#list + 1] = { AssetId = assetId, AccessoryType = accType, IsLayered = false }
					d:SetAccessories(list, true)
					hum:ApplyDescription(d)
					ccat._accB = ccat._accB or {}
					ccat._accB[key] = { id = assetId, t = accType }
				end)
				if okA then real = 1 end
			end
		end

		-- C) fallback tag
		local fallback = false
		if real == 0 then
			if __rvT1_2.placeFallbackTag(ch, key, name) then fallback = true end
		end

		if real > 0 or fallback then
			ccat.on[key] = { id = assetId, name = name or ("ID " .. assetId), fallback = fallback, kind = "Asset" }
			return true, fallback and "item can't be loaded — shown as a tag" or nil
		end
		return false, "equip failed"
	end

	-- bundle (Character / Heads / Animations): take the outfit / animations from the bundle then apply via HumanoidDescription (client)
	local CXB = {}
	CXB.ANIM_FIELD = { idle = "IdleAnimation", walk = "WalkAnimation", run = "RunAnimation", jump = "JumpAnimation", fall = "FallAnimation", climb = "ClimbAnimation", swim = "SwimAnimation" }
	CXB.BODY_FIELDS = { "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg", "Face", "HeadColor", "TorsoColor", "LeftArmColor", "RightArmColor", "LeftLegColor", "RightLegColor", "HeightScale", "WidthScale", "HeadScale", "DepthScale", "BodyTypeScale", "ProportionScale" }
	function U.ccatEquipBundle(it, key)
		local ch = player.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		if not hum then return false, "character not found yet" end
		if it.cat == "Animations" and hum.RigType == Enum.HumanoidRigType.R6 then return false, "R15 only" end
		local okA, det = pcall(function() return game:GetService("AssetService"):GetBundleDetailsAsync(it.id) end)
		if not okA or type(det) ~= "table" then return false, "failed to load bundle info" end
		if (it.cat == "Heads" or it.cat == "Bundles") and U.ccatBundleItems and U.ccatWearPart then
			-- apply part by part (head, torso, arms, legs, face, accessories, clothes) via the part path
			local rows, done = nil, false
			U.ccatBundleItems(it.id, function(r) rows, done = r, true end)
			local t0 = os.clock()
			while not done and os.clock() - t0 < 30 do task.wait(0.1) end
			ccatClearOne(key)
			local kids, lastErr = {}, nil
			local fields, anyF = {}, false
			for _, r in ipairs(rows or {}) do
				if r.field and not r.field:find("Animation") then fields[r.field] = r.id anyF = true end
			end
			if U.ccatLog then U.ccatLog("bundle", it.id, "rows:", #(rows or {}), "rig:", tostring(hum.RigType)) end
			local dmB = anyF and U.ccatDummy(fields, hum.RigType) or nil
			for _, r in ipairs(rows or {}) do
				local ck = (r.field and "p" or "x") .. tostring(r.id) .. "_" .. key
				local ok2, err2
				if r.field and not r.field:find("Animation") then
					ok2, err2 = U.ccatWearPart({ id = r.id, name = r.name, field = r.field, key = ck, dummy = dmB })
				elseif not r.field then
					ok2, err2 = U.ccatEquip(r.id, ck, r.name)
				end
				if U.ccatLog then U.ccatLog("  row", tostring(r.field), r.id, tostring(r.name), "->", tostring(ok2), tostring(err2)) end
				if ok2 ~= false and ccat.on[ck] then
					ccat.on[ck].fallback = true
					kids[#kids + 1] = ck
				elseif err2 then
					lastErr = err2
				end
				task.wait(0.05)
			end
			if dmB then pcall(function() dmB:Destroy() end) end
			if #kids == 0 then return false, lastErr or "Nothing in this bundle could be applied" end
			ccat.on[key] = { id = it.id, name = it.name or ("Bundle " .. it.id), bundle = true, kind = "Bundle", cat = it.cat, children = kids }
			return true
		end
		ccatClearOne(key)
		ccat._full = ccat._full or {}
		local okS, snap = pcall(function() return hum:GetAppliedDescription() end)
		if not okS then return false, "failed to read avatar" end
		local d = hum:GetAppliedDescription()
		local did = false
		for _, bi in ipairs(det.Items or {}) do
			if bi.Type == "UserOutfit" then
				local okO, od = pcall(function() return Players:GetHumanoidDescriptionFromOutfitId(bi.Id) end)
				if okO and od then
					for _, f in ipairs(CXB.BODY_FIELDS) do pcall(function() d[f] = od[f] end) end
					did = true
				end
			elseif bi.Type == "Asset" and it.cat == "Animations" then
				local nm = tostring(bi.Name or ""):lower()
				for kw, field in pairs(CXB.ANIM_FIELD) do
					if nm:find(kw, 1, true) then pcall(function() d[field] = bi.Id end) did = true end
				end
			end
		end
		if not did then return false, "this bundle can't be tried on" end
		local okP = pcall(function() hum:ApplyDescription(d) end)
		if not okP then return false, "failed to apply" end
		ccat._full[key] = snap
		ccat.on[key] = { id = it.id, name = it.name or ("Bundle " .. it.id), bundle = true, kind = "Bundle", cat = it.cat }
		return true
	end

	function U.ccatToggle(assetId, key, name, item)
		key = tostring(key or assetId)
		if ccat.on[key] then
			U.ccatUnequip(key)
			return false
		end
		if item and item.kind == "Bundle" then return U.ccatEquipBundle(item, key) end
		local ok, err = U.ccatEquip(assetId, key, name, item)
		return ok, err
	end

	-- ---------- helper umum ----------
	local function fmtNum(n)
		local s = tostring(floor(tonumber(n) or 0))
		local out = s:reverse():gsub("(%d%d%d)", "%1."):reverse()
		return (out:gsub("^%.", ""))
	end

	-- cache product info (name, price, creator, description) — 3-worker queue
	local infoCache, infoWait, infoQueue, infoWorkers = {}, {}, {}, 0
	function __rvT1_2.getInfo(id, cb)
		id = tonumber(id)
		if not id then return end
		local c = infoCache[id]
		if c ~= nil then
			if c and cb then cb(c) end
			return
		end
		if infoWait[id] then
			if cb then table.insert(infoWait[id], cb) end
			return
		end
		infoWait[id] = { cb }
		table.insert(infoQueue, id)
		local function worker()
			infoWorkers = infoWorkers + 1
			while #infoQueue > 0 do
				local nid = table.remove(infoQueue, 1)
				local ok, res = pcall(function() return MarketplaceService:GetProductInfo(nid, Enum.InfoType.Asset) end)
				infoCache[nid] = (ok and type(res) == "table") and res or false
				local waiters = infoWait[nid] or {}
				infoWait[nid] = nil
				if infoCache[nid] then
					for _, f in ipairs(waiters) do if f then pcall(f, infoCache[nid]) end end
				end
				task.wait(0.05)
			end
			infoWorkers = infoWorkers - 1
		end
		if infoWorkers < 3 then task.spawn(worker) end
	end

	-- teks harga: return label, tipe ("free"|"paid"|"off"|"load")
	local function priceLabel(it, info)
		local ps = it.pstatus
		if ps == "Off Sale" or ps == "OffSale" then return "Off sale", "off" end
		if type(it.price) == "number" and it.price > 0 then return fmtNum(it.price), "paid" end
		if it.price == 0 or ps == "Free" then return "Free", "free" end
		if info then
			if info.IsForSale == false then return "Off sale", "off" end
			if type(info.PriceInRobux) == "number" and info.PriceInRobux > 0 then return fmtNum(info.PriceInRobux), "paid" end
			return "Free", "free"
		end
		return "···", "load"
	end

	-- ---------- thumbnail loader: queue + IsLoaded check + retry (so images aren't blank / don't lag) ----------
	do
		local TQ = { q = {}, n = 0 }
		local THUMB_API = {
			Asset = "https://thumbnails.roblox.com/v1/assets?assetIds=%s&returnPolicy=PlaceHolder&size=150x150&format=Png&isCircular=false",
			BundleThumbnail = "https://thumbnails.roblox.com/v1/bundles/thumbnails?bundleIds=%s&size=150x150&format=Png",
			AvatarHeadShot = "https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds=%s&size=150x150&format=Png&isCircular=false",
			GameIcon = "https://thumbnails.roblox.com/v1/games/icons?universeIds=%s&size=150x150&format=Png&isCircular=false",
		}
		local FILEC, THDIR = {}, "imgcb20ce"
		-- last fallback: get the image URL from the thumbnail API, download, display via getcustomasset (works even if rbxthumb fails on mobile)
		local function fileThumb(img, url)
			if not (writefile and getcustomasset) then return false end
			local t, id = tostring(url):match("type=(%w+)&id=(%d+)")
			local api = t and THUMB_API[t]
			if not api then return false end
			local key = t .. id
			local asset = FILEC[key]
			if not asset then
				local path = THDIR .. "/th_" .. key .. ".png"
				pcall(function() if makefolder and not (isfolder and isfolder(THDIR)) then makefolder(THDIR) end end)
				local have = false
				pcall(function() have = isfile and isfile(path) end)
				if not have then
					local rq = httpReq()
					if not rq then return false end
					local okA, r = pcall(rq, { Url = string.format(api, id), Method = "GET" })
					local body = okA and type(r) == "table" and r.Body
					if type(body) ~= "string" then return false end
					local okJ, d = pcall(function() return HttpService:JSONDecode(body) end)
					local u = okJ and type(d) == "table" and type(d.data) == "table" and d.data[1] and d.data[1].imageUrl
					if type(u) ~= "string" then return false end
					local okB, r2 = pcall(rq, { Url = u, Method = "GET" })
					local b2 = okB and type(r2) == "table" and r2.Body
					if type(b2) ~= "string" or #b2 < 100 then return false end
					if not pcall(writefile, path, b2) then return false end
				end
				local okC, a = pcall(getcustomasset, path)
				if not okC or not a then return false end
				asset = a
				FILEC[key] = a
			end
			if img and img.Parent then img.Image = asset return true end
			return false
		end
		function U.thumbLoad(img, urls)
			if type(urls) == "string" then urls = { urls } end
			local CP = game:GetService("ContentProvider")
			for attempt = 1, 2 do
				if not (img and img.Parent) then return false end
				local u = urls[(attempt - 1) % #urls + 1]
				img.Image = u
				task.spawn(function() pcall(function() CP:PreloadAsync({ img }) end) end)
				local t0 = os.clock()
				while os.clock() - t0 < 4 do
					if not img.Parent or not alive() then return false end
					if img.IsLoaded then return true end
					local okS, st = pcall(function() return CP:GetAssetFetchStatus(u) end)
					if okS and st == Enum.AssetFetchStatus.Success then return true end
					if okS and st == Enum.AssetFetchStatus.Failure then break end
					task.wait(0.12)
				end
			end
			if img and img.Parent and fileThumb(img, urls[1]) then return true end
			if img and img.Parent then img.Image = urls[1] end
			return false
		end
		local function worker()
			infoWorkers = infoWorkers + 1
			while #infoQueue > 0 do
				local nid = table.remove(infoQueue, 1)
				local ok, res = pcall(function() return MarketplaceService:GetProductInfo(nid, Enum.InfoType.Asset) end)
				infoCache[nid] = (ok and type(res) == "table") and res or false
				local waiters = infoWait[nid] or {}
				infoWait[nid] = nil
				if infoCache[nid] then
					for _, f in ipairs(waiters) do if f then pcall(f, infoCache[nid]) end end
				end
				task.wait(0.05)
			end
			infoWorkers = infoWorkers - 1
		end
		if infoWorkers < 3 then task.spawn(worker) end
	end

	-- teks harga: return label, tipe ("free"|"paid"|"off"|"load")
	local function priceLabel(it, info)
		local ps = it.pstatus
		if ps == "Off Sale" or ps == "OffSale" then return "Off sale", "off" end
		if type(it.price) == "number" and it.price > 0 then return fmtNum(it.price), "paid" end
		if it.price == 0 or ps == "Free" then return "Free", "free" end
		if info then
			if info.IsForSale == false then return "Off sale", "off" end
			if type(info.PriceInRobux) == "number" and info.PriceInRobux > 0 then return fmtNum(info.PriceInRobux), "paid" end
			return "Free", "free"
		end
		return "···", "load"
	end

	-- ---------- thumbnail loader: queue + IsLoaded check + retry (so images aren't blank / don't lag) ----------
	do
		local TQ = { q = {}, n = 0 }
		function U.thumbLoad(img, urls)
			if type(urls) == "string" then urls = { urls } end
			local CP = game:GetService("ContentProvider")
			for attempt = 1, 3 do
				if not (img and img.Parent) then return false end
				img.Image = urls[(attempt - 1) % #urls + 1]
				local done = false
				task.spawn(function() pcall(function() CP:PreloadAsync({ img }) end) done = true end)
				local t0 = os.clock()
				while not done and os.clock() - t0 < 7 do
					if not img.Parent or not alive() then return false end
					if img.IsLoaded then return true end
					task.wait(0.1)
				end
				if img.IsLoaded then return true end
				task.wait(0.3)
			end
			if img and img.Parent then img.Image = urls[1] end
			return false
		end
		local function worker()
			infoWorkers = infoWorkers + 1
			while #infoQueue > 0 do
				local nid = table.remove(infoQueue, 1)
				local ok, res = pcall(function() return MarketplaceService:GetProductInfo(nid, Enum.InfoType.Asset) end)
				infoCache[nid] = (ok and type(res) == "table") and res or false
				local waiters = infoWait[nid] or {}
				infoWait[nid] = nil
				if infoCache[nid] then
					for _, f in ipairs(waiters) do if f then pcall(f, infoCache[nid]) end end
				end
				task.wait(0.05)
			end
			infoWorkers = infoWorkers - 1
		end
		if infoWorkers < 3 then task.spawn(worker) end
	end

	-- teks harga: return label, tipe ("free"|"paid"|"off"|"load")
	local function priceLabel(it, info)
		local ps = it.pstatus
		if ps == "Off Sale" or ps == "OffSale" then return "Off sale", "off" end
		if type(it.price) == "number" and it.price > 0 then return fmtNum(it.price), "paid" end
		if it.price == 0 or ps == "Free" then return "Free", "free" end
		if info then
			if info.IsForSale == false then return "Off sale", "off" end
			if type(info.PriceInRobux) == "number" and info.PriceInRobux > 0 then return fmtNum(info.PriceInRobux), "paid" end
			return "Free", "free"
		end
		return "···", "load"
	end

	-- ---------- thumbnail loader: queue + IsLoaded check + retry (so images aren't blank / don't lag) ----------
	do
		local TQ = { q = {}, n = 0 }
		function U.thumbLoad(img, urls)
			if type(urls) == "string" then urls = { urls } end
			for attempt = 1, 4 do
				if not (img and img.Parent) then return false end
				img.Image = urls[(attempt - 1) % #urls + 1]
				local t0 = os.clock()
				while os.clock() - t0 < 2.5 + attempt do
					if not img.Parent or not alive() then return false end
					if img.IsLoaded then return true end
					task.wait(0.15)
				end
				img.Image = ""
				task.wait(0.25 * attempt)
			end
			return false
		end
		local function worker()
			while #TQ.q > 0 and alive() do
				local j = table.remove(TQ.q, 1)
				if j[1] and j[1].Parent then pcall(U.thumbLoad, j[1], j[2]) end
			end
			TQ.n = TQ.n - 1
		end
		-- 3D avatar preview: drag to rotate, mouse wheel / +/- buttons to zoom, Auto to rotate by itself
		function U.avPreview(parent, o)
			o = o or {}
			local P = {}
			local vf = Instance.new("ViewportFrame")
			vf.BackgroundColor3 = Color3.fromRGB(16, 18, 28)
			vf.Size = o.size or UDim2.new(1, 0, 0, 200)
			vf.Position = o.pos or UDim2.new()
			vf.LayoutOrder = o.order or 0
			vf.Ambient = Color3.fromRGB(170, 170, 185)
			vf.LightColor = Color3.fromRGB(255, 250, 240)
			vf.LightDirection = Vector3.new(-0.6, -0.8, -0.5)
			vf.ZIndex = o.z or 1
			vf.Active = true
			vf.BorderSizePixel = 0
			local uc = Instance.new("UICorner") uc.CornerRadius = UDim.new(0, 10) uc.Parent = vf
			local cam = Instance.new("Camera") cam.FieldOfView = 38 cam.Parent = vf
			vf.CurrentCamera = cam
			vf.Parent = parent
			local model, root, animator, atrack, atrack2, altAt
			local liveParts, liveNames, liveMiss = {}, {}, {} -- for real-time pose sync (see syncLive below)
			local rootCF -- the clone's root CFrame at the last refresh; must be reset (nil) on every refresh() so the old root position isn't used
			local yaw, pitch, dist, base, center = 0.35, 0.12, 8, 8, Vector3.new()
			local auto, drag, last = true, false, nil
			local function refresh()
				if model then pcall(function() model:Destroy() end) model = nil end
				local ch = (o.target and o.target.Character) or (game:GetService("Players").LocalPlayer.Character)
				if not ch then return end
				animator, atrack, atrack2 = nil, nil, nil
				local isR6 = false
				-- idle: R6 = classic idle; R15 = idle from the animation pack the player uses (Animate.idle)
				local idleId
				pcall(function()
					local h0 = ch:FindFirstChildOfClass("Humanoid")
					if h0 and h0.RigType == Enum.HumanoidRigType.R6 then idleId = "rbxassetid://180435571" isR6 = true
					else
						local an = ch:FindFirstChild("Animate")
						local idf = an and an:FindFirstChild("idle")
						local a1 = idf and (idf:FindFirstChild("Animation1") or idf:FindFirstChildOfClass("Animation"))
						idleId = (a1 and a1.AnimationId ~= "" and a1.AnimationId) or "rbxassetid://507766388"
					end
				end)
				pcall(function() ch.Archivable = true end)
				local ok, cl = pcall(function() return ch:Clone() end)
				if not ok or not cl then return end
				for _, d in ipairs(cl:GetDescendants()) do
					if d:IsA("BaseScript") or d:IsA("Sound") or d:IsA("Tool") or d:IsA("ForceField") or d:IsA("BillboardGui") or d:IsA("Highlight") then
						pcall(function() d:Destroy() end)
					elseif d:IsA("BasePart") then
						d.Anchored = true
					end
				end
				local h = cl:FindFirstChildOfClass("Humanoid")
				if h then pcall(function() h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end) end
				cl.Parent = vf
				model = cl
				if h and idleId then
					pcall(function()
						animator = h:FindFirstChildOfClass("Animator") or Instance.new("Animator", h)
						local an = Instance.new("Animation")
						an.AnimationId = idleId
						atrack = animator:LoadAnimation(an)
						atrack.Looped = true
						atrack:Play()
						if isR6 then
							local an2 = Instance.new("Animation")
							an2.AnimationId = "rbxassetid://180435792"
							atrack2 = animator:LoadAnimation(an2)
							atrack2.Looped = false
							altAt = os.clock() + 6 + math.random() * 4
						end
					end)
				end
				root = cl:FindFirstChild("HumanoidRootPart") or cl.PrimaryPart or cl:FindFirstChildWhichIsA("BasePart")
				local okB, cf, size = pcall(function() return cl:GetBoundingBox() end)
				if okB then
					center = cf.Position
					base = math.max(size.Y * 1.35, 5.5)
					if dist < base * 0.4 or dist > base * 3 then dist = base end
				end
				-- list of body parts (other than root) whose pose is copied directly from the real character every frame (see syncLive)
				liveParts, liveNames, liveMiss = {}, {}, {}
				for _, d in ipairs(cl:GetDescendants()) do
					if d:IsA("BasePart") and d ~= root and d.Name ~= "HumanoidRootPart" and not liveParts[d.Name] then
						liveParts[d.Name] = d
						liveNames[#liveNames + 1] = d.Name
					end
				end
				rootCF = nil -- new root from this clone: recompute in syncLive, don't use the previous clone's
			end
			function P.refresh() refresh() end
			local function place()
				local f = root and root.CFrame or CFrame.new()
				local off = Vector3.new(math.sin(yaw) * math.cos(pitch), math.sin(pitch), -math.cos(yaw) * math.cos(pitch)) * dist
				local pos = center + f:VectorToWorldSpace(off)
				cam.CFrame = CFrame.lookAt(pos, center)
			end
			refresh()
			dist = base
			local UIS = game:GetService("UserInputService")
			vf.InputBegan:Connect(function(i)
				if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
					drag, last = true, i.Position
				end
			end)
			local cm = UIS.InputChanged:Connect(function(i)
				if drag and last and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
					local dx, dy = i.Position.X - last.X, i.Position.Y - last.Y
					last = i.Position
					yaw = yaw + dx * 0.012
					pitch = math.clamp(pitch + dy * 0.008, -0.9, 1.1)
				end
			end)
			local ce = UIS.InputEnded:Connect(function(i)
				if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = false end
			end)
			vf.InputChanged:Connect(function(i)
				if i.UserInputType == Enum.UserInputType.MouseWheel then dist = math.clamp(dist - i.Position.Z * base * 0.08, base * 0.45, base * 2.2) end
			end)
			local function mkb(txt, x, w, fn)
				local b = Instance.new("TextButton")
				b.Size = UDim2.fromOffset(w, 20) b.Position = UDim2.new(1, x, 1, -24)
				b.BackgroundColor3 = Color3.fromRGB(10, 12, 20) b.BackgroundTransparency = 0.25
				b.Text = txt b.Font = Enum.Font.GothamBold b.TextSize = 10 b.TextColor3 = Color3.new(1, 1, 1)
				b.AutoButtonColor = false b.ZIndex = (o.z or 1) + 2 b.Parent = vf
				local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 6) c.Parent = b
				b.MouseButton1Click:Connect(fn)
				return b
			end
			local compact = o.size and o.size.X.Scale == 0 and o.size.X.Offset > 0 and o.size.X.Offset < 160
			mkb("+", -28, 24, function() dist = math.clamp(dist - base * 0.15, base * 0.45, base * 2.2) end)
			mkb("-", -56, 24, function() dist = math.clamp(dist + base * 0.15, base * 0.45, base * 2.2) end)
			local ab = mkb(compact and "A" or "Auto", compact and -84 or -100, compact and 24 or 40, function() auto = not auto end)
			if not compact then mkb("Refresh", -168, 60, function() refresh() end) end
			-- real-time: copy the pose (CFrame of each body part) from the real character to the preview clone every frame.
			-- the clone's root is left in place (rootCF): only joint/limb rotations are copied, so walking / jumping / using tools all follow exactly without the preview model moving.
			local function syncLive()
				if not root or #liveNames == 0 then return false end
				local ch = (o.target and o.target.Character) or game:GetService("Players").LocalPlayer.Character
				local rr = ch and ch:FindFirstChild("HumanoidRootPart")
				if not rr then return false end
				rootCF = rootCF or root.CFrame
				local rrCF = rr.CFrame
				for i = 1, #liveNames do
					local nm = liveNames[i]
					local cp = liveParts[nm]
					local rp = cp and ch:FindFirstChild(nm)
					if cp and rp and rp:IsA("BasePart") then
						cp.CFrame = rootCF * rrCF:ToObjectSpace(rp.CFrame)
					end
				end
				return true
			end
			local sig, acc2 = 0, 0
			local rc
			rc = game:GetService("RunService").RenderStepped:Connect(function(dt)
				if not vf.Parent or not alive() then rc:Disconnect() cm:Disconnect() ce:Disconnect() return end
				if auto and not drag then yaw = yaw + dt * 0.7 end
				local okLive = false
				pcall(function() okLive = syncLive() end)
				if not okLive then -- fallback: real character not found (dead / far away) - play idle so it isn't stiffly still
					if animator then pcall(function() animator:StepAnimations(dt) end) end
					if atrack2 and altAt and os.clock() > altAt then
						altAt = os.clock() + 7 + math.random() * 6
						pcall(function()
							atrack:Stop(0.2)
							atrack2:Play(0.2)
							atrack2.Stopped:Once(function() pcall(function() atrack:Play(0.2) end) end)
						end)
					end
				end
				ab.TextColor3 = auto and Color3.fromRGB(110, 235, 170) or Color3.new(1, 1, 1)
				acc2 = acc2 + dt
				if acc2 > 1.2 and model then
					acc2 = 0
					local ch = (o.target and o.target.Character) or game:GetService("Players").LocalPlayer.Character
					local n = ch and #ch:GetDescendants() or 0
					if n ~= sig then sig = n if sig ~= 0 and model then rootCF = nil refresh() end end
				end
				place()
			end)
			P.frame = vf
			return P
		end
		function U.thumbQueue(img, urls)
			if U.skelOver then pcall(U.skelOver, img, 25) end
			TQ.q[#TQ.q + 1] = { img, urls }
			while TQ.n < 6 and TQ.n < #TQ.q do
				TQ.n = TQ.n + 1
				task.spawn(worker)
			end
		end
	end

	-- ===== SKELETON LOADER: kotak placeholder berkilau + progress bar + persen (pengganti teks "Loading...") =====
	do
		local SK = { list = {}, run = false }
		local function pump()
			if SK.run then return end
			SK.run = true
			task.spawn(function()
				while alive() and next(SK.list) do
					local t = os.clock()
					for fr, info in pairs(SK.list) do
						if not fr.Parent then
							SK.list[fr] = nil
						else
							pcall(function() info.gr.Offset = Vector2.new(((t * 0.8 + info.ph) % 2) - 1, 0) end)
							local w = info.watch
							if (w and (not w.Parent or (w.IsLoaded and w.Image ~= ""))) or (info.dead and t > info.dead) then
								pcall(function() fr:Destroy() end)
								SK.list[fr] = nil
							end
						end
					end
					task.wait(1 / 30)
				end
				SK.run = false
			end)
		end
		local function crn(o, r) local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, r) c.Parent = o end
		function U.skel(parent, size, pos, radius, z)
			local f = Instance.new("Frame")
			f.Name = "rvSkel"
			f.BackgroundColor3 = Color3.fromRGB(32, 38, 52)
			f.BorderSizePixel = 0
			f.Size = size or UDim2.fromScale(1, 1)
			f.Position = pos or UDim2.new()
			f.ZIndex = z or 5
			f.ClipsDescendants = true
			crn(f, radius or 8)
			local sh = Instance.new("Frame")
			sh.Name = "sh" sh.Size = UDim2.fromScale(1, 1) sh.BackgroundColor3 = Color3.new(1, 1, 1) sh.BorderSizePixel = 0 sh.ZIndex = f.ZIndex
			crn(sh, radius or 8)
			local gr = Instance.new("UIGradient")
			gr.Rotation = 20
			gr.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.35, 1), NumberSequenceKeypoint.new(0.5, 0.84), NumberSequenceKeypoint.new(0.65, 1), NumberSequenceKeypoint.new(1, 1) })
			gr.Parent = sh
			sh.Parent = f
			f.Parent = parent
			SK.list[f] = { gr = gr, ph = math.random() * 2 }
			pump()
			return f
		end
		-- skeleton over the image until the image is fully loaded
		function U.skelOver(img, maxSec)
			if not (img and img.Parent) then return end
			local f = U.skel(img, UDim2.fromScale(1, 1), UDim2.new(), 8, (img.ZIndex or 1) + 3)
			local info = SK.list[f]
			if info then info.watch = img info.dead = os.clock() + (maxSec or 30) end
			return f
		end
		local function accent()
			local ok, c = pcall(function() return U.accCol() end)
			return (ok and typeof(c) == "Color3") and c or Color3.fromRGB(110, 200, 255)
		end
		-- large skeleton box + status text + percent + progress bar (for video / downloads)
		function U.progress(parent, pos, size, label, z)
			z = z or 6
			local box = Instance.new("Frame")
			box.Name = "rvProg" box.BackgroundTransparency = 1 box.Position = pos or UDim2.new() box.Size = size or UDim2.fromScale(1, 1) box.ZIndex = z
			box.Parent = parent
			U.skel(box, UDim2.new(1, 0, 1, -40), UDim2.new(), 10, z)
			local function tl(p, sz, al, txt, font)
				local t = Instance.new("TextLabel")
				t.BackgroundTransparency = 1 t.Position = p t.Size = sz t.Font = font t.TextSize = 11 t.TextXAlignment = al t.TextColor3 = Color3.fromRGB(200, 210, 230) t.Text = txt t.ZIndex = z + 1 t.TextTruncate = Enum.TextTruncate.AtEnd
				t.Parent = box
				return t
			end
			local st = tl(UDim2.new(0, 2, 1, -34), UDim2.new(1, -54, 0, 16), Enum.TextXAlignment.Left, label or "Loading...", Enum.Font.GothamBold)
			local pl = tl(UDim2.new(1, -52, 1, -34), UDim2.fromOffset(50, 16), Enum.TextXAlignment.Right, "0%", Enum.Font.GothamBlack)
			local track = Instance.new("Frame")
			track.BackgroundColor3 = Color3.fromRGB(32, 38, 52) track.BorderSizePixel = 0 track.Position = UDim2.new(0, 0, 1, -10) track.Size = UDim2.new(1, 0, 0, 6) track.ZIndex = z + 1
			crn(track, 3) track.Parent = box
			local fill = Instance.new("Frame")
			fill.BackgroundColor3 = accent() fill.BorderSizePixel = 0 fill.Size = UDim2.fromScale(0, 1) fill.ZIndex = z + 2
			crn(fill, 3) fill.Parent = track
			local P = { pct = 0, fin = false }
			function P.set(p, txt)
				p = math.clamp(p, 0, 100)
				P.pct = p
				pcall(function() fill.Size = UDim2.fromScale(p / 100, 1) pl.Text = math.floor(p + 0.5) .. "%" if txt then st.Text = txt end end)
			end
			function P.auto(maxp, tau)
				local t0 = os.clock()
				task.spawn(function()
					while not P.fin and alive() and box.Parent do
						local p = (maxp or 92) * (1 - math.exp(-(os.clock() - t0) / (tau or 2.5)))
						if p > P.pct then P.set(p) end
						task.wait(0.08)
					end
				end)
			end
			function P.destroy() P.fin = true pcall(function() box:Destroy() end) end
			function P.done(txt) P.fin = true P.set(100, txt) task.delay(0.25, function() pcall(function() box:Destroy() end) end) end
			function P.fail(txt) P.fin = true pcall(function() fill.BackgroundColor3 = Color3.fromRGB(230, 90, 90) st.Text = txt or "Failed" end) task.delay(2.5, function() pcall(function() box:Destroy() end) end) end
			return P
		end
		-- skeleton card inside the grid + thin bar & percent above the grid; stops by itself when cond() is true (or 40 sec)
		function U.waiting(grid, cond, n)
			local W = { cards = {}, on = true }
			local host = grid and grid.Parent
			if not host then return W end
			local gl = grid:FindFirstChildOfClass("UIGridLayout")
			local cs = gl and gl.CellSize or UDim2.fromOffset(104, 104)
			for i = 1, n or 9 do
				local c = Instance.new("Frame")
				c.Name = "rvSkelCard" c.BackgroundColor3 = Color3.fromRGB(22, 26, 38) c.BorderSizePixel = 0 c.Size = cs c.LayoutOrder = 1000000 + i
				crn(c, 10)
				U.skel(c, UDim2.new(1, -8, 0.6, 0), UDim2.fromOffset(4, 4), 8, 3)
				U.skel(c, UDim2.new(0.8, 0, 0, 8), UDim2.new(0, 4, 0.6, 12), 4, 3)
				U.skel(c, UDim2.new(0.5, 0, 0, 8), UDim2.new(0, 4, 0.6, 26), 4, 3)
				c.Parent = grid
				W.cards[#W.cards + 1] = c
			end
			local gy = grid.Position.Y.Offset
			local track = Instance.new("Frame")
			track.BackgroundColor3 = Color3.fromRGB(32, 38, 52) track.BorderSizePixel = 0 track.Position = UDim2.fromOffset(0, gy - 4) track.Size = UDim2.new(1, 0, 0, 3) track.ZIndex = 40
			track.Parent = host
			local fill = Instance.new("Frame")
			fill.BackgroundColor3 = accent() fill.BorderSizePixel = 0 fill.Size = UDim2.fromScale(0, 1) fill.ZIndex = 41
			fill.Parent = track
			local pl = Instance.new("TextLabel")
			pl.BackgroundColor3 = Color3.fromRGB(14, 17, 26) pl.BackgroundTransparency = 0.25 pl.BorderSizePixel = 0 pl.AnchorPoint = Vector2.new(1, 0) pl.Position = UDim2.new(1, -6, 0, gy + 4) pl.Size = UDim2.fromOffset(44, 16)
			pl.Font = Enum.Font.GothamBlack pl.TextSize = 10 pl.TextColor3 = Color3.fromRGB(220, 230, 245) pl.Text = "0%" pl.ZIndex = 42
			crn(pl, 8) pl.Parent = host
			function W.stop()
				if not W.on then return end
				W.on = false
				for _, c in ipairs(W.cards) do pcall(function() c:Destroy() end) end
				pcall(function() fill.Size = UDim2.fromScale(1, 1) pl.Text = "100%" end)
				task.delay(0.25, function() pcall(function() track:Destroy() pl:Destroy() end) end)
			end
			local t0 = os.clock()
			task.spawn(function()
				while W.on and alive() and track.Parent do
					local p = 92 * (1 - math.exp(-(os.clock() - t0) / 2.4))
					pcall(function() fill.Size = UDim2.fromScale(p / 100, 1) pl.Text = math.floor(p) .. "%" end)
					local okc, stop = pcall(function() return cond and cond() end)
					if (okc and stop) or os.clock() - t0 > 40 then break end
					task.wait(0.08)
				end
				W.stop()
			end)
			return W
		end
	end

	do -- (wrapped so it doesn't exceed the 200 local limit)
	-- ---------- live catalog (cara kerja sama seperti game katalog: SearchCatalog + sort + filter harga + featured) ----------
	local SORTS = {
		{ key = "Popular", label = "Sort: Popular" },
		{ key = "PriceLow", label = "Sort: Price low" },
		{ key = "PriceHigh", label = "Sort: Price high" },
		{ key = "New", label = "Sort: Newest" },
	}
	local PRICES = {
		{ key = "Paid", label = "Filter: Paid" },
		{ key = "Free", label = "Filter: Free" },
		{ key = "All", label = "Filter: All" },
	}
	local CAT_TYPES = {
		Hats = { "Hat" }, Hair = { "HairAccessory" }, Shirts = { "Shirt" }, Pants = { "Pants" }, TShirts = { "TShirt" },
		Accessories = { "NeckAccessory", "ShoulderAccessory", "FrontAccessory", "BackAccessory", "WaistAccessory" },
		Gear = { "Gear" }, Face = { "FaceAccessory" }, Back = { "BackAccessory" }, Shoulder = { "ShoulderAccessory" }, Waist = { "WaistAccessory" },
	}
	local BUNDLE_TYPES = { Bundles = { "BodyParts" }, Heads = { "DynamicHead", "DynamicHeadAvatar" }, Animations = { "Animations" } }
	local FEATURED_SRC = { "Hats", "Hair", "Heads", "Shirts", "Pants", "TShirts", "Accessories", "Bundles", "Gear" }
	local function enumList(enumT, names)
		local out = {}
		for _, n in ipairs(names) do
			local okE, e = pcall(function() return enumT[n] end)
			if okE and e then out[#out + 1] = e end
		end
		return out
	end
	local function restrOf(it)
		local r = it.ItemRestrictions or it.itemRestrictions or it.Restrictions
		local txt = ""
		if type(r) == "table" then
			for _, v in pairs(r) do txt = txt .. " " .. tostring(v) end
		elseif r ~= nil then
			txt = tostring(r)
		end
		txt = txt:lower()
		if txt:find("limitedunique", 1, true) or txt:find("limited_unique", 1, true) then return "LTD U" end
		if txt:find("limited", 1, true) or txt:find("collectible", 1, true) then return "LTD" end
		return nil
	end
	local function parsePage(page, catKey)
		local out = {}
		if type(page) ~= "table" then return out end
		for _, it in ipairs(page) do
			local id = tonumber(it.Id or it.id)
			local itype = tostring(it.ItemType or it.itemType or "Asset")
			if id then
				out[#out + 1] = {
					id = id, name = tostring(it.Name or it.name or ("Item " .. id)), cat = catKey or "Search",
					price = tonumber(it.Price), lowest = tonumber(it.LowestPrice or it.lowestPrice), pstatus = it.PriceStatus, creator = it.CreatorName or it.creatorName, restr = restrOf(it),
					kind = itype:find("Bundle", 1, true) and "Bundle" or "Asset", live = true,
				}
			end
		end
		return out
	end
	local function openOne(catKey, keyword, sortKey, priceKey, creator)
		local p = CatalogSearchParams.new()
		if creator and creator ~= "" then
			pcall(function() p.CreatorName = creator end)
			pcall(function() p.IncludeOffSale = true end)
		end
		keyword = (keyword and keyword ~= "") and keyword or nil
		if keyword then p.SearchKeyword = keyword end
		if catKey == "Limited" then
			pcall(function() p.CategoryFilter = Enum.CatalogCategoryFilter.Collectibles end)
			pcall(function() p.IncludeOffSale = true end)
			p.SortType = keyword and Enum.CatalogSortType.Relevance or Enum.CatalogSortType.Bestselling
			if not keyword then pcall(function() p.SortAggregation = Enum.CatalogSortAggregation.AllTime end) end
		elseif BUNDLE_TYPES[catKey] then
			p.BundleTypes = enumList(Enum.BundleType, BUNDLE_TYPES[catKey])
			p.SortType = keyword and Enum.CatalogSortType.Relevance or Enum.CatalogSortType.Bestselling
			if not keyword then pcall(function() p.SortAggregation = Enum.CatalogSortAggregation.PastMonth end) end
		else
			p.AssetTypes = enumList(Enum.AvatarAssetType, CAT_TYPES[catKey] or CAT_TYPES.Accessories)
			if keyword then p.SortType = Enum.CatalogSortType.Relevance
			elseif sortKey == "PriceLow" then p.SortType = Enum.CatalogSortType.PriceLowToHigh
			elseif sortKey == "PriceHigh" then p.SortType = Enum.CatalogSortType.PriceHighToLow
			elseif sortKey == "New" then p.SortType = Enum.CatalogSortType.RecentlyCreated
			else
				p.SortType = Enum.CatalogSortType.Bestselling
				pcall(function() p.SortAggregation = Enum.CatalogSortAggregation.PastMonth end)
			end
			if priceKey == "Free" then p.MaxPrice = 0
			elseif priceKey == "All" then -- no limit
			else p.MinPrice = 1 end
		end
		local pages = AvatarEditorService:SearchCatalog(p)
		return pages, parsePage(pages:GetCurrentPage(), catKey)
	end
	local function shuffle(t)
		for i = #t, 2, -1 do
			local j = math.random(1, i)
			t[i], t[j] = t[j], t[i]
		end
		return t
	end
	-- return pages, firstItems | nil, err
	local function liveOpen(catKey, keyword, sortKey, priceKey, creator)
		if not AvatarEditorService then return nil, "live catalog unavailable" end
		if catKey == "Featured" then
			local multi, items = { multi = {} }, {}
			for _, c in ipairs(FEATURED_SRC) do
				local ok, pg, its = pcall(openOne, c, keyword, sortKey, priceKey, creator)
				task.wait(0.12)
				if ok and pg then
					multi.multi[#multi.multi + 1] = { p = pg, cat = c, fin = false }
					for _, x in ipairs(its) do items[#items + 1] = x end
				end
			end
			if #multi.multi == 0 then return nil, "failed" end
			return multi, shuffle(items)
		end
		local ok, pg, its = pcall(openOne, catKey, keyword, sortKey, priceKey, creator)
		if not ok or not pg then return nil, tostring(pg or "failed") end
		return pg, its
	end
	local function advance(pages, catKey)
		local ok = pcall(function() pages:AdvanceToNextPageAsync() end)
		if not ok then return {}, true end
		local okP, page = pcall(function() return pages:GetCurrentPage() end)
		local fin = false
		pcall(function() fin = pages.IsFinished end)
		return okP and parsePage(page, catKey) or {}, fin
	end
	local function liveNext(pages, catKey)
		if pages.multi then
			local items, allFin = {}, true
			for _, m in ipairs(pages.multi) do
				if not m.fin then
					local its, fin = advance(m.p, m.cat)
					m.fin = fin
					for _, x in ipairs(its) do items[#items + 1] = x end
				end
				if not m.fin then allFin = false end
			end
			return shuffle(items), allFin
		end
		return advance(pages, catKey)
	end

	U.ccatInfoQ = __rvT1_2.getInfo
	U.ccatLive = { open = liveOpen, nxt = liveNext, presets = __rvT1_2.CCAT_PRESETS, sorts = SORTS, prices = PRICES }
	end

	-- ===== Advanced catalog avatar: cache + asset queue (low lag), view/buy, bundle parts, save avatar, auto-load, share to RV users =====
	do
		local X = { tpl = {}, pend = {}, active = 0, peers = {} }
		-- asset cache: download once, afterwards just Clone (queue max 2 concurrent downloads)
		function U.ccatObjs(id)
			id = tonumber(id)
			if not id then return nil end
			local c = X.tpl[id]
			if c == nil then
				if X.pend[id] then
					local t0 = os.clock()
					while X.pend[id] and os.clock() - t0 < 25 do task.wait(0.1) end
					c = X.tpl[id]
				else
					X.pend[id] = true
					local t0 = os.clock()
					while X.active >= 2 and os.clock() - t0 < 25 do task.wait(0.08) end
					X.active = X.active + 1
					local ok, objs = pcall(loadAssetObjs, id)
					X.active = X.active - 1
					if ok and objs then
						local keep = {}
						for _, o in ipairs(objs) do
							local okC, cl = pcall(function() return o:Clone() end)
							if okC and cl then keep[#keep + 1] = cl end
							pcall(function() o:Destroy() end)
						end
						if #keep > 0 then X.tpl[id] = keep end
					end
					X.pend[id] = nil
					c = X.tpl[id]
					task.wait(0.03)
				end
			end
			if not c then return nil end
			local out = {}
			for _, o in ipairs(c) do out[#out + 1] = o:Clone() end
			return out
		end

		-- product info (name, creator, price, description); Asset or Bundle
		X.info = {}
		-- number with dot thousands separator: 17000 -> 17.000
		function U.fmtNum(n)
			n = math.floor(tonumber(n) or 0)
			local str = tostring(n)
			local out = str:reverse():gsub("(%d%d%d)", "%1."):reverse()
			return (out:gsub("^%.", ""))
		end
		-- most accurate price from GetProductInfo: limited = lowest resale price if any, off sale, free, or Robux
		function U.priceFromInfo(info)
			if type(info) ~= "table" then return nil end
			local cd = info.CollectiblesItemDetails
			local lim = info.IsLimited or info.IsLimitedUnique or (type(cd) == "table")
			local resale = type(cd) == "table" and tonumber(cd.CollectibleLowestResalePrice or cd.LowestResalePrice) or nil
			if lim then
				if resale and resale > 0 then return "R$ " .. U.fmtNum(resale), "paid" end
				if info.IsForSale == false then return "Resale only", "off" end
			end
			if info.IsForSale == false then return "Off sale", "off" end
			local pr = tonumber(info.PriceInRobux)
			if pr and pr > 0 then return "R$ " .. U.fmtNum(pr), "paid" end
			if info.IsPublicDomain or pr == 0 or info.IsFree then return "Free", "free" end
			return nil
		end
		function U.ccatGetInfo(id, kind, cb)
			local k = (kind or "Asset") .. id
			if X.info[k] then task.defer(cb, X.info[k]) return end
			task.spawn(function()
				local ok, res = pcall(function()
					return MarketplaceService:GetProductInfo(id, kind == "Bundle" and Enum.InfoType.Bundle or Enum.InfoType.Asset)
				end)
				if ok and type(res) == "table" then X.info[k] = res end
				cb(ok and type(res) == "table" and res or nil)
			end)
		end
		function U.ccatBuy(id, kind)
			id = tonumber(id)
			if not id then return false end
			local ok = pcall(function()
				if kind == "Bundle" then MarketplaceService:PromptBundlePurchase(player, id) else MarketplaceService:PromptPurchase(player, id) end
			end)
			if not ok then
				-- fallback: buka halaman item di browser Roblox
				local url = "https://www.roblox.com/" .. (kind == "Bundle" and "bundles/" or "catalog/") .. id
				local ok2 = pcall(function() game:GetService("GuiService"):OpenBrowserWindow(url) end)
				if not ok2 then pcall(function() if setclipboard then setclipboard(url) elseif toclipboard then toclipboard(url) end end) end
				if U.note then U.note(ok2 and "Buy prompt blocked - opened the item page" or "Buy prompt blocked - link copied") end
			end
			return ok
		end

		-- bundle contents: each asset + its body part (Torso / Arm / Leg / Head / Face) so they can be used one by one
		X.PART = { [17] = "Head", [18] = "Face", [27] = "Torso", [28] = "RightArm", [29] = "LeftArm", [30] = "LeftLeg", [31] = "RightLeg" }
		X.PART[79] = "Head"
		X.PART[48], X.PART[50], X.PART[51], X.PART[52], X.PART[53], X.PART[54], X.PART[55] = "ClimbAnimation", "FallAnimation", "IdleAnimation", "JumpAnimation", "RunAnimation", "SwimAnimation", "WalkAnimation"
		function U.ccatBundleItems(bundleId, cb)
			task.spawn(function()
				local ok, det = pcall(function() return game:GetService("AssetService"):GetBundleDetailsAsync(bundleId) end)
				local out, seen = {}, {}
				local function add(id, name, field)
					id = tonumber(id)
					if not id or id <= 0 or seen[id] then return end
					seen[id] = true
					out[#out + 1] = { id = id, name = name, field = field }
				end
				local FIELDS = { "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg", "Face" }
				local EXTRA = { "Shirt", "Pants", "GraphicTShirt", "IdleAnimation", "WalkAnimation", "RunAnimation", "JumpAnimation", "FallAnimation", "ClimbAnimation", "SwimAnimation" }
				if ok and type(det) == "table" then
					for _, bi in ipairs(det.Items or {}) do
						if bi.Type == "Asset" then add(bi.Id, tostring(bi.Name or "")) end
					end
					for _, bi in ipairs(det.Items or {}) do
						if bi.Type == "UserOutfit" then
							local okO, od = pcall(function() return Players:GetHumanoidDescriptionFromOutfitId(bi.Id) end)
							if okO and od then
								for _, f in ipairs(FIELDS) do local v = od[f] if v and v > 0 then add(v, nil, (f ~= "Face") and f or "Face") end end
								for _, f in ipairs(EXTRA) do local okF, v = pcall(function() return od[f] end) if okF and v and v > 0 then add(v, nil, (f:find("Animation")) and f or nil) end end
								local okA, accs = pcall(function() return od:GetAccessories(true) end)
								if okA and type(accs) == "table" then
									for _, a in ipairs(accs) do add(a.AssetId) end
								end
							end
						end
					end
				end
				for _, row in ipairs(out) do
					local okI, info = pcall(function() return MarketplaceService:GetProductInfo(row.id, Enum.InfoType.Asset) end)
					if okI and type(info) == "table" then
						row.name = row.name and row.name ~= "" and row.name or tostring(info.Name or "")
						row.typeId = tonumber(info.AssetTypeId)
						row.field = row.field or X.PART[row.typeId or 0]
					end
					row.name = (row.name and row.name ~= "") and row.name or ("Item " .. row.id)
					task.wait(0.03)
				end
				cb(out)
			end)
		end
		-- short log for debugging avatar application (can be copied from the LOG button in the View panel)
		U._clog = {}
		function U.ccatLog(...)
			local parts = {}
			for i = 1, select("#", ...) do parts[i] = tostring((select(i, ...))) end
			local line = os.date("%H:%M:%S") .. "  " .. table.concat(parts, " ")
			table.insert(U._clog, line)
			while #U._clog > 80 do table.remove(U._clog, 1) end
		end
		-- sample model from HumanoidDescription (Roblox builds the body parts, so it doesn't depend on asset download permission)
		function U.ccatDummy(fields, rig)
			local d
			if typeof(fields) == "Instance" then d = fields
			else
				d = Instance.new("HumanoidDescription")
				for f, v in pairs(fields) do pcall(function() d[f] = v end) end
			end
			local m, done = nil, false
			task.spawn(function()
				local ok, r = pcall(function() return Players:CreateHumanoidModelFromDescription(d, rig or Enum.HumanoidRigType.R15) end)
				if ok then m = r else U.ccatLog("dummy FAILED:", r) end
				done = true
			end)
			local t0 = os.clock()
			while not done and os.clock() - t0 < 25 do task.wait(0.1) end
			if not done then U.ccatLog("dummy TIMEOUT (25s)") elseif m then U.ccatLog("dummy ok, children:", #m:GetChildren()) end
			return m
		end
		-- replace one R15 limb with a MeshPart from the asset (old part is saved, Motor6D joints moved); can be restored
		function U.ccatReplacePart(ch, src, key)
			local old = ch and ch:FindFirstChild(src.Name)
			if not (old and old:IsA("BasePart") and src:IsA("BasePart")) then
				U.ccatLog("replace skipped:", src and src.Name, "old=", old and old.ClassName or "nil", "src=", src and src.ClassName or "nil")
				return false
			end
			local new = src:Clone()
			for _, d in ipairs(new:GetDescendants()) do
				if d:IsA("BaseScript") or d:IsA("JointInstance") then pcall(function() d:Destroy() end) end
			end
			new.Anchored, new.CanCollide, new.Massless = false, old.CanCollide, old.Massless
			new.CFrame = old.CFrame
			new:SetAttribute("ccatKey", key)
			local R = { old = old, new = new, joints = {}, moved = {} }
			new.Parent = ch
			for _, j in ipairs(ch:GetDescendants()) do
				if j:IsA("JointInstance") then
					if j.Part0 == old then
						R.joints[#R.joints + 1] = { inst = j, prop = "Part0", val = old }
						local at = j:IsA("Motor6D") and new:FindFirstChild(j.Name .. "RigAttachment")
						if at then R.joints[#R.joints + 1] = { inst = j, prop = "C0", val = j.C0 } pcall(function() j.C0 = at.CFrame end) end
						pcall(function() j.Part0 = new end)
					end
					if j.Part1 == old then
						R.joints[#R.joints + 1] = { inst = j, prop = "Part1", val = old }
						local at = j:IsA("Motor6D") and new:FindFirstChild(j.Name .. "RigAttachment")
						if at then R.joints[#R.joints + 1] = { inst = j, prop = "C1", val = j.C1 } pcall(function() j.C1 = at.CFrame end) end
						pcall(function() j.Part1 = new end)
					end
				elseif j:IsA("WeldConstraint") then
					if j.Part0 == old then R.joints[#R.joints + 1] = { inst = j, prop = "Part0", val = old } pcall(function() j.Part0 = new end) end
					if j.Part1 == old then R.joints[#R.joints + 1] = { inst = j, prop = "Part1", val = old } pcall(function() j.Part1 = new end) end
				end
			end
			-- wajah: kepala klasik memakai decal lama; kepala dinamis (FaceControls) menyembunyikannya
			if src.Name == "Head" then
				local dyn = src:FindFirstChildWhichIsA("FaceControls") ~= nil
				local sd = src:FindFirstChildWhichIsA("Decal")
				for _, d in ipairs(old:GetChildren()) do
					if d:IsA("Decal") and not d:GetAttribute("ccatKey") then
						if dyn or sd then R.moved[#R.moved + 1] = d d.Parent = nil
						else R.moved[#R.moved + 1] = d d.Parent = new end
					end
				end
			end
			old.Parent = nil
			U.ccatLog("replaced", src.Name, "mesh=", src:IsA("MeshPart") and src.MeshId or "-")
			ccat._partOld = ccat._partOld or {}
			local list = ccat._partOld[key] or {}
			list[#list + 1] = { replaced = R }
			ccat._partOld[key] = list
			return true
		end
		-- swap head (head from catalog / copy avatar)
		function U.ccatSwapHead(ch, src, key)
			local head = ch and ch:FindFirstChild("Head")
			if not (head and src and src:IsA("BasePart")) then return false end
			if head:IsA("MeshPart") and src:IsA("MeshPart") then return U.ccatReplacePart(ch, src, key) end
			local sm0, sm1 = head:FindFirstChildOfClass("SpecialMesh"), src:FindFirstChildOfClass("SpecialMesh")
			if not sm0 then return false end
			local mId, tId
			if sm1 then mId, tId = sm1.MeshId, sm1.TextureId
			elseif src:IsA("MeshPart") then mId, tId = src.MeshId, src.TextureID
			else return false end
			ccat._partOld = ccat._partOld or {}
			local list = ccat._partOld[key] or {}
			list[#list + 1] = { part = head, sm = sm0, smMesh = sm0.MeshId, smTex = sm0.TextureId }
			ccat._partOld[key] = list
			if not sm1 then pcall(function() sm0.MeshType = Enum.MeshType.FileMesh end) end
			sm0.MeshId, sm0.TextureId = mId, tId
			return true
		end
		-- HEAD = visual only: hide the old head, attach the new head (Massless, no collision, no ApplyDescription) -> no lag, no teleport
		function U.ccatVisualHead(rec, key, ch, hum)
			local head = ch:FindFirstChild("Head")
			if not (head and head:IsA("BasePart")) then return false, "character has no head yet" end
			local dm, ownDm = rec.dummy, false
			local roots, objs = {}, nil
			if not dm then dm = U.ccatDummy({ Head = rec.id }, hum.RigType) ownDm = dm ~= nil end
			if dm then roots[1] = dm end
			if #roots == 0 then objs = U.ccatObjs(rec.id) if objs then roots = objs end end
			local function done() if ownDm and dm then pcall(function() dm:Destroy() end) end if objs then for _, o in ipairs(objs) do pcall(function() o:Destroy() end) end end end
			local src
			for _, folder in ipairs({ "R15ArtistIntent", "R15Fixed" }) do
				for _, o in ipairs(roots) do
					local f = o.Name == folder and o or o:FindFirstChild(folder, true)
					local x = f and f:FindFirstChild("Head", true)
					if x and x:IsA("BasePart") then src = x break end
				end
				if src then break end
			end
			if not src then
				for _, o in ipairs(roots) do
					local x = (o:IsA("BasePart") and o.Name == "Head" and o) or o:FindFirstChild("Head", true)
					if x and x:IsA("BasePart") then src = x break end
				end
			end
			if not src then
				for _, o in ipairs(roots) do
					local x = (o:IsA("MeshPart") and o) or o:FindFirstChildWhichIsA("MeshPart", true)
					if x then src = x break end
				end
			end
			if not src then done() U.ccatLog("visual head: no source for", rec.id) return false, "Could not load this head (asset blocked or unavailable). Tap LOG to copy details." end
			local new = src:Clone()
			done()
			for _, d in ipairs(new:GetDescendants()) do
				if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("ModuleScript") or d:IsA("Motor6D") or d:IsA("JointInstance") or d:IsA("WeldConstraint") then pcall(function() d:Destroy() end) end
			end
			new.Name = "ccatHead"
			new:SetAttribute("ccatKey", key)
			new.Anchored, new.CanCollide, new.CanTouch, new.CanQuery, new.Massless, new.CastShadow = false, false, false, false, true, false
			pcall(function() new.CustomPhysicalProperties = PhysicalProperties.new(0.001, 0, 0, 0, 0) end)
			local a0, a1 = head:FindFirstChild("NeckRigAttachment"), new:FindFirstChild("NeckRigAttachment")
			local cf = head.CFrame
			if a0 and a1 and a0:IsA("Attachment") and a1:IsA("Attachment") then cf = head.CFrame * a0.CFrame * a1.CFrame:Inverse() end
			new.CFrame = cf
			-- classic face: if the new head doesn't carry a face, move the old face over
			if not new:FindFirstChildWhichIsA("Decal") then
				for _, d in ipairs(head:GetChildren()) do
					if d:IsA("Decal") and not d:GetAttribute("ccatKey") then local c = d:Clone() c:SetAttribute("ccatKey", key) c.Parent = new break end
				end
			end
			new.Parent = ch
			local w = Instance.new("WeldConstraint")
			w.Part0, w.Part1 = head, new
			w.Parent = new
			local V = { old = head, new = new, tr = head.Transparency }
			head.Transparency = 1
			V.conn = head:GetPropertyChangedSignal("Transparency"):Connect(function() if head.Transparency ~= 1 then head.Transparency = 1 end end)
			ccat._partOld = ccat._partOld or {}
			local list = ccat._partOld[key] or {}
			list[#list + 1] = { vhead = V }
			ccat._partOld[key] = list
			ccat.on[key] = { id = rec.id, name = rec.name, kind = "Part", field = "Head" }
			U.ccatLog("visual head applied", rec.id, "mesh=", src:IsA("MeshPart") and src.MeshId or "special")
			return true
		end
		function U.ccatWearPart0(rec)
			local ch = player.Character
			local hum = ch and ch:FindFirstChildOfClass("Humanoid")
			if not hum then return false, "character not found yet" end
			if not rec.field then return false, "not a body part" end
			local key = rec.key or ("p" .. rec.id)
			if ccat.on[key] then U.ccatUnequip(key) return false end
			-- one slot, one asset: remove the old one in the same slot
			for k, r in pairs(ccat.on) do
				if r.kind == "Part" and r.field == rec.field then U.ccatUnequip(k) end
			end
			local R6 = hum.RigType == Enum.HumanoidRigType.R6
			if rec.field == "Head" then
				local okV, a, b = pcall(U.ccatVisualHead, rec, key, ch, hum)
				if okV then return a, b end
				U.ccatLog("visual head error:", tostring(a))
				return false, "Could not apply this head. Tap LOG to copy details."
			end
			if (rec.field == "Face") and not R6 then
				-- kepala dinamis / wajah: terapkan lewat HumanoidDescription (cara resmi Roblox, FaceControls ikut), lalu cek hasilnya
				local h0 = ch:FindFirstChild("Head")
				local m0 = h0 and h0:IsA("MeshPart") and h0.MeshId or nil
				local f0 = h0 and h0:FindFirstChildWhichIsA("Decal")
				local f0t = f0 and f0.Texture
				local stash = {}
				for _, c in ipairs(ch:GetChildren()) do
					if c:GetAttribute("ccatKey") ~= nil and (c:IsA("Accessory") or c:IsA("Hat") or c:IsA("Clothing") or c:IsA("ShirtGraphic")) then stash[#stash + 1] = c end
				end
				for _, c in ipairs(stash) do c.Parent = nil end
				local snap
				local rootP = ch:FindFirstChild("HumanoidRootPart")
				local rcf = rootP and rootP.CFrame
				local wasA = rootP and rootP.Anchored
				if rootP then rootP.Anchored = true end
				local okD, eD = pcall(function()
					local d = hum:GetAppliedDescription()
					snap = d[rec.field]
					d[rec.field] = rec.id
					hum:ApplyDescription(d)
				end)
				task.wait(0.25)
				do
					local r2 = ch:FindFirstChild("HumanoidRootPart")
					if r2 and rcf then
						r2.CFrame = rcf
						r2.AssemblyLinearVelocity = Vector3.zero
						r2.Anchored = wasA == true
					end
				end
				for _, c in ipairs(stash) do
					if c:IsA("Accessory") or c:IsA("Hat") then pcall(function() hum:AddAccessory(c) end) end
					if c.Parent ~= ch then pcall(function() c.Parent = ch end) end
				end
				local h1 = ch:FindFirstChild("Head")
				local changed = okD and h1 ~= nil
				if changed and rec.field == "Head" then
					changed = (h1 ~= h0) or (h1:IsA("MeshPart") and h1.MeshId ~= m0)
				elseif changed then
					local f1 = h1:FindFirstChildWhichIsA("Decal")
					changed = (h1 ~= h0) or (f1 ~= f0) or (f1 and f1.Texture ~= f0t) or (snap ~= rec.id)
				end
				U.ccatLog("desc-apply", rec.field, rec.id, "ok=", tostring(okD), tostring(eD), "changed=", tostring(changed))
				if changed then
					ccat._descSnap = ccat._descSnap or {}
					ccat._descSnap[key] = { [rec.field] = snap }
					ccat.on[key] = { id = rec.id, name = rec.name, kind = "Part", field = rec.field }
					return true
				elseif okD and snap ~= nil then
					pcall(function() local d = hum:GetAppliedDescription() d[rec.field] = snap hum:ApplyDescription(d) end)
				end
			end
			if rec.field:find("Animation") then
				if R6 then return false, "Animations: R15 only" end
				local d = hum:GetAppliedDescription()
				ccat._descSnap = ccat._descSnap or {}
				ccat._descSnap[key] = { [rec.field] = d[rec.field] }
				d[rec.field] = rec.id
				if not pcall(function() hum:ApplyDescription(d) end) then ccat._descSnap[key] = nil return false, "failed to apply" end
				ccat.on[key] = { id = rec.id, name = rec.name, kind = "Part", field = rec.field }
				return true
			end
			-- part source: sample model from Roblox (primary), or downloaded asset (backup)
			local roots, dm, ownDm, objs = {}, rec.dummy, false, nil
			if not dm then dm = U.ccatDummy({ [rec.field] = rec.id }, hum.RigType) ownDm = dm ~= nil end
			if dm then roots[1] = dm end
			if #roots == 0 then
				objs = U.ccatObjs(rec.id)
				if objs then roots = objs end
			end
			if #roots == 0 then
				U.ccatLog("no source for", rec.field, rec.id, "- dummy and GetObjects both failed")
				return false, "Could not build this part: Roblox would not load the asset (blocked or unavailable). Tap LOG to copy details."
			end
			local function destroyAll()
				if ownDm and dm then pcall(function() dm:Destroy() end) end
				if objs then for _, o in ipairs(objs) do pcall(function() o:Destroy() end) end end
			end
			local function find(nm)
				for _, folder in ipairs({ "R15ArtistIntent", "R15Fixed" }) do
					for _, o in ipairs(roots) do
						local f = o.Name == folder and o or o:FindFirstChild(folder, true)
						local x = f and f:FindFirstChild(nm, true)
						if x and x:IsA("BasePart") then return x end
					end
				end
				for _, o in ipairs(roots) do
					local x = (o:IsA("BasePart") and o.Name == nm and o) or o:FindFirstChild(nm, true)
					if x and x:IsA("BasePart") then return x end
				end
			end
			local did = 0
			if rec.field == "Face" then
				local head = ch:FindFirstChild("Head")
				local dec
				local dh = dm and dm:FindFirstChild("Head")
				dec = dh and dh:FindFirstChildWhichIsA("Decal")
				if not dec then for _, o in ipairs(roots) do dec = (o:IsA("Decal") and o) or o:FindFirstChildWhichIsA("Decal", true) if dec then break end end end
				if head and dec then
					ccat._partOld = ccat._partOld or {}
					local olds = {}
					for _, d in ipairs(head:GetChildren()) do
						if d:IsA("Decal") and not d:GetAttribute("ccatKey") then olds[#olds + 1] = d d.Parent = nil end
					end
					local c = dec:Clone()
					c.Name = "face"
					c:SetAttribute("ccatKey", key)
					c.Parent = head
					ccat._partOld[key] = { { part = head, face = olds } }
					did = 1
				end
			elseif R6 then
				if rec.field == "Head" then
					local src = find("Head")
					if src and U.ccatSwapHead(ch, src, key) then did = 1 end
				end
				-- R6: classic body parts use CharacterMesh
				ccat._old = ccat._old or {}
				ccat._old[key] = ccat._old[key] or {}
				for _, o in ipairs(roots) do
					for _, cm in ipairs(o:GetDescendants()) do
						if cm:IsA("CharacterMesh") then
							for _, mine in ipairs(ch:GetChildren()) do
								if mine:IsA("CharacterMesh") and mine.BodyPart == cm.BodyPart and not mine:GetAttribute("ccatKey") then
									table.insert(ccat._old[key], { inst = mine, where = "char" })
									mine.Parent = nil
								end
							end
							local c = cm:Clone()
							c:SetAttribute("ccatKey", key)
							c.Parent = ch
							did = did + 1
						end
					end
				end
			else
				local MAP = {
					Head = { "Head" }, Torso = { "UpperTorso", "LowerTorso" },
					LeftArm = { "LeftUpperArm", "LeftLowerArm", "LeftHand" }, RightArm = { "RightUpperArm", "RightLowerArm", "RightHand" },
					LeftLeg = { "LeftUpperLeg", "LeftLowerLeg", "LeftFoot" }, RightLeg = { "RightUpperLeg", "RightLowerLeg", "RightFoot" },
				}
				for _, nm in ipairs(MAP[rec.field] or {}) do
					local src = find(nm)
					if not src then
						U.ccatLog("part", nm, "not found in source model (field " .. tostring(rec.field) .. ")")
					elseif U.ccatReplacePart(ch, src, key) then
						did = did + 1
					elseif nm == "Head" then
						-- backup: swap the head mesh/texture directly (without replacing the instance)
						local head = ch:FindFirstChild("Head")
						if head and head:IsA("MeshPart") and src:IsA("MeshPart") then
							local m0, t0 = head.MeshId, head.TextureID
							local okM, eM = pcall(function() head.MeshId = src.MeshId head.TextureID = src.TextureID end)
							if not okM and sethiddenproperty then
								okM = pcall(function() sethiddenproperty(head, "MeshId", src.MeshId) sethiddenproperty(head, "TextureID", src.TextureID) end)
							end
							if okM and head.MeshId == src.MeshId then
								ccat._partOld = ccat._partOld or {}
								local lst = ccat._partOld[key] or {}
								lst[#lst + 1] = { part = head, mesh = m0, tex = t0 }
								ccat._partOld[key] = lst
								did = did + 1
								U.ccatLog("head swapped via properties")
							else
								U.ccatLog("head property swap failed:", eM)
							end
						end
					end
				end
			end
			destroyAll()
			if did == 0 then
				local tail = U._clog[#U._clog] or ""
				return false, "Could not apply this part. " .. tostring(tail):sub(10, 150) .. " (tap LOG to copy details)"
			end
			ccat.on[key] = { id = rec.id, name = rec.name, kind = "Part", field = rec.field }
			return true
		end

		function U.ccatWearPart(rec)
			local ch0 = player.Character
			local root0 = ch0 and ch0:FindFirstChild("HumanoidRootPart")
			local cf0 = root0 and root0.CFrame
			local a, b = U.ccatWearPart0(rec)
			if cf0 then
				for _ = 1, 10 do
					task.wait()
					local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
					if r and (r.Position - cf0.Position).Magnitude > 8 then r.CFrame = cf0 r.AssemblyLinearVelocity = Vector3.zero end
				end
			end
			return a, b
		end
		-- save / load
		function U.ccatList()
			local out = {}
			for key, r in pairs(ccat.on) do
				if not r.fallback then
					out[#out + 1] = { key = key, id = r.id, name = r.name, kind = r.kind or (r.bundle and "Bundle") or "Asset", cat = r.cat, field = r.field }
				end
			end
			table.sort(out, function(a, b) return tostring(a.key) < tostring(b.key) end)
			return out
		end
		-- sync to cloud (presence database) so the saved avatar follows to other devices
		do
			local pushTok = 0
			function U.ccatCloudPush()
				if not (U.fb and CONFIG.PRESENCE_URL) then return end
				pushTok = pushTok + 1
				local my = pushTok
				task.delay(2, function()
					if my ~= pushTok or not alive() then return end
					pcall(U.fb, "PUT", "ccat/" .. player.UserId, { s = state.ccatSaves or {}, l = state.ccatLast or {}, a = state.ccatAuto ~= false, t = tonumber(state.ccatT) or 0 })
				end)
			end
			function U.ccatCloudPull()
				if not (U.fb and CONFIG.PRESENCE_URL) then return false end
				local d, ok = U.fb("GET", "ccat/" .. player.UserId)
				if not ok then return false end
				local ct, lt = type(d) == "table" and tonumber(d.t) or 0, tonumber(state.ccatT) or 0
				if type(d) == "table" and ct > lt then
					state.ccatSaves = type(d.s) == "table" and d.s or {}
					state.ccatLast = type(d.l) == "table" and d.l or {}
					if d.a ~= nil then state.ccatAuto = d.a ~= false end
					state.ccatT = ct
					saveSoon()
					return true
				elseif lt > ct then
					U.ccatCloudPush()
				end
				return false
			end
		end
		function U.ccatPersist()
			if ccat.loading then return end
			state.ccatLast = U.ccatList()
			state.ccatT = os.time()
			saveSoon()
			if U.ccatCloudPush then U.ccatCloudPush() end
		end
-- ===== copy avatar engine from the RenVersal hub (clone overlay: CreateHumanoidModelFromDescriptionAsync + hide real character + position/animation sync) =====
do
  local function __rvHubChar(env)
        local _nvAny = env._nvAny
        local _nvL = env._nvL
        local createInstance = env.createInstance
        local saveSettings = env.saveSettings
        local vars = {}
        local function say(text)
          if type(_nvL.notify) == 'function' then
            pcall(_nvL.notify, 'Char', tostring(text), 4)
          end
        end
        local ok, err = pcall(function()
          vars.ui = {}
          vars.WearButton = { Active = true, Visible = true }
          vars.Status = setmetatable({}, {
            __newindex = function(t, k, v)
              rawset(t, k, v)
              if k == 'Text' and type(v) == 'string' and string.sub(v, 1, 3) == '[!]' then
                say(string.gsub(v, '^%[!%]%s*', ''))
              end
            end,
          })
          vars.stopPlayerSelection = function() end
          vars.updateWearButtonState = function() end
          vars.clearDiagnostics = function() end
          vars.showDiagnostics = function(summary)
            say(string.gsub(tostring(summary or 'Could not wear that avatar.'), '^%[!%]%s*', ''))
          end
          vars.getService = function(name)
            local ok, service = pcall(function()
              local s = game:GetService(name)
              return (type(cloneref) == 'function') and cloneref(s) or s
            end)
            return ok and service or game:GetService(name)
          end
          vars.UI_FONT_FAMILY = 'rbxasset://fonts/families/BuilderExtended.json'
          vars.UI_WEIGHT = Enum.FontWeight.SemiBold
          vars.Players = vars.getService('Players')
          vars.HttpService = vars.getService('HttpService')
          vars.UserInputService = vars.getService('UserInputService')
          vars.RunService = vars.getService('RunService')
          vars.ContentProvider = vars.getService('ContentProvider')
          vars.TweenService = vars.getService('TweenService')
          vars.Workspace = vars.getService('Workspace')
          vars.CoreGui = vars.getService('CoreGui')
          vars.InsertService = vars.getService('InsertService')
          vars.StarterGui = vars.getService('StarterGui')
          vars.ReplicatedStorage = vars.getService('ReplicatedStorage')
          vars.IS_CATALOG_AVATAR_CREATOR = (game.PlaceId == 7041939546)
          vars.CATALOG_EVENTS = vars.ReplicatedStorage:FindFirstChild('Events')
          vars.CATALOG_GUI_REMOTE = vars.CATALOG_EVENTS
            and vars.CATALOG_EVENTS:FindFirstChild('CatalogGuiRemote')
          vars.SAVED_OUTFITS_REMOTE = vars.CATALOG_EVENTS
            and vars.CATALOG_EVENTS:FindFirstChild('SavedOutfitsRemote')
          vars.LocalPlayer = vars.Players.LocalPlayer
          if not vars.LocalPlayer then
            error('LocalPlayer was not available.')
          end
          vars.FOLDER_NAME = 'RenVersal'
          vars.FILE_PATH = vars.FOLDER_NAME .. '/SavedAvatars.json'
          vars.AVATARS_FOLDER = 'Avatars'
          vars.AVATAR_FILE_PREFIX = 'Avatar'
          vars.AVATAR_FILE_EXTENSION = '.ava'
          vars.SCREEN_GUI_NAME = 'RVHubCharUnused'
          vars.uiFont = function(weight)
            local ok, font = pcall(function()
              return Font.new(vars.UI_FONT_FAMILY, weight or Enum.FontWeight.Regular)
            end)
            if ok then
              return font
            end
            return Font.new(Enum.Font.Gotham, weight or Enum.FontWeight.Regular)
          end
          vars.runtimeConnections = {}
          vars.scriptAlive = true
          vars.tryOnActive = false
          vars.localTryOnModel = nil
          vars.hiddenCharacterParts = {}
          vars.hiddenCharacterDecals = {}
          vars.localTryOnConnections = {}
          vars.localTryOnRootPart = nil
          vars.localTryOnGroundOffset = Vector3.zero
          vars.localTryOnGroundOffsetValid = false
          vars.localTryOnNeutralCloneFeetRootOffsetY = nil
          vars.localTryOnSwimOffset = Vector3.zero
          vars.currentVerticalOffset = Vector3.zero
          vars.localTryOnSeatedHipOffsetLocal = Vector3.zero
          vars.localTryOnSeatedHipOffsetValid = false
          vars.localTryOnSeatTransitionActive = false
          vars.localTryOnSeatTransitionStartLocal = Vector3.zero
          vars.localTryOnSeatTransitionStartedAt = 0
          vars.localTryOnSwimTransitionActive = false
          vars.localTryOnSwimTransitionStart = Vector3.zero
          vars.localTryOnSwimTransitionStartedAt = 0
          vars.localTryOnLastSwimming = false
          vars.localTryOnSeatPart = nil
          vars.localTryOnPositionMode = 'Ground'
          vars.localTryOnSeatCalibrationPending = false
          vars.localTryOnSeatCalibrationToken = 0
          vars.localTryOnGroundCalibrationFrames = 0
          vars.localTryOnHiddenInFirstPerson = false
          vars.localTryOnBuilding = false
          vars.localTryOnBuildId = 0
          vars.localTryOnMissingRecoveryPending = false
          vars.localTryOnCollisionParts = {}
          vars.placeholderMode = false
          vars.placeholderR6Active = false
          vars.placeholderR6Building = false
          vars.placeholderR6Backup = nil
          vars.deathConnection = nil
          vars.characterAddedConnection = nil
          vars.searchDebounceThread = nil
          vars.activeCloneTracks = {}
          vars.activeCloneStopConnections = {}
          vars.activeCloneEmoteAnimations = {}
          vars.activeEmotePlayerTrack = nil
          vars.animPlayedConnection = nil
          vars.emoteAssetAnimationCache = {}
          vars.parseAssetId = function(val)
            if not val then
              return nil
            end
            if type(val) == 'number' then
              return val > 0 and val or nil
            end
            local digits = string.match(tostring(val), '%d+')
            return digits and tonumber(digits) or nil
          end
          vars.cloneEmoteTable = function(emotes)
            local copy = {}
            if type(emotes) ~= 'table' then
              return copy
            end
            for name, ids in emotes do
              if type(name) == 'string' and type(ids) == 'table' then
                local idList = {}
                for _, assetId in ids do
                  local parsed = vars.parseAssetId(assetId)
                  if parsed then
                    idList[#idList + 1] = parsed
                  end
                end
                if #idList > 0 then
                  copy[name] = idList
                end
              end
            end
            return copy
          end
          vars.BLUE_NORMAL = Color3.fromRGB(25, 115, 230)
          vars.BLUE_HOVER = Color3.fromRGB(45, 135, 255)
          vars.GREEN_NORMAL = Color3.fromRGB(35, 175, 80)
          vars.GREEN_HOVER = Color3.fromRGB(50, 200, 95)
          vars.R6_DEFAULTS = {
            Idle = 'rbxassetid://180435571',
            Walk = 'rbxassetid://180426354',
            Run = 'rbxassetid://180426354',
            Jump = 'rbxassetid://125750702',
            Fall = 'rbxassetid://180436148',
            Climb = 'rbxassetid://180436334',
            Swim = 'rbxassetid://180426354',
            SwimIdle = 'rbxassetid://180435571',
            Sit = 'rbxassetid://178130996',
          }
          vars.R15_DEFAULTS = {
            Idle = 'rbxassetid://507766388',
            Walk = 'rbxassetid://913403211',
            Run = 'rbxassetid://913384386',
            Jump = 'rbxassetid://507765000',
            Fall = 'rbxassetid://507767968',
            Climb = 'rbxassetid://507765644',
            Swim = 'rbxassetid://913389285',
            SwimIdle = 'rbxassetid://507785072',
            Sit = 'rbxassetid://507768133',
          }
          vars.R6_EMOTE_LIBRARY = {
            wave = { 'rbxassetid://128777973' },
            point = { 'rbxassetid://128853357' },
            dance = { 'rbxassetid://182435998', 'rbxassetid://182491037', 'rbxassetid://182491065' },
            dance1 = {
              'rbxassetid://182435998',
              'rbxassetid://182491037',
              'rbxassetid://182491065',
            },
            dance2 = { 'rbxassetid://182436842', 'rbxassetid://182491248', 'rbxassetid://182491277' },
            dance3 = { 'rbxassetid://182436935', 'rbxassetid://182491368', 'rbxassetid://182491423' },
            laugh = {
              'rbxassetid://129423131',
            },
            cheer = { 'rbxassetid://129423030' },
          }
          vars.R6_EMOTE_LOOPED = {
            wave = false,
            point = false,
            dance = true,
            dance1 = true,
            dance2 = true,
            dance3 = true,
            laugh = false,
            cheer = false,
          }
          vars.PLAYER_LEGACY_EMOTE_IDS = {
            ['507770239'] = 'wave',
            ['507770453'] = 'point',
            ['507771019'] = 'dance',
            ['507771955'] = 'dance',
            ['507772104'] = 'dance',
            ['507776043'] = 'dance2',
            ['507776720'] = 'dance2',
            ['507776879'] = 'dance2',
            ['507777268'] = 'dance3',
            ['507777451'] = 'dance3',
            ['507777623'] = 'dance3',
            ['507770818'] = 'laugh',
            ['507770677'] = 'cheer',
          }
          for emoteName, assetList in vars.R6_EMOTE_LIBRARY do
            for _, assetId in assetList do
              local parsed = vars.parseAssetId(assetId)
              if parsed then
                vars.PLAYER_LEGACY_EMOTE_IDS[tostring(parsed)] = emoteName
              end
            end
          end
          vars.previewQueue = {}
          vars.previewQueueRunning = false
          vars.previewQueueGeneration = 0
          vars.previewStates = {}
          vars.previewModelCache = {}
          vars.previewCacheOrder = {}
          vars.PREVIEW_CACHE_LIMIT = 24
          vars.getPreviewCacheKey = function(data)
            if not data then
              return nil
            end
            local stableId = data.Signature or data.FileName or data.UserId or data.Name
            if stableId ~= nil then
              return tostring(stableId) .. '|' .. tostring(data.RigType)
            end
            local ok, encoded = pcall(function()
              return vars.HttpService:JSONEncode({
                Properties = data.Properties,
                RigType = tostring(data.RigType),
              })
            end)
            if ok and encoded then
              return encoded
            end
            return tostring(data)
          end
          vars.clearPreviewModelCache = function()
            for key, model in vars.previewModelCache do
              pcall(function()
                if model then
                  model:Destroy()
                end
              end)
              vars.previewModelCache[key] = nil
            end
            table.clear(vars.previewCacheOrder)
          end
          vars.touchPreviewCache = function(key)
            for i = #vars.previewCacheOrder, 1, -1 do
              if vars.previewCacheOrder[i] == key then
                table.remove(vars.previewCacheOrder, i)
              end
            end
            table.insert(vars.previewCacheOrder, key)
            while #vars.previewCacheOrder > vars.PREVIEW_CACHE_LIMIT do
              local oldKey = table.remove(vars.previewCacheOrder, 1)
              local oldModel = vars.previewModelCache[oldKey]
              vars.previewModelCache[oldKey] = nil
              pcall(function()
                if oldModel then
                  oldModel:Destroy()
                end
              end)
            end
          end
          vars.wire = function(signal, callback)
            local connection = signal:Connect(callback)
            vars.runtimeConnections[#vars.runtimeConnections + 1] = connection
            return connection
          end
          vars.disconnectConnection = function(connection)
            if connection then
              pcall(function()
                if connection.Connected then
                  connection:Disconnect()
                end
              end)
            end
          end
          vars.setLocalTryOnConnection = function(name, signal, callback)
            vars.disconnectConnection(vars.localTryOnConnections[name])
            if signal and callback then
              vars.localTryOnConnections[name] = signal:Connect(callback)
            else
              vars.localTryOnConnections[name] = nil
            end
            return vars.localTryOnConnections[name]
          end
          vars.disconnectLocalTryOnConnections = function()
            for name, connection in vars.localTryOnConnections do
              vars.disconnectConnection(connection)
              vars.localTryOnConnections[name] = nil
            end
            table.clear(vars.localTryOnCollisionParts)
          end
          vars.resetLocalTryOnState = function()
            vars.localTryOnRootPart = nil
            vars.localTryOnGroundOffset = Vector3.zero
            vars.localTryOnGroundOffsetValid = false
            vars.localTryOnNeutralCloneFeetRootOffsetY = nil
            vars.localTryOnSwimOffset = Vector3.zero
            vars.currentVerticalOffset = Vector3.zero
            vars.localTryOnSeatedHipOffsetLocal = Vector3.zero
            vars.localTryOnSeatedHipOffsetValid = false
            vars.localTryOnSeatTransitionActive = false
            vars.localTryOnSeatTransitionStartLocal = Vector3.zero
            vars.localTryOnSeatTransitionStartedAt = 0
            vars.localTryOnSwimTransitionActive = false
            vars.localTryOnSwimTransitionStart = Vector3.zero
            vars.localTryOnSwimTransitionStartedAt = 0
            vars.localTryOnLastSwimming = false
            vars.localTryOnSeatPart = nil
            vars.localTryOnPositionMode = 'Ground'
            vars.localTryOnSeatCalibrationPending = false
            vars.localTryOnSeatCalibrationToken = vars.localTryOnSeatCalibrationToken + 1
            vars.localTryOnGroundCalibrationFrames = 0
            vars.localTryOnHiddenInFirstPerson = false
          end
          vars.vector3FromSaved = function(value, fallback)
            if typeof(value) == 'Vector3' then
              return value
            end
            if type(value) == 'table' then
              return Vector3.new(
                tonumber(value.X or value.x) or fallback.X,
                tonumber(value.Y or value.y) or fallback.Y,
                tonumber(value.Z or value.z) or fallback.Z
              )
            end
            return fallback
          end
          vars.getEnumRigType = function(value)
            if typeof(value) == 'EnumItem' then
              return value
            end
            local text = tostring(value or '')
            if text:find('R6') then
              return Enum.HumanoidRigType.R6
            end
            return Enum.HumanoidRigType.R15
          end
          vars.stopAllCloneTracks = function(fadeTime)
            for _, stoppedConnection in vars.activeCloneStopConnections do
              vars.disconnectConnection(stoppedConnection)
            end
            table.clear(vars.activeCloneStopConnections)
            for playerTrack, cloneTrack in vars.activeCloneTracks do
              pcall(function()
                cloneTrack:Stop(fadeTime or 0.05)
              end)
              local animation = vars.activeCloneEmoteAnimations[playerTrack]
              if animation then
                pcall(function()
                  animation:Destroy()
                end)
              end
              vars.activeCloneEmoteAnimations[playerTrack] = nil
            end
            table.clear(vars.activeCloneTracks)
            table.clear(vars.activeCloneEmoteAnimations)
            vars.activeEmotePlayerTrack = nil
          end
          vars.cleanupAnimationSync = function()
            if vars.animBackup then
              for _, rec in vars.animBackup do
                pcall(function()
                  rec[1].AnimationId = rec[2]
                end)
              end
              vars.animBackup = nil
            end
            vars.stopAllCloneTracks()
            vars.disconnectConnection(vars.animPlayedConnection)
            vars.animPlayedConnection = nil
          end
          vars.cleanup = function()
            vars.scriptAlive = false
            if vars.ui and vars.stopPlayerSelection then
              pcall(vars.stopPlayerSelection)
            end
            vars.localTryOnBuildId = vars.localTryOnBuildId + 1
            vars.localTryOnBuilding = false
            vars.tryOnActive = false
            vars.cleanupAnimationSync()
            if vars.searchDebounceThread then
              task.cancel(vars.searchDebounceThread)
              vars.searchDebounceThread = nil
            end
            vars.previewQueueGeneration = vars.previewQueueGeneration + 1
            vars.clearPreviewModelCache()
            table.clear(vars.previewQueue)
            table.clear(vars.previewStates)
            vars.previewQueueRunning = false
            vars.disconnectConnection(vars.deathConnection)
            vars.deathConnection = nil
            vars.disconnectConnection(vars.characterAddedConnection)
            vars.characterAddedConnection = nil
            vars.disconnectLocalTryOnConnections()
            pcall(function()
              if vars.localTryOnModel then
                vars.localTryOnModel:Destroy()
              end
            end)
            vars.localTryOnModel = nil
            vars.resetLocalTryOnState()
            for part, oldTransparency in vars.hiddenCharacterParts do
              pcall(function()
                if part and part.Parent then
                  part.LocalTransparencyModifier = oldTransparency
                end
              end)
            end
            table.clear(vars.hiddenCharacterParts)
            for decal, oldTransparency in vars.hiddenCharacterDecals do
              pcall(function()
                if decal and decal.Parent then
                  decal.Transparency = oldTransparency
                end
              end)
            end
            table.clear(vars.hiddenCharacterDecals)
            for _, connection in vars.runtimeConnections do
              vars.disconnectConnection(connection)
            end
            table.clear(vars.runtimeConnections)
            pcall(function()
              local roots = {}
              if type(gethui) == 'function' then
                table.insert(roots, gethui())
              end
              table.insert(roots, vars.CoreGui)
              if vars.LocalPlayer then
                table.insert(roots, vars.LocalPlayer:FindFirstChildOfClass('PlayerGui'))
              end
              for _, root in roots do
                if root then
                  local screenUi = root:FindFirstChild(vars.SCREEN_GUI_NAME)
                  if screenUi then
                    screenUi:Destroy()
                  end
                end
              end
            end)
            pcall(function()
              if
                type(getgenv) == 'function' and getgenv().__RVHubCharCleanup == vars.cleanup
              then
                getgenv().__RVHubCharCleanup = nil
              end
            end)
          end
          pcall(function()
            if
              type(getgenv) == 'function' and type(getgenv().__RVHubCharCleanup) == 'function'
            then
              pcall(getgenv().__RVHubCharCleanup)
            end
          end)
          vars.cleanup()
          vars.scriptAlive = true
          pcall(function()
            if type(getgenv) == 'function' then
              getgenv().__RVHubCharCleanup = vars.cleanup
            end
          end)
          vars.mainCamera = vars.Workspace.CurrentCamera
          vars.viewportSize = vars.mainCamera and vars.mainCamera.ViewportSize
            or Vector2.new(1024, 768)
          vars.mainWidth = 500
          vars.mainHeight = 400
          vars.minimizedWidth = 180
          vars.COLORS = {
            Background = Color3.fromRGB(9, 9, 10),
            Surface = Color3.fromRGB(15, 15, 17),
            Surface2 = Color3.fromRGB(21, 21, 23),
            Surface3 = Color3.fromRGB(28, 28, 31),
            Border = Color3.fromRGB(58, 58, 62),
            Text = Color3.fromRGB(242, 242, 242),
            Muted = Color3.fromRGB(145, 145, 150),
            Accent = Color3.fromRGB(205, 205, 210),
            AccentHover = Color3.fromRGB(190, 190, 190),
            Accent2 = Color3.fromRGB(105, 105, 110),
            Success = Color3.fromRGB(82, 130, 120),
            SuccessHover = Color3.fromRGB(105, 170, 142),
            Danger = Color3.fromRGB(225, 65, 80),
            DangerHover = Color3.fromRGB(245, 82, 98),
          }
          vars.SEATED_TRY_ON_BLOCK_MESSAGE =
            [[Please wear avatars while standing still. Cannot wear avatars while sitting at the moment because of the avatar placement glitch similar to wearing while flying and wearing while doing a forward/backward swim. The bug/glitch is under maintenance and is fixing right away. Thank you for understanding.

Knightingale.]]
          vars.isCharacterCurrentlySitting = function(character, humanoid)
            humanoid = humanoid or (character and character:FindFirstChildOfClass('Humanoid'))
            if not humanoid then
              return false
            end
            local state = humanoid:GetState()
            return humanoid.Sit
              or humanoid.SeatPart ~= nil
              or state == Enum.HumanoidStateType.Seated
          end
          vars.showSeatedTryOnBlocked = function()
            vars.showDiagnostics(
              '[!] Cannot wear avatars while sitting.',
              vars.SEATED_TRY_ON_BLOCK_MESSAGE
            )
          end
          vars.accessoryPropertyNames = {
            'HatAccessory',
            'HairAccessory',
            'FaceAccessory',
            'NeckAccessory',
            'ShouldersAccessory',
            'FrontAccessory',
            'BackAccessory',
            'WaistAccessory',
            'JacketAccessory',
            'ShortsAccessory',
            'SweaterAccessory',
            'TShirtAccessory',
            'PantsAccessory',
            'ShoesAccessory',
            'DressSkirtAccessory',
            'EyelashAccessory',
            'EyebrowAccessory',
            'MoodAccessory',
          }
          vars.rgbForSave = function(color)
            if not color then
              return { r = 255, g = 255, b = 255 }
            end
            return {
              r = math.floor(color.R * 255 + 0.5),
              g = math.floor(color.G * 255 + 0.5),
              b = math.floor(color.B * 255 + 0.5),
            }
          end
          vars.vectorForSave = function(value, fallback)
            fallback = fallback or Vector3.zero
            if typeof(value) == 'Vector3' then
              return { X = value.X, Y = value.Y, Z = value.Z }
            end
            if type(value) == 'table' then
              return {
                X = tonumber(value.X or value.x) or fallback.X,
                Y = tonumber(value.Y or value.y) or fallback.Y,
                Z = tonumber(value.Z or value.z) or fallback.Z,
              }
            end
            return { X = fallback.X, Y = fallback.Y, Z = fallback.Z }
          end
          vars.getSavedHeadShape = function(desc)
            local shape = ''
            pcall(function()
              for _, child in desc:GetChildren() do
                if child:IsA('BodyPartDescription') and child.BodyPart == Enum.BodyPart.Head then
                  local value = tostring(child.HeadShape or '')
                  if value ~= '' then
                    shape = value
                    break
                  end
                end
              end
            end)
            return shape
          end
          vars.getSavedMakeups = function(desc)
            local result, seen = {}, {}
            local function addMakeup(makeup)
              if not makeup then
                return
              end
              local assetId = tonumber(makeup.AssetId)
              if not assetId or assetId <= 0 then
                return
              end
              local makeupType = makeup.MakeupType
              local typeName = makeupType and makeupType.Name or tostring(makeupType or '')
              local order = tonumber(makeup.Order) or 1
              local key = tostring(assetId) .. '|' .. typeName .. '|' .. tostring(order)
              if seen[key] then
                return
              end
              seen[key] = true
              result[#result + 1] = { Order = order, AssetId = assetId, MakeupType = typeName }
            end
            pcall(function()
              for _, child in desc:GetChildren() do
                if child:IsA('MakeupDescription') then
                  addMakeup(child)
                end
              end
            end)
            pcall(function()
              if #result == 0 and type(desc.GetMakeups) == 'function' then
                for _, makeup in desc:GetMakeups() do
                  addMakeup(makeup)
                end
              end
            end)
            return result
          end
          vars.getSavedLayeredAccessories = function(desc)
            local result = {}
            pcall(function()
              if type(desc.GetAccessories) ~= 'function' then
                return
              end
              for _, accessory in desc:GetAccessories(true) do
                if accessory.IsLayered then
                  result[#result + 1] = {
                    Rotation = vars.vectorForSave(accessory.Rotation),
                    AssetId = accessory.AssetId,
                    AccessoryType = accessory.AccessoryType and accessory.AccessoryType.Name
                      or 'Unknown',
                    Position = vars.vectorForSave(accessory.Position),
                    Order = accessory.Order or 1,
                    IsLayered = true,
                    Puffiness = accessory.Puffiness or 0.5,
                    Scale = vars.vectorForSave(accessory.Scale, Vector3.one),
                  }
                end
              end
            end)
            return result
          end
          vars.getSavedAccessoryRefinements = function(desc, character)
            local refinements = {}
            pcall(function()
              if character then
                local raw = character:GetAttribute('AccessoryRefinements')
                  or desc:GetAttribute('AccessoryRefinements')
                if raw then
                  local decoded = type(raw) == 'string' and vars.HttpService:JSONDecode(raw) or raw
                  if type(decoded) == 'table' then
                    for id, value in decoded do
                      refinements[tostring(id)] = value
                    end
                  end
                end
              end
            end)
            pcall(function()
              if type(desc.GetAccessories) ~= 'function' then
                return
              end
              for _, accessory in desc:GetAccessories(true) do
                local id = tostring(accessory.AssetId or 0)
                if id ~= '0' then
                  local pos = accessory.Position
                  local scale = accessory.Scale
                  local rot = accessory.Rotation
                  local hasPos = pos and pos.Magnitude > 0.0001
                  local hasScale = scale
                    and (
                      math.abs(scale.X - 1) > 0.0001
                      or math.abs(scale.Y - 1) > 0.0001
                      or math.abs(scale.Z - 1) > 0.0001
                    )
                  local hasRot = rot and rot.Magnitude > 0.0001
                  if hasPos or hasScale or hasRot then
                    local ref = type(refinements[id]) == 'table' and refinements[id] or {}
                    if hasPos then
                      ref.Position = vars.vectorForSave(pos)
                    end
                    if hasScale then
                      ref.Scale = vars.vectorForSave(scale, Vector3.one)
                    end
                    if hasRot then
                      ref.Rotation = vars.vectorForSave(rot)
                    end
                    refinements[id] = ref
                  end
                end
              end
            end)
            return refinements
          end
          vars.createCopiedProperties = function(desc, character)
            if not desc then
              return nil
            end
            local categories = {
              'HatAccessory',
              'HairAccessory',
              'FaceAccessory',
              'NeckAccessory',
              'ShouldersAccessory',
              'FrontAccessory',
              'BackAccessory',
              'WaistAccessory',
              'JacketAccessory',
              'ShortsAccessory',
              'SweaterAccessory',
              'TShirtAccessory',
              'PantsAccessory',
              'ShoesAccessory',
              'DressSkirtAccessory',
              'EyelashAccessory',
              'EyebrowAccessory',
              'MoodAccessory',
            }
            local accLists = {}
            for _, category in categories do
              accLists[category] = {}
            end
            local function add(category, id)
              if not accLists[category] then
                return
              end
              id = tostring(id or '')
              if id ~= '' and id ~= '0' and not table.find(accLists[category], id) then
                table.insert(accLists[category], id)
              end
            end
            for _, category in categories do
              pcall(function()
                for id in tostring(desc[category] or ''):gmatch('%d+') do
                  add(category, id)
                end
              end)
            end
            pcall(function()
              if type(desc.GetAccessories) == 'function' then
                local typeToCategory = {
                  [Enum.AccessoryType.Hat] = 'HatAccessory',
                  [Enum.AccessoryType.Hair] = 'HairAccessory',
                  [Enum.AccessoryType.Face] = 'FaceAccessory',
                  [Enum.AccessoryType.Neck] = 'NeckAccessory',
                  [Enum.AccessoryType.Shoulder] = 'ShouldersAccessory',
                  [Enum.AccessoryType.Front] = 'FrontAccessory',
                  [Enum.AccessoryType.Back] = 'BackAccessory',
                  [Enum.AccessoryType.Waist] = 'WaistAccessory',
                  [Enum.AccessoryType.TShirt] = 'TShirtAccessory',
                  [Enum.AccessoryType.Shirt] = 'ShirtAccessory',
                  [Enum.AccessoryType.Pants] = 'PantsAccessory',
                  [Enum.AccessoryType.Jacket] = 'JacketAccessory',
                  [Enum.AccessoryType.Sweater] = 'SweaterAccessory',
                  [Enum.AccessoryType.Shorts] = 'ShortsAccessory',
                  [Enum.AccessoryType.LeftShoe] = 'ShoesAccessory',
                  [Enum.AccessoryType.RightShoe] = 'ShoesAccessory',
                  [Enum.AccessoryType.DressSkirt] = 'DressSkirtAccessory',
                  [Enum.AccessoryType.Eyebrow] = 'EyebrowAccessory',
                  [Enum.AccessoryType.Eyelash] = 'EyelashAccessory',
                }
                for _, accessory in desc:GetAccessories(true) do
                  if not accessory.IsLayered then
                    local category = typeToCategory[accessory.AccessoryType]
                    if category then
                      add(category, accessory.AssetId)
                    end
                  end
                end
              end
            end)
            local props = {
              WalkAnimation = desc.WalkAnimation or 0,
              MoodAnimation = desc.MoodAnimation or 0,
              ClimbAnimation = desc.ClimbAnimation or 0,
              FallAnimation = desc.FallAnimation or 0,
              RunAnimation = desc.RunAnimation or 0,
              SwimAnimation = desc.SwimAnimation or 0,
              IdleAnimation = desc.IdleAnimation or 0,
              JumpAnimation = desc.JumpAnimation or 0,
              Face = desc.Face or 0,
              Shirt = desc.Shirt or 0,
              Pants = desc.Pants or 0,
              GraphicTShirt = desc.GraphicTShirt or 0,
              RightArmColor = vars.rgbForSave(desc.RightArmColor),
              TorsoColor = vars.rgbForSave(desc.TorsoColor),
              RightLegColor = vars.rgbForSave(desc.RightLegColor),
              LeftLegColor = vars.rgbForSave(desc.LeftLegColor),
              LeftArmColor = vars.rgbForSave(desc.LeftArmColor),
              HeadColor = vars.rgbForSave(desc.HeadColor),
              Head = desc.Head or 0,
              Torso = desc.Torso or 0,
              LeftArm = desc.LeftArm or 0,
              RightArm = desc.RightArm or 0,
              LeftLeg = desc.LeftLeg or 0,
              RightLeg = desc.RightLeg or 0,
              HeadShape = vars.getSavedHeadShape(desc),
              MakeupItems = vars.getSavedMakeups(desc),
              ProportionScale = desc.ProportionScale or 0,
              DepthScale = desc.DepthScale or 1,
              HeightScale = desc.HeightScale or 1,
              WidthScale = desc.WidthScale or 1,
              BodyTypeScale = desc.BodyTypeScale or 0,
              HeadScale = desc.HeadScale or 1,
              LayeredAccessories = vars.getSavedLayeredAccessories(desc),
              AccessoryRefinements = vars.getSavedAccessoryRefinements(desc, character),
              StaticFacialAnimation = false,
            }
            for _, category in categories do
              props[category] = table.concat(accLists[category], ',')
            end
            pcall(function()
              props.StaticFacialAnimation = desc.StaticFacialAnimation == true
            end)
            pcall(function()
              local all = {}
              for _, accessory in desc:GetAccessories(true) do
                local entry = {
                  AssetId = accessory.AssetId,
                  AccessoryType = accessory.AccessoryType and accessory.AccessoryType.Name
                    or 'Unknown',
                  IsLayered = accessory.IsLayered == true,
                }
                if accessory.Order ~= nil then
                  entry.Order = accessory.Order
                end
                if accessory.Puffiness ~= nil then
                  entry.Puffiness = accessory.Puffiness
                end
                all[#all + 1] = entry
              end
              props.AllAccessories = all
            end)
            pcall(function()
              if type(desc.GetEmotes) == 'function' then
                props.Emotes = desc:GetEmotes()
              end
            end)
            pcall(function()
              if type(desc.GetEquippedEmotes) == 'function' then
                props.EquippedEmotes = desc:GetEquippedEmotes()
              end
            end)
            return props
          end
          vars.getAvatarSignature = function(properties, rigType)
            local ok, result = pcall(function()
              return vars.HttpService:JSONEncode({
                Properties = properties,
                RigType = tostring(rigType),
              })
            end)
            return ok and result or tostring(properties)
          end
          vars.getCatalogWearRemotes = function()
            if not vars.IS_CATALOG_AVATAR_CREATOR then
              return nil, nil
            end
            if not vars.CATALOG_EVENTS or not vars.CATALOG_EVENTS.Parent then
              vars.CATALOG_EVENTS = vars.ReplicatedStorage:FindFirstChild('Events')
            end
            vars.CATALOG_GUI_REMOTE = vars.CATALOG_EVENTS
              and vars.CATALOG_EVENTS:FindFirstChild('CatalogGuiRemote')
            vars.SAVED_OUTFITS_REMOTE = vars.CATALOG_EVENTS
              and vars.CATALOG_EVENTS:FindFirstChild('SavedOutfitsRemote')
            return vars.CATALOG_GUI_REMOTE, vars.SAVED_OUTFITS_REMOTE
          end
          vars.wearAvatarThroughCatalog = function(data)
            if not vars.IS_CATALOG_AVATAR_CREATOR then
              return false, 'Not in Catalog Avatar Creator.'
            end
            if not data or type(data.Properties) ~= 'table' then
              return false, 'Avatar has no saved properties.'
            end
            local catalogGuiRemote = vars.getCatalogWearRemotes()
            if not catalogGuiRemote then
              return false, 'CatalogGuiRemote was not found.'
            end
            local rigTypeEnum = (tostring(data.RigType):find('R6') and Enum.HumanoidRigType.R6)
              or Enum.HumanoidRigType.R15
            local cleanProps = {}
            for key, value in data.Properties do
              if key ~= 'Emotes' and key ~= 'EquippedEmotes' and key ~= 'AllAccessories' then
                cleanProps[key] = value
              end
            end
            local payload = {
              Properties = cleanProps,
              Action = 'CreateAndWearHumanoidDescription',
              RigType = rigTypeEnum,
            }
            local ok, result = pcall(function()
              return catalogGuiRemote:InvokeServer(payload)
            end)
            if not ok then
              return false, tostring(result)
            end
            return true, result
          end
          vars.saveAvatarToCatalogOutfit = function(data)
            if not vars.IS_CATALOG_AVATAR_CREATOR then
              return false, 'Not in Catalog Avatar Creator.'
            end
            if not data or not data.Properties then
              return false, 'Avatar has no saved properties.'
            end
            local _, savedOutfitsRemote = vars.getCatalogWearRemotes()
            if not savedOutfitsRemote then
              return false, 'SavedOutfitsRemote was not found.'
            end
            local okWear, wearErr = vars.wearAvatarThroughCatalog(data)
            if not okWear then
              return false, wearErr
            end
            local username = tostring(data.Name or data.Username or 'Unknown')
            local outfitName = 'Avatar Saver: ' .. username
            local ok, result = pcall(function()
              return savedOutfitsRemote:InvokeServer({
                OutfitName = outfitName,
                Configs = {},
                Action = 'CreateNewOutfit',
              })
            end)
            if not ok then
              return false, tostring(result)
            end
            return true, outfitName, result
          end
          vars.buildSavedAvatarDataFromUsername = function(username)
            username = tostring(username or ''):gsub('^%s+', ''):gsub('%s+$', '')
            username = username:gsub('^@', '')
            if username == '' then
              return nil, 'Enter a Roblox username first.'
            end
            local okId, userId = pcall(function()
              return vars.Players:GetUserIdFromNameAsync(username)
            end)
            if not okId or not userId then
              return nil, 'Could not find Roblox user @' .. username .. '.'
            end
            local desc
            local descOk, descResult = pcall(function()
              if type(vars.Players.GetHumanoidDescriptionFromUserIdAsync) == 'function' then
                return vars.Players:GetHumanoidDescriptionFromUserIdAsync(userId)
              end
              return vars.Players:GetHumanoidDescriptionFromUserId(userId)
            end)
            if not descOk or not descResult then
              return nil, 'Could not load the profile avatar for @' .. username .. '.'
            end
            desc = descResult
            local properties = vars.createCopiedProperties(desc, nil)
            if type(properties) ~= 'table' then
              return nil, 'Could not serialize the profile avatar for @' .. username .. '.'
            end
            local localHumanoid = vars.LocalPlayer.Character
              and vars.LocalPlayer.Character:FindFirstChildOfClass('Humanoid')
            local rigType = localHumanoid and localHumanoid.RigType or Enum.HumanoidRigType.R6
            local displayName = username
            pcall(function()
              local fetchedPlayer = vars.Players:GetPlayerByUserId(userId)
              if fetchedPlayer then
                displayName = fetchedPlayer.DisplayName
              end
            end)
            local data = {
              Name = username,
              Username = username,
              UserId = userId,
              DisplayName = displayName,
              Properties = properties,
              RigType = (rigType == Enum.HumanoidRigType.R6) and 'R6' or 'R15',
              Signature = vars.getAvatarSignature(properties, rigType),
              Order = 1,
            }
            return data
          end
          vars.applyBodyColors = function(character, props)
            if not character or type(props) ~= 'table' then
              return
            end
            local bodyColors = character:FindFirstChildOfClass('BodyColors')
              or createInstance('BodyColors')
            bodyColors.Parent = character
            local colorProps = {
              HeadColor = 'HeadColor3',
              TorsoColor = 'TorsoColor3',
              LeftArmColor = 'LeftArmColor3',
              RightArmColor = 'RightArmColor3',
              LeftLegColor = 'LeftLegColor3',
              RightLegColor = 'RightLegColor3',
            }
            for propKey, colorKey in colorProps do
              local colorData = props[propKey]
              if type(colorData) == 'table' then
                pcall(function()
                  bodyColors[colorKey] = Color3.fromRGB(
                    colorData.r or colorData.R or 255,
                    colorData.g or colorData.G or 255,
                    colorData.b or colorData.B or 255
                  )
                end)
              end
            end
          end
          vars.applyHeadShapeToModel = function(model, props)
            if not model or type(props) ~= 'table' or props.HeadShape == nil then
              return
            end
            local head = model:FindFirstChild('Head')
            if not head then
              return
            end
            local shapeStr = tostring(props.HeadShape):lower()
            local specialMesh = head:FindFirstChildOfClass('SpecialMesh')
            if specialMesh then
              if shapeStr:find('block') then
                specialMesh.MeshType = Enum.MeshType.Brick
              elseif shapeStr:find('round') or shapeStr:find('standard') then
                specialMesh.MeshType = Enum.MeshType.Head
              end
            end
          end
          vars.applyHeadShapeToDescription = function(description, props)
            if not description or type(props) ~= 'table' then
              return false
            end
            local rawShape = props.HeadShape
            local shape = tostring(rawShape or '')
            shape = string.match(shape, '^%s*(.-)%s*$')
            if shape == '' then
              return false
            end
            local headAssetId = vars.parseAssetId(props.Head)
              or vars.parseAssetId(props.HeadAssetId)
              or vars.parseAssetId(props.HeadId)
              or (type(props.BodyParts) == 'table' and vars.parseAssetId(props.BodyParts.Head))
              or (
                type(props.EquippedAssets) == 'table'
                and vars.parseAssetId(props.EquippedAssets.Head)
              )
            if not headAssetId then
              return false
            end
            local ok = pcall(function()
              local headDescription = createInstance(
                'BodyPartDescription',
                {
                  BodyPart = Enum.BodyPart.Head,
                  AssetId = headAssetId,
                  HeadShape = shape,
                  Parent = description,
                }
              )
            end)
            return ok
          end
          vars.reconstructHumanoidDescription = function(props)
            local desc = createInstance('HumanoidDescription')
            if type(props) ~= 'table' then
              return desc
            end
            local headShape = tostring(props.HeadShape or '')
            headShape = string.match(headShape, '^%s*(.-)%s*$')
            local hasHeadShape = headShape ~= ''
            local headShapeApplied = vars.applyHeadShapeToDescription(desc, props)
            local directProps = {
              'Face',
              'Shirt',
              'Pants',
              'GraphicTShirt',
              'Head',
              'Torso',
              'LeftArm',
              'RightArm',
              'LeftLeg',
              'RightLeg',
              'WalkAnimation',
              'MoodAnimation',
              'ClimbAnimation',
              'FallAnimation',
              'RunAnimation',
              'SwimAnimation',
              'IdleAnimation',
              'JumpAnimation',
            }
            for _, prop in directProps do
              local parsedId = vars.parseAssetId(props[prop])
              if parsedId and not (prop == 'Head' and hasHeadShape and headShapeApplied) then
                pcall(function()
                  desc[prop] = parsedId
                end)
              end
            end
            if not headShapeApplied and (desc.Head == 0 or not desc.Head) then
              local fallbackHeadId = vars.parseAssetId(props.HeadAssetId)
                or vars.parseAssetId(props.HeadId)
                or (type(props.BodyParts) == 'table' and vars.parseAssetId(props.BodyParts.Head))
                or (
                  type(props.EquippedAssets) == 'table'
                  and vars.parseAssetId(props.EquippedAssets.Head)
                )
              if fallbackHeadId then
                pcall(function()
                  desc.Head = fallbackHeadId
                end)
              end
            end
            if props.StaticFacialAnimation ~= nil then
              pcall(function()
                desc.StaticFacialAnimation = props.StaticFacialAnimation == true
              end)
            end
            if type(props.Emotes) == 'table' then
              pcall(function()
                desc:SetEmotes(props.Emotes)
              end)
            end
            if type(props.EquippedEmotes) == 'table' then
              pcall(function()
                desc:SetEquippedEmotes(props.EquippedEmotes)
              end)
            end
            if type(props.MakeupItems) == 'table' then
              for _, makeup in props.MakeupItems do
                pcall(function()
                  local assetId = vars.parseAssetId(makeup.AssetId)
                  local makeupType = Enum.MakeupType[tostring(makeup.MakeupType)]
                  if assetId and makeupType then
                    local makeupDescription = createInstance(
                      'MakeupDescription',
                      {
                        AssetId = assetId,
                        Order = tonumber(makeup.Order) or 1,
                        MakeupType = makeupType,
                        Parent = desc,
                      }
                    )
                  end
                end)
              end
            end
            local refinements = props.AccessoryRefinements or {}
            if props.AllAccessories and type(props.AllAccessories) == 'table' then
              local accessories = {}
              for _, entry in props.AllAccessories do
                if type(entry) == 'table' and entry.AssetId and entry.AccessoryType then
                  local parsedAssetId = vars.parseAssetId(entry.AssetId)
                  local accessoryType = Enum.AccessoryType[entry.AccessoryType]
                  if parsedAssetId and accessoryType then
                    local accessory = { AssetId = parsedAssetId, AccessoryType = accessoryType }
                    local refData = refinements[tostring(parsedAssetId)] or entry
                    if refData then
                      if refData.Position then
                        accessory.Position = vars.vector3FromSaved(refData.Position, Vector3.zero)
                      end
                      if refData.Rotation then
                        accessory.Rotation = vars.vector3FromSaved(refData.Rotation, Vector3.zero)
                      end
                      if refData.Scale then
                        accessory.Scale = vars.vector3FromSaved(refData.Scale, Vector3.one)
                      end
                    end
                    if entry.IsLayered then
                      accessory.IsLayered = true
                      accessory.Order = tonumber(entry.Order) or 0
                      if entry.Puffiness ~= nil then
                        accessory.Puffiness = tonumber(entry.Puffiness) or 0
                      end
                    end
                    table.insert(accessories, accessory)
                  end
                end
              end
              pcall(function()
                desc:SetAccessories(accessories, true)
              end)
            else
              for _, propertyName in vars.accessoryPropertyNames do
                if props[propertyName] ~= nil then
                  pcall(function()
                    desc[propertyName] = tostring(props[propertyName])
                  end)
                end
              end
            end
            local colorProps = {
              'RightArmColor',
              'TorsoColor',
              'RightLegColor',
              'LeftLegColor',
              'LeftArmColor',
              'HeadColor',
            }
            for _, colorName in colorProps do
              local colorData = props[colorName]
              if type(colorData) == 'table' then
                pcall(function()
                  desc[colorName] = Color3.fromRGB(
                    colorData.r or colorData.R or 255,
                    colorData.g or colorData.G or 255,
                    colorData.b or colorData.B or 255
                  )
                end)
              end
            end
            local scaleProps = {
              'ProportionScale',
              'DepthScale',
              'HeightScale',
              'WidthScale',
              'BodyTypeScale',
              'HeadScale',
            }
            for _, scaleName in scaleProps do
              if props[scaleName] ~= nil then
                pcall(function()
                  desc[scaleName] = tonumber(props[scaleName]) or 1
                end)
              end
            end
            return desc
          end
          vars.applyRigidAccessoryRefinements = function(model, props)
            local refinements = props and props.AccessoryRefinements
            if type(refinements) ~= 'table' then
              return 0
            end
            local matched = 0
            local used = {}
            for _, accessory in model:GetDescendants() do
              if accessory:IsA('Accessory') then
                local handle = accessory:FindFirstChild('Handle')
                if handle then
                  local assetId = nil
                  pcall(function()
                    assetId = vars.parseAssetId(accessory:GetAttribute('AssetId'))
                  end)
                  if not assetId then
                    pcall(function()
                      assetId = vars.parseAssetId(handle:GetAttribute('AssetId'))
                    end)
                  end
                  if not assetId then
                    local specialMesh = handle:FindFirstChildOfClass('SpecialMesh')
                    if specialMesh and specialMesh.MeshId then
                      assetId = vars.parseAssetId(specialMesh.MeshId)
                    end
                  end
                  if not assetId and handle:IsA('MeshPart') and handle.MeshId then
                    assetId = vars.parseAssetId(handle.MeshId)
                  end
                  local ref = (assetId and refinements[tostring(assetId)])
                    or refinements[accessory.Name]
                  if ref and type(ref) == 'table' then
                    local key = assetId or accessory.Name
                    if not used[key] then
                      local position = vars.vector3FromSaved(ref.Position, Vector3.zero)
                      local rotation = vars.vector3FromSaved(ref.Rotation, Vector3.zero)
                      local scale = vars.vector3FromSaved(ref.Scale, Vector3.one)
                      local offsetCF = CFrame.new(position)
                        * CFrame.Angles(
                          math.rad(rotation.X),
                          math.rad(rotation.Y),
                          math.rad(rotation.Z)
                        )
                      local attachment = handle:FindFirstChildOfClass('Attachment')
                      if attachment then
                        attachment.CFrame = attachment.CFrame * offsetCF
                      else
                        local weld = handle:FindFirstChildOfClass('Weld')
                          or handle:FindFirstChildOfClass('WeldConstraint')
                          or handle:FindFirstChildOfClass('ManualWeld')
                        if weld and weld:IsA('Weld') then
                          weld.C0 = weld.C0 * offsetCF
                        end
                      end
                      if scale ~= Vector3.one then
                        handle.Size = handle.Size * scale
                        local specialMesh = handle:FindFirstChildOfClass('SpecialMesh')
                        if specialMesh then
                          specialMesh.Scale = specialMesh.Scale * scale
                        end
                      end
                      used[key] = true
                      matched = matched + 1
                    end
                  end
                end
              end
            end
            return matched
          end
          vars.getAnimationIdFromFolder = function(container, animName)
            if not container then
              return nil
            end
            local target = container:FindFirstChild(animName)
              or container:FindFirstChild(string.lower(animName))
              or (animName == 'SwimIdle' and (container:FindFirstChild('swimidle') or container:FindFirstChild(
                'SwimIdle'
              )))
              or (
                animName == 'Swim'
                and (container:FindFirstChild('swim') or container:FindFirstChild('Swim'))
              )
            if not target then
              return nil
            end
            if target:IsA('Animation') and target.AnimationId ~= '' then
              return target.AnimationId
            elseif target:IsA('StringValue') and target.Value ~= '' then
              return target.Value
            end
            for _, child in target:GetChildren() do
              if child:IsA('Animation') and child.AnimationId ~= '' then
                return child.AnimationId
              elseif child:IsA('StringValue') and child.Value ~= '' then
                return child.Value
              end
            end
            return nil
          end
          vars.resolveAnimationIds = function(cloneModel, savedProps, isR6)
            local defaults = isR6 and vars.R6_DEFAULTS or vars.R15_DEFAULTS
            local animFolder = cloneModel:FindFirstChild('Animate')
            local animIds = {}
            local animKeys =
              { 'Idle', 'Walk', 'Run', 'Jump', 'Fall', 'Climb', 'Swim', 'SwimIdle', 'Sit' }
            for _, key in animKeys do
              if key == 'Sit' then
                local cloneSitId = vars.getAnimationIdFromFolder(animFolder, 'Sit')
                animIds[key] = cloneSitId or defaults[key]
              elseif isR6 then
                animIds[key] = defaults[key]
              else
                local idFromAnimate = vars.getAnimationIdFromFolder(animFolder, key)
                local propKey = key .. 'Animation'
                local rawPropVal = savedProps and savedProps[propKey]
                local parsedPropId = vars.parseAssetId(rawPropVal)
                local finalId = (idFromAnimate and idFromAnimate ~= '') and idFromAnimate or nil
                if not finalId and parsedPropId then
                  finalId = 'rbxassetid://' .. tostring(parsedPropId)
                end
                if not finalId or finalId == '' then
                  finalId = defaults[key]
                end
                animIds[key] = finalId
              end
            end
            return animIds
          end
          vars.getAppliedPlayerEmoteData = function(humanoid)
            if not humanoid then
              return {}, {}
            end
            local description = nil
            local ok = pcall(function()
              description = humanoid:GetAppliedDescription()
            end)
            if not ok or not description then
              return {}, {}
            end
            local emotes = {}
            local equipped = {}
            pcall(function()
              emotes = vars.cloneEmoteTable(description:GetEmotes())
            end)
            pcall(function()
              local value = description:GetEquippedEmotes()
              if type(value) == 'table' then
                for _, entry in value do
                  if
                    type(entry) == 'table'
                    and type(entry.Name) == 'string'
                    and entry.Name ~= ''
                  then
                    equipped[#equipped + 1] =
                      { Slot = tonumber(entry.Slot) or (#equipped + 1), Name = entry.Name }
                  end
                end
              end
            end)
            pcall(function()
              description:Destroy()
            end)
            return emotes, equipped
          end
          vars.mergePlayerEmotesIntoDescription = function(description, playerHumanoid, rigType)
            if not description or vars.getEnumRigType(rigType) ~= Enum.HumanoidRigType.R15 then
              return
            end
            local playerEmotes, playerEquippedEmotes =
              vars.getAppliedPlayerEmoteData(playerHumanoid)
            local merged = {}
            pcall(function()
              merged = vars.cloneEmoteTable(description:GetEmotes())
            end)
            for name, ids in playerEmotes do
              merged[name] = ids
            end
            if _nvAny(merged) ~= nil then
              pcall(function()
                description:SetEmotes(merged)
              end)
            end
            if #playerEquippedEmotes > 0 then
              local validEquipped = {}
              for _, entry in playerEquippedEmotes do
                if merged[entry.Name] then
                  validEquipped[#validEquipped + 1] = entry
                end
              end
              if #validEquipped > 0 then
                pcall(function()
                  description:SetEquippedEmotes(validEquipped)
                end)
              end
            end
          end
          vars.bindAnimationSync = function(playerCharacter, cloneModel, savedProps)
            vars.cleanupAnimationSync()
            local playerHumanoid = playerCharacter
              and playerCharacter:FindFirstChildOfClass('Humanoid')
            local cloneHumanoid = cloneModel and cloneModel:FindFirstChildOfClass('Humanoid')
            local playerAnimator = playerHumanoid
              and playerHumanoid:FindFirstChildOfClass('Animator')
            if not playerAnimator or not cloneHumanoid then
              return function() end
            end
            local cloneAnimator = cloneHumanoid:FindFirstChildOfClass('Animator')
              or createInstance('Animator', { Parent = cloneHumanoid })
            local cloneAnimate = cloneModel:FindFirstChild('Animate')
            local playerAnimate = playerCharacter:FindFirstChild('Animate')
            if cloneAnimate then
              pcall(function()
                cloneAnimate.Disabled = true
              end)
              local KEYMAP = {
                idle = 'IdleAnimation', walk = 'WalkAnimation', run = 'RunAnimation', jump = 'JumpAnimation',
                fall = 'FallAnimation', climb = 'ClimbAnimation', swim = 'SwimAnimation', swimidle = 'SwimAnimation',
              }
              local copiedFolders = {}
              if playerAnimate and savedProps and playerHumanoid.RigType == Enum.HumanoidRigType.R15 then
                vars.animBackup = vars.animBackup or {}
                for _, cf in cloneAnimate:GetChildren() do
                  local pk = KEYMAP[string.lower(cf.Name)]
                  local pid = pk and vars.parseAssetId(savedProps[pk])
                  local pf = pid and pid ~= 0 and playerAnimate:FindFirstChild(cf.Name)
                  if pf then
                    for _, anim in cf:GetChildren() do
                      local twin = anim:IsA('Animation') and pf:FindFirstChild(anim.Name)
                      if twin and twin:IsA('Animation') and anim.AnimationId ~= '' then
                        table.insert(vars.animBackup, { twin, twin.AnimationId })
                        pcall(function()
                          twin.AnimationId = anim.AnimationId
                        end)
                      end
                    end
                    copiedFolders[cf.Name] = true
                  end
                end
              end
              if playerAnimate then
                for _, folder in playerAnimate:GetChildren() do
                  local mine = not copiedFolders[folder.Name] and cloneAnimate:FindFirstChild(folder.Name)
                  if mine then
                    for _, anim in folder:GetChildren() do
                      local twin = anim:IsA('Animation') and mine:FindFirstChild(anim.Name)
                      if twin and twin:IsA('Animation') then
                        twin.AnimationId = anim.AnimationId
                      end
                    end
                  end
                end
              end
            end
            for _, track in cloneAnimator:GetPlayingAnimationTracks() do
              pcall(function()
                track:Stop(0)
              end)
            end
            local loaded = {}
            local function mirror(playerTrack)
              if not vars.scriptAlive or vars.activeCloneTracks[playerTrack] then
                return
              end
              local source = playerTrack.Animation
              local id = source and source.AnimationId
              if not id or id == '' then
                return
              end
              local animation = loaded[id]
              if not animation then
                animation = createInstance('Animation', { AnimationId = id })
                loaded[id] = animation
              end
              local ok, cloneTrack = pcall(function()
                return cloneAnimator:LoadAnimation(animation)
              end)
              if not ok or not cloneTrack then
                return
              end
              pcall(function()
                cloneTrack.Priority = playerTrack.Priority
                cloneTrack.Looped = playerTrack.Looped
              end)
              pcall(function()
                cloneTrack:Play(0.1, math.max(playerTrack.WeightTarget, 0.001), playerTrack.Speed)
              end)
              pcall(function()
                cloneTrack.TimePosition = playerTrack.TimePosition
              end)
              vars.activeCloneTracks[playerTrack] = cloneTrack
              vars.activeCloneStopConnections[playerTrack] = playerTrack.Stopped:Connect(function()
                vars.disconnectConnection(vars.activeCloneStopConnections[playerTrack])
                vars.activeCloneStopConnections[playerTrack] = nil
                local active = vars.activeCloneTracks[playerTrack]
                vars.activeCloneTracks[playerTrack] = nil
                if active then
                  pcall(function()
                    active:Stop(0.15)
                  end)
                end
              end)
            end
            for _, track in playerAnimator:GetPlayingAnimationTracks() do
              mirror(track)
            end
            vars.animPlayedConnection = playerAnimator.AnimationPlayed:Connect(mirror)
            local joints = {}
            local cloneMotors = {}
            for _, m in cloneModel:GetDescendants() do
              if m:IsA('Motor6D') and m.Part1 then
                cloneMotors[m.Name .. '|' .. m.Part1.Name] = m
              end
            end
            for _, motor in playerCharacter:GetDescendants() do
              if motor:IsA('Motor6D') and motor.Part1 then
                local twin = cloneMotors[motor.Name .. '|' .. motor.Part1.Name]
                if twin then
                  joints[#joints + 1] = { motor, twin, motor.C0, twin.C0 }
                end
              end
            end
            vars.setLocalTryOnConnection('pose', vars.RunService.PreSimulation, function()
              if not vars.scriptAlive or not cloneModel.Parent then
                return
              end
              for i = 1, #joints do
                local joint = joints[i]
                local source, target = joint[1], joint[2]
                local p0, p1 = source.Part0, source.Part1
                if p0 and p1 and target.Parent then
                  target.Transform = (p0.CFrame * joint[3]):Inverse() * (p1.CFrame * source.C1)
                  if target.C0 ~= joint[4] then
                    target.C0 = joint[4]
                  end
                end
              end
            end)
            return function()
              if not vars.scriptAlive or not cloneModel.Parent then
                return
              end
              for playerTrack, cloneTrack in vars.activeCloneTracks do
                if not playerTrack.IsPlaying then
                  vars.activeCloneTracks[playerTrack] = nil
                  pcall(function()
                    cloneTrack:Stop(0.15)
                  end)
                else
                  if math.abs(cloneTrack.WeightTarget - playerTrack.WeightTarget) > 0.01 then
                    pcall(function()
                      cloneTrack:AdjustWeight(math.max(playerTrack.WeightTarget, 0.001), 0.1)
                    end)
                  end
                  if math.abs(cloneTrack.Speed - playerTrack.Speed) > 0.01 then
                    pcall(function()
                      cloneTrack:AdjustSpeed(playerTrack.Speed)
                    end)
                  end
                  local length = playerTrack.Length
                  local drift = math.abs(cloneTrack.TimePosition - playerTrack.TimePosition)
                  if length > 0 and drift > 0.12 and drift < length - 0.12 then
                    pcall(function()
                      cloneTrack.TimePosition = playerTrack.TimePosition
                    end)
                  end
                end
              end
            end
          end
          vars.preloadAvatarVisualContent = function(model)
            if not model then
              return false
            end
            local targets = {}
            for _, instance in model:GetDescendants() do
              if
                instance:IsA('MeshPart')
                or instance:IsA('SpecialMesh')
                or instance:IsA('Decal')
                or instance:IsA('Texture')
              then
                targets[#targets + 1] = instance
              end
            end
            if #targets == 0 then
              return true
            end
            return pcall(function()
              vars.ContentProvider:PreloadAsync(targets)
            end)
          end
          vars.restoreLocalCharacter = function()
            for part, oldTransparency in vars.hiddenCharacterParts do
              pcall(function()
                if part and part.Parent then
                  part.LocalTransparencyModifier = oldTransparency
                end
              end)
            end
            table.clear(vars.hiddenCharacterParts)
            for decal, oldTransparency in vars.hiddenCharacterDecals do
              pcall(function()
                if decal and decal.Parent then
                  decal.Transparency = oldTransparency
                end
              end)
            end
            table.clear(vars.hiddenCharacterDecals)
          end
          vars.destroyOrphanedLocalTryOnModels = function(exceptModel)
            for _, instance in vars.Workspace:GetDescendants() do
              if
                instance:IsA('Model')
                and instance.Name == 'LocalWearer_LocalTryOn'
                and instance ~= exceptModel
              then
                pcall(function()
                  instance:Destroy()
                end)
              end
            end
          end
          vars.capturePlaceholderR6Backup = function(character)
            if not character or not character.Parent then
              return nil
            end
            local backup = {
              Character = character,
              Items = {},
              PartAppearance = {},
              HeadVisuals = {},
            }
            for _, child in character:GetChildren() do
              if
                child:IsA('Accessory')
                or child:IsA('Shirt')
                or child:IsA('Pants')
                or child:IsA('ShirtGraphic')
                or child:IsA('BodyColors')
                or child:IsA('CharacterMesh')
              then
                local ok, clone = pcall(function()
                  return child:Clone()
                end)
                if ok and clone then
                  backup.Items[#backup.Items + 1] = clone
                end
              end
            end
            for _, name in
              {
                'Head',
                'Torso',
                'Left Arm',
                'Right Arm',
                'Left Leg',
                'Right Leg',
              }
            do
              local part = character:FindFirstChild(name)
              if part and part:IsA('BasePart') then
                backup.PartAppearance[name] = { Color = part.Color, Material = part.Material }
              end
            end
            local head = character:FindFirstChild('Head')
            if head then
              for _, child in head:GetChildren() do
                if child:IsA('SpecialMesh') or child:IsA('Mesh') or child:IsA('Decal') then
                  local ok, clone = pcall(function()
                    return child:Clone()
                  end)
                  if ok and clone then
                    backup.HeadVisuals[#backup.HeadVisuals + 1] = clone
                  end
                end
              end
            end
            return backup
          end
          vars.clearPlaceholderR6Appearance = function(character)
            if not character then
              return
            end
            for _, child in character:GetChildren() do
              if
                child:IsA('Accessory')
                or child:IsA('Shirt')
                or child:IsA('Pants')
                or child:IsA('ShirtGraphic')
                or child:IsA('BodyColors')
                or child:IsA('CharacterMesh')
              then
                pcall(function()
                  child:Destroy()
                end)
              end
            end
            local head = character:FindFirstChild('Head')
            if head then
              for _, child in head:GetChildren() do
                if child:IsA('SpecialMesh') or child:IsA('Mesh') or child:IsA('Decal') then
                  pcall(function()
                    child:Destroy()
                  end)
                end
              end
            end
          end
          vars.restorePlaceholderR6 = function()
            local backup = vars.placeholderR6Backup
            vars.placeholderR6Backup = nil
            vars.placeholderR6Active = false
            vars.placeholderR6Building = false
            if not backup then
              return
            end
            local character = backup.Character
            if not character or not character.Parent then
              for _, item in backup.Items or {} do
                pcall(function()
                  item:Destroy()
                end)
              end
              for _, item in backup.HeadVisuals or {} do
                pcall(function()
                  item:Destroy()
                end)
              end
              return
            end
            vars.clearPlaceholderR6Appearance(character)
            for name, appearance in backup.PartAppearance or {} do
              local part = character:FindFirstChild(name)
              if part and part:IsA('BasePart') then
                pcall(function()
                  part.Color = appearance.Color
                end)
                pcall(function()
                  part.Material = appearance.Material
                end)
              end
            end
            local head = character:FindFirstChild('Head')
            if head then
              for _, item in backup.HeadVisuals or {} do
                pcall(function()
                  item.Parent = head
                end)
              end
            end
            for _, item in backup.Items or {} do
              pcall(function()
                item.Parent = character
              end)
            end
          end
          vars.applyPlaceholderR6 = function(selectedData)
            if vars.placeholderR6Building then
              return false, 'Already applying placeholder mode.'
            end
            if vars.placeholderR6Active or vars.placeholderR6Backup then
              vars.restorePlaceholderR6()
            end
            local character = vars.LocalPlayer.Character
            local humanoid = character and character:FindFirstChildOfClass('Humanoid')
            if not character or not character.Parent or not humanoid then
              return false, 'Your character is not available.'
            end
            if humanoid.RigType ~= Enum.HumanoidRigType.R6 then
              return false, 'R15 uses the normal local try-on path.'
            end
            if not selectedData or not selectedData.Properties then
              return false, 'The selected avatar has no saved properties.'
            end
            vars.placeholderR6Building = true
            vars.placeholderR6Backup = vars.capturePlaceholderR6Backup(character)
            if not vars.placeholderR6Backup then
              vars.placeholderR6Building = false
              return false, 'Could not back up your current R6 appearance.'
            end
            local description = vars.reconstructHumanoidDescription(selectedData.Properties)
            local okCreate, modelOrError = pcall(function()
              return vars.Players:CreateHumanoidModelFromDescriptionAsync(
                description,
                Enum.HumanoidRigType.R6
              )
            end)
            pcall(function()
              description:Destroy()
            end)
            if not okCreate or not modelOrError or not modelOrError:IsA('Model') then
              vars.restorePlaceholderR6()
              return false, tostring(modelOrError)
            end
            local model = modelOrError
            local ok, err = xpcall(function()
              vars.clearPlaceholderR6Appearance(character)
              local bp = {
                Head = character:FindFirstChild('Head'),
                Torso = character:FindFirstChild('Torso'),
                ['Left Arm'] = character:FindFirstChild('Left Arm'),
                ['Right Arm'] = character:FindFirstChild('Right Arm'),
                ['Left Leg'] = character:FindFirstChild('Left Leg'),
                ['Right Leg'] = character:FindFirstChild('Right Leg'),
              }
              for _, child in model:GetChildren() do
                if child:IsA('Accessory') then
                  local a = child:Clone()
                  local handle = a:FindFirstChild('Handle')
                  if handle then
                    handle.Anchored = false
                    handle.CanCollide = false
                    handle.CanTouch = false
                    handle.CanQuery = false
                    handle.Massless = true
                    local at = handle:FindFirstChildWhichIsA('Attachment')
                    local targetAttachment = at and character:FindFirstChild(at.Name, true)
                    local part = targetAttachment
                        and targetAttachment.Parent:IsA('BasePart')
                        and targetAttachment.Parent
                      or bp.Head
                      or bp.Torso
                    if targetAttachment and targetAttachment.Parent:IsA('BasePart') then
                      handle.CFrame = targetAttachment.WorldCFrame * at.CFrame:Inverse()
                    elseif at and part then
                      handle.CFrame = part.CFrame * CFrame.new(at.Position)
                    elseif part then
                      handle.CFrame = part.CFrame
                    end
                    if part then
                      local weld = createInstance(
                        'WeldConstraint',
                        { Part0 = handle, Part1 = part, Parent = handle }
                      )
                    end
                    for _, q in a:GetDescendants() do
                      if q:IsA('BasePart') and q ~= handle then
                        q.CanCollide = false
                        q.CanTouch = false
                        q.CanQuery = false
                        q.Massless = true
                        if part then
                          local weld = createInstance('WeldConstraint', {
                            Part0 = q,
                            Part1 = handle,
                            Parent = q,
                          })
                        end
                      end
                    end
                    a.Parent = character
                  else
                    a:Destroy()
                  end
                elseif
                  child:IsA('Shirt')
                  or child:IsA('Pants')
                  or child:IsA('ShirtGraphic')
                  or child:IsA('BodyColors')
                  or child:IsA('CharacterMesh')
                then
                  child:Clone().Parent = character
                end
              end
              for _, name in { 'Head', 'Torso', 'Left Arm', 'Right Arm', 'Left Leg', 'Right Leg' } do
                local sourcePart, targetPart =
                  model:FindFirstChild(name), character:FindFirstChild(name)
                if
                  sourcePart
                  and targetPart
                  and sourcePart:IsA('BasePart')
                  and targetPart:IsA('BasePart')
                then
                  targetPart.Color = sourcePart.Color
                  targetPart.Material = sourcePart.Material
                end
              end
              local sourceHead, targetHead =
                model:FindFirstChild('Head'), character:FindFirstChild('Head')
              if sourceHead and targetHead then
                for _, child in sourceHead:GetChildren() do
                  if child:IsA('SpecialMesh') or child:IsA('Mesh') or child:IsA('Decal') then
                    child:Clone().Parent = targetHead
                  end
                end
              end
            end, debug.traceback)
            pcall(function()
              model:Destroy()
            end)
            if not ok then
              vars.restorePlaceholderR6()
              return false, tostring(err)
            end
            vars.placeholderR6Building = false
            vars.placeholderR6Active = true
            return true
          end
          vars.stopLocalTryOn = function(preserveActiveState)
            vars.localTryOnBuildId = vars.localTryOnBuildId + 1
            if vars.placeholderR6Active or vars.placeholderR6Backup then
              vars.restorePlaceholderR6()
            end
            vars.localTryOnBuilding = false
            vars.localTryOnMissingRecoveryPending = false
            if not preserveActiveState then
              vars.tryOnActive = false
            end
            vars.cleanupAnimationSync()
            vars.disconnectLocalTryOnConnections()
            if vars.localTryOnModel then
              pcall(function()
                vars.localTryOnModel:Destroy()
              end)
              vars.localTryOnModel = nil
            end
            vars.destroyOrphanedLocalTryOnModels(nil)
            vars.resetLocalTryOnState()
            vars.restoreLocalCharacter()
            vars.updateWearButtonState()
          end
          vars.abortLocalTryOnForSeatedPlayer = function()
            vars.stopLocalTryOn(false)
            vars.WearButton.Active = true
            vars.updateWearButtonState()
            vars.showSeatedTryOnBlocked()
          end
          vars.CHARACTER_BODY_PART_NAMES = {
            Head = true,
            HumanoidRootPart = true,
            Torso = true,
            UpperTorso = true,
            LowerTorso = true,
            ['Left Arm'] = true,
            ['Right Arm'] = true,
            ['Left Leg'] = true,
            ['Right Leg'] = true,
            LeftUpperArm = true,
            LeftLowerArm = true,
            LeftHand = true,
            RightUpperArm = true,
            RightLowerArm = true,
            RightHand = true,
            LeftUpperLeg = true,
            LeftLowerLeg = true,
            LeftFoot = true,
            RightUpperLeg = true,
            RightLowerLeg = true,
            RightFoot = true,
          }
          vars.getCharacterTopLevel = function(instance, character)
            local current = instance
            while current and current.Parent and current.Parent ~= character do
              current = current.Parent
            end
            return current and current.Parent == character and current or nil
          end
          vars.isExternalCharacterAttachment = function(instance, character)
            if
              instance:FindFirstAncestorOfClass('Tool')
              or instance:FindFirstAncestorOfClass('VehicleSeat')
            then
              return true
            end
            local topLevel = vars.getCharacterTopLevel(instance, character)
            if not topLevel then
              return true
            end
            if topLevel:IsA('Accessory') then
              return false
            end
            local modelAncestor = instance:FindFirstAncestorOfClass('Model')
            if modelAncestor and modelAncestor ~= character then
              return true
            end
            if topLevel:IsA('BasePart') and vars.CHARACTER_BODY_PART_NAMES[topLevel.Name] then
              if
                instance:IsA('BasePart')
                and instance ~= topLevel
                and instance.Parent == topLevel
                and not vars.CHARACTER_BODY_PART_NAMES[instance.Name]
              then
                return true
              end
              return false
            end
            return true
          end
          vars.hideCharacterInstance = function(instance)
            if not instance then
              return
            end
            local character = vars.LocalPlayer.Character
            if not character or not instance:IsDescendantOf(character) then
              return
            end
            if vars.isExternalCharacterAttachment(instance, character) then
              return
            end
            if instance:IsA('BasePart') then
              if vars.hiddenCharacterParts[instance] == nil then
                vars.hiddenCharacterParts[instance] = instance.LocalTransparencyModifier
              end
              instance.LocalTransparencyModifier = 1
            elseif instance:IsA('Decal') or instance:IsA('Texture') then
              if vars.hiddenCharacterDecals[instance] == nil then
                vars.hiddenCharacterDecals[instance] = instance.Transparency
              end
              instance.Transparency = 1
            end
          end
          vars.hideCharacterLocally = function(character)
            if not character then
              return
            end
            for _, instance in character:GetDescendants() do
              vars.hideCharacterInstance(instance)
            end
            vars.setLocalTryOnConnection(
              'visibility',
              character.DescendantAdded,
              vars.hideCharacterInstance
            )
          end
          vars.enforceCharacterHidden = function()
            for part in vars.hiddenCharacterParts do
              if part and part.Parent and part.LocalTransparencyModifier ~= 1 then
                part.LocalTransparencyModifier = 1
              end
            end
            for decal in vars.hiddenCharacterDecals do
              if decal and decal.Parent and decal.Transparency ~= 1 then
                decal.Transparency = 1
              end
            end
          end
          vars.isFirstPersonCamera = function(character)
            local camera = vars.Workspace.CurrentCamera
            local head = character and character:FindFirstChild('Head', true)
            local humanoid = character and character:FindFirstChildOfClass('Humanoid')
            if not camera or not head or not humanoid then
              return false
            end
            local cameraDistance = (camera.CFrame.Position - head.Position).Magnitude
            local cameraFollowsCharacter = camera.CameraSubject == humanoid
              or (camera.CameraSubject and camera.CameraSubject:IsDescendantOf(character))
            return cameraFollowsCharacter and cameraDistance <= 1.65
          end
          vars.setLocalTryOnFirstPersonVisibility = function(hidden)
            if not vars.localTryOnModel or vars.localTryOnHiddenInFirstPerson == hidden then
              return
            end
            vars.localTryOnHiddenInFirstPerson = hidden
            for _, instance in vars.localTryOnModel:GetDescendants() do
              if instance:IsA('BasePart') then
                instance.LocalTransparencyModifier = hidden and 1 or 0
              elseif instance:IsA('Decal') or instance:IsA('Texture') then
                pcall(function()
                  instance.LocalTransparencyModifier = hidden and 1 or 0
                end)
              end
            end
          end
          vars.disableLocalTryOnCollision = function(instance)
            if not instance or not instance:IsA('BasePart') then
              return
            end
            vars.localTryOnCollisionParts[instance] = true
            pcall(function()
              if instance.CanCollide then
                instance.CanCollide = false
              end
              if instance.CanTouch then
                instance.CanTouch = false
              end
              if instance.CanQuery then
                instance.CanQuery = false
              end
              if not instance.Massless then
                instance.Massless = true
              end
            end)
          end
          vars.enforceLocalTryOnNoCollision = function()
            for instance in vars.localTryOnCollisionParts do
              if instance and instance.Parent then
                pcall(function()
                  if instance.CanCollide then
                    instance.CanCollide = false
                  end
                  if instance.CanTouch then
                    instance.CanTouch = false
                  end
                  if instance.CanQuery then
                    instance.CanQuery = false
                  end
                  if not instance.Massless then
                    instance.Massless = true
                  end
                end)
              else
                vars.localTryOnCollisionParts[instance] = nil
              end
            end
          end
          vars.isLocalTryOnModelValid = function(model)
            if not model or not model:IsA('Model') then
              return false
            end
            if not model:IsDescendantOf(vars.Workspace) then
              return false
            end
            if not model:FindFirstChildOfClass('Humanoid') then
              return false
            end
            local root = model:FindFirstChild('HumanoidRootPart', true)
              or model.PrimaryPart
              or model:FindFirstChild('Head', true)
            return root ~= nil and root:IsA('BasePart')
          end
          vars.prepareLocalModel = function(model)
            local modelHumanoid = model:FindFirstChildOfClass('Humanoid')
            if modelHumanoid then
              modelHumanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
              modelHumanoid.RequiresNeck = false
              modelHumanoid.AutomaticScalingEnabled = false
              pcall(function()
                modelHumanoid.EvaluateStateMachine = false
              end)
              pcall(function()
                for _, state in Enum.HumanoidStateType:GetEnumItems() do
                  if state ~= Enum.HumanoidStateType.None then
                    modelHumanoid:SetStateEnabled(state, false)
                  end
                end
                modelHumanoid:ChangeState(Enum.HumanoidStateType.None)
              end)
            end
            local rootPart = model:FindFirstChild('HumanoidRootPart') or model.PrimaryPart
            for _, instance in model:GetDescendants() do
              if instance:IsA('BasePart') then
                instance.Anchored = (instance == rootPart)
                instance.CanCollide = false
                instance.CanTouch = false
                instance.CanQuery = false
                instance.Massless = true
                instance.LocalTransparencyModifier = 0
              elseif instance:IsA('Decal') or instance:IsA('Texture') then
                pcall(function()
                  instance.LocalTransparencyModifier = 0
                end)
              elseif instance:IsA('Script') or instance:IsA('LocalScript') then
                pcall(function()
                  instance.Disabled = true
                end)
              end
            end
          end
          vars.setLocalTryOnStagingVisibility = function(model, hidden)
            if not model then
              return
            end
            for _, instance in model:GetDescendants() do
              if instance:IsA('BasePart') then
                instance.LocalTransparencyModifier = hidden and 1 or 0
              elseif instance:IsA('Decal') or instance:IsA('Texture') then
                pcall(function()
                  instance.LocalTransparencyModifier = hidden and 1 or 0
                end)
              end
            end
          end
          vars.getPartBottomY = function(part)
            local halfSize = part.Size / 2
            local lowestY = math.huge
            for _, x in { -halfSize.X, halfSize.X } do
              for _, y in { -halfSize.Y, halfSize.Y } do
                for _, z in { -halfSize.Z, halfSize.Z } do
                  lowestY = math.min(lowestY, part.CFrame:PointToWorldSpace(Vector3.new(x, y, z)).Y)
                end
              end
            end
            return lowestY
          end
          vars.getFeetBottomY = function(model)
            local footNames = { 'LeftFoot', 'RightFoot', 'Left Leg', 'Right Leg' }
            local lowestY = math.huge
            local foundFoot = false
            local seen = {}
            for _, footName in footNames do
              local foot = model:FindFirstChild(footName, true)
              if foot and foot:IsA('BasePart') and not seen[foot] then
                seen[foot] = true
                foundFoot = true
                lowestY = math.min(lowestY, vars.getPartBottomY(foot))
              end
            end
            return foundFoot and lowestY or nil
          end
          vars.calculateLocalTryOnSwimOffset = function(
            character,
            model,
            characterRoot,
            generatedRoot
          )
            local charTorso = character:FindFirstChild('UpperTorso')
              or character:FindFirstChild('Torso')
              or characterRoot
            local modelTorso = model:FindFirstChild('UpperTorso')
              or model:FindFirstChild('Torso')
              or generatedRoot
            local charTorsoY = characterRoot.CFrame:ToObjectSpace(charTorso.CFrame).Y
            local modelTorsoY = generatedRoot.CFrame:ToObjectSpace(modelTorso.CFrame).Y
            return Vector3.new(0, charTorsoY - modelTorsoY, 0)
          end
          vars.calculateGroundOffsetFromCurrentPlacement = function(character, model, currentOffset)
            if not character or not model then
              return nil
            end
            local characterFeetY = vars.getFeetBottomY(character)
            local modelFeetY = vars.getFeetBottomY(model)
            if not characterFeetY or not modelFeetY then
              return nil
            end
            local currentOffsetY = currentOffset and currentOffset.Y or 0
            return Vector3.new(0, characterFeetY - modelFeetY + currentOffsetY, 0)
          end
          vars.calculateGroundOffsetFromNeutralCloneFeet = function(character, characterRoot)
            if
              not character
              or not characterRoot
              or vars.localTryOnNeutralCloneFeetRootOffsetY == nil
            then
              return nil
            end
            local characterFeetY = vars.getFeetBottomY(character)
            if not characterFeetY then
              return nil
            end
            return Vector3.new(
              0,
              characterFeetY - characterRoot.Position.Y - vars.localTryOnNeutralCloneFeetRootOffsetY,
              0
            )
          end
          vars.getLocalTryOnHipReference = function(model)
            if not model then
              return nil
            end
            local lowerTorso = model:FindFirstChild('LowerTorso', true)
            if lowerTorso and lowerTorso:IsA('BasePart') then
              local leftHipRigAttachment = lowerTorso:FindFirstChild('LeftHipRigAttachment')
              local rightHipRigAttachment = lowerTorso:FindFirstChild('RightHipRigAttachment')
              if
                leftHipRigAttachment
                and leftHipRigAttachment:IsA('Attachment')
                and rightHipRigAttachment
                and rightHipRigAttachment:IsA('Attachment')
              then
                return (leftHipRigAttachment.WorldPosition + rightHipRigAttachment.WorldPosition)
                  * 0.5
              end
              local leftUpperLeg = model:FindFirstChild('LeftUpperLeg', true)
              local rightUpperLeg = model:FindFirstChild('RightUpperLeg', true)
              local leftHipAttachment = leftUpperLeg
                and leftUpperLeg:FindFirstChild('LeftHipAttachment')
              local rightHipAttachment = rightUpperLeg
                and rightUpperLeg:FindFirstChild('RightHipAttachment')
              if
                leftHipAttachment
                and leftHipAttachment:IsA('Attachment')
                and rightHipAttachment
                and rightHipAttachment:IsA('Attachment')
              then
                return (leftHipAttachment.WorldPosition + rightHipAttachment.WorldPosition) * 0.5
              end
            end
            local torso = model:FindFirstChild('Torso', true)
            if torso and torso:IsA('BasePart') then
              local leftHip = torso:FindFirstChild('Left Hip')
              local rightHip = torso:FindFirstChild('Right Hip')
              if leftHip and leftHip:IsA('Motor6D') and rightHip and rightHip:IsA('Motor6D') then
                local leftPart0 = leftHip.Part0 or torso
                local rightPart0 = rightHip.Part0 or torso
                local leftJointWorld = leftPart0.CFrame * leftHip.C0 * leftHip.Transform
                local rightJointWorld = rightPart0.CFrame * rightHip.C0 * rightHip.Transform
                return (leftJointWorld.Position + rightJointWorld.Position) * 0.5
              end
            end
            return nil
          end
          vars.calculateLocalTryOnSeatedHipOffset = function(character, model, currentOffset)
            if
              not vars.scriptAlive
              or not model
              or model ~= vars.localTryOnModel
              or not model:IsDescendantOf(vars.Workspace)
            then
              return nil
            end
            if not character or not character.Parent then
              return nil
            end
            local characterHip = vars.getLocalTryOnHipReference(character)
            local modelHip = vars.getLocalTryOnHipReference(model)
            if not characterHip or not modelHip then
              return nil
            end
            local baseOffset = currentOffset or Vector3.zero
            return baseOffset + (characterHip - modelHip)
          end
          vars.getLocalTryOnSeatedHipOffsetLocal = function(characterRoot, worldOffset)
            if not characterRoot or not worldOffset then
              return Vector3.zero
            end
            return characterRoot.CFrame:VectorToObjectSpace(worldOffset)
          end
          vars.isCloneSitAnimationSettled = function(model)
            if not model then
              return false
            end
            local humanoid = model:FindFirstChildOfClass('Humanoid')
            if not humanoid then
              return false
            end
            local animator = humanoid:FindFirstChildOfClass('Animator')
            if not animator then
              return false
            end
            local enumRig = humanoid.RigType
            local isR6 = enumRig == Enum.HumanoidRigType.R6
              or (
                model:FindFirstChild('Torso') ~= nil
                and model:FindFirstChild('UpperTorso') == nil
              )
            local resolved = vars.resolveAnimationIds(model, nil, isR6)
            local sitId = vars.parseAssetId(resolved and resolved.Sit)
            if not sitId then
              return false
            end
            local sitTrack = nil
            for _, track in animator:GetPlayingAnimationTracks() do
              if track and track.Animation then
                local trackId = vars.parseAssetId(track.Animation.AnimationId)
                if trackId == sitId and track.IsPlaying then
                  sitTrack = track
                  break
                end
              end
            end
            if not sitTrack then
              return false
            end
            if sitTrack.WeightTarget < 0.95 then
              return false
            end
            if math.abs(sitTrack.WeightCurrent - sitTrack.WeightTarget) > 0.02 then
              return false
            end
            for _, track in animator:GetPlayingAnimationTracks() do
              if track ~= sitTrack and track.IsPlaying and track.WeightCurrent > 0.05 then
                return false
              end
            end
            return true
          end
          vars.isPlayerSitAnimationCleared = function(character)
            if not character then
              return true
            end
            local humanoid = character:FindFirstChildOfClass('Humanoid')
            if not humanoid then
              return true
            end
            local animator = humanoid:FindFirstChildOfClass('Animator')
            if not animator then
              return true
            end
            local isR6 = humanoid.RigType == Enum.HumanoidRigType.R6
              or (
                character:FindFirstChild('Torso') ~= nil
                and character:FindFirstChild('UpperTorso') == nil
              )
            local resolved = vars.resolveAnimationIds(character, nil, isR6)
            local sitId = vars.parseAssetId(resolved and resolved.Sit)
            if not sitId then
              return true
            end
            for _, track in animator:GetPlayingAnimationTracks() do
              if track and track.Animation then
                local trackId = vars.parseAssetId(track.Animation.AnimationId)
                if
                  trackId == sitId
                  and (track.IsPlaying or track.WeightCurrent > 0.05 or track.WeightTarget > 0.05)
                then
                  return false
                end
              end
            end
            return true
          end
          vars.waitForCloneSitAnimationToSettle = function(
            character,
            model,
            playerHumanoid,
            seatPart,
            timeoutSeconds
          )
            local deadline = os.clock() + (timeoutSeconds or 0.6)
            while vars.scriptAlive and os.clock() < deadline do
              if not character or not character.Parent or not playerHumanoid then
                return false
              end
              if
                not model
                or model ~= vars.localTryOnModel
                or not model:IsDescendantOf(vars.Workspace)
              then
                return false
              end
              local state = playerHumanoid:GetState()
              local stillSeated = playerHumanoid.Sit
                or playerHumanoid.SeatPart ~= nil
                or state == Enum.HumanoidStateType.Seated
              if not stillSeated or playerHumanoid.SeatPart ~= seatPart then
                return false
              end
              if vars.isCloneSitAnimationSettled(model) then
                return true
              end
              vars.RunService.Heartbeat:Wait()
            end
            return false
          end
          vars.scheduleSeatHipCalibrationAfterHeartbeat = function(
            character,
            model,
            playerHumanoid,
            seatPart,
            baseGroundOffset
          )
            vars.localTryOnSeatCalibrationToken = vars.localTryOnSeatCalibrationToken + 1
            local calibrationToken = vars.localTryOnSeatCalibrationToken
            vars.localTryOnSeatCalibrationPending = true
            task.spawn(function()
              local settled = vars.waitForCloneSitAnimationToSettle(
                character,
                model,
                playerHumanoid,
                seatPart,
                0.6
              )
              if
                not vars.scriptAlive or calibrationToken ~= vars.localTryOnSeatCalibrationToken
              then
                return
              end
              if not settled then
                vars.localTryOnSeatCalibrationPending = false
                return
              end
              if
                not model
                or model ~= vars.localTryOnModel
                or not model:IsDescendantOf(vars.Workspace)
              then
                vars.localTryOnSeatCalibrationPending = false
                return
              end
              if not character or not character.Parent or not playerHumanoid then
                vars.localTryOnSeatCalibrationPending = false
                return
              end
              local state = playerHumanoid:GetState()
              local stillSeated = playerHumanoid.Sit
                or playerHumanoid.SeatPart ~= nil
                or state == Enum.HumanoidStateType.Seated
              if not stillSeated or playerHumanoid.SeatPart ~= seatPart then
                vars.localTryOnSeatCalibrationPending = false
                return
              end
              local characterRoot = character:FindFirstChild('HumanoidRootPart')
                or character.PrimaryPart
              if not characterRoot then
                vars.localTryOnSeatCalibrationPending = false
                return
              end
              local seatedOffset =
                vars.calculateLocalTryOnSeatedHipOffset(character, model, baseGroundOffset)
              if seatedOffset then
                vars.localTryOnSeatedHipOffsetLocal =
                  vars.getLocalTryOnSeatedHipOffsetLocal(characterRoot, seatedOffset)
                vars.localTryOnSeatedHipOffsetValid = true
                vars.localTryOnPositionMode = 'Seat'
              end
              vars.localTryOnSeatCalibrationPending = false
            end)
          end
          vars.isGroundPlacementState = function(state)
            return state == Enum.HumanoidStateType.Running
              or state == Enum.HumanoidStateType.Landed
              or state == Enum.HumanoidStateType.Standing
              or state == Enum.HumanoidStateType.PlatformStanding
          end
          vars.tryOnSelectedAvatarLocally = function()
            if vars.localTryOnBuilding then
              return
            end
            vars.boundCharacter = vars.LocalPlayer.Character
            local selectedData = vars.ui.selectedAvatar
            if not selectedData or not selectedData.Properties then
              vars.Status.Text = '[!] Select an avatar first.'
              vars.clearDiagnostics()
              return
            end
            if vars.IS_CATALOG_AVATAR_CREATOR then
              local ok, err = vars.wearAvatarThroughCatalog(selectedData)
              if ok then
                vars.tryOnActive = true
                vars.Status.Text = '[FE] Avatar worn through Catalog Avatar Creator.'
                vars.clearDiagnostics()
                return
              end
              vars.tryOnActive = false
              vars.showDiagnostics('CAC avatar wear failed.', tostring(err))
              return
            end
            local character = vars.LocalPlayer.Character
            local initialHumanoid = character and character:FindFirstChildOfClass('Humanoid')
            if
              vars.placeholderMode
              and initialHumanoid
              and initialHumanoid.RigType == Enum.HumanoidRigType.R6
            then
              vars.tryOnActive = true
              vars.Status.Text = '[...] Applying R6 placeholder...'
              vars.clearDiagnostics()
              local ok, err = vars.applyPlaceholderR6(selectedData)
              if ok then
                vars.Status.Text = '[OK] R6 placeholder active!'
                return
              end
              vars.tryOnActive = false
              vars.showDiagnostics('R6 placeholder failed.', tostring(err))
              return
            end
            if not character or not character.Parent then
              vars.showDiagnostics(
                'Local try-on failed.',
                'Your character is not available yet. Waiting for spawn...'
              )
              return
            end
            if vars.isCharacterCurrentlySitting(character, initialHumanoid) then
              vars.abortLocalTryOnForSeatedPlayer()
              return
            end
            vars.tryOnActive = true
            vars.stopLocalTryOn(true)
            vars.localTryOnBuildId = vars.localTryOnBuildId + 1
            local currentBuildId = vars.localTryOnBuildId
            vars.localTryOnBuilding = true
            vars.WearButton.Active = false
            vars.updateWearButtonState()
            vars.Status.Text = '[...] Building local avatar...'
            vars.clearDiagnostics()
            local rigType = vars.getEnumRigType(selectedData.RigType)
            local playerHumanoidForEmotes = initialHumanoid
            local lastTryOnError = 'Unknown local avatar creation failure.'
            local seatDetectedDuringBuild = false
            if initialHumanoid then
              vars.setLocalTryOnConnection('buildSeat', initialHumanoid.Seated, function(active)
                if active then
                  seatDetectedDuringBuild = true
                end
              end)
            end
            local function seatBlockedDuringBuild()
              return seatDetectedDuringBuild
                or vars.isCharacterCurrentlySitting(character, initialHumanoid)
            end
            for attempt = 1, 3 do
              if seatBlockedDuringBuild() then
                vars.abortLocalTryOnForSeatedPlayer()
                return
              end
              if not vars.scriptAlive or currentBuildId ~= vars.localTryOnBuildId then
                vars.localTryOnBuilding = false
                vars.WearButton.Active = true
                vars.updateWearButtonState()
                return
              end
              if attempt > 1 then
                vars.Status.Text = string.format('[...] Retrying local avatar... (%d/3)', attempt)
                task.wait(0.1 * (attempt - 1))
                if seatBlockedDuringBuild() then
                  vars.abortLocalTryOnForSeatedPlayer()
                  return
                end
                if not vars.scriptAlive or currentBuildId ~= vars.localTryOnBuildId then
                  vars.localTryOnBuilding = false
                  vars.WearButton.Active = true
                  vars.updateWearButtonState()
                  return
                end
              end
              local description = vars.reconstructHumanoidDescription(selectedData.Properties)
              vars.mergePlayerEmotesIntoDescription(description, playerHumanoidForEmotes, rigType)
              local okCreate, modelOrError = pcall(function()
                return vars.Players:CreateHumanoidModelFromDescriptionAsync(description, rigType)
              end)
              pcall(function()
                description:Destroy()
              end)
              if seatBlockedDuringBuild() then
                if typeof(modelOrError) == 'Instance' then
                  pcall(function()
                    modelOrError:Destroy()
                  end)
                end
                vars.abortLocalTryOnForSeatedPlayer()
                return
              end
              if
                not okCreate
                or typeof(modelOrError) ~= 'Instance'
                or not modelOrError:IsA('Model')
              then
                lastTryOnError = tostring(modelOrError)
                if modelOrError and typeof(modelOrError) == 'Instance' then
                  pcall(function()
                    modelOrError:Destroy()
                  end)
                end
                continue
              end
              local model = modelOrError
              local updateCloneAnims = nil
              local okSetup, setupError = pcall(function()
                model.Name = 'LocalWearer_LocalTryOn'
                vars.applyBodyColors(model, selectedData.Properties)
                vars.applyHeadShapeToModel(model, selectedData.Properties)
                vars.applyRigidAccessoryRefinements(model, selectedData.Properties)
                local generatedRoot = model:FindFirstChild('HumanoidRootPart', true)
                  or model.PrimaryPart
                  or model:FindFirstChild('Head', true)
                local characterRoot = character:FindFirstChild('HumanoidRootPart')
                  or character.PrimaryPart
                if not generatedRoot then
                  error('Generated avatar missing root part.')
                end
                if not characterRoot then
                  error('Your character missing root part.')
                end
                vars.prepareLocalModel(model)
                for _, instance in model:GetDescendants() do
                  vars.disableLocalTryOnCollision(instance)
                end
                vars.setLocalTryOnConnection(
                  'collision',
                  model.DescendantAdded,
                  vars.disableLocalTryOnCollision
                )
                vars.setLocalTryOnConnection(
                  'preSimulation',
                  vars.RunService.PreSimulation,
                  vars.enforceLocalTryOnNoCollision
                )
                vars.enforceLocalTryOnNoCollision()
                vars.setLocalTryOnStagingVisibility(model, true)
                generatedRoot.CFrame = characterRoot.CFrame + Vector3.new(0, 100, 0)
                model.Parent = vars.Workspace
                if not vars.isLocalTryOnModelValid(model) then
                  error(
                    [[Generated avatar was removed or invalid immediately after entering Workspace.]]
                  )
                end
                vars.localTryOnModel = model
                vars.RunService.Heartbeat:Wait()
                if seatBlockedDuringBuild() then
                  error([[Local try-on blocked: player became seated during avatar build.]])
                end
                if not vars.isLocalTryOnModelValid(model) then
                  error('Generated avatar did not survive initial rig settling.')
                end
                generatedRoot = model:FindFirstChild('HumanoidRootPart', true)
                  or model.PrimaryPart
                  or model:FindFirstChild('Head', true)
                if not generatedRoot then
                  error('Generated avatar root disappeared after rig settling.')
                end
                generatedRoot.CFrame = characterRoot.CFrame
                local initialState = initialHumanoid and initialHumanoid:GetState()
                local initiallySwimming = initialState == Enum.HumanoidStateType.Swimming
                vars.currentVerticalOffset = Vector3.zero
                vars.localTryOnRootPart = generatedRoot
                vars.localTryOnSwimOffset =
                  vars.calculateLocalTryOnSwimOffset(character, model, characterRoot, generatedRoot)
                local cloneFeetY = vars.getFeetBottomY(model)
                vars.localTryOnNeutralCloneFeetRootOffsetY = cloneFeetY
                    and (cloneFeetY - characterRoot.Position.Y)
                  or nil
                vars.localTryOnGroundOffset =
                  vars.calculateGroundOffsetFromCurrentPlacement(character, model, Vector3.zero)
                if not vars.localTryOnGroundOffset then
                  error('Could not establish initial feet-to-feet ground alignment.')
                end
                vars.localTryOnGroundOffsetValid = true
                vars.localTryOnSeatedHipOffsetValid = false
                vars.localTryOnPositionMode = 'Ground'
                vars.localTryOnSeatCalibrationPending = false
                vars.localTryOnSeatCalibrationToken = vars.localTryOnSeatCalibrationToken + 1
                vars.localTryOnGroundCalibrationFrames = 0
                vars.localTryOnSwimTransitionActive = false
                vars.localTryOnSwimTransitionStart = Vector3.zero
                vars.localTryOnSwimTransitionStartedAt = 0
                vars.localTryOnLastSwimming = initiallySwimming
                vars.localTryOnSeatPart = nil
                vars.currentVerticalOffset = initiallySwimming and vars.localTryOnSwimOffset
                  or vars.localTryOnGroundOffset
                vars.localTryOnRootPart.CFrame = characterRoot.CFrame + vars.currentVerticalOffset
                vars.enforceLocalTryOnNoCollision()
                vars.setLocalTryOnStagingVisibility(model, false)
                vars.localTryOnHiddenInFirstPerson = false
                vars.setLocalTryOnFirstPersonVisibility(vars.isFirstPersonCamera(character))
                updateCloneAnims = vars.bindAnimationSync(
                  character,
                  model,
                  selectedData.Properties,
                  selectedData.RigType
                )
                if seatBlockedDuringBuild() then
                  error([[Local try-on blocked: player became seated during avatar build.]])
                end
                if not vars.isLocalTryOnModelValid(model) then
                  error('Generated avatar did not survive animation setup.')
                end
                vars.hideCharacterLocally(character)
                task.spawn(function()
                  if vars.scriptAlive and model.Parent and model:IsDescendantOf(vars.Workspace) then
                    vars.preloadAvatarVisualContent(model)
                  end
                end)
              end)
              if not okSetup then
                if vars.localTryOnModel == model then
                  vars.localTryOnModel = nil
                end
                vars.setLocalTryOnConnection('collision', nil)
                vars.setLocalTryOnConnection('preSimulation', nil)
                pcall(function()
                  model:Destroy()
                end)
                lastTryOnError = tostring(setupError)
                if seatBlockedDuringBuild() then
                  vars.abortLocalTryOnForSeatedPlayer()
                  return
                end
              end
              if
                okSetup
                and vars.scriptAlive
                and currentBuildId == vars.localTryOnBuildId
                and vars.isLocalTryOnModelValid(model)
              then
                if seatBlockedDuringBuild() then
                  vars.abortLocalTryOnForSeatedPlayer()
                  return
                end
                vars.destroyOrphanedLocalTryOnModels(model)
                vars.enforceLocalTryOnNoCollision()
                vars.setLocalTryOnConnection('buildSeat', nil)
                vars.localTryOnBuilding = false
                vars.WearButton.Active = true
                vars.setLocalTryOnConnection('position', vars.RunService.RenderStepped, function()
                  if not vars.scriptAlive then
                    return
                  end
                  if
                    not vars.localTryOnModel
                    or not vars.localTryOnModel:IsDescendantOf(vars.Workspace)
                  then
                    if
                      vars.tryOnActive
                      and not vars.localTryOnBuilding
                      and not vars.localTryOnMissingRecoveryPending
                    then
                      vars.localTryOnMissingRecoveryPending = true
                      local missingBuildId = vars.localTryOnBuildId
                      task.delay(0.15, function()
                        vars.localTryOnMissingRecoveryPending = false
                        if
                          not vars.scriptAlive
                          or missingBuildId ~= vars.localTryOnBuildId
                          or vars.localTryOnBuilding
                          or not vars.tryOnActive
                        then
                          return
                        end
                        if
                          not vars.localTryOnModel
                          or not vars.localTryOnModel:IsDescendantOf(vars.Workspace)
                        then
                          vars.stopLocalTryOn(false)
                          vars.Status.Text =
                            [[[!] Local try-on was removed by this experience. Original avatar restored.]]
                          vars.showDiagnostics(
                            'Local try-on unavailable in this experience.',
                            [[The generated avatar was removed after creation. Your real avatar has been restored. Try again; some games replace or restrict local Humanoid models.]]
                          )
                        end
                      end)
                    end
                    return
                  end
                  vars.localTryOnMissingRecoveryPending = false
                  vars.enforceLocalTryOnNoCollision()
                  if not character or not character.Parent then
                    vars.stopLocalTryOn(vars.tryOnActive)
                    vars.updateWearButtonState()
                    if vars.tryOnActive then
                      vars.Status.Text = '[...] Character respawning...'
                    end
                    return
                  end
                  local characterRoot = character:FindFirstChild('HumanoidRootPart')
                    or character.PrimaryPart
                  local playerHumanoid = character:FindFirstChildOfClass('Humanoid')
                  if not characterRoot or not vars.localTryOnRootPart then
                    vars.stopLocalTryOn(vars.tryOnActive)
                    vars.updateWearButtonState()
                    if vars.tryOnActive then
                      vars.Status.Text = '[...] Waiting for character...'
                    end
                    return
                  end
                  local currentState = playerHumanoid and playerHumanoid:GetState()
                  local isSwimming = (currentState == Enum.HumanoidStateType.Swimming)
                  local isSeated = playerHumanoid
                      and (playerHumanoid.Sit or playerHumanoid.SeatPart ~= nil or currentState == Enum.HumanoidStateType.Seated)
                    or false
                  local seatPart = playerHumanoid and playerHumanoid.SeatPart or nil
                  if not isSeated and isSwimming ~= vars.localTryOnLastSwimming then
                    vars.localTryOnLastSwimming = isSwimming
                    vars.localTryOnSwimTransitionActive = isSwimming
                      or vars.localTryOnGroundOffsetValid
                    vars.localTryOnSwimTransitionStart = vars.currentVerticalOffset
                    vars.localTryOnSwimTransitionStartedAt = os.clock()
                  elseif isSeated then
                    vars.localTryOnLastSwimming = isSwimming
                    vars.localTryOnSwimTransitionActive = false
                  end
                  if updateCloneAnims then
                    updateCloneAnims()
                  end
                  local targetOffset = vars.currentVerticalOffset
                  if isSeated then
                    if
                      (
                        vars.localTryOnPositionMode ~= 'Seat'
                        and not vars.localTryOnSeatCalibrationPending
                      ) or vars.localTryOnSeatPart ~= seatPart
                    then
                      vars.localTryOnPositionMode = 'SeatCalibration'
                      vars.localTryOnGroundCalibrationFrames = 0
                      vars.localTryOnSeatPart = seatPart
                      vars.localTryOnSeatedHipOffsetValid = false
                      vars.localTryOnSeatTransitionActive = false
                      if not vars.localTryOnSeatCalibrationPending then
                        vars.scheduleSeatHipCalibrationAfterHeartbeat(
                          character,
                          vars.localTryOnModel,
                          playerHumanoid,
                          seatPart,
                          vars.localTryOnGroundOffset
                        )
                      end
                    end
                    if vars.localTryOnSeatedHipOffsetValid then
                      if not vars.localTryOnSeatTransitionActive then
                        vars.localTryOnSeatTransitionActive = true
                        vars.localTryOnSeatTransitionStartLocal =
                          characterRoot.CFrame:VectorToObjectSpace(vars.currentVerticalOffset)
                        vars.localTryOnSeatTransitionStartedAt = os.clock()
                      end
                      local alpha = math.clamp(
                        (os.clock() - vars.localTryOnSeatTransitionStartedAt) / 0.16,
                        0,
                        1
                      )
                      local eased = alpha * alpha * (3 - 2 * alpha)
                      local blendedLocalOffset = vars.localTryOnSeatTransitionStartLocal:Lerp(
                        vars.localTryOnSeatedHipOffsetLocal,
                        eased
                      )
                      targetOffset = characterRoot.CFrame:VectorToWorldSpace(blendedLocalOffset)
                    else
                      targetOffset = vars.currentVerticalOffset
                    end
                  else
                    if
                      vars.localTryOnPositionMode == 'Seat'
                      or vars.localTryOnPositionMode == 'SeatCalibration'
                    then
                      vars.localTryOnSeatCalibrationToken = vars.localTryOnSeatCalibrationToken + 1
                      vars.localTryOnSeatCalibrationPending = false
                      vars.localTryOnSeatPart = nil
                      vars.localTryOnSeatedHipOffsetValid = false
                      vars.localTryOnSeatTransitionActive = false
                      vars.localTryOnSeatTransitionStartLocal = Vector3.zero
                      vars.localTryOnSeatTransitionStartedAt = 0
                      if vars.localTryOnGroundOffsetValid then
                        vars.localTryOnPositionMode = 'Ground'
                        vars.localTryOnGroundCalibrationFrames = 0
                        targetOffset = isSwimming and vars.localTryOnSwimOffset
                          or vars.localTryOnGroundOffset
                      else
                        vars.localTryOnPositionMode = 'GroundCalibration'
                        vars.localTryOnGroundCalibrationFrames = 2
                      end
                    end
                    if vars.localTryOnPositionMode == 'GroundCalibration' then
                      if not isSwimming and vars.isGroundPlacementState(currentState) then
                        if not vars.isPlayerSitAnimationCleared(character) then
                          vars.localTryOnGroundCalibrationFrames = 2
                        elseif vars.localTryOnGroundCalibrationFrames > 0 then
                          vars.localTryOnGroundCalibrationFrames = vars.localTryOnGroundCalibrationFrames
                            - 1
                        end
                        if
                          vars.localTryOnGroundCalibrationFrames == 0
                          and vars.isPlayerSitAnimationCleared(character)
                        then
                          local groundOffset =
                            vars.calculateGroundOffsetFromNeutralCloneFeet(character, characterRoot)
                          if groundOffset then
                            vars.localTryOnGroundOffset = groundOffset
                            vars.localTryOnGroundOffsetValid = true
                            vars.localTryOnPositionMode = 'Ground'
                            targetOffset = groundOffset
                          else
                            vars.localTryOnGroundCalibrationFrames = 1
                          end
                        end
                      else
                        vars.localTryOnGroundCalibrationFrames = 2
                      end
                      targetOffset = (vars.localTryOnPositionMode == 'Ground')
                          and vars.localTryOnGroundOffset
                        or targetOffset
                    elseif isSwimming then
                      local desiredSwimOffset = vars.localTryOnSwimOffset
                      if vars.localTryOnSwimTransitionActive then
                        local alpha = math.clamp(
                          (os.clock() - vars.localTryOnSwimTransitionStartedAt) / 0.16,
                          0,
                          1
                        )
                        local eased = alpha * alpha * (3 - 2 * alpha)
                        targetOffset =
                          vars.localTryOnSwimTransitionStart:Lerp(desiredSwimOffset, eased)
                        if alpha >= 1 then
                          vars.localTryOnSwimTransitionActive = false
                          targetOffset = desiredSwimOffset
                        end
                      else
                        targetOffset = desiredSwimOffset
                      end
                    else
                      local desiredGroundOffset = vars.localTryOnGroundOffset
                      if vars.localTryOnSwimTransitionActive then
                        local alpha = math.clamp(
                          (os.clock() - vars.localTryOnSwimTransitionStartedAt) / 0.16,
                          0,
                          1
                        )
                        local eased = alpha * alpha * (3 - 2 * alpha)
                        targetOffset =
                          vars.localTryOnSwimTransitionStart:Lerp(desiredGroundOffset, eased)
                        if alpha >= 1 then
                          vars.localTryOnSwimTransitionActive = false
                          targetOffset = desiredGroundOffset
                        end
                      else
                        targetOffset = desiredGroundOffset
                      end
                    end
                  end
                  vars.currentVerticalOffset = targetOffset
                  vars.localTryOnRootPart.CFrame = characterRoot.CFrame + vars.currentVerticalOffset
                  if vars.retargetTags then
                    pcall(vars.retargetTags)
                  end
                  vars.enforceCharacterHidden()
                  vars.setLocalTryOnFirstPersonVisibility(vars.isFirstPersonCamera(character))
                end)
                vars.updateWearButtonState()
                vars.Status.Text = '[OK] Local try-on active!'
                return
              end
              lastTryOnError = tostring(setupError)
              pcall(function()
                model:Destroy()
              end)
              vars.localTryOnModel = nil
              vars.localTryOnRootPart = nil
              vars.localTryOnGroundOffset = Vector3.zero
              vars.localTryOnSwimOffset = Vector3.zero
              vars.currentVerticalOffset = Vector3.zero
              vars.localTryOnSeatedHipOffsetValid = false
              vars.localTryOnSeatPart = nil
              vars.localTryOnPositionMode = 'Ground'
              vars.localTryOnSeatCalibrationPending = false
              vars.localTryOnSeatCalibrationToken = vars.localTryOnSeatCalibrationToken + 1
              vars.resetLocalTryOnState()
              vars.disconnectLocalTryOnConnections()
            end
            vars.setLocalTryOnConnection('buildSeat', nil)
            vars.localTryOnBuilding = false
            vars.WearButton.Active = true
            vars.updateWearButtonState()
            vars.showDiagnostics('Local try-on failed.', lastTryOnError)
          end
          vars.bindCharacterLifecycle = function(character)
            local bound = vars.boundCharacter
            local model = vars.localTryOnModel
            if bound and character and bound.Parent and model and model.Parent then
              if bound == character then
                return
              end
              local boundHumanoid = bound:FindFirstChildOfClass('Humanoid')
              if boundHumanoid and boundHumanoid.Health > 0 then
                return
              end
            end
            vars.disconnectConnection(vars.deathConnection)
            vars.deathConnection = nil
            if not character then
              return
            end
            task.spawn(function()
              local humanoid = character:WaitForChild('Humanoid', 10)
              local root = character:WaitForChild('HumanoidRootPart', 10)
              if not humanoid or not root or not vars.scriptAlive then
                return
              end
              vars.deathConnection = humanoid.Died:Connect(function()
                if vars.tryOnActive or vars.localTryOnModel or vars.localTryOnBuilding then
                  vars.stopLocalTryOn(true)
                  vars.WearButton.Active = false
                  vars.updateWearButtonState()
                  vars.Status.Text = '[...] Character died. Respawning try-on...'
                end
              end)
              if vars.tryOnActive and vars.ui.selectedAvatar and vars.scriptAlive then
                task.wait(0.15)
                if vars.scriptAlive and vars.LocalPlayer.Character == character then
                  vars.tryOnSelectedAvatarLocally()
                end
              else
                vars.WearButton.Active = true
                vars.updateWearButtonState()
              end
            end)
          end
          vars.characterAddedConnection =
            vars.LocalPlayer.CharacterAdded:Connect(vars.bindCharacterLifecycle)
          if vars.LocalPlayer.Character then
            vars.bindCharacterLifecycle(vars.LocalPlayer.Character)
          end
          local tags = {}
          local images = {}
          local myId = tostring(vars.LocalPlayer.UserId)
          local idPattern = '%f[%d]' .. myId .. '%f[%D]'
          local tagModel = nil
          local function liftOf(gui, state)
            if not (state and state.lift) then
              return
            end
            local cur = gui.StudsOffsetWorldSpace
            if state.wrote and cur == state.wrote then
              return
            end
            state.base = cur
            state.wrote = cur - Vector3.new(0, state.lift, 0)
            gui.StudsOffsetWorldSpace = state.wrote
          end
          local function redirect(gui)
            local state = tags[gui]
            if state == nil then
              return
            end
            local ad = gui.Adornee
            if state and state.twin and ad == state.twin then
              ad = state.real
            end
            local model, character = tagModel, vars.LocalPlayer.Character
            local target = ad
            local nextState = false
            if
              model
              and character
              and ad
              and ad:IsA('BasePart')
              and ad:IsDescendantOf(character)
            then
              local twin = model:FindFirstChild(ad.Name) or model:FindFirstChild(ad.Name, true)
              local lift = nil
              if ad.Name == 'HumanoidRootPart' and string.sub(gui.Name, 1, 11) == 'BubbleChat_' then
                local head, root =
                  model:FindFirstChild('Head'), model:FindFirstChild('HumanoidRootPart')
                if head and root and head:IsA('BasePart') and root:IsA('BasePart') then
                  twin = head
                  lift = root.CFrame:PointToObjectSpace(head.Position).Y
                end
              end
              if twin and twin:IsA('BasePart') then
                target = twin
                nextState = {
                  real = ad,
                  twin = twin,
                  lift = lift,
                }
                if lift and state and state.lift then
                  nextState.base, nextState.wrote = state.base, state.wrote
                end
              end
            end
            local restore = state
              and state.lift
              and not (nextState and nextState.lift)
              and state.wrote
              and gui.StudsOffsetWorldSpace == state.wrote
            tags[gui] = nextState
            if restore then
              gui.StudsOffsetWorldSpace = state.base
            end
            if gui.Adornee ~= target then
              gui.Adornee = target
            end
            if tags[gui] ~= nextState then
              return
            end
            if nextState and nextState.lift then
              if nextState.wrote and gui.StudsOffsetWorldSpace == nextState.wrote then
                local want = nextState.base - Vector3.new(0, nextState.lift, 0)
                if want ~= nextState.wrote then
                  nextState.wrote = want
                  gui.StudsOffsetWorldSpace = want
                end
              else
                nextState.wrote = nil
                liftOf(gui, nextState)
              end
            end
          end
          local function retarget()
            local model = vars.tryOnActive and vars.localTryOnModel or nil
            if model and not model.Parent then
              model = nil
            end
            if model == tagModel then
              return
            end
            tagModel = model
            for gui in tags do
              if gui.Parent then
                pcall(redirect, gui)
              else
                tags[gui] = nil
              end
            end
          end
          vars.retargetTags = retarget
          local function swapImage(obj)
            local img = obj.Image
            local to = tonumber(_G._rvhub_charUserId)
            if to and string.find(img, idPattern) then
              images[obj] = img
              obj.Image = string.gsub(img, idPattern, tostring(to))
            elseif not to and images[obj] then
              local original = images[obj]
              images[obj] = false
              obj.Image = original
            end
          end
          local worn = {}
          local redirecting = false
          local function learnNames(userId)
            worn = { id = userId }
            task.spawn(function()
              local ok, info = pcall(function()
                return game:GetService('UserService'):GetUserInfosByUserIdsAsync({
                  userId,
                })[1]
              end)
              if worn.id ~= userId then
                return
              end
              if ok and type(info) == 'table' then
                worn.display, worn.name = info.DisplayName, info.Username
              else
                local okName, name = pcall(function()
                  return vars.Players:GetNameFromUserIdAsync(userId)
                end)
                if okName then
                  worn.display, worn.name = name, name
                end
              end
            end)
          end
          local function shownName()
            local fake = _G._nv_spoof_display
            if type(fake) == 'string' and fake ~= '' then
              return fake
            end
            return vars.LocalPlayer.DisplayName
          end
          local function swapWord(text, from, to)
            local i, j = string.find(text, from, 1, true)
            if not i then
              return nil
            end
            return string.sub(text, 1, i - 1) .. to .. string.sub(text, j + 1)
          end
          local function inspectHeader(label)
            local wornId = tonumber(_G._rvhub_charUserId)
            if not wornId then
              return
            end
            local text = label.Text
            if text == '' or label:GetAttribute('NvCharWrote') == text then
              return
            end
            local renamed = worn.display
              and worn.display ~= ''
              and swapWord(text, worn.display, shownName())
            if renamed then
              label:SetAttribute('NvCharWrote', renamed)
              label.Text = renamed
              return
            end
            local me = vars.LocalPlayer.DisplayName
            local fake = _G._nv_spoof_display
            local isMe = string.find(text, me, 1, true)
              or (type(fake) == 'string' and fake ~= '' and string.find(text, fake, 1, true))
            if not isMe or redirecting then
              return
            end
            redirecting = true
            task.defer(function()
              local guiService = game:GetService('GuiService')
              pcall(function()
                guiService:CloseInspectMenu()
              end)
              task.wait(0.1)
              pcall(function()
                guiService:InspectPlayerFromUserId(wornId)
              end)
              task.delay(1, function()
                redirecting = false
              end)
            end)
          end
          local function watch(obj)
            if obj:IsA('BillboardGui') then
              if tags[obj] == nil then
                tags[obj] = false
                obj:GetPropertyChangedSignal('Adornee'):Connect(function()
                  pcall(redirect, obj)
                end)
                obj:GetPropertyChangedSignal('StudsOffsetWorldSpace'):Connect(function()
                  local state = tags[obj]
                  if state and state.lift then
                    pcall(liftOf, obj, state)
                  end
                end)
                pcall(redirect, obj)
              end
            elseif
              obj:IsA('TextLabel')
              and obj.Name == 'HeaderText'
              and obj:FindFirstAncestor('InspectAndBuy')
            then
              obj:GetPropertyChangedSignal('Text'):Connect(function()
                pcall(inspectHeader, obj)
              end)
              pcall(inspectHeader, obj)
            elseif (obj:IsA('ImageLabel') or obj:IsA('ImageButton')) and images[obj] == nil then
              images[obj] = false
              obj:GetPropertyChangedSignal('Image'):Connect(function()
                swapImage(obj)
              end)
              obj.Destroying:Connect(function()
                images[obj] = nil
              end)
              if tonumber(_G._rvhub_charUserId) then
                swapImage(obj)
              end
            end
          end
          local function refreshImages()
            for obj in images do
              if obj.Parent then
                pcall(swapImage, obj)
              end
            end
          end
          local watched = false
          local function startWatching()
            if watched then
              return
            end
            watched = true
            local roots = {}
            pcall(function()
              roots[#roots + 1] = vars.CoreGui
            end)
            pcall(function()
              roots[#roots + 1] = vars.LocalPlayer:WaitForChild('PlayerGui', 5)
            end)
            for _, root in roots do
              pcall(function()
                for _, obj in root:GetDescendants() do
                  watch(obj)
                end
                root.DescendantAdded:Connect(function(obj)
                  pcall(watch, obj)
                end)
              end)
            end
            pcall(function()
              vars.RunService:BindToRenderStep(
                'RVHubCharTags',
                Enum.RenderPriority.Last.Value + 1,
                function()
                  if vars.scriptAlive then
                    pcall(retarget)
                  end
                end
              )
            end)
          end
          local function refreshPictures()
            if _G._nv_refreshSelfThumbs then
              pcall(_G._nv_refreshSelfThumbs)
            end
            pcall(refreshImages)
          end
          -- ===== catalog layer: base avatar (copied user or yourself) + edits (accessory / head / body / clothes / animation) => one clone overlay =====
          local H = { edits = {}, order = {}, gen = 0, copyData = nil }
          vars.hub = H
          _G._rvhub_hub = H
          local ACC_TYPE = {
            [8] = 'Hat', [41] = 'Hair', [42] = 'Face', [43] = 'Neck', [44] = 'Shoulder', [45] = 'Front',
            [46] = 'Back', [47] = 'Waist', [64] = 'TShirt', [65] = 'Shirt', [66] = 'Pants', [67] = 'Jacket',
            [68] = 'Sweater', [69] = 'Shorts', [70] = 'LeftShoe', [71] = 'RightShoe', [72] = 'DressSkirt',
            [76] = 'Eyebrow', [77] = 'Eyelash',
          }
          local FIELD_TYPE = {
            [2] = 'GraphicTShirt', [11] = 'Shirt', [12] = 'Pants', [17] = 'Head', [18] = 'Face', [27] = 'Torso',
            [28] = 'RightArm', [29] = 'LeftArm', [30] = 'LeftLeg', [31] = 'RightLeg', [48] = 'ClimbAnimation',
            [50] = 'FallAnimation', [51] = 'IdleAnimation', [52] = 'JumpAnimation', [53] = 'RunAnimation',
            [54] = 'SwimAnimation', [55] = 'WalkAnimation',
          }
          H.ACC_TYPE, H.FIELD_TYPE = ACC_TYPE, FIELD_TYPE
          H.FIELDS = {}
          for _, f in FIELD_TYPE do
            H.FIELDS[f] = true
          end
          local typeCache = {}
          function H.classifyType(tid)
            tid = tonumber(tid)
            if tid and ACC_TYPE[tid] then
              return { acc = ACC_TYPE[tid], layered = tid >= 64 and tid <= 72 }
            elseif tid and FIELD_TYPE[tid] then
              return { field = FIELD_TYPE[tid] }
            end
            return nil
          end
          function H.classify(assetId)
            assetId = tonumber(assetId)
            if not assetId then
              return nil
            end
            if typeCache[assetId] ~= nil then
              return typeCache[assetId] or nil
            end
            local ok, info = pcall(function()
              return game:GetService('MarketplaceService'):GetProductInfo(assetId, Enum.InfoType.Asset)
            end)
            local res = false
            if ok and type(info) == 'table' then
              res = H.classifyType(info.AssetTypeId) or false
            end
            typeCache[assetId] = res
            return res or nil
          end
          local function deepCopy(t)
            if type(t) ~= 'table' then
              return t
            end
            local c = {}
            for k, v in t do
              c[k] = deepCopy(v)
            end
            return c
          end
          function H.compose(copyData)
            local cd = copyData or H.copyData
            local ch = vars.LocalPlayer.Character
            local hum = ch and ch:FindFirstChildOfClass('Humanoid')
            local base, uname, uid, dname
            if cd then
              base, uname, uid, dname = cd.Properties, cd.Username, cd.UserId, cd.DisplayName
            else
              local desc
              if hum then
                pcall(function()
                  desc = hum:GetAppliedDescription()
                end)
              end
              if not desc then
                pcall(function()
                  desc = vars.Players:GetHumanoidDescriptionFromUserId(vars.LocalPlayer.UserId)
                end)
              end
              if not desc then
                return nil, 'could not read your avatar'
              end
              base = vars.createCopiedProperties(desc, ch)
              uname, uid, dname = vars.LocalPlayer.Name, vars.LocalPlayer.UserId, vars.LocalPlayer.DisplayName
            end
            if type(base) ~= 'table' then
              return nil, 'could not read the avatar data'
            end
            local props = deepCopy(base)
            props.AllAccessories = props.AllAccessories or {}
            for _, key in H.order do
              local e = H.edits[key]
              if e then
                for f, id in e.fields do
                  props[f] = id
                  if f == 'Head' then
                    props.HeadShape = ''
                  end
                end
                for _, a in e.acc do
                  for i = #props.AllAccessories, 1, -1 do
                    if tonumber(props.AllAccessories[i].AssetId) == a.AssetId then
                      table.remove(props.AllAccessories, i)
                    end
                  end
                  props.AllAccessories[#props.AllAccessories + 1] = {
                    AssetId = a.AssetId,
                    AccessoryType = a.AccessoryType,
                    IsLayered = a.IsLayered == true,
                    Order = a.IsLayered and 1 or nil,
                  }
                end
              end
            end
            local rigT = hum and hum.RigType or Enum.HumanoidRigType.R6
            return {
              Name = uname,
              Username = uname,
              UserId = uid,
              DisplayName = dname,
              Properties = props,
              RigType = (rigT == Enum.HumanoidRigType.R6) and 'R6' or 'R15',
              Signature = vars.getAvatarSignature(props, rigT),
              Order = 1,
            }
          end
          function H.set(key, edit)
            if not H.edits[key] then
              H.order[#H.order + 1] = key
            end
            H.edits[key] = edit
          end
          function H.unset(key, noRebuild)
            if not H.edits[key] then
              return false
            end
            H.edits[key] = nil
            for i, k in H.order do
              if k == key then
                table.remove(H.order, i)
                break
              end
            end
            if not noRebuild then
              task.spawn(H.rebuild)
            end
            return true
          end
          function H.clearAll()
            H.edits, H.order = {}, {}
            task.spawn(H.rebuild)
          end
          -- build the overlay from base + edits; waits for the result (up to ~45 s)
          function H.rebuild()
            H.gen += 1
            local my = H.gen
            local t0 = os.clock()
            while vars.localTryOnBuilding and os.clock() - t0 < 30 do
              task.wait(0.1)
            end
            if my ~= H.gen then
              return true
            end
            if next(H.edits) == nil and not H.copyData then
              vars.ui.selectedAvatar = nil
              if vars.tryOnActive or vars.localTryOnModel or vars.placeholderR6Active then
                vars.tryOnActive = false
                vars.stopLocalTryOn(false)
              end
              return true
            end
            local data, why = H.compose()
            if not data then
              return false, why
            end
            if vars.tryOnActive or vars.localTryOnModel or vars.placeholderR6Active then
              vars.tryOnActive = false
              vars.stopLocalTryOn(false)
            end
            vars.ui.selectedAvatar = data
            task.spawn(vars.tryOnSelectedAvatarLocally)
            local t1 = os.clock()
            repeat
              task.wait(0.1)
            until (not vars.localTryOnBuilding and os.clock() - t1 > 0.3) or os.clock() - t1 > 45
            local m = vars.localTryOnModel
            if vars.tryOnActive and m and m.Parent then
              return true
            end
            return false, 'the avatar overlay could not be built (seated, or Roblox refused the item)'
          end
          _G._rvhub_charWear = function(username)
            if vars.localTryOnBuilding then
              return false, 'Still loading the last avatar.'
            end
            local data, problem = vars.buildSavedAvatarDataFromUsername(username)
            if not data then
              return false, problem
            end
            if vars.tryOnActive or vars.localTryOnModel or vars.placeholderR6Active then
              vars.tryOnActive = false
              vars.stopLocalTryOn(false)
            end
            H.copyData = data
            vars.ui.selectedAvatar = (next(H.edits) ~= nil and H.compose(data)) or data
            task.spawn(vars.tryOnSelectedAvatarLocally)
            _G._rvhub_charUserId = data.UserId
            learnNames(data.UserId)
            startWatching()
            refreshPictures()
            return true, data
          end
          _G._rvhub_charStop = function()
            H.copyData = nil
            vars.ui.selectedAvatar = nil
            if next(H.edits) ~= nil then
              task.defer(H.rebuild)
            end
            _G._rvhub_charUserId = nil
            refreshPictures()
            pcall(retarget)
            if
              not (
                vars.tryOnActive
                or vars.localTryOnModel
                or vars.localTryOnBuilding
                or vars.placeholderR6Active
              )
            then
              return false
            end
            vars.tryOnActive = false
            vars.stopLocalTryOn(false)
            return true
          end
          local function remember()
            if type(saveSettings) == 'function' then
              pcall(saveSettings)
            end
          end
          _G._rvhub_charSet = function(name)
            name = tostring(name or ''):gsub('^%s+', ''):gsub('%s+$', ''):gsub('^@', '')
            if name == '' then
              _G._rvhub_charName = ''
              _G._rvhub_charStop()
              remember()
              return true
            end
            local ok, res = _G._rvhub_charWear(name)
            if not ok then
              return false, res
            end
            _G._rvhub_charName = res.Username or name
            remember()
            return true, res
          end
          _G._rvhub_charApply = function()
            local name = _G._rvhub_charName
            if type(name) ~= 'string' or name == '' then
              if vars.tryOnActive or vars.localTryOnModel then
                _G._rvhub_charStop()
              end
              return
            end
            local picked = vars.ui.selectedAvatar
            if picked and picked.Username == name then
              return
            end
            task.spawn(function()
              local me = vars.LocalPlayer
              local character = me.Character or me.CharacterAdded:Wait()
              character:WaitForChild('HumanoidRootPart', 10)
              if _G._rvhub_charName ~= name then
                return
              end
              local ok, problem = _G._rvhub_charWear(name)
              if not ok then
                say(problem)
              end
            end)
          end
          task.defer(_G._rvhub_charApply)
        end)
        if not ok then
          warn('RV hub char: ' .. tostring(err))
        end
  end
  local okE, errE = pcall(__rvHubChar, {
    _nvAny = next,
    _nvL = {
      notify = function(_, text)
        pcall(function()
          if U.note then U.note(tostring(text)) end
        end)
      end,
    },
    createInstance = function(class, props)
      local o = Instance.new(class)
      if props then
        for k, v in pairs(props) do
          if k ~= 'Parent' and type(k) == 'string' then o[k] = v end
        end
        if props.Parent ~= nil then o.Parent = props.Parent end
      end
      return o
    end,
    saveSettings = function() end,
  })
  if okE and type(_G._rvhub_charWear) == 'function' then
    U._hubChar = { wear = _G._rvhub_charWear, stop = _G._rvhub_charStop }
  else
    U._hubChar = nil
    warn('RV hub copy-avatar engine failed to start: ' .. tostring(errE))
  end
  local HB = U._hubChar and _G._rvhub_hub
  if HB then
    U._hubChar.hub = HB
    local CXBr = CXB or { ANIM_FIELD = { idle = "IdleAnimation", walk = "WalkAnimation", run = "RunAnimation", jump = "JumpAnimation", fall = "FallAnimation", climb = "ClimbAnimation", swim = "SwimAnimation" } }
    local oEquip, oBundle, oPart = U.ccatEquip, U.ccatEquipBundle, U.ccatWearPart
    local function isR6()
      local ch = player.Character
      local h = ch and ch:FindFirstChildOfClass("Humanoid")
      return h ~= nil and h.RigType == Enum.HumanoidRigType.R6
    end
    local function clearKey(key)
      local r = ccat.on[key]
      if r and r.hub then
        HB.unset(key, true)
        ccat.on[key] = nil
      elseif r then
        U.ccatUnequip(key)
      end
    end
    local function finish(key, rec)
      rec.hub = true
      ccat.on[key] = rec
      if ccat.onChange then pcall(ccat.onChange) end
      pcall(U.ccatPersist)
    end
    local function commit(key, e, rec)
      clearKey(key)
      HB.set(key, e)
      local ok, err = HB.rebuild()
      if not ok then
        HB.unset(key)
        return false, err or "overlay failed"
      end
      finish(key, rec)
      return true
    end
    -- accessory / hat / hair / face / clothes / body part / animation by asset id
    function U.ccatEquip(assetId, key, name, it)
      local id = tonumber(assetId)
      key = tostring(key or assetId)
      local kind = id and HB.classify(id)
      if not kind then return oEquip(assetId, key, name, it) end
      if kind.layered and isR6() then return false, "Layered accessory: R15 only" end
      if kind.field and kind.field:find("Animation") and isR6() then return false, "Animations: R15 only" end
      local e = { fields = {}, acc = {} }
      if kind.acc then
        e.acc[1] = { AssetId = id, AccessoryType = kind.acc, IsLayered = kind.layered == true }
      else
        e.fields[kind.field] = id
      end
      return commit(key, e, { id = id, name = name or ("ID " .. id), kind = "Asset" })
    end
    -- body part / head / face / animation row from the catalog
    function U.ccatWearPart(rec)
      local field = rec and rec.field
      if not (field and HB.FIELDS[field]) then return oPart(rec) end
      local key = rec.key or ("p" .. rec.id)
      if ccat.on[key] then U.ccatUnequip(key) return false end
      if field:find("Animation") and isR6() then return false, "Animations: R15 only" end
      local same = {}
      for k, r in pairs(ccat.on) do
        if r.kind == "Part" and r.field == field then same[#same + 1] = k end
      end
      for _, k in ipairs(same) do U.ccatUnequip(k) end
      return commit(key, { fields = { [field] = tonumber(rec.id) }, acc = {} }, { id = rec.id, name = rec.name, kind = "Part", field = field })
    end
    -- whole bundles: characters, heads, animation packs
    function U.ccatEquipBundle(it, key)
      key = tostring(key or (it and it.id))
      if not (it and (it.cat == "Heads" or it.cat == "Bundles" or it.cat == "Animations")) then return oBundle(it, key) end
      if it.cat == "Animations" and isR6() then return false, "R15 only" end
      local e = { fields = {}, acc = {} }
      if it.cat == "Animations" then
        local okA, det = pcall(function() return game:GetService("AssetService"):GetBundleDetailsAsync(it.id) end)
        if not okA or type(det) ~= "table" then return false, "failed to load bundle info" end
        for _, bi in ipairs(det.Items or {}) do
          if bi.Type == "Asset" then
            local nm = tostring(bi.Name or ""):lower()
            for kw, field in pairs(CXBr.ANIM_FIELD) do
              if nm:find(kw, 1, true) then e.fields[field] = tonumber(bi.Id) end
            end
          end
        end
      else
        local rows, got = nil, false
        U.ccatBundleItems(it.id, function(r) rows, got = r, true end)
        local t0 = os.clock()
        while not got and os.clock() - t0 < 30 do task.wait(0.1) end
        for _, r in ipairs(rows or {}) do
          local k = r.typeId and HB.classifyType(r.typeId)
          if r.field and HB.FIELDS[r.field] then
            if not (r.field:find("Animation") and isR6()) then e.fields[r.field] = r.id end
          elseif k and k.acc then
            if not (k.layered and isR6()) then e.acc[#e.acc + 1] = { AssetId = r.id, AccessoryType = k.acc, IsLayered = k.layered == true } end
          elseif k and k.field then
            e.fields[k.field] = r.id
          end
        end
      end
      if next(e.fields) == nil and #e.acc == 0 then return false, "Nothing in this bundle could be applied" end
      return commit(key, e, { id = it.id, name = it.name or ("Bundle " .. it.id), bundle = true, kind = "Bundle", cat = it.cat })
    end
    -- respawn: ccat.on is reset by the old code, so drop stale overlay edits (the saved list is re-applied after a moment)
    player.CharacterAdded:Connect(function()
      task.delay(0.6, function()
        local changed = false
        for k in pairs(HB.edits) do
          if not ccat.on[k] then HB.unset(k, true) changed = true end
        end
        if changed then task.spawn(HB.rebuild) end
      end)
    end)
  end
end
-- copy another player's avatar: hub engine first, the old 4.22 method as fallback
function U.ccatCopyAvatar(uid, name)
  uid = tonumber(uid)
  if not uid then return false, "Invalid user" end
  local E = U._hubChar
  if E then
    if ccat.on.copy then U.ccatUnequip("copy") end
    local uname = nil
    pcall(function() uname = Players:GetNameFromUserIdAsync(uid) end)
    uname = uname or (type(name) == "string" and name ~= "" and name) or tostring(uid)
    local ok, res = E.wear(uname)
    if ok or (type(res) == "string" and res:find("Still loading")) then
      ccat.on.copy = { id = uid, name = "Copy: " .. tostring(name or uname), kind = "Copy", hub = true }
      U.ccatPersist()
      if ccat.onChange then pcall(ccat.onChange) end
      return true, "hub avatar applied"
    end
    warn("RV hub copy failed, using the 4.22 method: " .. tostring(res))
  end
  return U.ccatCopyAvatarClassic(uid, name)
end
function U.ccatCopyAvatarClassic(uid, name)
			uid = tonumber(uid)
			local ch = player.Character
			local hum = ch and ch:FindFirstChildOfClass("Humanoid")
			if not uid then return false, "Invalid user" end
			if not (hum and ch) then return false, "Character not ready" end
			-- how it works: get the player's appearance (GetCharacterAppearanceAsync), remove the old ones (saved), apply the new ones one by one
			local okM, model = pcall(function() return Players:GetCharacterAppearanceAsync(uid) end)
			if not okM or not model then return false, "Could not load that avatar (private or invalid)" end
			if ccat.on.copy then U.ccatUnequip("copy") end
			local key = "copy"
			ccat._old = ccat._old or {}
			ccat._old[key] = {}
			local function stash(inst, where)
				table.insert(ccat._old[key], { inst = inst, where = where })
				inst.Parent = nil
			end
			-- remove old accessories, clothes, body colors (can be restored)
			for _, o in ipairs(ch:GetChildren()) do
				if (o:IsA("Accessory") or o:IsA("Hat") or o:IsA("Clothing") or o:IsA("ShirtGraphic") or o:IsA("BodyColors")) and not o:GetAttribute("ccatKey") then
					pcall(stash, o, "char")
				end
			end
			local head = ch:FindFirstChild("Head")
			if head then
				for _, o in ipairs(head:GetChildren()) do
					if o:IsA("Decal") and not o:GetAttribute("ccatKey") then pcall(stash, o, "head") end
				end
			end
			local added, skipped = 0, 0
			-- body + head: built by Roblox from that player's description, then each part is applied to replace yours (R15)
			local bodyDone = false
			if hum.RigType == Enum.HumanoidRigType.R15 then
				local okD0, desc0 = pcall(function() return Players:GetHumanoidDescriptionFromUserId(uid) end)
				if okD0 and desc0 then
					local dm0 = U.ccatDummy(desc0, Enum.HumanoidRigType.R15)
					if dm0 then
						for _, nm in ipairs({ "Head", "UpperTorso", "LowerTorso", "LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm", "RightLowerArm", "RightHand", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot" }) do
							local sp = dm0:FindFirstChild(nm)
							if sp and sp:IsA("BasePart") and U.ccatReplacePart(ch, sp, key) then added = added + 1 bodyDone = true end
						end
						pcall(function() dm0:Destroy() end)
					end
				end
			end
			for _, o in ipairs(model:GetChildren()) do
				pcall(function()
					if o:IsA("Accessory") or o:IsA("Hat") then
						o.Name = "ccat_copy_" .. tostring(o.Name)
						o:SetAttribute("ccatKey", key)
						o:SetAttribute("_cb20ce54", true)
						if attachAcc(ch, hum, o) then added = added + 1 else skipped = skipped + 1 o:Destroy() end
					elseif o:IsA("Clothing") or o:IsA("ShirtGraphic") or o:IsA("BodyColors") then
						o:SetAttribute("ccatKey", key)
						o.Parent = ch
						added = added + 1
					elseif o:IsA("BasePart") and o.Name == "Head" and head and not bodyDone then
						-- kepala (mesh klasik) + wajah
						if U.ccatSwapHead(ch, o, key) then added = added + 1 end
						for _, f in ipairs(o:GetChildren()) do
							if f:IsA("Decal") then
								local c = f:Clone()
								c:SetAttribute("ccatKey", key)
								c.Parent = head
							end
						end
					end
				end)
			end
			pcall(function() model:Destroy() end)
			-- backup: HumanoidDescription (for layered accessories that can't be applied manually)
			if skipped > 0 then
				local okD, desc = pcall(function() return Players:GetHumanoidDescriptionFromUserId(uid) end)
				if okD and desc then
					ccat._full = ccat._full or {}
					local okS, snap = pcall(function() return hum:GetAppliedDescription() end)
					if okS then ccat._full[key] = snap end
					pcall(function() hum:ApplyDescription(desc) end)
				end
			end
			ccat.on.copy = { id = uid, name = "Copy: " .. tostring(name or uid), kind = "Copy" }
			U.ccatPersist()
			if ccat.onChange then pcall(ccat.onChange) end
			return true, added .. " items applied"
		end
		-- plain / bald: remove all your accessories, clothes, and face (can be restored via REMOVE / Worn)
		function U.ccatBald()
			local ch = player.Character
			local hum = ch and ch:FindFirstChildOfClass("Humanoid")
			if not (ch and hum) then return false, "Character not ready" end
			if ccat.on.bald then U.ccatUnequip("bald") end
			ccat._old = ccat._old or {}
			ccat._old.bald = {}
			local n = 0
			local function stash(inst, where) table.insert(ccat._old.bald, { inst = inst, where = where }) inst.Parent = nil n = n + 1 end
			for _, o in ipairs(ch:GetChildren()) do
				if (o:IsA("Accessory") or o:IsA("Hat") or o:IsA("Clothing") or o:IsA("ShirtGraphic")) and not o:GetAttribute("ccatKey") then pcall(stash, o, "char") end
			end
			local head = ch:FindFirstChild("Head")
			if head then
				for _, o in ipairs(head:GetChildren()) do
					if o:IsA("Decal") and not o:GetAttribute("ccatKey") then pcall(stash, o, "head") end
				end
			end
			ccat.on.bald = { id = 0, name = "Bald / plain", kind = "Bald" }
			U.ccatPersist()
			if ccat.onChange then pcall(ccat.onChange) end
			return true
		end
		function U.ccatWear(rec)
			if rec.kind == "Bald" then return U.ccatBald() end
			if rec.kind == "Copy" then return U.ccatCopyAvatar(rec.id, tostring(rec.name or ""):gsub("^Copy: ", "")) end
			rec.key = rec.key or ((rec.kind == "Bundle" and "b" or rec.kind == "Part" and "p" or "") .. tostring(rec.id))
			if rec.kind == "Part" then return U.ccatWearPart(rec) end
			if rec.kind == "Bundle" then return U.ccatEquipBundle({ id = rec.id, name = rec.name, cat = rec.cat, kind = "Bundle" }, rec.key) end
			return U.ccatEquip(rec.id, rec.key, rec.name)
		end
		function U.ccatApplyList(list)
			if ccat.loading then return end
			ccat.loading = true
			for _, rec in ipairs(list or {}) do
				if not alive() then break end
				local key = rec.key or ((rec.kind == "Bundle" and "b" or rec.kind == "Part" and "p" or "") .. tostring(rec.id))
				if not ccat.on[key] then pcall(U.ccatWear, { key = key, id = rec.id, name = rec.name, kind = rec.kind, cat = rec.cat, field = rec.field }) end
				task.wait(0.2)
			end
			ccat.loading = false
			if ccat.onChange then pcall(ccat.onChange) end
			U.ccatPersist()
		end
		function U.ccatSaveAvatar(name)
			if type(state.ccatSaves) ~= "table" then state.ccatSaves = {} end
			local list = U.ccatList()
			if #list == 0 then return false, "Nothing equipped" end
			name = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
			if name == "" then name = "Avatar " .. (#state.ccatSaves + 1) end
			for i, sv in ipairs(state.ccatSaves) do
				if sv.name == name then state.ccatSaves[i] = { name = name, items = list } state.ccatT = os.time() saveSoon() U.ccatCloudPush() return true, name end
			end
			if #state.ccatSaves >= 24 then return false, "Max 24 saved avatars" end
			state.ccatSaves[#state.ccatSaves + 1] = { name = name, items = list }
			state.ccatT = os.time()
			saveSoon()
			U.ccatCloudPush()
			return true, name
		end
		function U.ccatLoadAvatar(idx)
			local sv = type(state.ccatSaves) == "table" and state.ccatSaves[idx]
			if not sv then return end
			task.spawn(function()
				U.ccatUnequipAll()
				U.ccatApplyList(sv.items)
			end)
		end
		function U.ccatDeleteAvatar(idx)
			if type(state.ccatSaves) == "table" and state.ccatSaves[idx] then table.remove(state.ccatSaves, idx) state.ccatT = os.time() saveSoon() U.ccatCloudPush() end
		end
		-- auto-persist on every change
		do
			local oUn, oAll, oTog = U.ccatUnequip, U.ccatUnequipAll, U.ccatToggle
			function U.ccatUnequip(k)
				local rec0 = ccat.on[k]
				if k == "copy" and U._hubChar then pcall(U._hubChar.stop) end
				if rec0 and rec0.hub and k ~= "copy" and U._hubChar and U._hubChar.hub then pcall(U._hubChar.hub.unset, k) end
				if rec0 and rec0.children then
					for _, c in ipairs(rec0.children) do pcall(U.ccatUnequip, c) end
				end
				local po = ccat._partOld and ccat._partOld[k]
				if po then
					ccat._partOld[k] = nil
					for _, r in ipairs(po) do
						if r.vhead then
							local V = r.vhead
							pcall(function() V.conn:Disconnect() end)
							pcall(function() V.new:Destroy() end)
							pcall(function() V.old.Transparency = V.tr end)
						end
						if r.replaced then
							local R = r.replaced
							pcall(function() R.old.Parent = player.Character end)
							for _, j in ipairs(R.joints) do pcall(function() j.inst[j.prop] = j.val end) end
							for _, d in ipairs(R.moved or {}) do pcall(function() d.Parent = R.old end) end
							pcall(function() R.new:Destroy() end)
						end
						if r.size then pcall(function() r.part.Size = r.size end) end
						pcall(function()
							if r.part then
								for _, c in ipairs(r.part:GetChildren()) do if c:GetAttribute("ccatKey") == k then c:Destroy() end end
								if r.sa then r.sa.Parent = r.part end
								for _, d in ipairs(r.face or {}) do d.Parent = r.part end
							end
						end)
						if r.sm then pcall(function() r.sm.MeshId = r.smMesh r.sm.TextureId = r.smTex end) end
						pcall(function() if r.mesh then r.part.MeshId = r.mesh r.part.TextureID = r.tex end end)
					end
				end
				oUn(k) U.ccatPersist()
			end
			function U.ccatUnequipAll() local l = ccat.loading ccat.loading = true oAll() ccat.loading = l if not l then U.ccatPersist() end end
			function U.ccatToggle(a, k, n, it)
				local r1, r2 = oTog(a, k, n, it)
				U.ccatPersist()
				return r1, r2
			end
		end
		-- auto-load the saved / last-used avatar (on join & respawn)
		local function autoApply()
			if state.ccatAuto == false or not alive() then return end
			local list = state.ccatLast
			if type(list) ~= "table" or #list == 0 then return end
			U.ccatApplyList(list)
		end
		task.spawn(function() task.wait(3) pcall(U.ccatCloudPull) task.wait(1) autoApply() end)
		bind(player.CharacterAdded, function()
			ccat.on, ccat._descSnap, ccat._full, ccat._accB, ccat._old = {}, {}, {}, {}, {}
			if ccat.onChange then pcall(ccat.onChange) end
			task.delay(2.5, autoApply)
		end)

		-- share to users of the same script (like aura): list of asset IDs (accessory / clothes) via presence
		function U.ccatShare()
			local ids = {}
			for _, r in pairs(ccat.on) do
				if (r.kind or "Asset") == "Asset" and not r.fallback and r.id then ids[#ids + 1] = tostring(r.id) end
			end
			table.sort(ids)
			if #ids == 0 then return nil end
			while #ids > 10 do table.remove(ids) end
			return table.concat(ids, ",")
		end
		function U.ccatPeerClear(uid)
			local p = X.peers[uid]
			if not p then return end
			X.peers[uid] = nil
			for _, o in ipairs(p.objs) do pcall(function() o:Destroy() end) end
			for _, h in ipairs(p.hidden or {}) do pcall(function() if h.Parent == nil and p.ch and p.ch.Parent then h.Parent = p.ch end end) end
		end
		function U.ccatPeer(uid, pl, str)
			if type(str) ~= "string" or str == "" then
				if X.peers[uid] then U.ccatPeerClear(uid) end
				return
			end
			local ch = pl and pl.Character
			local hum = ch and ch:FindFirstChildOfClass("Humanoid")
			if not (ch and hum and ch:FindFirstChild("Head")) then return end
			local p = X.peers[uid]
			if p and (p.busy or (p.sig == str and p.ch == ch and ch.Parent)) then return end
			if not p then
				local n = 0
				for _ in pairs(X.peers) do n = n + 1 end
				if n >= 4 then return end
			end
			U.ccatPeerClear(uid)
			p = { sig = str, ch = ch, objs = {}, hidden = {}, busy = true }
			X.peers[uid] = p
			task.spawn(function()
				local cnt = 0
				for idS in str:gmatch("%d+") do
					cnt = cnt + 1
					if cnt > 10 or not alive() or X.peers[uid] ~= p then break end
					local objs = U.ccatObjs(tonumber(idS))
					for _, o in ipairs(objs or {}) do
						pcall(function()
							o:SetAttribute("_cb20ce54", true)
							if o:IsA("Accessory") or o:IsA("Hat") then
								o.Name = "ccat_peer"
								if attachAcc(ch, hum, o) then p.objs[#p.objs + 1] = o else o:Destroy() end
							elseif o:IsA("Shirt") or o:IsA("Pants") or o:IsA("ShirtGraphic") then
								local old = ch:FindFirstChildOfClass(o.ClassName)
								if old then old.Parent = nil p.hidden[#p.hidden + 1] = old end
								o.Parent = ch
								p.objs[#p.objs + 1] = o
							else
								o:Destroy()
							end
						end)
					end
					task.wait(0.15)
				end
				p.busy = false
			end)
		end
	end

	-- Voidstar (from Studio "Tes Emote R6"): original mesh black core + swirl layers; used by aura & Black Hole kill effect
	function U.vsCore(k, parent)
		if U.vsTpl == nil then
			U.vsTpl = false
			pcall(function() U.vsTpl = game:GetService("InsertService"):CreateMeshPartAsync("rbxassetid://124898867275569", Enum.CollisionFidelity.Box, Enum.RenderFidelity.Automatic) end)
		end
		local t = U.vsTpl
		if not t then return nil end
		local p = t:Clone()
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow, p.Massless = true, false, false, false, false, true
		p.Size, p.Material, p.Color, p.Transparency = Vector3.new(k * 1.2, k * 0.85, k * 1.2), Enum.Material.Neon, Color3.new(0, 0, 0), 0
		p.Parent = parent
		return p
	end
	function U.vsFx(p, k, col)
		col = col or Color3.fromRGB(255, 90, 247)
		for _, d in ipairs({ { 92361888182962, 7, 1, 2.6, 100, 360, 1 }, { 84251750889260, 9, 1, 2.2, 100, 360, 1 }, { 130617249307568, 8, 0.5, 1.5, 700, 1500, 1 }, { 137710412554130, 3, 1.2, 1.3, -90, 90, 1 }, { 14050492427, 6, 1.4, 3, -60, 60, 0.6 } }) do
			local e = Instance.new("ParticleEmitter")
			e.Texture, e.Color, e.Rate, e.Lifetime, e.Speed = "rbxassetid://" .. d[1], ColorSequence.new(col), d[2], NumberRange.new(d[3]), NumberRange.new(0.01)
			e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, k * d[4]), NumberSequenceKeypoint.new(1, k * d[4] * 0.5) })
			e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(1, 1) })
			e.LightEmission, e.LockedToPart, e.Rotation, e.RotSpeed = d[7], true, NumberRange.new(-180, 180), NumberRange.new(d[5], d[6])
			e.Parent = p
		end
	end
	-- HTTP fallback (if live catalog is blocked)
	function U.ccatSearch(q, limit)
		q = tostring(q or ""):gsub("^%s+", ""):gsub("%s+$", "")
		if #q < 2 then return {}, "type at least 2 letters" end
		limit = clamp(tonumber(limit) or 30, 1, 50)
		local urls = {
			"https://catalog.roblox.com/v1/search/items/details?Category=11&Keyword=" .. HttpService:UrlEncode(q) .. "&Limit=" .. limit,
			"https://catalog.roblox.com/v2/search/items/details?Keyword=" .. HttpService:UrlEncode(q) .. "&Category=11&Limit=" .. limit,
			"https://catalog.roblox.com/v1/search/items?category=Accessories&keyword=" .. HttpService:UrlEncode(q) .. "&limit=" .. limit,
		}
		local items, seen = {}, {}
		for _, u in ipairs(urls) do
			local body = http(u)
			local d = jdecode(body or "")
			local arr = d and (d.data or d)
			if type(arr) == "table" then
				for _, it in ipairs(arr) do
					local id = tonumber(it.id or it.itemId or (it.item and it.item.id))
					local nm = it.name or (it.item and it.item.name) or ("Item " .. tostring(id))
					if id and not seen[id] then
						seen[id] = true
						items[#items + 1] = {
							id = id, name = tostring(nm), cat = "Search",
							price = tonumber(it.price), creator = it.creatorName, live = true,
						}
					end
				end
			end
			if #items > 0 then break end
		end
		return items, #items == 0 and "no results / API blocked" or nil
	end

	-- ========== AURA (bertier rarity, ala Sol's RNG) ==========
	local kp = NumberSequenceKeypoint.new
	local RAR = { -- now = THEME (not rarity)
		{ name = "Fire", col = rgb(255, 128, 56), col2 = rgb(190, 40, 24) },
		{ name = "Nature", col = rgb(96, 226, 150), col2 = rgb(24, 130, 120) },
		{ name = "Storm", col = rgb(255, 232, 92), col2 = rgb(60, 130, 255) },
		{ name = "Frost", col = rgb(150, 226, 255), col2 = rgb(70, 130, 220) },
		{ name = "Void", col = rgb(176, 120, 255), col2 = rgb(40, 24, 96) },
		{ name = "Holy", col = rgb(255, 236, 168), col2 = rgb(255, 170, 90) },
	}
	local AURAS = {
		{ key = "emberlight", name = "Emberlight", rar = 1, tag = "A small warmth that always follows you.",
			c1 = rgb(255, 140, 50), c2 = rgb(255, 215, 120),
			em = { { tex = "spark", c = { rgb(255, 210, 100), rgb(255, 90, 30) }, rate = 18, life = { 1, 1.8 }, speed = { 0.5, 1.5 }, size = { 0.4, 0.5, 0 }, accel = V3(0, 2.6, 0), vol = "body", light = 0.9 } },
			light = { rgb(255, 150, 60), 1.4, 12 }, ring = { style = "plain", size = 7, spin = 0.3 } },
		{ key = "tidewater", name = "Tidewater", rar = 2, tag = "Deep-sea bubbles slowly rising.",
			c1 = rgb(70, 200, 255), c2 = rgb(200, 246, 255),
			em = { { tex = "smoke", c = { rgb(200, 246, 255), rgb(70, 200, 255) }, rate = 9, life = { 1.6, 2.6 }, speed = { 0.4, 1.1 }, size = { 0.5, 0.9, 0.3 }, accel = V3(0, 1.3, 0), vol = "body", light = 0.3, t0 = 0.45 } },
			light = { rgb(80, 210, 255), 1.2, 11 }, ring = { style = "plain", size = 8, spin = -0.25 } },
		{ key = "verdant", name = "Verdant", rar = 2, tag = "Forest leaves and spores swirling around you.",
			c1 = rgb(90, 222, 112), c2 = rgb(224, 255, 150),
			orbit = { n = 6, shape = "leaf", r = 3.2, h = 0.4, amp = 0.9, speed = 0.9, size = 0.55, tilt = 0.18 },
			em = { { tex = "spark", c = { rgb(224, 255, 150), rgb(90, 222, 112) }, rate = 12, life = { 1.2, 2 }, speed = { 0.3, 1 }, size = { 0.3, 0.35, 0 }, accel = V3(0, 1.4, 0), vol = "wide", light = 0.7 } },
			light = { rgb(110, 235, 130), 1.1, 10 }, ring = { style = "plain", size = 8, spin = 0.2 } },
		{ key = "static", name = "Static", rar = 3, tag = "Wild lightning that never rests.",
			c1 = rgb(255, 236, 90), c2 = rgb(255, 255, 255),
			bolts = { n = 3, r = 4.5 }, glow = { fill = 0.93 },
			em = { { tex = "spark", c = { rgb(255, 255, 255), rgb(255, 232, 80) }, rate = 22, life = { 0.3, 0.6 }, speed = { 3, 6 }, size = { 0.3, 0.3, 0 }, vol = "body", light = 1 } },
			light = { rgb(255, 238, 120), 1.8, 13 } },
		{ key = "crimsonmoon", name = "Crimson Moon", rar = 5, tag = "A red moon orbits, watching in silence.",
			c1 = rgb(255, 70, 60), c2 = rgb(255, 176, 150),
			orbit = { n = 1, shape = "orb", r = 4.2, h = 1, amp = 0.5, speed = 0.7, size = 1.5, tilt = 0.25, trail = true },
			ring = { style = "rune", size = 9, spin = 0.4 },
			em = { { tex = "smoke", c = { rgb(120, 10, 20), rgb(40, 0, 10) }, rate = 8, life = { 1.5, 2.4 }, speed = { 0.5, 1.2 }, size = { 1.2, 2.4, 3 }, accel = V3(0, 0.6, 0), vol = "ground", light = 0.2, t0 = 0.4 } },
			light = { rgb(255, 80, 70), 1.4, 12 } },
		{ key = "glacier", name = "Glacier", rar = 4, tag = "Pecahan es abadi melayang di sekitarmu.",
			c1 = rgb(130, 222, 255), c2 = rgb(238, 250, 255),
			orbit = { n = 6, shape = "shard", r = 3.6, h = 0.2, amp = 1.2, speed = 1.1, size = 1, tilt = 0.35 },
			ring = { style = "rune", size = 10, spin = -0.35 }, glow = { fill = 0.9 },
			em = { { tex = "spark", c = { rgb(255, 255, 255), rgb(150, 225, 255) }, rate = 16, life = { 2, 3 }, speed = { 0.2, 0.8 }, size = { 0.25, 0.3, 0.1 }, accel = V3(0, -1.2, 0), vol = "wide", light = 0.8 } },
			light = { rgb(150, 230, 255), 1.5, 13 } },
		{ key = "solarflare", name = "Solar Flare", rar = 1, tag = "A blazing solar flare wraps around you.",
			c1 = rgb(255, 170, 40), c2 = rgb(255, 238, 160),
			disc = { kind = "sun", size = 9, rays = 14, off = V3(0, 1.5, 3.2), spin = 10 },
			ring = { style = "halo", size = 8, spin = 0.5 }, pillar = { w = 2.5, h = 30, core = false },
			em = { { tex = "fire", c = { rgb(255, 235, 150), rgb(255, 110, 20) }, rate = 16, life = { 0.8, 1.4 }, speed = { 1, 2.5 }, size = { 0.8, 1, 0 }, accel = V3(0, 3, 0), vol = "body", light = 0.9, spread = 60 } },
			light = { rgb(255, 170, 60), 2, 15 } },
		{ key = "nocturne", name = "Nocturne", rar = 5, tag = "A pale moon and falling stars in the night sky.",
			c1 = rgb(90, 130, 255), c2 = rgb(215, 228, 255),
			disc = { kind = "moon", size = 6, rays = 0, off = V3(0, 2.6, 3), spin = 0 },
			orbit = { n = 8, shape = "cube", r = 3.4, h = 0.6, amp = 1.4, speed = 0.8, size = 0.28, flicker = true },
			ring = { style = "rune", size = 10, spin = 0.3 },
			em = { { tex = "spark", c = { rgb(255, 255, 255), rgb(150, 180, 255) }, rate = 14, life = { 1.6, 2.6 }, speed = { 0.2, 0.7 }, size = { 0.35, 0.4, 0 }, vol = "wide", light = 1 } },
			light = { rgb(130, 160, 255), 1.3, 13 } },
		{ key = "auroraveil", name = "Aurora Veil", rar = 4, tag = "Polar light ribbons dance along your steps.",
			c1 = rgb(60, 230, 170), c2 = rgb(90, 170, 255), hue = { a = 0.36, b = 0.6 },
			trail = { body = true, hands = true, life = 1.1 }, pillar = { w = 5, h = 40 }, ring = { style = "plain", size = 10, spin = 0.2 },
			em = { { tex = "smoke", c = { rgb(120, 255, 190), rgb(90, 170, 255) }, rate = 10, life = { 1.4, 2.2 }, speed = { 0.5, 1.4 }, size = { 1, 1.8, 2.4 }, accel = V3(0, 1, 0), vol = "body", light = 1, t0 = 0.5 } },
			light = { rgb(90, 240, 190), 1.6, 14 } },
		{ key = "stormbringer", name = "Stormbringer", rar = 3, tag = "The storm walks, lightning bows to you.",
			c1 = rgb(90, 170, 255), c2 = rgb(238, 246, 255),
			bolts = { n = 6, r = 7, w = 0.22 }, ring = { style = "rune", size = 12, spin = 0.5 }, pillar = { w = 3.5, h = 45 }, glow = { fill = 0.9 },
			em = { { tex = "smoke", c = { rgb(70, 84, 112), rgb(30, 36, 52) }, rate = 7, life = { 2, 3 }, speed = { 0.3, 0.8 }, size = { 3, 5, 6 }, vol = "sky", light = 0, t0 = 0.35 },
				{ tex = "spark", c = { rgb(255, 255, 255), rgb(120, 190, 255) }, rate = 18, life = { 0.25, 0.5 }, speed = { 3, 7 }, size = { 0.3, 0.3, 0 }, vol = "body", light = 1 } },
			light = { rgb(140, 200, 255), 2, 16 } },
		{ key = "eclipse", name = "Eclipse", rar = 5, tag = "Black that swallows light, edged in gold.",
			c1 = rgb(255, 200, 80), c2 = rgb(255, 244, 200),
			disc = { kind = "eclipse", size = 10, rays = 16, off = V3(0, 1.8, 3.4), spin = 6 },
			ring = { style = "rune", size = 12, spin = 0.35 }, halo = { size = 3.2 },
			orbit = { n = 3, shape = "orb", r = 3.4, h = 0.8, amp = 0.6, speed = 1.0, size = 0.6, tilt = 0.3, trail = true },
			em = { { tex = "smoke", c = { rgb(20, 14, 6), rgb(0, 0, 0) }, rate = 10, life = { 1.5, 2.4 }, speed = { 0.4, 1 }, size = { 1.4, 2.6, 3.2 }, accel = V3(0, 0.8, 0), vol = "ground", light = 0, t0 = 0.3 } },
			light = { rgb(255, 210, 100), 1.8, 14 } },
		{ key = "bloodsigil", name = "Blood Sigil", rar = 1, tag = "A forbidden seal rises from the ground, thirsting for blood.",
			c1 = rgb(255, 56, 56), c2 = rgb(255, 150, 100),
			ring = { style = "rune", size = 15, spin = 0.6 }, pillar = { w = 4, h = 40 }, glow = { fill = 0.88 },
			orbit = { n = 4, shape = "shard", r = 3, h = -0.8, amp = 0.4, speed = 1.6, size = 1.1, tilt = 0.1 },
			em = { { tex = "fire", c = { rgb(255, 120, 80), rgb(150, 10, 20) }, rate = 18, life = { 1, 1.8 }, speed = { 1, 3 }, size = { 0.7, 0.9, 0 }, accel = V3(0, 3.4, 0), vol = "ground", light = 0.8, spread = 30 } },
			light = { rgb(255, 60, 60), 2, 15 } },
		{ key = "celestia", name = "Celestia", rar = 6, tag = "Heavenly light: double halo and holy stars.",
			c1 = rgb(255, 236, 170), c2 = rgb(255, 255, 255),
			disc = { kind = "sun", size = 11, rays = 20, off = V3(0, 1.8, 3.4), spin = 8 },
			halo = { size = 3.6, n = 2 }, ring = { style = "rune", size = 14, spin = 0.3 }, pillar = { w = 7, h = 50 },
			orbit = { { n = 6, shape = "orb", r = 3.6, h = 0.8, amp = 0.5, speed = 0.9, size = 0.55, tilt = 0.35, trail = true },
				{ n = 6, shape = "orb", r = 3.6, h = 0.8, amp = 0.5, speed = -0.9, size = 0.55, tilt = -0.35, yaw = 1.5, trail = true } },
			em = { { tex = "spark", c = { rgb(255, 255, 255), rgb(255, 220, 130) }, rate = 28, life = { 1.4, 2.2 }, speed = { 0.4, 1.6 }, size = { 0.5, 0.6, 0 }, accel = V3(0, 1.2, 0), vol = "wide", light = 1 } },
			light = { rgb(255, 240, 190), 2.2, 18 } },
		{ key = "glitch", name = "Glitch", rar = 3, tag = "Reality cracks. Don't blink.",
			c1 = rgb(0, 255, 220), c2 = rgb(255, 70, 90), glitch = true,
			orbit = { n = 10, shape = "cube", r = 3.4, h = 0.4, amp = 1.5, speed = 1.3, size = 0.38, flicker = true },
			bolts = { n = 4, r = 4, rate = 0.05, w = 0.12 }, glow = { fill = 0.85 }, trail = { body = true, life = 0.4 },
			em = { { tex = "spark", c = { rgb(0, 255, 220), rgb(255, 255, 255) }, rate = 26, life = { 0.3, 0.7 }, speed = { 2, 6 }, size = { 0.4, 0.4, 0 }, vol = "body", light = 1 } },
			light = { rgb(0, 255, 220), 1.8, 13 } },
		{ key = "prismatic", name = "Prismatic Genesis", rar = 6, tag = "The beginning of all colors. Every spectrum bows.",
			c1 = rgb(255, 120, 120), c2 = rgb(120, 200, 255), hue = { full = true },
			disc = { kind = "sun", size = 12, rays = 24, off = V3(0, 1.8, 3.4), spin = 12 },
			ring = { style = "rune", size = 16, spin = 0.6 }, halo = { size = 3.6, n = 2 }, pillar = { w = 6, h = 55 }, bolts = { n = 4, r = 6 },
			trail = { body = true, hands = true, life = 1 }, glow = { fill = 0.86 },
			orbit = { { n = 8, shape = "orb", r = 3.8, h = 0.8, amp = 0.8, speed = 1.1, size = 0.55, tilt = 0.4, trail = true },
				{ n = 6, shape = "shard", r = 5, h = 0.4, amp = 1, speed = -0.7, size = 1, tilt = -0.25, yaw = 1.2 } },
			em = { { tex = "spark", c = { rgb(255, 255, 255), rgb(255, 200, 255) }, rate = 30, life = { 1.4, 2.4 }, speed = { 0.5, 2 }, size = { 0.5, 0.6, 0 }, accel = V3(0, 1, 0), vol = "wide", light = 1 } },
			light = { rgb(255, 255, 255), 2.4, 20 } },
		{ key = "phoenix", name = "Phoenix Rebirth", rar = 1, tag = "Burned, fallen, then risen again from the ashes.",
			c1 = rgb(255, 160, 40), c2 = rgb(255, 70, 30),
			disc = { kind = "sun", size = 10, rays = 16, off = V3(0, 1.6, 3.2), spin = 6 },
			ring = { style = "rune", size = 13, spin = 0.5 }, halo = { size = 3.2, n = 2 }, pillar = { w = 5, h = 40 },
			orbit = { n = 6, shape = "shard", r = 3.8, h = 0.6, amp = 0.9, speed = 1.3, size = 0.9, tilt = 0.3, trail = true },
			trail = { body = true, hands = true, life = 0.9 }, glow = { fill = 0.88 },
			em = { { tex = "fire", c = { rgb(255, 214, 96), rgb(255, 60, 20) }, rate = 30, life = { 1, 2 }, speed = { 1, 3.5 }, size = { 0.8, 1, 0 }, accel = V3(0, 4, 0), vol = "wide", light = 1, spread = 35 } },
			light = { rgb(255, 130, 40), 2.2, 18 } },
		{ key = "sakura", name = "Sakura Storm", rar = 2, tag = "Sakura petals swirl in the spring wind.",
			c1 = rgb(255, 160, 200), c2 = rgb(255, 232, 242),
			orbit = { { n = 8, shape = "leaf", r = 3.6, h = 0.8, amp = 1.1, speed = 1.0, size = 0.6, tilt = 0.3 },
				{ n = 6, shape = "leaf", r = 4.6, h = 0.2, amp = 0.8, speed = -0.7, size = 0.5, tilt = -0.25, yaw = 1.3 } },
			ring = { style = "plain", size = 11, spin = 0.3 }, halo = { size = 3, n = 1 }, glow = { fill = 0.92 }, trail = { body = true, life = 0.7 },
			em = { { tex = "spark", c = { rgb(255, 214, 232), rgb(255, 140, 190) }, rate = 26, life = { 1.6, 2.6 }, speed = { 0.5, 1.8 }, size = { 0.5, 0.45, 0 }, accel = V3(0, -0.8, 0), vol = "wide", light = 0.9 } },
			light = { rgb(255, 170, 210), 1.5, 14 } },
		{ key = "cyberpulse", name = "Cyber Overdrive", rar = 3, tag = "Neon circuits glow, the system breaks its limits.",
			c1 = rgb(0, 240, 255), c2 = rgb(255, 50, 200),
			ring = { style = "rune", size = 12, spin = 1.2 }, bolts = { n = 5, r = 5, rate = 0.07, w = 0.14 }, glow = { fill = 0.86 }, trail = { body = true, hands = true, life = 0.5 },
			orbit = { { n = 6, shape = "cube", r = 3.4, h = 0.6, amp = 0.9, speed = 1.6, size = 0.42, tilt = 0.4, trail = true },
				{ n = 4, shape = "shard", r = 4.6, h = 0.2, amp = 0.6, speed = -1.1, size = 0.8, tilt = -0.3, yaw = 0.9 } },
			em = { { tex = "spark", c = { rgb(0, 240, 255), rgb(255, 60, 210) }, rate = 30, life = { 0.5, 1.1 }, speed = { 2, 5 }, size = { 0.4, 0.4, 0 }, vol = "body", light = 1 } },
			light = { rgb(80, 230, 255), 2, 15 } },
		{ key = "reaper", name = "Reaper's Gate", rar = 5, tag = "The soul gate opens; darkness comes to claim you.",
			c1 = rgb(160, 70, 255), c2 = rgb(30, 0, 70),
			ring = { style = "rune", size = 15, spin = -0.5 }, pillar = { w = 5, h = 46 }, glow = { fill = 0.9 }, halo = { size = 3.4, n = 2 },
			holes = { n = 5, size = 1.0, r = 4.4, h = 2.2, speed = 1.4, tilt = 0.4 }, trail = { body = true, life = 0.9 },
			em = { { tex = "smoke", c = { rgb(110, 40, 200), rgb(15, 0, 40) }, rate = 14, life = { 1.6, 2.6 }, speed = { 0.5, 1.6 }, size = { 1.2, 2.6, 3.4 }, accel = V3(0, 1.2, 0), vol = "ground", light = 0.4, t0 = 0.4 },
				{ tex = "spark", c = { rgb(210, 150, 255), rgb(120, 60, 255) }, rate = 18, life = { 1, 1.8 }, speed = { 0.5, 2 }, size = { 0.4, 0.4, 0 }, accel = V3(0, 2, 0), vol = "wide", light = 1 } },
			light = { rgb(170, 90, 255), 2, 16 } },
		{ key = "seraph", name = "Seraphim", rar = 6, tag = "Light that pierces the sky, with stars orbiting you.",
			c1 = rgb(255, 240, 180), c2 = rgb(190, 230, 255),
			disc = { kind = "sun", size = 13, rays = 28, off = V3(0, 1.8, 3.6), spin = 10 },
			halo = { size = 4, n = 3 }, ring = { style = "rune", size = 16, spin = 0.35 }, pillar = { w = 8, h = 60 }, glow = { fill = 0.86 }, trail = { body = true, hands = true, life = 1 },
			wings = { n = 8, span = 3.4 }, bolts = { n = 6, r = 2.6, rate = 0.05, w = 0.1 },
			em = { { tex = "spark", c = { rgb(255, 255, 255), rgb(255, 230, 150) }, rate = 34, life = { 1.4, 2.4 }, speed = { 0.4, 1.8 }, size = { 0.5, 0.6, 0 }, accel = V3(0, 1.4, 0), vol = "wide", light = 1 } },
			light = { rgb(255, 245, 200), 2.4, 20 } },
		{ key = "glitchcore", name = "Glitch Core", rar = 5, tag = "Corrupted code: purple-green flashes, pink flames, halftone.",
			c1 = rgb(233, 35, 99), c2 = rgb(87, 182, 56),
			ring = { style = "rune", size = 11, spin = 0.9 }, glow = { fill = 0.9 }, bolts = { n = 4, r = 4, rate = 0.08, w = 0.12 },
			em = {
				{ texId = 105789591577641, c = { rgb(233, 35, 99) }, rate = 16, life = { 0.15, 0.3 }, speed = { 0, 0.6 }, size = { 1.2, 1.9, 0.4 }, vol = "body", light = 0.3, t0 = 0, rs = { -30, 30 } },
				{ texId = 133824968140672, c = { rgb(87, 182, 56), rgb(179, 0, 229) }, rate = 10, life = { 0.25, 0.4 }, speed = { 0, 0.6 }, size = { 1.1, 1.7, 0.3 }, vol = "body", light = 1, t0 = 0 },
				{ texId = 120642338828822, c = { rgb(227, 33, 174) }, rate = 12, life = { 0.4, 0.8 }, speed = { 0.5, 2 }, size = { 1.2, 2.4, 2.8 }, vol = "wide", light = 1, t0 = 0.5, rs = { -120, 120 } },
				{ texId = 13724982927, c = { rgb(241, 128, 241), rgb(150, 40, 200) }, rate = 18, life = { 0.9, 1.4 }, speed = { 0.3, 1 }, size = { 0.8, 1.6, 0 }, accel = V3(0, 2.2, 0), vol = "body", light = 0.6, t0 = 0.1 },
			},
			light = { rgb(220, 50, 160), 1.8, 14 } },
		{ key = "voidstar", name = "Voidstar", rar = 5, tag = "Void stars spin, cosmic slashes tear the air.",
			c1 = rgb(255, 90, 247), c2 = rgb(171, 146, 181),
			ring = { style = "rune", size = 13, spin = -0.6 }, halo = { size = 3.4, n = 2 }, glow = { fill = 0.88 }, pillar = { w = 4, h = 40 },
			hole = { size = 1.9, h = 4.4, spin = 2.2, tilt = 0.55, debris = 18 },
			em = {
				{ texId = 92361888182962, c = { rgb(255, 90, 247) }, rate = 6, life = { 1, 1.4 }, speed = { 0, 0.4 }, size = { 2.4, 3.4, 1 }, vol = "body", light = 1, t0 = 0.3, rs = { 100, 360 } },
				{ texId = 84251750889260, c = { rgb(255, 90, 247) }, rate = 8, life = { 1, 1.4 }, speed = { 0, 0.4 }, size = { 2, 3, 0.8 }, vol = "body", light = 1, t0 = 0.2, rs = { 100, 360 } },
				{ texId = 130617249307568, c = { rgb(255, 120, 250), rgb(171, 146, 181) }, rate = 8, life = { 0.4, 0.6 }, speed = { 0, 1 }, size = { 1.2, 2.2, 0.4 }, vol = "wide", light = 1, t0 = 0, rs = { 400, 900 } },
				{ texId = 137710412554130, c = { rgb(255, 90, 247) }, rate = 3, life = { 1.2, 1.8 }, speed = { 0, 0.3 }, size = { 1, 2, 0.5 }, vol = "body", light = 1, t0 = 0.2, rs = { -90, 90 } },
				{ texId = 14050492427, c = { rgb(167, 126, 255), rgb(60, 20, 120) }, rate = 5, life = { 2, 3 }, speed = { 0.2, 0.8 }, size = { 2, 3.6, 4.4 }, accel = V3(0, 0.8, 0), vol = "ground", light = 0.3, t0 = 0.55 },
			},
			light = { rgb(200, 90, 255), 2, 15 } },
		{ key = "nightshade", name = "Nightshade", rar = 5, tag = "Black ink drips, purple embers glow in the dark.",
			c1 = rgb(158, 39, 255), c2 = rgb(30, 0, 50),
			ring = { style = "rune", size = 10, spin = 0.4 }, glow = { fill = 0.93 }, trail = { body = true, life = 0.8 },
			em = {
				{ texId = 92203067866304, c = { rgb(0, 0, 0) }, rate = 12, life = { 1, 1.6 }, speed = { 0.2, 0.8 }, size = { 1.6, 2.6, 1.2 }, vol = "body", light = 0, t0 = 0.1, rs = { -40, 40 } },
				{ texId = 78822754594445, c = { rgb(0, 0, 0) }, rate = 7, life = { 1, 1.4 }, speed = { 0.4, 1 }, size = { 1.2, 1.8, 0.6 }, accel = V3(0, -1.5, 0), vol = "body", light = 0, t0 = 0.1 },
				{ texId = 138934162187813, c = { rgb(10, 0, 20) }, rate = 10, life = { 1.2, 1.8 }, speed = { 0.1, 0.5 }, size = { 2.2, 3.8, 2 }, vol = "ground", light = 0, t0 = 0.2 },
				{ texId = 122268206410205, c = { rgb(158, 39, 255), rgb(90, 10, 160) }, rate = 22, life = { 0.8, 1.4 }, speed = { 0.5, 3 }, size = { 1, 1.8, 0 }, accel = V3(0, 2.4, 0), vol = "body", light = 1, t0 = 0.1, rs = { -90, 90 } },
				{ texId = 134399639839028, c = { rgb(187, 52, 255) }, rate = 3, life = { 1.5, 2.2 }, speed = { 0, 0.3 }, size = { 1, 1.6, 0.6 }, vol = "body", light = 1, t0 = 0.2, rs = { -180, 180 } },
			},
			light = { rgb(150, 50, 255), 1.6, 13 } },
		{ key = "crimsonwings", name = "Crimson Veil", rar = 1, tag = "A red cloak of embers glowing across the whole body.",
			c1 = rgb(255, 20, 20), c2 = rgb(135, 0, 0),
			ring = { style = "rune", size = 11, spin = 0.5 }, wings = { n = 6, span = 3 }, glow = { fill = 0.9 }, trail = { body = true, hands = true, life = 0.7 },
			em = {
				{ texId = 122356223802475, c = { rgb(180, 0, 0), rgb(60, 0, 0) }, rate = 24, life = { 0.8, 1.2 }, speed = { 0.5, 1.5 }, size = { 1.4, 2.6, 0 }, accel = V3(0, 2.4, 0), vol = "body", light = 0.4, t0 = 0.2, rs = { -50, 50 } },
				{ texId = 76407227385210, c = { rgb(255, 0, 0) }, rate = 12, life = { 0.8, 1.2 }, speed = { 2, 3 }, size = { 1.6, 2.8, 0.5 }, vol = "wide", light = 0.6, t0 = 0.3 },
				{ texId = 18856103258, c = { rgb(255, 40, 30), rgb(255, 150, 60) }, rate = 40, life = { 0.8, 1.4 }, speed = { 0.5, 3 }, size = { 0.2, 0.3, 0 }, accel = V3(0, 3, 0), vol = "body", light = 1, t0 = 0 },
				{ texId = 251657030, c = { rgb(255, 0, 0) }, rate = 10, life = { 1, 1.2 }, speed = { 1, 3 }, size = { 1.6, 2.4, 0.8 }, vol = "body", light = 1, t0 = 0.6 },
				{ texId = 121865172303641, c = { rgb(255, 0, 0) }, rate = 1, life = { 4, 6 }, speed = { 0, 0.2 }, size = { 3, 4.6, 3 }, vol = "ground", light = 1, t0 = 0.5, rs = { 5, 5 } },
			},
			light = { rgb(255, 40, 30), 2, 14 } },
		{ key = "hellforge", name = "Hellforge Crown", rar = 1, tag = "A crown of molten iron; the ground cracks open under your feet.",
			c1 = rgb(255, 96, 24), c2 = rgb(255, 214, 90), gyro = 3, helix = 2, sfx = { 102328911487610, 135641108853004, 0.16, 0.8 },
			ring = { style = "rune", size = 15, spin = 0.7 }, halo = { size = 3.6, n = 3 }, pillar = { w = 5, h = 46 }, glow = { fill = 0.86 },
			orbit = { { n = 8, shape = "shard", r = 3.8, h = 0.5, amp = 1, speed = 1.4, size = 1, tilt = 0.3, trail = true },
				{ n = 5, shape = "orb", r = 5, h = 1, amp = 0.6, speed = -0.8, size = 0.5, tilt = -0.2, yaw = 1.1, trail = true } },
			trail = { body = true, hands = true, life = 0.9 },
			em = { { tex = "fire", c = { rgb(255, 224, 120), rgb(230, 40, 10) }, rate = 36, life = { 0.9, 1.7 }, speed = { 1.5, 4 }, size = { 0.9, 1.2, 0 }, accel = V3(0, 4.2, 0), vol = "wide", light = 1, spread = 40 },
				{ tex = "smoke", c = { rgb(70, 20, 10), rgb(10, 4, 4) }, rate = 9, life = { 1.6, 2.6 }, speed = { 0.5, 1.4 }, size = { 1.4, 2.8, 3.4 }, accel = V3(0, 1.4, 0), vol = "ground", light = 0, t0 = 0.4 } },
			light = { rgb(255, 110, 40), 2.4, 18 } },
		{ key = "edengrove", name = "Eden Grove", rar = 2, tag = "Spring that never ends: living leaves, pollen and a ring of green light.",
			c1 = rgb(80, 255, 150), c2 = rgb(226, 255, 120), helix = 3, sfx = { 135920151923218, 18983281063, 0.1, 1.2 },
			ring = { style = "rune", size = 13, spin = 0.35 }, halo = { size = 3.2, n = 2 }, glow = { fill = 0.9 }, trail = { body = true, life = 0.8 },
			wings = { n = 4, span = 2.6 },
			orbit = { { n = 10, shape = "leaf", r = 3.6, h = 0.8, amp = 1.2, speed = 1.0, size = 0.65, tilt = 0.3 },
				{ n = 6, shape = "orb", r = 4.6, h = 0.4, amp = 0.8, speed = -0.7, size = 0.4, tilt = -0.3, yaw = 1.3, trail = true } },
			em = { { tex = "spark", c = { rgb(240, 255, 170), rgb(80, 255, 150) }, rate = 30, life = { 1.6, 2.8 }, speed = { 0.4, 1.6 }, size = { 0.5, 0.5, 0 }, accel = V3(0, 1.2, 0), vol = "wide", light = 1 } },
			light = { rgb(110, 255, 160), 1.8, 15 } },
		{ key = "thundersovereign", name = "Thunder Sovereign", rar = 3, tag = "The sky answers to you. Bolts crown your head and the ground hums.",
			c1 = rgb(120, 170, 255), c2 = rgb(255, 244, 140), gyro = 4, sfx = { 113964966358375, 135641108853004, 0.2, 0.9 },
			ring = { style = "rune", size = 14, spin = 1.2 }, halo = { size = 3.4, n = 2 }, pillar = { w = 3.5, h = 52 }, glow = { fill = 0.86 },
			bolts = { n = 7, r = 5.5, rate = 0.06, w = 0.16 }, trail = { body = true, hands = true, life = 0.4 },
			orbit = { n = 6, shape = "cube", r = 3.6, h = 0.6, amp = 1, speed = 1.8, size = 0.4, tilt = 0.4, trail = true },
			em = { { tex = "spark", c = { rgb(255, 255, 255), rgb(150, 190, 255) }, rate = 34, life = { 0.3, 0.8 }, speed = { 3, 7 }, size = { 0.4, 0.4, 0 }, vol = "wide", light = 1 } },
			light = { rgb(150, 190, 255), 2.4, 18 } },
		{ key = "absolutezero", name = "Absolute Zero", rar = 4, tag = "Time itself freezes: crystal blades turn slowly around you.",
			c1 = rgb(120, 232, 255), c2 = rgb(255, 255, 255), gyro = 2, helix = 2, sfx = { 99963459517796, 18983281063, 0.12, 1.4 },
			ring = { style = "rune", size = 14, spin = -0.4 }, halo = { size = 3.4, n = 2 }, pillar = { w = 4, h = 42 }, glow = { fill = 0.88 }, trail = { body = true, life = 0.9 },
			orbit = { { n = 10, shape = "shard", r = 4, h = 0.4, amp = 1.2, speed = 0.9, size = 1.2, tilt = 0.35 },
				{ n = 6, shape = "shard", r = 5.4, h = 0.8, amp = 0.8, speed = -0.6, size = 0.9, tilt = -0.3, yaw = 1.2 } },
			em = { { tex = "spark", c = { rgb(255, 255, 255), rgb(150, 230, 255) }, rate = 26, life = { 2, 3.4 }, speed = { 0.2, 0.8 }, size = { 0.45, 0.5, 0.1 }, accel = V3(0, -1.4, 0), vol = "wide", light = 1 },
				{ tex = "smoke", c = { rgb(210, 245, 255), rgb(120, 200, 255) }, rate = 8, life = { 2, 3 }, speed = { 0.3, 0.9 }, size = { 1.6, 3, 3.6 }, vol = "ground", light = 0.3, t0 = 0.5 } },
			light = { rgb(160, 235, 255), 2, 16 } },
		{ key = "eventhorizon", name = "Event Horizon", rar = 5, tag = "A violet singularity bends the light around you.",
			c1 = rgb(140, 90, 255), c2 = rgb(255, 80, 200), hue = { a = 0.72, b = 0.92 }, gyro = 4, helix = 2, sfx = { 106438039031725, 9125970709, 0.16, 0.6 },
			ring = { style = "rune", size = 15, spin = -0.7 }, halo = { size = 3.6, n = 2 }, pillar = { w = 4.5, h = 46 }, glow = { fill = 0.86 }, trail = { body = true, hands = true, life = 1 },
			holes = { n = 3, size = 1.3, r = 4.6, h = 2, speed = 1.1, tilt = 0.5 },
			orbit = { n = 8, shape = "orb", r = 4, h = 0.8, amp = 0.9, speed = 1.2, size = 0.5, tilt = 0.4, trail = true },
			em = { { tex = "spark", c = { rgb(255, 160, 240), rgb(140, 90, 255) }, rate = 30, life = { 1, 2 }, speed = { 0.6, 2.6 }, size = { 0.5, 0.5, 0 }, accel = V3(0, 1.6, 0), vol = "wide", light = 1 },
				{ tex = "smoke", c = { rgb(80, 30, 160), rgb(10, 0, 30) }, rate = 12, life = { 1.6, 2.6 }, speed = { 0.5, 1.4 }, size = { 1.4, 2.8, 3.4 }, accel = V3(0, 0.8, 0), vol = "ground", light = 0, t0 = 0.4 } },
			light = { rgb(170, 110, 255), 2.2, 17 } },
		{ key = "divinejudgement", name = "Divine Judgement", rar = 6, tag = "Three halos and a column of light. The verdict is yours.",
			c1 = rgb(255, 238, 170), c2 = rgb(255, 176, 96), gyro = 3, helix = 2, sfx = { 135920151923218, 9125898973, 0.14, 1.8 },
			disc = { kind = "sun", size = 12, rays = 22, off = V3(0, 1.8, 3.4), spin = 8 },
			wings = { n = 6, span = 3.2 }, halo = { size = 4, n = 3 }, ring = { style = "rune", size = 16, spin = 0.3 }, pillar = { w = 7, h = 56 }, glow = { fill = 0.86 },
			trail = { body = true, hands = true, life = 1 },
			orbit = { { n = 6, shape = "orb", r = 3.8, h = 0.8, amp = 0.6, speed = 0.9, size = 0.55, tilt = 0.35, trail = true },
				{ n = 6, shape = "orb", r = 3.8, h = 0.8, amp = 0.6, speed = -0.9, size = 0.55, tilt = -0.35, yaw = 1.5, trail = true } },
			em = { { tex = "spark", c = { rgb(255, 255, 255), rgb(255, 214, 120) }, rate = 36, life = { 1.4, 2.4 }, speed = { 0.4, 1.8 }, size = { 0.5, 0.6, 0 }, accel = V3(0, 1.4, 0), vol = "wide", light = 1 } },
			light = { rgb(255, 240, 190), 2.4, 20 } },
	}
	local AURA_BY = {}
	for _, a in ipairs(AURAS) do AURA_BY[a.key] = a end
	AURA_BY.singularity = AURA_BY.voidstar -- old users who chose the Black Hole aura -> Voidstar (black hole)
	-- extra layers from VFX Studio (original textures) for the old aura
	local function addEm(k, e) local a = AURA_BY[k] if a then a.em = a.em or {} table.insert(a.em, e) end end
	addEm("reaper", { texId = 92203067866304, c = { rgb(0, 0, 0) }, rate = 10, life = { 1, 1.6 }, speed = { 0.2, 0.8 }, size = { 1.8, 3, 1.4 }, vol = "body", light = 0, t0 = 0.1, rs = { -40, 40 } })
	addEm("reaper", { texId = 122268206410205, c = { rgb(158, 39, 255), rgb(90, 10, 160) }, rate = 16, life = { 0.8, 1.4 }, speed = { 0.5, 3 }, size = { 1, 1.8, 0 }, accel = V3(0, 2.4, 0), vol = "body", light = 1, t0 = 0.1 })
	addEm("cyberpulse", { texId = 105789591577641, c = { rgb(0, 240, 255) }, rate = 14, life = { 0.15, 0.3 }, speed = { 0, 0.6 }, size = { 1.2, 1.9, 0.4 }, vol = "body", light = 0.3, t0 = 0 })
	addEm("cyberpulse", { texId = 120642338828822, c = { rgb(255, 50, 200) }, rate = 10, life = { 0.4, 0.8 }, speed = { 0.5, 2 }, size = { 1.2, 2.4, 2.8 }, vol = "wide", light = 1, t0 = 0.5, rs = { -120, 120 } })
	addEm("crimsonmoon", { texId = 122356223802475, c = { rgb(180, 0, 0), rgb(60, 0, 0) }, rate = 16, life = { 0.8, 1.2 }, speed = { 0.5, 1.5 }, size = { 1.4, 2.4, 0 }, accel = V3(0, 2.2, 0), vol = "body", light = 0.4, t0 = 0.2, rs = { -50, 50 } })
	addEm("seraph", { texId = 92361888182962, c = { rgb(255, 240, 180) }, rate = 5, life = { 1, 1.4 }, speed = { 0, 0.4 }, size = { 2.4, 3.6, 1 }, vol = "body", light = 1, t0 = 0.3, rs = { 60, 200 } })
	addEm("glacier", { texId = 137710412554130, c = { rgb(200, 240, 255) }, rate = 3, life = { 1.2, 1.8 }, speed = { 0, 0.3 }, size = { 1, 2, 0.5 }, vol = "body", light = 1, t0 = 0.2, rs = { -90, 90 } })
	U.ccatAuras, U.ccatRar = AURAS, RAR
	if U.auraSfxOn == nil then U.auraSfxOn = true end
	-- VFX tambahan (gyro ring / helix) + SFX per aura: { start id, ambient loop id, vol loop, pitch }
	local EXTRA = {
		emberlight = { helix = 1, sfx = { 102328911487610, 135641108853004, 0.10, 1.1 } },
		tidewater = { helix = 2, sfx = { 99963459517796, 18983281063, 0.12, 0.9 } },
		verdant = { helix = 2, sfx = { 135920151923218, 18983281063, 0.12, 1.2 } },
		static = { gyro = 2, sfx = { 113964966358375, 135641108853004, 0.16, 1.3 } },
		crimsonmoon = { gyro = 1, sfx = { 106438039031725, 9125898973, 0.12, 0.8 } },
		glacier = { helix = 2, gyro = 1, sfx = { 99963459517796, 18983281063, 0.12, 1.4 } },
		solarflare = { gyro = 2, sfx = { 102328911487610, 135641108853004, 0.14, 0.8 } },
		nocturne = { helix = 2, sfx = { 99963459517796, 9125898973, 0.12, 1.0 } },
		auroraveil = { helix = 3, sfx = { 135920151923218, 9125898973, 0.1, 1.5 } },
		stormbringer = { gyro = 3, sfx = { 113964966358375, 135641108853004, 0.2, 0.9 } },
		eclipse = { gyro = 3, sfx = { 106438039031725, 9125970709, 0.14, 0.9 } },
		bloodsigil = { helix = 2, gyro = 1, sfx = { 106438039031725, 9125970709, 0.14, 0.7 } },
		celestia = { gyro = 3, helix = 2, sfx = { 135920151923218, 9125898973, 0.12, 1.7 } },
		glitch = { gyro = 2, sfx = { 85153803826022, 135641108853004, 0.1, 1.6 } },
		singularity = { gyro = 4, hole = true, sfx = { 78597539698030, 9125970709, 0.22, 0.55 } },
		prismatic = { gyro = 3, helix = 3, sfx = { 99963459517796, 9125898973, 0.14, 1.3 } },
		phoenix = { gyro = 3, helix = 2, sfx = { 102328911487610, 135641108853004, 0.16, 0.85 } },
		sakura = { helix = 3, gyro = 1, sfx = { 135920151923218, 18983281063, 0.1, 1.5 } },
		cyberpulse = { gyro = 4, sfx = { 85153803826022, 135641108853004, 0.12, 1.8 } },
		reaper = { gyro = 3, helix = 2, sfx = { 106438039031725, 9125970709, 0.16, 0.6 } },
		seraph = { gyro = 4, helix = 3, sfx = { 135920151923218, 9125898973, 0.14, 1.9 } },
	}
	-- visual enhancer: old aura made livelier (glow, trails, halo, orbit)
	__rvT1_2.BOOST = {
		emberlight = { glow = { fill = 0.92 }, trail = { body = true, life = 0.5 }, halo = { size = 2.6, n = 1 } },
		tidewater = { glow = { fill = 0.92 }, orbit = { n = 6, shape = "orb", r = 3.2, h = 0.8, amp = 0.7, speed = 0.9, size = 0.45, tilt = 0.25, trail = true } },
		verdant = { glow = { fill = 0.93 }, trail = { body = true, life = 0.6 } },
		static = { ring = { style = "plain", size = 9, spin = 1.2 }, trail = { body = true, life = 0.3 } },
		crimsonmoon = { glow = { fill = 0.92 }, pillar = { w = 3, h = 30 } },
		glacier = { halo = { size = 3, n = 1 }, trail = { body = true, life = 0.6 } },
		solarflare = { glow = { fill = 0.92 }, trail = { body = true, hands = true, life = 0.6 } },
		nocturne = { glow = { fill = 0.92 }, trail = { body = true, life = 0.6 }, pillar = { w = 3, h = 28 } },
		auroraveil = { glow = { fill = 0.92 }, orbit = { n = 6, shape = "orb", r = 3.4, h = 0.9, amp = 0.8, speed = 0.8, size = 0.45, tilt = 0.3, trail = true } },
		stormbringer = { trail = { body = true, life = 0.4 } },
		eclipse = { glow = { fill = 0.9 }, pillar = { w = 4, h = 36 } },
		bloodsigil = { trail = { body = true, life = 0.6 } },
		singularity = { halo = { size = 3, n = 2 }, trail = { body = true, life = 0.8 } },
	}
	for _, a in ipairs(AURAS) do
		local x = EXTRA[a.key]
		if x then for k, v in pairs(x) do a[k] = v end end
	end
	for _, a in ipairs(AURAS) do
		local x = __rvT1_2.BOOST[a.key]
		if x then for k, v in pairs(x) do if a[k] == nil then a[k] = v end end end
	end

	for _, a in ipairs(AURAS) do
		local lost = a.ring ~= nil or a.disc ~= nil or a.wings ~= nil
		a.ring, a.disc, a.wings = nil, nil, nil
		if (a.helix or 0) < 2 then a.helix = lost and 3 or 2 end
		a.glow = a.glow or { fill = 0.93 }
		a.halo = nil
		a.trail = a.trail or { body = true, life = 0.45 }
		if a.c1 then
			a.em = a.em or {}
			a.em[#a.em + 1] = { tex = "spark", c = { a.c2 or a.c1, a.c1 }, rate = 7, life = { 1.6, 2.6 }, speed = { 0.1, 0.5 }, size = { 1.7, 2.6, 0.3 }, vol = "body", light = 0.3, t0 = 0.55 }
		end
	end

	function __rvT1_2.auraTags(a)
		local t = {}
		if a.ring then t[#t + 1] = "Sigil" end
		if a.halo then t[#t + 1] = "Halo" end
		if a.orbit then t[#t + 1] = "Orbit" end
		if a.pillar then t[#t + 1] = "Light Pillar" end
		if a.bolts then t[#t + 1] = "Lightning" end
		if a.wings then t[#t + 1] = "Wings" end
		if a.trail then t[#t + 1] = "Ribbons" end
		if a.disc then t[#t + 1] = "Radiant Disc" end
		if a.glow then t[#t + 1] = "Body Glow" end
		if a.em then t[#t + 1] = "Particles" end
		if a.hue then t[#t + 1] = "Spectrum" end
		return t
	end

	-- ---------- builder UI di dunia (SurfaceGui / BillboardGui) ----------
	local function mkFrame(parent, size, pos, anchor)
		local f = Instance.new("Frame")
		f.BackgroundTransparency = 1
		f.BorderSizePixel = 0
		f.AnchorPoint = anchor or Vector2.new(0.5, 0.5)
		f.Position = pos or UD2(0.5, 0, 0.5, 0)
		f.Size = size
		f.Parent = parent
		return f
	end
	local function circleF(parent, scale, thick, col, fillT)
		local f = mkFrame(parent, UD2(scale, 0, scale, 0))
		if fillT then
			f.BackgroundTransparency = fillT
			f.BackgroundColor3 = col
		end
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0.5, 0)
		c.Parent = f
		local s
		if thick and thick > 0 then
			s = Instance.new("UIStroke")
			s.Thickness = thick
			s.Color = col
			s.Parent = f
		end
		return f, s
	end
	local function squareF(parent, scale, thick, col, rot)
		local f = mkFrame(parent, UD2(scale, 0, scale, 0))
		f.Rotation = rot or 0
		local s = Instance.new("UIStroke")
		s.Thickness = thick
		s.Color = col
		s.Parent = f
		return f, s
	end

	local function buildSigil(part, style, c1, c2, anim, R)
		local sg = Instance.new("SurfaceGui")
		sg.Face = Enum.NormalId.Top
		sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		sg.CanvasSize = Vector2.new(600, 600)
		sg.LightInfluence = 0
		pcall(function() sg.Brightness = 2.5 end)
		sg.AlwaysOnTop = false
		sg.Parent = part
		local root = mkFrame(sg, UD2(1, 0, 1, 0))
		if style == "plain" then
			local f, _ = circleF(root, 0.96, 0, c1, 0.82)
			R(f, "BackgroundColor3")
			local o, os2 = circleF(root, 0.96, 10, c1)
			R(os2, "Color")
			local i, is2 = circleF(root, 0.7, 3, c2)
			R(is2, "Color")
			local g = circleF(root, 0.46, 0, c2, 0.85)
			R(g, "BackgroundColor3")
			anim[#anim + 1] = function(t) i.Rotation = t * 20 end
		elseif style == "halo" then
			local f = circleF(root, 0.94, 0, c1, 0.8)
			R(f, "BackgroundColor3")
			local _, s1 = circleF(root, 0.94, 14, c1)
			R(s1, "Color")
			local _, s2 = circleF(root, 0.8, 4, c2)
			R(s2, "Color")
		else -- rune
			local f = circleF(root, 0.98, 0, c1, 0.88)
			R(f, "BackgroundColor3")
			local _, so = circleF(root, 0.98, 10, c1)
			R(so, "Color")
			local ticks = mkFrame(root, UD2(1, 0, 1, 0))
			for i = 0, 35 do
				local a = i / 36 * math.pi * 2
				local tk = mkFrame(ticks, UD2(0, (i % 3 == 0) and 8 or 5, 0, (i % 3 == 0) and 30 or 18), UD2(0.5 + cos(a) * 0.44, 0, 0.5 + sin(a) * 0.44, 0))
				tk.BackgroundTransparency = 0
				tk.BackgroundColor3 = c2
				tk.Rotation = math.deg(a) + 90
				R(tk, "BackgroundColor3")
			end
			local _, s3 = circleF(root, 0.86, 3, c2)
			R(s3, "Color")
			local _, s4 = circleF(root, 0.7, 4, c1)
			R(s4, "Color")
			local sqA = mkFrame(root, UD2(1, 0, 1, 0))
			local _, q1 = squareF(sqA, 0.5, 4, c2, 0)
			local _, q2 = squareF(sqA, 0.5, 4, c2, 45)
			R(q1, "Color")
			R(q2, "Color")
			local sqB = mkFrame(root, UD2(1, 0, 1, 0))
			local _, q3 = squareF(sqB, 0.32, 4, c1, 22.5)
			local _, q4 = squareF(sqB, 0.32, 4, c1, 67.5)
			R(q3, "Color")
			R(q4, "Color")
			local cd = circleF(root, 0.09, 0, c2, 0.1)
			R(cd, "BackgroundColor3")
			anim[#anim + 1] = function(t)
				ticks.Rotation = t * 22
				sqA.Rotation = -t * 16
				sqB.Rotation = t * 34
			end
		end
	end

	function __rvT1_2.buildDisc(part, d, c1, c2, sc, anim, R)
		local bb = Instance.new("BillboardGui")
		bb.Adornee = part
		bb.Size = UD2(d.size * sc, 0, d.size * sc, 0)
		bb.AlwaysOnTop = false
		bb.LightInfluence = 0
		pcall(function() bb.Brightness = 2 end)
		bb.Parent = part
		local root = mkFrame(bb, UD2(1, 0, 1, 0))
		local kind = d.kind
		local g1 = circleF(root, 0.78, 0, c1, 0.9)
		local g2 = circleF(root, 0.58, 0, c1, 0.78)
		R(g1, "BackgroundColor3")
		R(g2, "BackgroundColor3")
		local rc
		if (d.rays or 0) > 0 then
			rc = mkFrame(root, UD2(1, 0, 1, 0))
			local cnt = floor(d.rays / 2)
			for i = 1, cnt do
				local long = (i % 2 == 1)
				local ray = mkFrame(rc, UD2(long and 0.035 or 0.022, 0, long and 1 or 0.72, 0))
				ray.BackgroundTransparency = 0
				ray.BackgroundColor3 = c2
				ray.Rotation = (i - 1) * (180 / cnt)
				local gr = Instance.new("UIGradient")
				gr.Rotation = 90
				gr.Transparency = NumberSequence.new({ kp(0, 1), kp(0.5, 0.3), kp(1, 1) })
				gr.Parent = ray
				R(ray, "BackgroundColor3")
			end
		end
		local pulse
		if kind == "eclipse" then
			local ring = circleF(root, 0.5, 4, c1)
			ring.Parent = root
			local core = circleF(root, 0.42, 6, c2, 0)
			core.BackgroundColor3 = Color3.new(0, 0, 0)
			local st = core:FindFirstChildOfClass("UIStroke")
			if st then R(st, "Color") end
			pulse = g2
		elseif kind == "moon" then
			local core = circleF(root, 0.46, 0, c2, 0)
			local gr = Instance.new("UIGradient")
			gr.Color = ColorSequence.new(c2, c1)
			gr.Rotation = 40
			gr.Parent = core
			circleF(core, 0.22, 0, c1, 0.6).Position = UD2(0.32, 0, 0.36, 0)
			circleF(core, 0.14, 0, c1, 0.65).Position = UD2(0.64, 0, 0.62, 0)
			pulse = g1
		elseif kind == "hole" then
			rc = rc or mkFrame(root, UD2(1, 0, 1, 0))
			local e1 = mkFrame(rc, UD2(0.98, 0, 0.3, 0))
			e1.Rotation = -16
			local ec1 = Instance.new("UICorner")
			ec1.CornerRadius = UDim.new(0.5, 0)
			ec1.Parent = e1
			local es1 = Instance.new("UIStroke")
			es1.Thickness = 6
			es1.Color = c1
			es1.Parent = e1
			R(es1, "Color")
			local e2 = mkFrame(rc, UD2(0.82, 0, 0.22, 0))
			e2.Rotation = 14
			local ec2 = Instance.new("UICorner")
			ec2.CornerRadius = UDim.new(0.5, 0)
			ec2.Parent = e2
			local es2 = Instance.new("UIStroke")
			es2.Thickness = 4
			es2.Color = c2
			es2.Parent = e2
			R(es2, "Color")
			local core = circleF(root, 0.34, 5, c2, 0)
			core.BackgroundColor3 = Color3.new(0, 0, 0)
			local st = core:FindFirstChildOfClass("UIStroke")
			if st then R(st, "Color") end
			pulse = g1
		else -- sun
			local core = circleF(root, 0.36, 5, c1, 0)
			core.BackgroundColor3 = c2
			R(core, "BackgroundColor3")
			local st = core:FindFirstChildOfClass("UIStroke")
			if st then R(st, "Color") end
			pulse = g2
		end
		anim[#anim + 1] = function(t)
			if rc then rc.Rotation = t * (d.spin or 10) end
			if pulse then pulse.BackgroundTransparency = 0.78 + 0.08 * sin(t * 2.2) end
		end
		return bb
	end

	-- ---------- engine aura ----------
	local function stopAuraFor(S, plr)
		if S._auraConn then
			pcall(function() S._auraConn:Disconnect() end)
			S._auraConn = nil
		end
		S.auraStyle = nil
		local ch = plr.Character
		if ch then
			local f = ch:FindFirstChild(".ccat_aura")
			if f then pcall(function() f:Destroy() end) end
		end
		for _, o in ipairs(S._auraJunk or {}) do pcall(function() o:Destroy() end) end
		S._auraJunk = {}
		if S == ccat and ccat.onChange then pcall(ccat.onChange) end
	end
	function U.ccatStopAura() stopAuraFor(ccat, player) end

	local function setAuraFor(S, plr, styleKey)
		stopAuraFor(S, plr)
		if not styleKey then return end
		local spec = AURA_BY[styleKey]
		if not spec then return end
		local ch = plr.Character
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		if not hrp or not hum then return end
		S.auraStyle = styleKey
		local fold = Instance.new("Folder")
		fold.Name = ".ccat_aura"
		fold:SetAttribute("_cb20ce54", true)
		fold.Parent = ch
		S._auraJunk = S._auraJunk or {}
		local junk = S._auraJunk
		local sc = clamp(hrp.Size.Y / 2, 0.6, 3)
		local feetY = (hum.RigType == Enum.HumanoidRigType.R6) and -3 or -(hrp.Size.Y / 2 + hum.HipHeight)
		local head = ch:FindFirstChild("Head")
		local headY = head and (hrp.CFrame:PointToObjectSpace(head.Position).Y + head.Size.Y / 2) or 2.5
		local c1, c2 = spec.c1, spec.c2
		local anim, recs = {}, {}
		local rar = RAR[spec.rar]

		local function R(obj, prop)
			if spec.hue and obj then recs[#recs + 1] = { o = obj, p = prop, off = (#recs * 0.083) % 1 } end
		end
		local function RS(obj, prop)
			if spec.hue and obj then recs[#recs + 1] = { o = obj, p = prop, off = (#recs * 0.083) % 1, seq = true } end
		end
		local function mkPart(size, shape)
			local p = Instance.new("Part")
			p.Anchored = true
			p.CanCollide = false
			p.CanTouch = false
			p.CanQuery = false
			p.CastShadow = false
			p.Massless = true
			p.Transparency = 1
			p.Size = size
			p.Material = Enum.Material.SmoothPlastic
			if shape then p.Shape = shape end
			p.Parent = fold
			return p
		end
		local function try(f)
			local ok, err = pcall(f)
			if not ok then warn("[aura " .. tostring(styleKey) .. "] " .. tostring(err)) end
		end

		-- cahaya
		try(function()
			if not spec.light then return end
			local lp = mkPart(V3(0.2, 0.2, 0.2))
			local l = Instance.new("PointLight")
			l.Color = spec.light[1]
			l.Brightness = spec.light[2]
			l.Range = spec.light[3] * sc
			l.Shadows = false
			l.Parent = lp
			R(l, "Color")
			anim[#anim + 1] = function(t, dt, pos)
				lp.Position = pos
				l.Brightness = spec.light[2] * (0.85 + 0.15 * sin(t * 3))
			end
		end)

		-- volume emitter
		local vols = {}
		local VOL = {
			body = { V3(3, 5, 3), function(pos) return pos end },
			ground = { V3(7, 0.2, 7), function(pos, gy) return V3(pos.X, gy + 0.1, pos.Z) end },
			head = { V3(2, 0.5, 2), function(pos) return pos + V3(0, headY + 0.5, 0) end },
			wide = { V3(10, 8, 10), function(pos) return pos + V3(0, 1, 0) end },
			sky = { V3(9, 1, 9), function(pos) return pos + V3(0, headY + 4, 0) end },
		}
		local function volPart(name)
			if vols[name] then return vols[name].p end
			local def = VOL[name] or VOL.body
			local p = mkPart(def[1] * sc)
			vols[name] = { p = p, f = def[2] }
			return p
		end
		try(function()
			for _, e in ipairs(spec.em or {}) do
				local p = volPart(e.vol or "body")
				local pe = Instance.new("ParticleEmitter")
				pe.Texture = e.texId and ("rbxassetid://" .. e.texId) or (e.tex == "fire" and TEX_FIRE) or (e.tex == "smoke" and TEX_SMOKE) or TEX_SPARK
				local cs = e.c or { c1, c2 }
				pe.Color = #cs > 1 and ColorSequence.new(cs[1], cs[2]) or ColorSequence.new(cs[1])
				pe.Rate = (e.rate or 12) * 1.8
				pe.Lifetime = NumberRange.new(e.life[1], e.life[2])
				pe.Speed = NumberRange.new(e.speed[1], e.speed[2])
				local s = e.size
				pe.Size = NumberSequence.new({ kp(0, s[1] * sc * 1.3), kp(0.5, s[2] * sc * 1.3), kp(1, s[3] * sc * 1.3) })
				pe.Transparency = NumberSequence.new({ kp(0, math.max(0, (e.t0 or 0.1) - 0.1)), kp(0.7, 0.3), kp(1, 1) })
				pe.Acceleration = e.accel or V3(0, 0, 0)
				pe.LightEmission = e.light or 0.8
				pe.SpreadAngle = Vector2.new(e.spread or 180, e.spread or 180)
				pe.Rotation = NumberRange.new(0, 360)
				pe.RotSpeed = e.rs and NumberRange.new(e.rs[1], e.rs[2]) or NumberRange.new(-60, 60)
				pe.LockedToPart = false
				pe.Parent = p
				if e.light ~= 0 then RS(pe, "Color") end
			end
		end)

		-- ring di tanah
		local ringPart
		try(function()
			if not spec.ring then return end
			local rg = spec.ring
			local sz = (rg.size or 9) * sc
			ringPart = mkPart(V3(sz, 0.05, sz))
			buildSigil(ringPart, rg.style or "rune", c1, c2, anim, R)
		end)
		local ringSpin = spec.ring and spec.ring.spin or 0

		-- halo di atas kepala
		local halos = {}
		try(function()
			if not spec.halo then return end
			for i = 1, (spec.halo.n or 1) do
				local sz = (spec.halo.size or 3.2) * sc * (1 + (i - 1) * 0.45)
				local hp = mkPart(V3(sz, 0.05, sz))
				buildSigil(hp, "halo", c1, c2, anim, R)
				halos[#halos + 1] = { p = hp, i = i }
			end
		end)

		-- pilar cahaya
		local pillar
		try(function()
			if not spec.pillar then return end
			local pl = spec.pillar
			local pp = mkPart(V3(0.2, 0.2, 0.2))
			local a0 = Instance.new("Attachment")
			a0.Parent = pp
			local a1 = Instance.new("Attachment")
			a1.Position = V3(0, (pl.h or 38) * sc, 0)
			a1.Parent = pp
			local function beam(w0, w1, ca, cb, t1, t2)
				local b = Instance.new("Beam")
				b.Attachment0 = a0
				b.Attachment1 = a1
				b.Width0 = w0 * sc
				b.Width1 = w1 * sc
				b.FaceCamera = true
				b.LightEmission = 1
				b.LightInfluence = 0
				b.Segments = 1
				b.Color = ColorSequence.new(ca, cb)
				b.Transparency = NumberSequence.new({ kp(0, t1), kp(0.5, t2), kp(1, 1) })
				b.Parent = pp
				return b
			end
			local w = pl.w or 4
			local b1 = beam(w, w * 0.4, c1, c2, 0.35, 0.72)
			RS(b1, "Color")
			local b2
			if pl.core ~= false then
				b2 = beam(w * 0.32, 0.1, Color3.new(1, 1, 1), c2, 0.1, 0.5)
			end
			pillar = { p = pp, b1 = b1, w = w }
			anim[#anim + 1] = function(t, dt, pos, gy)
				pp.Position = V3(pos.X, gy, pos.Z)
				local k = 1 + 0.12 * sin(t * 2.2)
				b1.Width0 = w * k * sc
				if b2 then b2.Width0 = w * 0.32 * (1 + 0.2 * sin(t * 3.1)) * sc end
			end
		end)

		-- lubang hitam mini berputar (gaya kill effect Black Hole)
		try(function()
			local hs = spec.holes
			if not hs then return end
			local hotC, goldC, orangeC, blueC = Color3.fromRGB(255, 247, 225), Color3.fromRGB(255, 205, 105), Color3.fromRGB(255, 120, 30), Color3.fromRGB(90, 170, 255)
			local items = {}
			for i = 1, hs.n do
				local k = hs.size * sc * (0.75 + 0.5 * ((i * 0.37) % 1))
				local core = U.vsCore(k, fold)
				if not core then
					core = mkPart(V3(k, k, k), Enum.PartType.Ball)
					core.Material, core.Color, core.Transparency, core.Reflectance = Enum.Material.Metal, Color3.fromRGB(4, 4, 8), 0, 0.3
				end
				if i <= 3 then U.vsFx(core, k) end
				local halo = mkPart(V3(k * 1.55, k * 1.55, k * 1.55), Enum.PartType.Ball)
				halo.Material, halo.Color, halo.Transparency = Enum.Material.Neon, blueC, 0.82
				local d1 = mkPart(V3(0.05 * k, k * 3.1, k * 3.1), Enum.PartType.Cylinder)
				d1.Material, d1.Color, d1.Transparency = Enum.Material.Neon, (i % 2 == 0) and goldC or orangeC, 0.35
				local d2 = mkPart(V3(0.04 * k, k * 2.1, k * 2.1), Enum.PartType.Cylinder)
				d2.Material, d2.Color, d2.Transparency = Enum.Material.Neon, hotC, 0.2
				local a0 = Instance.new("Attachment")
				a0.Position = V3(0, k * 0.5, 0)
				a0.Parent = core
				local a1 = Instance.new("Attachment")
				a1.Position = V3(0, -k * 0.5, 0)
				a1.Parent = core
				local tr = Instance.new("Trail")
				tr.Attachment0, tr.Attachment1, tr.Lifetime, tr.LightEmission, tr.FaceCamera = a0, a1, 0.6, 1, true
				tr.Color = ColorSequence.new(goldC, orangeC)
				tr.Transparency = NumberSequence.new({ kp(0, 0.25), kp(1, 1) })
				tr.WidthScale = NumberSequence.new({ kp(0, 1), kp(1, 0) })
				tr.Parent = core
				items[i] = { core = core, halo = halo, d1 = d1, d2 = d2, ph = (i / hs.n) * math.pi * 2, rad = hs.r * (0.8 + 0.4 * ((i * 0.61) % 1)) * sc,
					sp = hs.speed * (0.8 + 0.4 * ((i * 0.43) % 1)) * ((i % 2 == 0) and 1 or -1), tl = ((i % 2 == 0) and 1 or -1) * hs.tilt, hy = ((i * 0.53) % 1 - 0.5) * 1.6 * sc }
			end
			anim[#anim + 1] = function(t, dt, pos)
				local base = V3(pos.X, pos.Y + hs.h * sc * 0.5, pos.Z)
				for _, it in ipairs(items) do
					local ang = t * it.sp + it.ph
					local plane = CFrame.new(base) * CFrame.Angles(it.tl, it.ph, it.tl * 0.6)
					local p = plane:PointToWorldSpace(V3(math.cos(ang) * it.rad, it.hy + math.sin(t * 1.3 + it.ph) * 0.5 * sc, math.sin(ang) * it.rad))
					it.core.CFrame = CFrame.new(p)
					it.halo.CFrame = CFrame.new(p)
					local dcf = CFrame.new(p) * CFrame.Angles(0.35 * math.sin(t * 2 + it.ph), t * 3 + it.ph, 0) * CFrame.Angles(0, 0, math.pi / 2)
					it.d1.CFrame = dcf
					it.d2.CFrame = dcf * CFrame.Angles(0.15, 0, 0)
				end
			end
		end)

		-- one big black hole (Voidstar): original black mesh core + accretion disk + debris being pulled in
		try(function()
			local hl = spec.hole
			if not hl then return end
			local k = hl.size * sc
			local core = U.vsCore(k, fold)
			if not core then
				core = mkPart(V3(k, k, k), Enum.PartType.Ball)
				core.Material, core.Color, core.Transparency, core.Reflectance = Enum.Material.Metal, Color3.fromRGB(2, 2, 5), 0, 0.3
			end
			U.vsFx(core, k, c1)
			local discs = {}
			for i = 1, 3 do
				local dd = mkPart(V3(0.03 * k, k * (2.6 + i * 0.9), k * (2.6 + i * 0.9)), Enum.PartType.Cylinder)
				dd.Material, dd.Transparency = Enum.Material.Neon, 0.35 + i * 0.15
				dd.Color = (i % 2 == 0) and c2 or c1
				R(dd, "Color")
				discs[i] = dd
			end
			local rim = mkPart(V3(0.02 * k, k * 2.5, k * 2.5), Enum.PartType.Cylinder)
			rim.Material, rim.Color, rim.Transparency = Enum.Material.Neon, Color3.new(1, 1, 1), 0.2
			local deb = {}
			for i = 1, (hl.debris or 16) do
				local dp = mkPart(V3(k * 0.12, k * 0.12, k * 0.12), Enum.PartType.Ball)
				dp.Material, dp.Transparency = Enum.Material.Neon, 0.1
				dp.Color = (i % 2 == 0) and c1 or c2
				R(dp, "Color")
				deb[i] = { p = dp, ph = i / (hl.debris or 16), rr = 0.85 + 0.3 * ((i * 0.37) % 1) }
			end
			local tilt = hl.tilt or 0.55
			anim[#anim + 1] = function(t, dt, pos)
				local base = V3(pos.X, pos.Y + (hl.h or 4.2) * sc, pos.Z)
				local frame = CFrame.new(base) * CFrame.Angles(tilt, t * 0.35, 0)
				core.CFrame = frame * CFrame.Angles(0, t * (hl.spin or 2), 0)
				for i, dd in ipairs(discs) do
					dd.CFrame = frame * CFrame.Angles(0, t * (1.4 + i * 0.5) * (i % 2 == 0 and -1 or 1), math.pi / 2)
				end
				rim.CFrame = frame * CFrame.Angles(0, 0, math.pi / 2)
				local R0 = k * 2.1
				for _, d in ipairs(deb) do
					local f = (t * 0.22 + d.ph) % 1 -- 0 = far, 1 = swallowed
					local rad = R0 * d.rr * (1 - f * 0.9)
					local ang = t * (1.2 + f * 5) + d.ph * 6.283
					d.p.CFrame = frame * CFrame.new(math.cos(ang) * rad, math.sin(ang * 2 + d.ph) * 0.12 * rad, math.sin(ang) * rad)
					d.p.Transparency = 0.1 + f * 0.85
				end
			end
		end)

		-- orbit
		try(function()
			local groups = spec.orbit
			if not groups then return end
			if groups.n then groups = { groups } end
			for _, ob in ipairs(groups) do
				local items = {}
				for i = 1, ob.n do
					local shape = ob.shape or "orb"
					local sz = (ob.size or 0.6) * sc
					local p
					if shape == "orb" then
						p = mkPart(V3(sz, sz, sz), Enum.PartType.Ball)
					elseif shape == "shard" then
						p = mkPart(V3(sz * 0.28, sz * 1.3, sz * 0.28))
					elseif shape == "leaf" then
						p = mkPart(V3(sz * 0.9, sz * 0.08, sz * 0.55))
					else
						p = mkPart(V3(sz, sz, sz))
					end
					p.Material = Enum.Material.Neon
					p.Transparency = 0.05
					p.Color = (i % 2 == 0) and c2 or c1
					R(p, "Color")
					if ob.trail then
						local a0 = Instance.new("Attachment")
						a0.Position = V3(0, sz * 0.4, 0)
						a0.Parent = p
						local a1 = Instance.new("Attachment")
						a1.Position = V3(0, -sz * 0.4, 0)
						a1.Parent = p
						local tr = Instance.new("Trail")
						tr.Attachment0 = a0
						tr.Attachment1 = a1
						tr.Lifetime = 0.45
						tr.MinLength = 0.02
						tr.FaceCamera = true
						tr.LightEmission = 1
						tr.LightInfluence = 0
						tr.Color = ColorSequence.new(c1, c2)
						tr.Transparency = NumberSequence.new({ kp(0, 0.2), kp(1, 1) })
						tr.WidthScale = NumberSequence.new({ kp(0, 1), kp(1, 0) })
						tr.Parent = p
						RS(tr, "Color")
					end
					items[i] = { p = p, seed = math.random() * 6.28 }
				end
				anim[#anim + 1] = function(t, dt, pos)
					for i, it in ipairs(items) do
						local ang = t * ob.speed + (i / ob.n) * math.pi * 2
						local radius = ob.r * sc
						if ob.inward then
							local k = (t * 0.18 + i / ob.n) % 1
							radius = radius * (1 - k * 0.88)
							it.p.Transparency = 0.05 + k * 0.6
						end
						local y = (ob.h or 0) * sc + sin(t * 1.7 + it.seed) * (ob.amp or 0) * sc
						local off = V3(cos(ang) * radius, y, sin(ang) * radius)
						if ob.flicker then
							off = off + V3(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 0.18 * sc
							it.p.Transparency = (sin(t * 38 + i * 7) > 0.82) and 0.8 or 0.05
						end
						it.p.CFrame = cfn(pos) * cfa(ob.tilt or 0, ob.yaw or 0, 0) * cfn(off) * cfa(t * 3 + i, t * 2, 0)
					end
				end
			end
		end)

		-- sayap (bulu neon, mengepak pelan; dua sisi di punggung)
		try(function()
			local wg = spec.wings
			if not wg then return end
			local feathers = {}
			for side = -1, 1, 2 do
				for i = 1, wg.n do
					local L = (wg.span or 3) * sc * (0.55 + 0.45 * math.sin(math.pi * (0.25 + 0.75 * (i - 1) / math.max(1, wg.n - 1))))
					local p = mkPart(V3(L, 0.55 * sc, 0.05 * sc))
					p.Material = Enum.Material.Neon
					p.Transparency = 0.12 + 0.05 * (i % 2)
					p.Color = c1:Lerp(c2, (i - 1) / math.max(1, wg.n - 1))
					R(p, "Color")
					feathers[#feathers + 1] = { p = p, side = side, i = i, L = L }
				end
			end
			anim[#anim + 1] = function(t, dt, pos)
				local flap = math.sin(t * 2.2) * 0.22
				local root = hrp.CFrame
				for _, f in ipairs(feathers) do
					local a = (f.i - 1) / math.max(1, wg.n - 1) * 1.3 - 0.35 + flap * 0.4
					local base = root * cfn(f.side * 0.35 * sc, 0.9 * sc, 0.55 * sc) * cfa(0, -f.side * (0.7 + flap), 0)
					f.p.CFrame = base * cfa(0, 0, f.side * a) * cfn(f.side * f.L / 2, 0, 0)
				end
			end
		end)

		-- petir
		local boltSrc
		try(function()
			if not spec.bolts then return end
			local bo = spec.bolts
			local src = Instance.new("Attachment")
			src.Parent = hrp
			junk[#junk + 1] = src
			local bolts = {}
			for i = 1, bo.n do
				local tp = mkPart(V3(0.2, 0.2, 0.2))
				local a1 = Instance.new("Attachment")
				a1.Parent = tp
				local b = Instance.new("Beam")
				b.Attachment0 = src
				b.Attachment1 = a1
				b.Width0 = (bo.w or 0.16) * sc
				b.Width1 = (bo.w or 0.16) * 0.4 * sc
				b.LightEmission = 1
				b.LightInfluence = 0
				b.FaceCamera = true
				b.Segments = 12
				b.Color = ColorSequence.new(c2, c1)
				b.Parent = tp
				RS(b, "Color")
				bolts[i] = { tp = tp, b = b, off = V3(0, 0, 0) }
			end
			local nextRoll = 0
			anim[#anim + 1] = function(t, dt, pos)
				if t > nextRoll then
					nextRoll = t + (bo.rate or 0.09)
					for _, bl in ipairs(bolts) do
						local th = math.random() * 6.28
						local ph = (math.random() - 0.3) * 2
						local rr = (bo.r or 5) * sc * (0.5 + 0.5 * math.random())
						bl.off = V3(cos(th) * rr, ph * rr * 0.7, sin(th) * rr)
						bl.b.CurveSize0 = (math.random() - 0.5) * 3 * sc
						bl.b.CurveSize1 = (math.random() - 0.5) * 3 * sc
						bl.b.Enabled = math.random() > 0.15
					end
				end
				for _, bl in ipairs(bolts) do bl.tp.Position = pos + bl.off end
			end
		end)

		-- pita / trail
		try(function()
			if not spec.trail then return end
			local tr = spec.trail
			local function addTrail(part, p0, p1, life)
				local a0 = Instance.new("Attachment")
				a0.Position = p0
				a0.Parent = part
				local a1 = Instance.new("Attachment")
				a1.Position = p1
				a1.Parent = part
				local t = Instance.new("Trail")
				t.Attachment0 = a0
				t.Attachment1 = a1
				t.Lifetime = life
				t.MinLength = 0.02
				t.FaceCamera = true
				t.LightEmission = 1
				t.LightInfluence = 0
				t.Color = ColorSequence.new(c1, c2)
				t.Transparency = NumberSequence.new({ kp(0, 0.15), kp(1, 1) })
				t.WidthScale = NumberSequence.new({ kp(0, 1), kp(1, 0) })
				t.Parent = part
				junk[#junk + 1] = a0
				junk[#junk + 1] = a1
				junk[#junk + 1] = t
				RS(t, "Color")
			end
			if tr.body then addTrail(hrp, V3(0, 2 * sc, 0), V3(0, -2.4 * sc, 0), tr.life or 0.7) end
			if tr.hands then
				for _, nm in ipairs({ "RightHand", "LeftHand" }) do
					local pt = ch:FindFirstChild(nm)
					if pt then addTrail(pt, V3(0, -0.2, 0.3), V3(0, -0.2, -0.3), 0.55) end
				end
				for _, nm in ipairs({ "Right Arm", "Left Arm" }) do
					local pt = ch:FindFirstChild(nm)
					if pt then addTrail(pt, V3(0, -0.9, 0.35), V3(0, -0.9, -0.35), 0.55) end
				end
			end
		end)

		-- glow badan
		local hl
		try(function()
			if not spec.glow then return end
			hl = Instance.new("Highlight")
			hl.Adornee = ch
			hl.FillColor = c1
			hl.OutlineColor = c2
			hl.FillTransparency = math.max(0.55, (spec.glow.fill or 0.88) - 0.25)
			hl.OutlineTransparency = 0.35
			hl.DepthMode = Enum.HighlightDepthMode.Occluded
			hl.Parent = fold
			R(hl, "FillColor")
			R(hl, "OutlineColor")
			local base = math.max(0.55, (spec.glow.fill or 0.88) - 0.25)
			anim[#anim + 1] = function(t)
				hl.FillTransparency = base + 0.06 * sin(t * 2.4)
				if spec.glitch then
					if math.random() < 0.12 then
						local sw = math.random() > 0.5
						hl.FillColor = sw and c2 or c1
						hl.OutlineColor = sw and c1 or c2
						hl.FillTransparency = 0.55
					end
				end
			end
		end)

		-- disc / matahari / bulan / lubang hitam
		local discPart
		try(function()
			if not spec.disc then return end
			local d = spec.disc
			discPart = mkPart(V3(0.2, 0.2, 0.2))
			__rvT1_2.buildDisc(discPart, d, c1, c2, sc, anim, R)
		end)

		-- === New VFX: gyro ring, helix, ground pulse, intro burst ===
		try(function()
			if not spec.gyro then return end
			local n = spec.gyro
			for k = 1, n do
				local rad = (spec.hole and (3.2 + k * 0.9) or (2.6 + k * 0.55)) * sc
				local segs = 30
				local parts = {}
				for i = 1, segs do
					local p = mkPart(V3(0.16 * sc, 0.16 * sc, rad * 6.28 / segs * 0.9))
					p.Material = Enum.Material.Neon
					p.Color = (i % 2 == 0) and c1 or c2
					p.Transparency = 0.15 + 0.5 * (i / segs)
					R(p, "Color")
					parts[i] = p
				end
				local tiltX = (k * 1.1 + (spec.hole and 0.2 or 0))
				local tiltZ = k * 0.7
				local spd = (spec.hole and 1.4 or 0.9) * (k % 2 == 0 and -1 or 1) * (0.7 + k * 0.2)
				local cy = spec.hole and (spec.disc and spec.disc.off.Y * sc or 5) or (1 * sc)
				anim[#anim + 1] = function(tm, dt, pos)
					local base = cfn(pos.X, pos.Y + (spec.hole and cy - 1 or 0) + (spec.hole and 0 or 0.2), pos.Z) * cfa(tiltX + (spec.hole and 0 or 0.3 * sin(tm * 0.6 + k)), tm * 0.3 * k, tiltZ)
					local ang0 = tm * spd
					for i = 1, segs do
						local a = ang0 + (i / segs) * 6.2832
						local lp = V3(cos(a) * rad, 0, sin(a) * rad)
						local tg = V3(-sin(a), 0, cos(a))
						parts[i].CFrame = base * CFrame.lookAt(lp, lp + tg)
					end
				end
			end
		end)
		try(function()
			if not spec.helix then return end
			local strands = spec.helix
			local per = 12
			for s = 1, strands do
				local parts = {}
				for i = 1, per do
					local p = mkPart(V3(0.3 * sc, 0.3 * sc, 0.3 * sc), Enum.PartType.Ball)
					p.Material = Enum.Material.Neon
					p.Color = (s % 2 == 1) and c1 or c2
					R(p, "Color")
					parts[i] = p
				end
				local off = (s - 1) / strands * 6.2832
				anim[#anim + 1] = function(tm, dt, pos, gyy)
					for i = 1, per do
						local f = ((i / per) + tm * 0.22) % 1
						local a = off + f * 12.566 + tm * 1.6
						local r = (1.9 + 0.5 * sin(f * 6.28 + tm)) * sc
						parts[i].Position = V3(pos.X + cos(a) * r, gyy + f * (headY - feetY + 2.5 * sc), pos.Z + sin(a) * r)
						parts[i].Transparency = 0.1 + 0.85 * (f ^ 3)
						local z = 0.34 * sc * (1 - f * 0.7)
						parts[i].Size = V3(z, z, z)
					end
				end
			end
		end)
		try(function()
			local pulses = {}
			for i = 1, 2 do
				local p = mkPart(V3(0.12, 1, 1), Enum.PartType.Cylinder)
				p.Material = Enum.Material.Neon
				p.Color = (i == 1) and c1 or c2
				R(p, "Color")
				pulses[i] = p
			end
			local PERIOD = 2.8
			anim[#anim + 1] = function(tm, dt, pos, gyy)
				for i = 1, 2 do
					local f = ((tm / PERIOD) + (i - 1) * 0.5) % 1
					local d = (2 + f * 15) * sc
					pulses[i].Size = V3(0.12, d, d)
					pulses[i].Transparency = 0.45 + 0.55 * f
					pulses[i].CFrame = cfn(pos.X, gyy + 0.08, pos.Z) * cfa(0, 0, 1.5708)
				end
			end
		end)
		-- burst intro
		try(function()
			for _, v in pairs(vols) do
				for _, pe in ipairs(v.p:GetChildren()) do
					if pe:IsA("ParticleEmitter") then pcall(function() pe:Emit(35) end) end
				end
			end
			local sw = mkPart(V3(0.3, 1, 1), Enum.PartType.Cylinder)
			sw.Material = Enum.Material.Neon
			sw.Color = c2
			local p0 = hrp.Position
			task.spawn(function()
				local t1 = os.clock()
				while sw.Parent and os.clock() - t1 < 0.9 do
					local f = (os.clock() - t1) / 0.9
					local d = (1 + f * 30) * sc
					sw.Size = V3(0.3, d, d)
					sw.Transparency = 0.2 + 0.8 * f
					sw.CFrame = cfn(hrp.Position.X, hrp.Position.Y + feetY + 0.1, hrp.Position.Z) * cfa(0, 0, 1.5708)
					task.wait()
				end
				pcall(function() sw:Destroy() end)
			end)
		end)

		-- === SFX ===
		try(function()
			if not (spec.sfx and U.auraSfxOn and plr == player) then return end
			local function snd(id, vol, pitch, loop)
				local s = Instance.new("Sound")
				s.SoundId = "rbxassetid://" .. id
				s.Volume = vol
				s.PlaybackSpeed = pitch
				s.Looped = loop
				s.RollOffMaxDistance = 90
				s.Parent = hrp
				junk[#junk + 1] = s
				return s
			end
			local st = snd(spec.sfx[1], 0.55, 1, false)
			st:Play()
			task.delay(1.2, function()
				if fold.Parent and S.auraStyle == styleKey then
					local lp = snd(spec.sfx[2], 0, spec.sfx[4], true)
					lp:Play()
					pcall(function() TweenService:Create(lp, TweenInfo.new(1.5), { Volume = spec.sfx[3] }):Play() end)
				end
			end)
		end)

		-- extra SFX: theme thud when the aura turns on + random chimes while the aura is used
		try(function()
			if not (U.auraSfxOn and plr == player) then return end
			local layer = ({ SFX.golden, SFX.wind, SFX.thunder, SFX.wind, SFX.bhimpact, SFX.golden })[spec.rar] or SFX.wind
			local function one(id, vol, pitch)
				local s2 = Instance.new("Sound")
				s2.SoundId, s2.Volume, s2.PlaybackSpeed, s2.RollOffMaxDistance = id, vol, pitch, 90
				s2.Parent = hrp
				s2.Ended:Connect(function() pcall(function() s2:Destroy() end) end)
				s2:Play()
				task.delay(9, function() pcall(function() s2:Destroy() end) end)
			end
			one(layer, 0.45, 1)
			task.spawn(function()
				while fold.Parent and S.auraStyle == styleKey and U.auraSfxOn and alive() do
					task.wait(4 + math.random() * 4)
					if not (fold.Parent and S.auraStyle == styleKey and U.auraSfxOn) then break end
					one(spec.sfx and ("rbxassetid://" .. spec.sfx[1]) or layer, 0.16, 0.75 + math.random() * 0.6)
				end
			end)
		end)

		-- name tag ala Sol's RNG
		local tagPart, tagGrad
		try(function()
			tagPart = mkPart(V3(0.2, 0.2, 0.2))
			local bb = Instance.new("BillboardGui")
			bb.Adornee = tagPart
			bb.Size = UDim2.fromOffset(260, 54)
			bb.AlwaysOnTop = false
			bb.MaxDistance = 140
			bb.LightInfluence = 0
			bb.Parent = tagPart
			local l1 = Instance.new("TextLabel")
			l1.Size = UDim2.new(1, 0, 0, 30)
			l1.BackgroundTransparency = 1
			l1.Text = spec.name
			l1.TextColor3 = Color3.new(1, 1, 1)
			l1.Font = Enum.Font.GothamBlack
			l1.TextSize = 24
			l1.TextStrokeTransparency = 0.45
			l1.TextStrokeColor3 = Color3.new(0, 0, 0)
			l1.Parent = bb
			tagGrad = Instance.new("UIGradient")
			tagGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, rar.col),
				ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
				ColorSequenceKeypoint.new(1, rar.col2),
			})
			tagGrad.Parent = l1
			local l2 = Instance.new("TextLabel")
			l2.Position = UDim2.fromOffset(0, 30)
			l2.Size = UDim2.new(1, 0, 0, 18)
			l2.BackgroundTransparency = 1
			l2.Text = rar.name:upper()
			l2.TextColor3 = rar.col
			l2.Font = Enum.Font.GothamBold
			l2.TextSize = 13
			l2.TextStrokeTransparency = 0.5
			l2.Parent = bb
		end)

		-- loop utama
		-- preview only: a ViewportFrame cannot draw particles / beams, so part versions of them are animated instead
		try(function()
			if not S.preview then return end
			local rnd = math.random
			local VOLP = {
				body = function(pos) return pos + V3((rnd() - 0.5) * 3, (rnd() - 0.5) * 5, (rnd() - 0.5) * 3) * sc end,
				ground = function(pos, gy) return V3(pos.X + (rnd() - 0.5) * 7 * sc, gy + 0.1, pos.Z + (rnd() - 0.5) * 7 * sc) end,
				head = function(pos) return pos + V3((rnd() - 0.5) * 2, headY + 0.5, (rnd() - 0.5) * 2) end,
				wide = function(pos) return pos + V3((rnd() - 0.5) * 10 * sc, 1 + (rnd() - 0.5) * 8 * sc, (rnd() - 0.5) * 10 * sc) end,
				sky = function(pos) return pos + V3((rnd() - 0.5) * 9 * sc, headY + 4, (rnd() - 0.5) * 9 * sc) end,
			}
			local motes, budget = {}, 90
			for _, e in ipairs(spec.em or {}) do
				local L = ((e.life and e.life[1] or 1) + (e.life and e.life[2] or 1.6)) / 2
				local n = math.min(budget, clamp(math.floor((e.rate or 10) * L * 0.5), 3, 26))
				budget = budget - n
				local cs = e.c or { c1, c2 }
				local big = (e.tex == "smoke") or (e.size and e.size[2] and e.size[2] > 1.2)
				for _ = 1, n do
					local p = mkPart(V3(0.4, 0.4, 0.4), Enum.PartType.Ball)
					p.Material = Enum.Material.Neon
					motes[#motes + 1] = { p = p, e = e, L = L, age = 0, ca = cs[1], cb = cs[2] or cs[1], big = big, v = V3(0, 0, 0), pos = V3(0, 0, 0), fresh = true }
				end
			end
			anim[#anim + 1] = function(t, dt, pos, gy)
				for _, m in ipairs(motes) do
					local e = m.e
					m.age = m.age + dt
					if m.fresh or m.age > m.L then
						local first = m.fresh
						m.fresh = nil
						m.age = first and rnd() * m.L or 0
						m.pos = (VOLP[e.vol or "body"] or VOLP.body)(pos, gy)
						local sp = e.speed and (e.speed[1] + (e.speed[2] - e.speed[1]) * rnd()) or 1
						local d = V3(rnd() - 0.5, rnd() - 0.2, rnd() - 0.5)
						m.v = (d.Magnitude > 0.01 and d.Unit or V3(0, 1, 0)) * sp * 0.6 * sc
					end
					if e.accel then m.v = m.v + e.accel * dt end
					m.pos = m.pos + m.v * dt
					local f = clamp(m.age / m.L, 0, 1)
					local s0 = e.size and e.size[1] or 0.5
					local s1 = e.size and e.size[2] or s0
					local sz = clamp((s0 + (s1 - s0) * f) * sc * (m.big and 0.7 or 0.45), 0.1, 2.4)
					m.p.Size = V3(sz, sz, sz)
					m.p.Position = m.pos
					m.p.Color = m.ca:Lerp(m.cb, f)
					m.p.Transparency = clamp((m.big and 0.6 or 0.12) + 0.88 * f * f, 0, 1)
				end
			end
			if spec.bolts then
				local bo = spec.bolts
				local lines = {}
				for i = 1, math.min(bo.n or 3, 6) do
					local segs = {}
					for k = 1, 4 do
						local p = mkPart(V3(0.1 * sc, 0.1 * sc, 1))
						p.Material = Enum.Material.Neon
						p.Color = (i % 2 == 0) and c1 or c2
						segs[k] = p
					end
					lines[i] = { segs = segs, off = V3(0, 0, 0), j = { V3(0, 0, 0), V3(0, 0, 0), V3(0, 0, 0) }, on = false }
				end
				local nxt = -1
				anim[#anim + 1] = function(t, dt, pos)
					if t > nxt then
						nxt = t + (bo.rate or 0.09) * 2
						for _, ln in ipairs(lines) do
							local th, ph = rnd() * 6.28, (rnd() - 0.3) * 2
							local rr = (bo.r or 5) * sc * (0.5 + 0.5 * rnd())
							ln.off = V3(cos(th) * rr, ph * rr * 0.7, sin(th) * rr)
							for k = 1, 3 do ln.j[k] = V3(rnd() - 0.5, rnd() - 0.5, rnd() - 0.5) * 1.6 * sc end
							ln.on = rnd() > 0.15
						end
					end
					for _, ln in ipairs(lines) do
						local pts = { pos, pos + ln.off * 0.25 + ln.j[1], pos + ln.off * 0.5 + ln.j[2], pos + ln.off * 0.75 + ln.j[3], pos + ln.off }
						for k = 1, 4 do
							local a, b = pts[k], pts[k + 1]
							local len = (b - a).Magnitude
							local sg = ln.segs[k]
							if ln.on and len > 0.05 then
								sg.Size = V3(0.1 * sc, 0.1 * sc, len)
								sg.CFrame = CFrame.lookAt((a + b) / 2, b)
								sg.Transparency = 0.05
							else
								sg.Transparency = 1
							end
						end
					end
				end
			end
			if spec.pillar then
				local pl = spec.pillar
				local h, w = math.min((pl.h or 38) * sc * 0.5, 22 * sc), (pl.w or 4) * sc * 0.2
				local col = mkPart(V3(w, h, w))
				col.Material, col.Color = Enum.Material.Neon, c1
				local core = mkPart(V3(w * 0.4, h, w * 0.4))
				core.Material, core.Color = Enum.Material.Neon, Color3.new(1, 1, 1)
				anim[#anim + 1] = function(t, dt, pos, gy)
					col.Position = V3(pos.X, gy + h / 2, pos.Z)
					core.Position = col.Position
					col.Transparency = 0.8 + 0.06 * sin(t * 2.2)
					core.Transparency = 0.55 + 0.1 * sin(t * 3.1)
				end
			end
		end)

		local t0 = os.clock()
		local gy = hrp.Position.Y + feetY
		local gyT = gy
		local lastRay, lastHue = -1, 0
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		rp.FilterDescendantsInstances = { ch, fold }
		local conn
		conn = RunService.RenderStepped:Connect(function(dt)
			if not fold.Parent or not hrp.Parent or S.auraStyle ~= styleKey then
				pcall(function() conn:Disconnect() end)
				return
			end
			local ok, err = pcall(function()
				local t = os.clock() - t0
				local pos = hrp.Position
				if t - lastRay > 0.07 then
					lastRay = t
					-- light under the feet follows the character: only sticks to the floor if the floor is right under the feet; in the air / at a platform edge it doesn't drop to a far floor
					local r = (hum.FloorMaterial ~= Enum.Material.Air) and workspace:Raycast(pos, V3(0, -(-feetY + 1.2), 0), rp) or nil
					gyT = r and (r.Position.Y + 0.06) or (pos.Y + feetY)
				end
				gy = gy + (gyT - gy) * clamp(dt * 16, 0, 1)
				for i = 1, #anim do anim[i](t, dt, pos, gy) end
				for _, v in pairs(vols) do v.p.Position = v.f(pos, gy) end
				if ringPart then ringPart.CFrame = cfn(pos.X, gy + 0.05, pos.Z) * cfa(0, t * ringSpin, 0) end
				for _, h in ipairs(halos) do
					h.p.CFrame = cfn(pos + V3(0, headY + (0.7 + (h.i - 1) * 0.25 + 0.06 * sin(t * 2 + h.i)) * sc, 0)) * cfa(0.12 * sin(t + h.i), t * (0.5 + h.i * 0.3), 0)
				end
				if discPart then
					local d = spec.disc
					if d.abs then
						discPart.Position = pos + V3(d.off.X, d.off.Y * sc + sin(t * 1.5) * 0.2, d.off.Z)
					else
						discPart.Position = hrp.CFrame:PointToWorldSpace(d.off * sc)
					end
				end
				if tagPart then tagPart.Position = pos + V3(0, headY + 3.2 * sc + sin(t * 1.6) * 0.15, 0) end
				if tagGrad then tagGrad.Offset = Vector2.new(((t * 0.35) % 2) - 1, 0) end
				if spec.hue and t - lastHue > 0.05 then
					lastHue = t
					local h = spec.hue
					for _, rc in ipairs(recs) do
						local function hv(o)
							if h.full then return (t * 0.12 + o) % 1 end
							return h.a + (h.b - h.a) * (0.5 + 0.5 * sin(t * 0.6 + o * 6.28))
						end
						if rc.o.Parent then
							if rc.seq then
								rc.o[rc.p] = ColorSequence.new(Color3.fromHSV(hv(rc.off), 0.75, 1), Color3.fromHSV(hv(rc.off + 0.15), 0.5, 1))
							else
								rc.o[rc.p] = Color3.fromHSV(hv(rc.off), 0.75, 1)
							end
						end
					end
				end
			end)
			if not ok then
				pcall(function() conn:Disconnect() end)
				warn("[aura] " .. tostring(err))
				if U.note then U.note("Aura error: " .. tostring(err):sub(1, 60)) end
			end
		end)
		S._auraConn = conn
		if S == ccat and ccat.onChange then pcall(ccat.onChange) end
	end
	function U.ccatSetAura(k) setAuraFor(ccat, player, k) end
	U.auraFor, U.auraStopFor = setAuraFor, stopAuraFor

	task.spawn(function()
		player.CharacterAdded:Connect(function()
			task.wait(0.9)
			local snap = {}
			for k, v in pairs(ccat.on) do snap[k] = v end
			for k, v in pairs(snap) do pcall(U.ccatEquip, v.id, k, v.name) end
			if ccat.auraStyle then
				local a = ccat.auraStyle
				ccat.auraStyle = nil
				U.ccatSetAura(a)
			end
			if ccat.onChange then pcall(ccat.onChange) end
		end)
	end)

	-- ========== UI CATALOG ==========
	end -- do (client catalog v2)

	function U.avatarItems(uid)
		local req = httpReq()
		if not req then return nil, "executor has no request()" end
		local ok, res = pcall(req, { Url = "https://avatar.roblox.com/v1/users/" .. uid .. "/avatar", Method = "GET" })
		local d = ok and type(res) == "table" and type(res.Body) == "string" and jdecode(res.Body)
		if type(d) ~= "table" or type(d.assets) ~= "table" then return nil, "failed to read avatar (private profile / API blocked)" end
		local out = {}
		for _, a in ipairs(d.assets) do
			out[#out + 1] = { id = a.id, name = a.name or "?", kind = a.assetType and a.assetType.name or "?" }
		end
		return out
	end
	function U.itemWear(id)
		local hum = myHum()
		if not hum then return false, "character not found yet" end
		local ok, m = pcall(function() return game:GetService("InsertService"):LoadAsset(id) end)
		if not ok or not m then return false, "failed to load item (executor doesn't support LoadAsset?)" end
		local worn = false
		for _, c in ipairs(m:GetChildren()) do
			if c:IsA("Accessory") then
				pcall(function() hum:AddAccessory(c) end)
				worn = true
			elseif c:IsA("Shirt") or c:IsA("Pants") or c:IsA("ShirtGraphic") then
				local ch = hum.Parent
				for _, o in ipairs(ch:GetChildren()) do
					if o.ClassName == c.ClassName then o:Destroy() end
				end
				c.Parent = ch
				worn = true
			end
		end
		pcall(function() m:Destroy() end)
		return worn, worn and nil or "this item type can't be equipped locally"
	end
	-- buy: show the Roblox purchase prompt (you confirm each item)
	function U.itemBuy(id)
		local MS = game:GetService("MarketplaceService")
		local ok, owned = pcall(function() return MS:PlayerOwnsAsset(player, id) end)
		if ok and owned then return "owned" end
		local ok2, info = pcall(function() return MS:GetProductInfo(id, Enum.InfoType.Asset) end)
		if ok2 and info and info.IsForSale == false then return "notforsale" end
		local done, bought = false, false
		local c = MS.PromptPurchaseFinished:Connect(function(pl, aid, isBought)
			if pl == player and aid == id then done, bought = true, isBought end
		end)
		pcall(function() MS:PromptPurchase(player, id) end)
		local t = os.clock()
		while not done and os.clock() - t < 90 do task.wait(0.3) end
		c:Disconnect()
		return bought and "bought" or "skipped"
	end

	-- remote spy ringan (butuh hookmetamethod)
	local spyLog, spyOn, spyHooked = {}, false, false
	function U.spyToggle(on)
		spyOn = on
		if on and not spyHooked then
			if not (hookmetamethod and getnamecallmethod) then
				spyOn = false
				return false
			end
			spyHooked = true
			local old
			local wrap = newcclosure or function(f) return f end
			old = hookmetamethod(game, "__namecall", wrap(function(self, ...)
				local m = getnamecallmethod()
				if spyOn and (m == "FireServer" or m == "InvokeServer") then
					local a = { ... }
					pcall(function()
						local parts = {}
						for i = 1, math.min(#a, 4) do
							parts[i] = (type(a[i]) == "string") and ('"' .. a[i]:sub(1, 30) .. '"') or tostring(a[i])
						end
						spyLog[#spyLog + 1] = os.date("%H:%M:%S") .. "  " .. tostring(self.Name) .. ":" .. m .. "(" .. table.concat(parts, ", ") .. ")"
						if #spyLog > 80 then table.remove(spyLog, 1) end
					end)
				end
				return old(self, ...)
			end))
		end
		return true
	end
	function U.spyLines() return spyLog end
	function U.spyOn() return spyOn end

	-- ---------- init & cleanup ----------
	function U.init()
		if killed then return end
		U.setAfk(state.afk)
		if state.perf > 0 then
			state.shader = false
			U.setPerf(state.perf)
		elseif state.shader then
			U.setShader(true)
		end
		U.light()
		U.ctpRefresh()
		if state.fly then U.setFly(true) end
		if state.noclip then U.setNoclip(true) end
		if state.infJump then U.setInfJump(true) end
		if state.thirdPerson then U.setThirdPerson(true) end
		if state.esp then U.setEsp(true) end
		if player.Character and wpData().spawn ~= 0 then applySpawn(player.Character) end
		U.hopArrive()
		pcall(U.autoApply)
		task.delay(4, function() if U.cfgOffer then U.cfgOffer() end end)
		local ge = getgenv and getgenv()
		if ge and ge.aucb20ce54 then
			ge.aucb20ce54 = nil
			task.delay(2.5, function()
				if killed then return end
				U.prompt("Auto Execute", "Script is running automatically. Turn off auto execute?", function()
					state.autoExec = false
					saveSoon()
					pcall(U.autoApply)
					U.quiet("Auto execute turned off.")
				end, nil, 10)
			end)
		end
	end
	-- ---------- search history / saved players / watchlist ----------
	local function listOf(k) if type(state[k]) ~= "table" then state[k] = {} end return state[k] end
	-- local note: the last game a player was SEEN playing (filled every time a player is read as playing)
	function U.seenRecord(r)
		if type(r) ~= "table" or r.status ~= "ingame" or not r.uid then return end
		local g = r.game or r.where
		local p = tonumber(r.place)
		if not (g or p) then return end
		if type(state.lookSeen) ~= "table" then state.lookSeen = {} end
		local key, now = tostring(r.uid), os.time()
		local cur = state.lookSeen[key]
		if cur and cur.g == (g and tostring(g):sub(1, 80)) and cur.p == p and now - (cur.t or 0) < 120 then return end
		state.lookSeen[key] = { g = g and tostring(g):sub(1, 80) or (cur and cur.g), p = p or (cur and cur.p), t = now }
		local n, oldK, oldT = 0, nil, math.huge
		for k, v in pairs(state.lookSeen) do
			n = n + 1
			if (v.t or 0) < oldT then oldK, oldT = k, v.t or 0 end
		end
		if n > 200 and oldK then state.lookSeen[oldK] = nil end
		saveSoon()
	end
	function U.histAdd(uid, name, display)
		uid = tonumber(uid)
		if not uid then return end
		local h = listOf("lookHist")
		for i = #h, 1, -1 do if tonumber(h[i].uid) == uid then table.remove(h, i) end end
		table.insert(h, 1, { uid = uid, name = name, display = display, t = os.time() })
		while #h > 15 do table.remove(h) end
		saveSoon()
	end
	function U.histClear() state.lookHist = {} saveSoon() end
	function U.savedHas(uid)
		for _, s in ipairs(listOf("lookSaved")) do if tonumber(s.uid) == tonumber(uid) then return true end end
		return false
	end
	function U.savedToggle(uid, name, display)
		local l = listOf("lookSaved")
		for i = #l, 1, -1 do if tonumber(l[i].uid) == tonumber(uid) then table.remove(l, i) saveSoon() return false end end
		table.insert(l, { uid = tonumber(uid), name = name, display = display, t = os.time() })
		saveSoon()
		return true
	end
	-- watchlist: notification when a saved player joins this server / is online in the script
	task.spawn(function()
		local seenSrv, seenDb, tick = {}, {}, 0
		while alive() and not killed do
			task.wait(6)
			if state.watch ~= false and #listOf("lookSaved") > 0 then
				for _, s in ipairs(state.lookSaved) do
					local uid = tonumber(s.uid)
					local inSrv = uid and Players:GetPlayerByUserId(uid) ~= nil
					if inSrv and not seenSrv[uid] then U.note("{i:star} " .. tostring(s.display or s.name) .. " joined this server") end
					seenSrv[uid] = inSrv
				end
				tick = tick + 1
				if tick % 5 == 0 and PURL then
					local all = U.presenceAll()
					if all then
						local now = {}
						for _, it in ipairs(all) do if U.serverNow() - it.t < 30000 then now[tonumber(it.uid) or 0] = it end end
						for _, s in ipairs(state.lookSaved) do
							local uid = tonumber(s.uid)
							if uid and now[uid] and not seenDb[uid] then U.note("{i:star} " .. tostring(s.display or s.name) .. " online (using the script)" .. (now[uid].g and (" - " .. tostring(now[uid].g)) or "")) end
							seenDb[uid] = now[uid] ~= nil
						end
					end
				end
			end
		end
	end)
	-- ---------- utilitas cepat (kamera, gravitasi, respawn, chat log, radar) ----------
	U.chatLog = {}
	local baseFov, baseGrav, baseZoom = nil, nil, nil
	function U.cam() return workspace.CurrentCamera end
	function U.setFov(v)
		local c = U.cam()
		if not c then return end
		baseFov = baseFov or c.FieldOfView
		state.fov = math.clamp(v, 30, 120)
		c.FieldOfView = state.fov
		saveSoon()
	end
	function U.resetFov() local c = U.cam() if c then c.FieldOfView = baseFov or 70 end state.fov = nil saveSoon() end
	function U.zoomFree(on)
		baseZoom = baseZoom or player.CameraMaxZoomDistance
		state.zoomFree = on and true or false
		pcall(function() player.CameraMaxZoomDistance = on and 10000 or (baseZoom or 128) end)
		saveSoon()
	end
	function U.setGrav(v)
		baseGrav = baseGrav or workspace.Gravity
		state.grav = math.clamp(v, 0, 400)
		workspace.Gravity = state.grav
		saveSoon()
	end
	function U.resetGrav() workspace.Gravity = baseGrav or 196.2 state.grav = nil saveSoon() end
	function U.respawnHere()
		local ch = player.Character
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		if not hrp then return false end
		local cf = hrp.CFrame
		local conn
		conn = player.CharacterAdded:Connect(function(nc)
			conn:Disconnect()
			local r = nc:WaitForChild("HumanoidRootPart", 5)
			if r then task.wait(0.15) r.CFrame = cf end
		end)
		local hum = ch:FindFirstChildOfClass("Humanoid")
		if hum then hum.Health = 0 end
		return true
	end
	function U.radar()
		local out = {}
		local me = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if not me then return out end
		for _, pl in ipairs(Players:GetPlayers()) do
			local r = pl ~= player and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
			if r then
				local d = r.Position - me.Position
				local look = me.CFrame.LookVector
				local ang = math.deg(math.atan2(d.X * look.Z - d.Z * look.X, d.X * look.X + d.Z * look.Z))
				out[#out + 1] = { pl = pl, dist = d.Magnitude, ang = ang }
			end
		end
		table.sort(out, function(a, b) return a.dist < b.dist end)
		return out
	end
	function U.arrow(a)
		a = (a + 360) % 360
		local arrows = { "\u{2191}", "\u{2197}", "\u{2192}", "\u{2198}", "\u{2193}", "\u{2199}", "\u{2190}", "\u{2196}" }
		return arrows[math.floor((a + 22.5) / 45) % 8 + 1]
	end
	local function logChat(pl, msg)
		table.insert(U.chatLog, os.date("%H:%M", os.time()) .. " " .. pl.DisplayName .. ": " .. tostring(msg))
		while #U.chatLog > 80 do table.remove(U.chatLog, 1) end
	end
	local function hookChat(pl) pcall(function() pl.Chatted:Connect(function(m) logChat(pl, m) end) end) end
	for _, pl in ipairs(Players:GetPlayers()) do hookChat(pl) end
	Players.PlayerAdded:Connect(function(pl)
		hookChat(pl)
		if state.joinNote then U.toast("Player joined", pl.DisplayName, "info") end
	end)
	Players.PlayerRemoving:Connect(function(pl) if state.joinNote then U.toast("Player left", pl.DisplayName, "info") end end)
	task.defer(function()
		if state.fov then pcall(U.setFov, state.fov) end
		if state.grav then pcall(U.setGrav, state.grav) end
		if state.zoomFree then pcall(U.zoomFree, true) end
	end)
	function U.cleanup()
		killed = true
		pcall(function() if baseFov then U.cam().FieldOfView = baseFov end if baseGrav then workspace.Gravity = baseGrav end if baseZoom then player.CameraMaxZoomDistance = baseZoom end end)
		pcall(clearShader)
		pcall(function() if perfConn then perfConn:Disconnect() end end)
		pcall(function() if afkConn then afkConn:Disconnect() end end)
		pcall(perfRestore, true)
		pcall(reapply)
		pcall(dropTool)
		pcall(flyStop)
		pcall(function() if ncConn then ncConn:Disconnect() end if jumpConn then jumpConn:Disconnect() end end)
		pcall(espClear)
		pcall(function() if U.ccatUnequipAll then U.ccatUnequipAll() end end)
		pcall(function() for pl in pairs(hlSel) do hlSel[pl] = nil end for pl in pairs(hlObj) do hlClearOne(pl) end end)
		pcall(function() if toastGui then toastGui:Destroy() end end)
		pcall(function() if promptGui then promptGui:Destroy() end end)
	end
end
U.boot()

-- Chiaro UI library
__rvT1_1.ChiaroLib = (function()
-- Chiaro UI library v2.5.3  |  usage: local Chiaro = loadstring(game:HttpGet(...))()  or paste inline
--[[ Chiaro UI library — core: services, Maid, Signal, themes, widget factory, icons ]]
local C = {}
C.Version = "2.5.3"

local function svc(n)
	local ok, s = pcall(game.GetService, game, n)
	if ok then
		return s
	end
	return nil
end

local S = {
	Players = svc("Players"),
	Run = svc("RunService"),
	UIS = svc("UserInputService"),
	Tween = svc("TweenService"),
	Http = svc("HttpService"),
	Stats = svc("Stats"),
	Market = svc("MarketplaceService"),
	Teleport = svc("TeleportService"),
	CoreGui = svc("CoreGui"),
}
C.S = S

function C.genv()
	local ok, e = pcall(function()
		return getgenv()
	end)
	if ok and type(e) == "table" then
		return e
	end
	return shared
end

local function clamp(x, a, b)
	if x < a then
		return a
	elseif x > b then
		return b
	end
	return x
end
C.clamp = clamp

function C.round(x, step)
	step = step or 1
	return math.floor(x / step + 0.5) * step
end

function C.fmtTime(sec)
	sec = math.max(0, math.floor(sec or 0))
	local h = math.floor(sec / 3600)
	local m = math.floor((sec % 3600) / 60)
	local s = sec % 60
	if h > 0 then
		return string.format("%d:%02d:%02d", h, m, s)
	end
	return string.format("%02d:%02d", m, s)
end

C.touch = false
do
	local ok, t = pcall(function()
		return S.UIS.TouchEnabled and not S.UIS.KeyboardEnabled
	end)
	C.touch = ok and t or false
end

---------------------------------------------------------------- Maid / Signal
local Maid = {}
Maid.__index = Maid
function Maid.new()
	return setmetatable({ t = {} }, Maid)
end
function Maid:Add(x)
	self.t[#self.t + 1] = x
	return x
end
function Maid:Clean()
	local t = self.t
	self.t = {}
	for i = #t, 1, -1 do
		local x = t[i]
		local ty = typeof(x)
		if ty == "RBXScriptConnection" then
			pcall(x.Disconnect, x)
		elseif ty == "Instance" then
			pcall(x.Destroy, x)
		elseif type(x) == "function" then
			pcall(x)
		elseif type(x) == "table" then
			if x.Disconnect then
				pcall(x.Disconnect, x)
			elseif x.Destroy then
				pcall(x.Destroy, x)
			end
		end
	end
end
C.Maid = Maid

local Signal = {}
Signal.__index = Signal
function Signal.new()
	return setmetatable({ h = {} }, Signal)
end
function Signal:Connect(fn)
	local h = self.h
	local e = { fn = fn }
	h[#h + 1] = e
	return {
		Disconnect = function()
			e.dead = true
			for i = #h, 1, -1 do
				if h[i] == e then
					table.remove(h, i)
					break
				end
			end
		end,
	}
end
function Signal:Fire(...)
	local snap = table.clone(self.h)
	for _, e in ipairs(snap) do
		if not e.dead then
			local ok, err = pcall(e.fn, ...)
			if not ok then
				warn("[Chiaro] callback error: " .. tostring(err))
			end
		end
	end
end
C.Signal = Signal

---------------------------------------------------------------- Themes
local rgb = Color3.fromRGB
local function T(o)
	return o
end

C.Themes = {
	Monochrome = T({
		isLight = false,
		bg1 = rgb(27, 27, 30), bg2 = rgb(12, 12, 14), bg3 = rgb(4, 4, 5),
		side = rgb(9, 9, 10),
		card1 = rgb(30, 30, 33), card2 = rgb(17, 17, 19),
		surface = rgb(10, 10, 11), surface2 = rgb(26, 26, 29), surface3 = rgb(42, 42, 46),
		line = rgb(255, 255, 255),
		text = rgb(245, 245, 247), muted = rgb(160, 160, 167), dim = rgb(98, 98, 105),
		acc1 = rgb(255, 255, 255), acc2 = rgb(170, 170, 178), onAcc = rgb(10, 10, 11),
		good = rgb(143, 227, 176), warn = rgb(242, 200, 121), bad = rgb(242, 139, 130),
		s1 = rgb(255, 255, 255), s2 = rgb(142, 182, 235), s3 = rgb(196, 170, 235),
		rim = rgb(255, 255, 255), rimT1 = 0.55, rimT2 = 0.88, rimT3 = 0.94, rimT4 = 0.72,
		cardT = 0.12, sheenT = 0.9, lineT = 0.9,
	}),
	Bone = T({
		isLight = true,
		bg1 = rgb(252, 251, 248), bg2 = rgb(242, 240, 235), bg3 = rgb(231, 228, 221),
		side = rgb(236, 233, 227),
		card1 = rgb(255, 255, 255), card2 = rgb(247, 245, 241),
		surface = rgb(233, 230, 224), surface2 = rgb(244, 242, 237), surface3 = rgb(222, 219, 212),
		line = rgb(0, 0, 0),
		text = rgb(23, 23, 25), muted = rgb(100, 100, 106), dim = rgb(156, 155, 152),
		acc1 = rgb(18, 18, 20), acc2 = rgb(78, 78, 84), onAcc = rgb(250, 250, 248),
		good = rgb(34, 140, 84), warn = rgb(176, 120, 16), bad = rgb(196, 62, 52),
		s1 = rgb(20, 20, 22), s2 = rgb(52, 108, 196), s3 = rgb(128, 84, 196),
		rim = rgb(0, 0, 0), rimT1 = 0.7, rimT2 = 0.92, rimT3 = 0.96, rimT4 = 0.82,
		cardT = 0.0, sheenT = 0.6, lineT = 0.92,
	}),
	Graphite = T({
		isLight = false,
		bg1 = rgb(35, 40, 52), bg2 = rgb(20, 24, 32), bg3 = rgb(10, 12, 17),
		side = rgb(14, 17, 23),
		card1 = rgb(38, 44, 58), card2 = rgb(24, 28, 38),
		surface = rgb(14, 17, 24), surface2 = rgb(32, 37, 50), surface3 = rgb(48, 55, 72),
		line = rgb(214, 226, 255),
		text = rgb(236, 241, 252), muted = rgb(150, 160, 182), dim = rgb(92, 101, 122),
		acc1 = rgb(226, 235, 255), acc2 = rgb(140, 158, 200), onAcc = rgb(12, 15, 22),
		good = rgb(130, 224, 178), warn = rgb(240, 199, 125), bad = rgb(244, 140, 140),
		s1 = rgb(226, 235, 255), s2 = rgb(108, 214, 196), s3 = rgb(250, 190, 130),
		rim = rgb(214, 226, 255), rimT1 = 0.5, rimT2 = 0.86, rimT3 = 0.93, rimT4 = 0.7,
		cardT = 0.12, sheenT = 0.88, lineT = 0.88,
	}),
	Ember = T({
		isLight = false,
		bg1 = rgb(40, 29, 24), bg2 = rgb(21, 15, 13), bg3 = rgb(9, 6, 5),
		side = rgb(14, 10, 9),
		card1 = rgb(46, 33, 27), card2 = rgb(28, 20, 17),
		surface = rgb(14, 10, 9), surface2 = rgb(37, 27, 22), surface3 = rgb(56, 41, 33),
		line = rgb(255, 214, 170),
		text = rgb(250, 240, 230), muted = rgb(176, 156, 140), dim = rgb(112, 96, 84),
		acc1 = rgb(255, 205, 140), acc2 = rgb(226, 128, 70), onAcc = rgb(24, 12, 6),
		good = rgb(160, 226, 160), warn = rgb(255, 214, 120), bad = rgb(255, 134, 116),
		s1 = rgb(255, 205, 140), s2 = rgb(164, 214, 232), s3 = rgb(236, 160, 200),
		rim = rgb(255, 214, 170), rimT1 = 0.5, rimT2 = 0.86, rimT3 = 0.93, rimT4 = 0.68,
		cardT = 0.1, sheenT = 0.88, lineT = 0.88,
	}),
	Verdigris = T({
		isLight = false,
		bg1 = rgb(22, 40, 38), bg2 = rgb(11, 24, 23), bg3 = rgb(5, 12, 12),
		side = rgb(8, 18, 17),
		card1 = rgb(26, 48, 45), card2 = rgb(15, 30, 29),
		surface = rgb(8, 18, 17), surface2 = rgb(22, 40, 38), surface3 = rgb(34, 60, 57),
		line = rgb(176, 255, 236),
		text = rgb(234, 250, 246), muted = rgb(140, 176, 170), dim = rgb(84, 112, 108),
		acc1 = rgb(160, 240, 220), acc2 = rgb(64, 168, 148), onAcc = rgb(5, 20, 18),
		good = rgb(150, 232, 168), warn = rgb(240, 208, 120), bad = rgb(246, 142, 130),
		s1 = rgb(160, 240, 220), s2 = rgb(190, 214, 255), s3 = rgb(250, 200, 150),
		rim = rgb(176, 255, 236), rimT1 = 0.5, rimT2 = 0.86, rimT3 = 0.93, rimT4 = 0.7,
		cardT = 0.1, sheenT = 0.88, lineT = 0.88,
	}),
}
local function derive(base, o)
	local t = {}
	for k, v in pairs(C.Themes[base]) do
		t[k] = v
	end
	for k, v in pairs(o) do
		t[k] = v
	end
	return t
end
local function flowTheme(o)
	local t = derive("Monochrome", {
		anim = true, cardT = 0.34, sheenT = 0.84, lineT = 0.86, rimT1 = 0.45, rimT2 = 0.84, rimT3 = 0.92, rimT4 = 0.64,
	})
	for k, v in pairs(o) do
		t[k] = v
	end
	return t
end
C.Themes.Aurora = flowTheme({
	bg1 = rgb(14, 44, 56), bg2 = rgb(20, 22, 58), bg3 = rgb(8, 10, 28),
	flow = { rgb(10, 52, 62), rgb(28, 22, 74), rgb(62, 18, 70), rgb(12, 56, 64) },
	accent = { rgb(120, 255, 214), rgb(120, 190, 255), rgb(196, 140, 255) },
	side = rgb(6, 10, 24), card1 = rgb(34, 50, 82), card2 = rgb(16, 24, 48),
	surface = rgb(7, 11, 27), surface2 = rgb(22, 34, 64), surface3 = rgb(36, 52, 90),
	line = rgb(190, 232, 255), rim = rgb(190, 232, 255), s1 = rgb(150, 255, 225), s2 = rgb(160, 190, 255), s3 = rgb(222, 170, 255),
})
C.Themes.Sunset = flowTheme({
	bg1 = rgb(60, 24, 40), bg2 = rgb(34, 16, 40), bg3 = rgb(12, 6, 14),
	flow = { rgb(66, 22, 40), rgb(78, 34, 28), rgb(46, 18, 62), rgb(70, 24, 48) },
	accent = { rgb(255, 196, 120), rgb(255, 126, 140), rgb(206, 124, 255) },
	side = rgb(16, 8, 14), card1 = rgb(66, 36, 52), card2 = rgb(34, 18, 32),
	surface = rgb(16, 8, 14), surface2 = rgb(48, 26, 40), surface3 = rgb(70, 40, 58),
	line = rgb(255, 214, 200), rim = rgb(255, 214, 200), s1 = rgb(255, 200, 130), s2 = rgb(255, 150, 170), s3 = rgb(214, 160, 255),
})
C.Themes.Ocean = flowTheme({
	bg1 = rgb(10, 36, 64), bg2 = rgb(8, 24, 52), bg3 = rgb(3, 8, 22),
	flow = { rgb(8, 34, 62), rgb(10, 58, 80), rgb(8, 26, 70), rgb(6, 48, 66) },
	accent = { rgb(110, 224, 255), rgb(92, 160, 255), rgb(120, 255, 224) },
	side = rgb(4, 12, 26), card1 = rgb(26, 52, 84), card2 = rgb(12, 28, 54),
	surface = rgb(5, 12, 28), surface2 = rgb(18, 40, 70), surface3 = rgb(30, 60, 96),
	line = rgb(180, 228, 255), rim = rgb(180, 228, 255), s1 = rgb(130, 230, 255), s2 = rgb(150, 190, 255), s3 = rgb(150, 255, 220),
})
C.Themes.Nebula = flowTheme({
	bg1 = rgb(40, 18, 68), bg2 = rgb(20, 18, 56), bg3 = rgb(8, 6, 22),
	flow = { rgb(40, 16, 68), rgb(20, 24, 76), rgb(62, 18, 70), rgb(26, 16, 56) },
	accent = { rgb(255, 144, 224), rgb(164, 144, 255), rgb(120, 204, 255) },
	side = rgb(10, 8, 24), card1 = rgb(48, 36, 84), card2 = rgb(24, 18, 52),
	surface = rgb(10, 8, 26), surface2 = rgb(34, 26, 64), surface3 = rgb(52, 40, 92),
	line = rgb(226, 200, 255), rim = rgb(226, 200, 255), s1 = rgb(255, 170, 232), s2 = rgb(176, 170, 255), s3 = rgb(140, 214, 255),
})
C.Themes.Prism = flowTheme({
	bg1 = rgb(24, 22, 28), bg2 = rgb(12, 12, 15), bg3 = rgb(4, 4, 6),
	flow = { rgb(22, 18, 30), rgb(16, 24, 28), rgb(28, 20, 18), rgb(18, 18, 32) },
	accent = { rgb(255, 96, 110), rgb(255, 208, 90), rgb(96, 230, 140), rgb(96, 170, 255), rgb(190, 110, 255) },
	cardT = 0.22,
})
-- holiday themes (flowing colours + their own accent gradient)
C.Themes.Halloween = flowTheme({
	bg1 = rgb(44, 18, 30), bg2 = rgb(26, 12, 38), bg3 = rgb(8, 4, 14),
	flow = { rgb(52, 20, 16), rgb(30, 12, 48), rgb(58, 26, 10), rgb(36, 12, 34) },
	accent = { rgb(255, 150, 40), rgb(255, 92, 28), rgb(176, 96, 255) },
	side = rgb(12, 6, 16), card1 = rgb(56, 30, 46), card2 = rgb(28, 14, 34),
	surface = rgb(13, 7, 17), surface2 = rgb(42, 22, 40), surface3 = rgb(64, 34, 56),
	line = rgb(255, 206, 150), rim = rgb(255, 190, 120), s1 = rgb(255, 160, 60), s2 = rgb(190, 120, 255), s3 = rgb(140, 230, 110),
})
C.Themes.Christmas = flowTheme({
	bg1 = rgb(16, 56, 40), bg2 = rgb(40, 16, 26), bg3 = rgb(6, 16, 12),
	flow = { rgb(14, 58, 40), rgb(62, 18, 28), rgb(12, 46, 48), rgb(48, 22, 26) },
	accent = { rgb(255, 92, 92), rgb(255, 222, 130), rgb(116, 232, 156) },
	side = rgb(8, 22, 16), card1 = rgb(34, 70, 56), card2 = rgb(16, 36, 28),
	surface = rgb(8, 22, 17), surface2 = rgb(24, 52, 40), surface3 = rgb(38, 76, 60),
	line = rgb(255, 240, 220), rim = rgb(255, 236, 210), s1 = rgb(255, 120, 110), s2 = rgb(255, 226, 150), s3 = rgb(130, 236, 170),
})
C.Themes.Ramadan = flowTheme({
	bg1 = rgb(10, 44, 52), bg2 = rgb(16, 20, 56), bg3 = rgb(4, 8, 24),
	flow = { rgb(8, 48, 54), rgb(20, 24, 66), rgb(14, 40, 60), rgb(30, 22, 62) },
	accent = { rgb(255, 220, 128), rgb(126, 228, 206), rgb(255, 244, 208) },
	side = rgb(5, 14, 26), card1 = rgb(26, 58, 78), card2 = rgb(12, 28, 48),
	surface = rgb(5, 14, 28), surface2 = rgb(18, 42, 66), surface3 = rgb(30, 62, 94),
	line = rgb(255, 238, 190), rim = rgb(255, 232, 170), s1 = rgb(255, 224, 140), s2 = rgb(130, 232, 214), s3 = rgb(190, 176, 255),
})
C.Themes.Eid = flowTheme({
	bg1 = rgb(12, 58, 46), bg2 = rgb(8, 34, 38), bg3 = rgb(3, 14, 16),
	flow = { rgb(10, 62, 46), rgb(26, 56, 40), rgb(8, 44, 52), rgb(34, 60, 38) },
	accent = { rgb(255, 228, 150), rgb(120, 242, 190), rgb(255, 255, 255) },
	side = rgb(5, 22, 20), card1 = rgb(28, 76, 62), card2 = rgb(12, 40, 36),
	surface = rgb(5, 22, 20), surface2 = rgb(20, 56, 46), surface3 = rgb(32, 80, 66),
	line = rgb(255, 244, 210), rim = rgb(255, 240, 190), s1 = rgb(255, 230, 160), s2 = rgb(130, 244, 200), s3 = rgb(210, 255, 236),
})
C.Themes["New Year"] = flowTheme({
	bg1 = rgb(26, 22, 44), bg2 = rgb(14, 12, 26), bg3 = rgb(4, 3, 10),
	flow = { rgb(30, 24, 56), rgb(40, 20, 52), rgb(20, 22, 48), rgb(46, 34, 24) },
	accent = { rgb(255, 214, 102), rgb(232, 232, 255), rgb(255, 102, 196) },
	side = rgb(8, 7, 18), card1 = rgb(44, 38, 74), card2 = rgb(22, 18, 40),
	surface = rgb(8, 7, 18), surface2 = rgb(32, 28, 56), surface3 = rgb(50, 44, 86),
	line = rgb(255, 240, 200), rim = rgb(255, 232, 170), s1 = rgb(255, 220, 120), s2 = rgb(220, 224, 255), s3 = rgb(255, 130, 210),
})
C.Themes.Valentine = flowTheme({
	bg1 = rgb(64, 20, 40), bg2 = rgb(36, 14, 32), bg3 = rgb(14, 4, 12),
	flow = { rgb(70, 22, 42), rgb(54, 18, 54), rgb(78, 28, 36), rgb(48, 16, 40) },
	accent = { rgb(255, 112, 164), rgb(255, 176, 206), rgb(255, 92, 112) },
	side = rgb(18, 7, 16), card1 = rgb(80, 36, 62), card2 = rgb(40, 16, 34),
	surface = rgb(18, 7, 16), surface2 = rgb(58, 26, 46), surface3 = rgb(84, 40, 68),
	line = rgb(255, 214, 230), rim = rgb(255, 200, 220), s1 = rgb(255, 130, 176), s2 = rgb(255, 190, 214), s3 = rgb(255, 110, 130),
})
C.Themes.Merdeka = flowTheme({
	bg1 = rgb(66, 16, 22), bg2 = rgb(34, 12, 16), bg3 = rgb(12, 4, 6),
	flow = { rgb(72, 16, 24), rgb(56, 20, 26), rgb(80, 26, 30), rgb(44, 14, 20) },
	accent = { rgb(255, 66, 70), rgb(255, 255, 255), rgb(255, 130, 130) },
	side = rgb(16, 6, 8), card1 = rgb(84, 34, 40), card2 = rgb(42, 16, 20),
	surface = rgb(16, 6, 8), surface2 = rgb(60, 24, 30), surface3 = rgb(88, 38, 46),
	line = rgb(255, 230, 230), rim = rgb(255, 220, 220), s1 = rgb(255, 90, 94), s2 = rgb(255, 240, 240), s3 = rgb(255, 150, 150),
})
C.Themes["Lunar New Year"] = flowTheme({
	bg1 = rgb(70, 14, 14), bg2 = rgb(40, 10, 10), bg3 = rgb(14, 3, 3),
	flow = { rgb(76, 14, 14), rgb(60, 22, 10), rgb(84, 20, 18), rgb(50, 12, 16) },
	accent = { rgb(255, 72, 60), rgb(255, 206, 92), rgb(255, 142, 60) },
	side = rgb(18, 5, 5), card1 = rgb(86, 32, 28), card2 = rgb(44, 14, 14),
	surface = rgb(18, 5, 5), surface2 = rgb(62, 22, 20), surface3 = rgb(90, 36, 32),
	line = rgb(255, 224, 160), rim = rgb(255, 214, 130), s1 = rgb(255, 96, 80), s2 = rgb(255, 214, 110), s3 = rgb(255, 150, 80),
})
-- clean everyday themes: neutral graphite surfaces, one soft accent, almost invisible rims
local function cleanTheme(acc1, acc2)
	local lum = 0.2126 * acc1.R + 0.7152 * acc1.G + 0.0722 * acc1.B
	return derive("Monochrome", {
		bg1 = rgb(31, 32, 37), bg2 = rgb(23, 24, 28), bg3 = rgb(17, 18, 21),
		side = rgb(20, 21, 25), card1 = rgb(34, 35, 40), card2 = rgb(27, 28, 32),
		surface = rgb(19, 20, 23), surface2 = rgb(32, 33, 38), surface3 = rgb(46, 47, 53),
		line = rgb(255, 255, 255), text = rgb(236, 237, 241), muted = rgb(148, 151, 160), dim = rgb(98, 101, 110),
		acc1 = acc1, acc2 = acc2, onAcc = lum > 0.5 and rgb(14, 15, 18) or rgb(250, 250, 252),
		s1 = acc1, s2 = acc1:Lerp(rgb(255, 255, 255), 0.25), s3 = acc2,
		rim = acc1, rimT1 = 0.72, rimT2 = 0.92, rimT3 = 0.95, rimT4 = 0.84,
		cardT = 0.04, sheenT = 0.97, lineT = 0.92,
	})
end
C.Themes.Slate = cleanTheme(rgb(124, 164, 255), rgb(158, 190, 255))
C.Themes.Sage = cleanTheme(rgb(126, 214, 168), rgb(172, 232, 198))
C.Themes.Sand = cleanTheme(rgb(234, 196, 142), rgb(244, 218, 178))
C.EyeOffAsset = "85207295981701" -- Lucide eye-off image (icons.rest), used for the hide-name button
C.clean = true -- flat accent, hairline rims, no moving gradients
C.ThemeOrder = { "Slate", "Sage", "Sand", "Monochrome", "Bone", "Graphite", "Ember", "Verdigris", "Aurora", "Sunset", "Ocean", "Nebula", "Prism", "Halloween", "Christmas", "Ramadan", "Eid", "New Year", "Valentine", "Merdeka", "Lunar New Year" }

---------------------------------------------------------------- calendar: which holiday is it?
--- Gregorian -> tabular Islamic (Kuwaiti algorithm). Accurate to about +-1 day; real dates depend on moon sighting.
function C.gregorianToHijri(y, m, d)
	local a = math.floor((14 - m) / 12)
	local yy = y + 4800 - a
	local mm = m + 12 * a - 3
	local jd = d + math.floor((153 * mm + 2) / 5) + 365 * yy + math.floor(yy / 4) - math.floor(yy / 100) + math.floor(yy / 400) - 32045
	local l = jd - 1948440 + 10632
	local n = math.floor((l - 1) / 10631)
	l = l - 10631 * n + 354
	local j = math.floor((10985 - l) / 5316) * math.floor((50 * l) / 17719) + math.floor(l / 5670) * math.floor((43 * l) / 15238)
	l = l - math.floor((30 - j) / 15) * math.floor((17719 * j) / 50) - math.floor(j / 16) * math.floor((15238 * j) / 43) + 29
	local month = math.floor((24 * l) / 709)
	local day = l - math.floor((709 * month) / 24)
	local year = 30 * n + j - 30
	return year, month, day
end

local LUNAR_NY = { [2025] = { 1, 29 }, [2026] = { 2, 17 }, [2027] = { 2, 6 }, [2028] = { 1, 26 }, [2029] = { 2, 13 }, [2030] = { 2, 3 }, [2031] = { 1, 23 }, [2032] = { 2, 11 }, [2033] = { 1, 31 }, [2034] = { 2, 19 }, [2035] = { 2, 8 } }

local function dayOfYear(y, m, d)
	return os.time and os.time({ year = y, month = m, day = d, hour = 12 }) or (y * 372 + m * 31 + d) * 86400
end

--- ordered list; the first match wins. bg = suggested background effect
C.Holidays = {
	{ key = "ramadan", name = "Ramadan", theme = "Ramadan", bg = "Stars", test = function(t)
		local _, hm = C.gregorianToHijri(t.year, t.month, t.day)
		return hm == 9
	end },
	{ key = "eid", name = "Eid al-Fitr", theme = "Eid", bg = "Fireflies", test = function(t)
		local _, hm, hd = C.gregorianToHijri(t.year, t.month, t.day)
		return hm == 10 and hd <= 3
	end },
	{ key = "halloween", name = "Halloween", theme = "Halloween", bg = "Embers", test = function(t)
		return t.month == 10 and t.day >= 25
	end },
	{ key = "christmas", name = "Christmas", theme = "Christmas", bg = "Snow", test = function(t)
		return t.month == 12 and t.day >= 20 and t.day <= 26
	end },
	{ key = "newyear", name = "New Year", theme = "New Year", bg = "Orbs", test = function(t)
		return (t.month == 12 and t.day >= 30) or (t.month == 1 and t.day <= 2)
	end },
	{ key = "valentine", name = "Valentine's Day", theme = "Valentine", bg = "Bubbles", test = function(t)
		return t.month == 2 and (t.day == 13 or t.day == 14)
	end },
	{ key = "merdeka", name = "Indonesian Independence Day", theme = "Merdeka", bg = "Waves", test = function(t)
		return t.month == 8 and t.day >= 14 and t.day <= 17
	end },
	{ key = "lunar", name = "Lunar New Year", theme = "Lunar New Year", bg = "Embers", test = function(t)
		local e = LUNAR_NY[t.year]
		if not e then
			return false
		end
		local diff = (dayOfYear(t.year, t.month, t.day) - dayOfYear(t.year, e[1], e[2])) / 86400
		return diff >= -1 and diff <= 2
	end },
}

--- t = { year, month, day } (defaults to today). Returns the holiday entry and a "name-year" key, or nil
function C.currentHoliday(t)
	t = t or (os.date and os.date("*t")) or { year = 2026, month = 1, day = 1 }
	for _, h in ipairs(C.Holidays) do
		local ok, hit = pcall(h.test, t)
		if ok and hit then
			return h, h.key .. "-" .. tostring(t.year)
		end
	end
end


-- accent presets (up to 5 colors). nil stops = follow the theme
C.Palettes = {
	{ "Theme", nil },
	{ "Rainbow", { rgb(255, 84, 96), rgb(255, 208, 88), rgb(92, 230, 138), rgb(92, 168, 255), rgb(190, 110, 255) } },
	{ "Aurora", { rgb(120, 255, 214), rgb(120, 190, 255), rgb(196, 140, 255) } },
	{ "Sunset", { rgb(255, 196, 120), rgb(255, 126, 140), rgb(206, 124, 255) } },
	{ "Ocean", { rgb(110, 224, 255), rgb(92, 160, 255), rgb(120, 255, 224) } },
	{ "Neon", { rgb(255, 60, 172), rgb(120, 80, 255), rgb(60, 220, 255) } },
	{ "Candy", { rgb(255, 154, 202), rgb(255, 222, 154), rgb(154, 226, 255) } },
	{ "Lava", { rgb(255, 72, 48), rgb(255, 150, 40), rgb(255, 224, 120) } },
	{ "Mint", { rgb(170, 255, 214), rgb(90, 214, 190), rgb(60, 160, 170) } },
	{ "Gold", { rgb(255, 238, 170), rgb(240, 190, 90), rgb(190, 130, 50) } },
	{ "Mono", { rgb(255, 255, 255), rgb(168, 168, 176) } },
}

C.base = C.Themes.Monochrome
C.themeName = "Monochrome"
C.custom = { stops = nil, anim = false, speed = 0.12, calm = 1 }
C.phase, C.phaseBg, C.time = 0, 0, 0
C.opq = 1
C.glass = true
C.reduceMotion = false
C.uiScale = 1

local function lerpC(a, b, t)
	return Color3.new(a.R + (b.R - a.R) * t, a.G + (b.G - a.G) * t, a.B + (b.B - a.B) * t)
end

function C.accentStops()
	local b = C.base
	local st = C.custom.stops or b.accent or { b.acc1, b.acc2 }
	local k = C.custom.calm or 0
	if k <= 0 or #st < 2 then
		return st
	end
	-- calm: pull every stop towards the first one so the UI reads as one hue with a soft shade
	local out = { st[1] }
	for i = 2, #st do
		out[i] = lerpC(st[i], st[1], k)
	end
	return out
end

function C.rebuildTheme()
	local b = C.base
	local t = {}
	for k, v in pairs(b) do
		t[k] = v
	end
	local st = C.accentStops()
	t.acc1, t.acc2 = st[1], st[#st]
	if C.custom.stops or b.accent then
		local r, g, bl = 0, 0, 0
		for _, c in ipairs(st) do
			r, g, bl = r + c.R, g + c.G, bl + c.B
		end
		local n = #st
		local lum = 0.2126 * (r / n) + 0.7152 * (g / n) + 0.0722 * (bl / n)
		t.onAcc = lum > 0.5 and rgb(10, 10, 12) or rgb(250, 250, 252)
	end
	C.theme = t
end
C.rebuildTheme()

--- accent gradient as a ColorSequence; phase shifts it around the (circular) palette
function C.accentSeq(phase, reverse)
	local st = C.accentStops()
	local n = #st
	if n == 1 then
		return ColorSequence.new(st[1], st[1])
	end
	if not phase or phase == 0 then
		local kps = {}
		for i = 1, n do
			kps[i] = ColorSequenceKeypoint.new((i - 1) / (n - 1), reverse and st[n - i + 1] or st[i])
		end
		return ColorSequence.new(kps)
	end
	local K = 10
	local kps = {}
	for k = 0, K do
		local t = k / K
		local u = ((reverse and (1 - t) or t) * 0.999 + phase) % 1
		local pos = u * n
		local i = math.floor(pos)
		local f = pos - i
		kps[k + 1] = ColorSequenceKeypoint.new(t, lerpC(st[i % n + 1], st[(i + 1) % n + 1], f))
	end
	return ColorSequence.new(kps)
end

local function flowAt(flow, u)
	local n = #flow
	local pos = (u % 1) * n
	local i = math.floor(pos)
	return lerpC(flow[i % n + 1], flow[(i + 1) % n + 1], pos - i)
end
function C.flowSeq(flow, phase)
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, flowAt(flow, phase)),
		ColorSequenceKeypoint.new(0.5, flowAt(flow, phase + 0.17)),
		ColorSequenceKeypoint.new(1, flowAt(flow, phase + 0.38)),
	})
end

--- overall opacity transform for a base transparency
--- overall opacity transform for a base transparency
function C.T(base)
	return 1 - (1 - base) * C.opq * (C.glass and 0.88 or 1)
end

local function CS(a, b, c)
	if c then
		return ColorSequence.new({
			ColorSequenceKeypoint.new(0, a),
			ColorSequenceKeypoint.new(0.5, b),
			ColorSequenceKeypoint.new(1, c),
		})
	end
	return ColorSequence.new(a, b)
end
C.CS = CS

C._w = {}
function C.watch(owner, fn)
	local e = { o = owner, f = fn }
	C._w[#C._w + 1] = e
	local ok, err = pcall(fn, C.theme)
	if not ok then
		warn("[Chiaro] theme watcher: " .. tostring(err))
	end
	return e
end

function C.applyTheme(name)
	if name then
		local th = C.Themes[name]
		if not th then
			return false
		end
		C.base = th
		C.themeName = name
	end
	C.rebuildTheme()
	local w = C._w
	local j = 0
	for i = 1, #w do
		local e = w[i]
		local o = e.o
		if o == nil or o.Parent ~= nil then
			j = j + 1
			w[j] = e
		end
	end
	for i = #w, j + 1, -1 do
		w[i] = nil
	end
	local snap = table.clone(w)
	for _, e in ipairs(snap) do
		pcall(e.f, C.theme)
	end
	return true
end

function C.bind(inst, prop, key)
	return C.watch(inst, function(t)
		if type(key) == "function" then
			inst[prop] = key(t)
		else
			inst[prop] = t[key]
		end
	end)
end

---------------------------------------------------------------- widget factory
local BASE = { Frame = true, TextLabel = true, TextButton = true, TextBox = true, ImageLabel = true, ImageButton = true, ScrollingFrame = true }
local TXT = { TextLabel = true, TextButton = true, TextBox = true }

local function new(class, props, kids)
	local o = Instance.new(class)
	if BASE[class] then
		o.BorderSizePixel = 0
		if TXT[class] then
			o.BackgroundTransparency = 1
			o.Font = Enum.Font.GothamMedium
			o.TextSize = 13
			o.Text = ""
			o.TextColor3 = Color3.new(1, 1, 1)
			if class == "TextButton" then
				o.AutoButtonColor = false
			end
		elseif class == "ImageLabel" or class == "ImageButton" then
			o.BackgroundTransparency = 1
			if class == "ImageButton" then
				o.AutoButtonColor = false
			end
		elseif class == "ScrollingFrame" then
			o.BackgroundTransparency = 1
			o.ScrollBarThickness = 0
		end
	end
	local parent
	if props then
		for k, v in pairs(props) do
			if k == "Parent" then
				parent = v
			else
				o[k] = v
			end
		end
	end
	if kids then
		for _, k in ipairs(kids) do
			k.Parent = o
		end
	end
	if parent then
		o.Parent = parent
	end
	return o
end
C.new = new

function C.tween(o, props, t, style, dir)
	if C.reduceMotion then
		for k, v in pairs(props) do
			o[k] = v
		end
		return nil
	end
	local tw = S.Tween:Create(o, TweenInfo.new(t or 0.18, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

local function corner(parent, r)
	return new("UICorner", { CornerRadius = UDim.new(0, r), Parent = parent })
end
C.corner = corner

local function pad(parent, l, t, r, b)
	return new("UIPadding", {
		PaddingLeft = UDim.new(0, l or 0),
		PaddingTop = UDim.new(0, t or l or 0),
		PaddingRight = UDim.new(0, r or l or 0),
		PaddingBottom = UDim.new(0, b or t or l or 0),
		Parent = parent,
	})
end
C.pad = pad

local function list(parent, gap, dir)
	return new("UIListLayout", {
		Padding = UDim.new(0, gap or 0),
		SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = dir or Enum.FillDirection.Vertical,
		Parent = parent,
	})
end
C.list = list

--- diagonal rim light stroke (lit from top-left, bounce light bottom-right)
function C.rim(parent, thickness)
	local s = new("UIStroke", {
		Thickness = thickness or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = Color3.new(1, 1, 1),
		Parent = parent,
	})
	local g = new("UIGradient", { Rotation = 135, Parent = s })
	C.watch(s, function(t)
		s.Color = t.rim
		g.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, t.rimT1),
			NumberSequenceKeypoint.new(0.45, t.rimT2),
			NumberSequenceKeypoint.new(0.7, t.rimT3),
			NumberSequenceKeypoint.new(1, t.rimT4),
		})
	end)
	return s
end

--- flat hairline stroke
function C.hair(parent, thickness)
	local s = new("UIStroke", { Thickness = thickness or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = parent })
	C.watch(s, function(t)
		s.Color = t.line
		s.Transparency = t.lineT
	end)
	return s
end

--- gradient bound to theme keys (a, b[, c])
function C.grad(parent, a, b, c, rotation)
	local g = new("UIGradient", { Rotation = rotation or 90, Parent = parent })
	C.watch(g, function(t)
		g.Color = CS(t[a], t[b], c and t[c] or nil)
	end)
	return g
end

--- label factory
---------------------------------------------------------------- language (i18n) : English keys, per-language dictionaries
C.Lang = { code = "en", dict = {}, reg = {}, list = { { "en", "English" }, { "id", "Indonesia" } } }
C.LangChanged = nil -- created after Signal exists (see below)

function C.tr(s)
	if type(s) ~= "string" or C.Lang.code == "en" then
		return s
	end
	local d = C.Lang.dict[C.Lang.code]
	return (d and d[s]) or s
end

--- show C.tr(key) in inst[prop] now and after every language switch (unless the prop was changed by something else meanwhile)
function C.trBind(inst, prop, key)
	if type(key) ~= "string" or key == "" then
		return
	end
	local v = C.tr(key)
	inst[prop] = v
	local reg = C.Lang.reg
	reg[#reg + 1] = { inst, prop, key, v }
end

function C.addLanguage(code, name, dict)
	local known = false
	for _, e in ipairs(C.Lang.list) do
		if e[1] == code then
			known = true
		end
	end
	if not known then
		C.Lang.list[#C.Lang.list + 1] = { code, name or code }
	end
	local d = C.Lang.dict[code] or {}
	for k, v in pairs(dict or {}) do
		d[k] = v
	end
	C.Lang.dict[code] = d
end

function C.hasLanguage(code)
	for _, e in ipairs(C.Lang.list) do
		if e[1] == code then
			return true
		end
	end
	return false
end

function C.setLanguage(code)
	if not C.hasLanguage(code) or C.Lang.code == code then
		return
	end
	C.Lang.code = code
	local keep = {}
	for _, r in ipairs(C.Lang.reg) do
		local inst = r[1]
		local ok, alive = pcall(function()
			return inst.Parent ~= nil
		end)
		if ok and alive then
			local cur = inst[r[2]]
			if cur == r[4] then
				local v = C.tr(r[3])
				inst[r[2]] = v
				r[4] = v
			end
			keep[#keep + 1] = r
		end
	end
	C.Lang.reg = keep
	if C.LangChanged then
		C.LangChanged:Fire(code)
	end
end

--- language code from the player's Roblox / system locale ("id-id" -> "id"), "en" when unknown
function C.detectLanguage()
	local code = "en"
	pcall(function()
		local ls = game:GetService("LocalizationService")
		local id = string.lower(tostring(ls.RobloxLocaleId or ls.SystemLocaleId or "en"))
		local base = string.match(id, "^(%a+)")
		if base and C.hasLanguage(base) then
			code = base
		end
	end)
	return code
end

function C.label(parent, text, size, colorKey, props)
	local p = {
		Text = text or "",
		TextSize = size or 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent,
	}
	if props then
		for k, v in pairs(props) do
			p[k] = v
		end
	end
	if p.Font ~= Enum.Font.GothamBold and p.Font ~= Enum.Font.GothamSemibold and p.TextSize >= 11 and p.TextSize <= 14 then p.TextSize -= 1 end
	local noTr = p.NoTr
	p.NoTr = nil
	local l = new("TextLabel", p)
	C.bind(l, "TextColor3", colorKey or "text")
	if not noTr and type(text) == "string" and text ~= "" then
		C.trBind(l, "Text", text)
	end
	return l
end

---------------------------------------------------------------- mount / tickers / registries
function C.mount(gui)
	local ok = pcall(function()
		gui.Parent = gethui()
	end)
	if ok and gui.Parent then
		return
	end
	ok = pcall(function()
		gui.Parent = S.CoreGui
	end)
	if ok and gui.Parent then
		return
	end
	gui.Parent = S.Players.LocalPlayer:WaitForChild("PlayerGui")
end

C._tk, C._ag, C._bg = {}, {}, {}
C._tkRefs, C._tkConn, C._acc = 0, nil, 0

function C.addTicker(fn)
	C._tk[#C._tk + 1] = fn
	return fn
end

local function updateAnimated(elapsed)
	local th = C.theme
	if C.custom.anim then
		C.phase = (C.phase + elapsed * C.custom.speed) % 1
	end
	local ag = C._ag
	local j = 0
	for i = 1, #ag do
		local e = ag[i]
		if e.g.Parent ~= nil then
			j = j + 1
			ag[j] = e
			if C.custom.anim then
				e.g.Color = C.accentSeq(C.phase, e.rev)
			end
		end
	end
	for i = #ag, j + 1, -1 do
		ag[i] = nil
	end
	if th.anim and th.flow then
		C.phaseBg = (C.phaseBg + elapsed * 0.018) % 1
		local seq = C.flowSeq(th.flow, C.phaseBg)
		local bg = C._bg
		local k = 0
		for i = 1, #bg do
			local e = bg[i]
			if e.g.Parent ~= nil then
				k = k + 1
				bg[k] = e
				e.g.Color = seq
				e.g.Rotation = e.rot + 16 * math.sin(C.time * 0.15)
			end
		end
		for i = #bg, k + 1, -1 do
			bg[i] = nil
		end
	end
end

function C.tick(dt)
	C._tkAcc = (C._tkAcc or 0) + dt
	if C.anyOpen == false and C._tkAcc < 0.05 then return end
	dt, C._tkAcc = C._tkAcc, 0
	C.time = C.time + dt
	if C.glassTick then C.glassTick(C.time) end
	if not C.reduceMotion then
		C._acc = C._acc + dt
		if C._acc >= 0.05 then
			local el = C._acc
			C._acc = 0
			updateAnimated(el)
		end
	end
	local tk = C._tk
	local j = 0
	for i = 1, #tk do
		local fn = tk[i]
		local ok, r = pcall(fn, dt)
		if ok and r ~= false then
			j = j + 1
			tk[j] = fn
		elseif not ok then
			warn("[Chiaro] ticker removed: " .. tostring(r))
		end
	end
	for i = #tk, j + 1, -1 do
		tk[i] = nil
	end
end

--- reference-counted Heartbeat driver; returns a handle with :Disconnect()
function C.startTicker()
	C._tkRefs = C._tkRefs + 1
	if not C._tkConn then
		C._tkConn = S.Run.Heartbeat:Connect(function(dt)
			C.tick(dt)
		end)
	end
	local done = false
	return {
		Disconnect = function()
			if done then
				return
			end
			done = true
			C._tkRefs = C._tkRefs - 1
			if C._tkRefs <= 0 then
				C._tkRefs = 0
				if C._tkConn then
					C._tkConn:Disconnect()
					C._tkConn = nil
				end
				C._tk, C._ag, C._bg = {}, {}, {}
			end
		end,
	}
end

--- UIGradient bound to the accent palette (animated when accent flow is on)
function C.accentGrad(parent, rotation, reverse)
	local g = new("UIGradient", { Rotation = rotation or 0, Parent = parent })
	C._ag[#C._ag + 1] = { g = g, rev = reverse }
	C.watch(g, function()
		g.Color = C.accentSeq(C.custom.anim and C.phase or 0, reverse)
	end)
	return g
end

--- window / card background gradient; flows for animated themes
function C.bgGrad(parent, rotation)
	local g = new("UIGradient", { Rotation = rotation or 60, Parent = parent })
	C._bg[#C._bg + 1] = { g = g, rot = rotation or 60 }
	C.watch(g, function(t)
		if t.anim and t.flow and not C.clean then
			g.Color = C.flowSeq(t.flow, C.phaseBg)
		elseif C.clean then
			g.Color = CS(t.bg1, t.bg2)
			g.Rotation = rotation or 60
		else
			g.Color = CS(t.bg1, t.bg2, t.bg3)
			g.Rotation = rotation or 60
		end
	end)
	return g
end

function C.toHex(c)
	return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end
function C.fromHex(s)
	local r, g, b = string.match(tostring(s), "^%s*#?(%x%x)(%x%x)(%x%x)%s*$")
	if not r then
		return nil
	end
	return Color3.fromRGB(tonumber(r, 16), tonumber(g, 16), tonumber(b, 16))
end
function C.stopsToString(list)
	local out = {}
	for i, c in ipairs(list) do
		out[i] = C.toHex(c)
	end
	return table.concat(out, ",")
end
function C.stringToStops(str)
	local out = {}
	if type(str) ~= "string" then
		return out
	end
	for part in string.gmatch(str, "[^,]+") do
		local c = C.fromHex(part)
		if c and #out < 5 then
			out[#out + 1] = c
		end
	end
	return out
end

--- set / clear the custom accent gradient (list of 1-5 Color3, nil = follow theme)
function C.setAccent(list)
	if list and #list > 0 then
		local c = {}
		for i = 1, math.min(5, #list) do
			c[i] = list[i]
		end
		C.custom.stops = c
	else
		C.custom.stops = nil
	end
	C.applyTheme()
end

--- drifting dust motes behind the content
function C.particles(parent, count)
	local layer = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 1, Parent = parent })
	local ps = {}
	for i = 1, count do
		local d = 2 + (i % 3)
		local f = new("Frame", { Size = UDim2.fromOffset(d, d), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.88, ZIndex = 1, Parent = layer })
		corner(f, 4)
		C.bind(f, "BackgroundColor3", "rim")
		ps[i] = { f = f, x = (i * 0.6180339) % 1, y = (i * 0.3819660 + 0.2) % 1, sp = 0.012 + (i % 4) * 0.006, ph = 1 + (i % 5) * 0.7, dr = (i % 2 == 0) and 0.004 or -0.004 }
	end
	C.addTicker(function(dt)
		if layer.Parent == nil then
			return false
		end
		if not layer.Visible or C.reduceMotion or C.anyOpen == false then
			return true
		end
		for _, p in ipairs(ps) do
			p.y = p.y - p.sp * dt
			p.x = p.x + p.dr * dt
			if p.y < -0.02 then
				p.y, p.x = 1.02, (p.x * 7.13) % 1
			end
			if p.x < 0 then
				p.x = p.x + 1
			elseif p.x > 1 then
				p.x = p.x - 1
			end
			p.f.Position = UDim2.fromScale(p.x, p.y)
			p.f.BackgroundTransparency = 0.82 + 0.1 * (0.5 + 0.5 * math.sin(C.time * p.ph))
		end
		return true
	end)
	return layer
end

--- expanding touch/click ripple inside a button (button should have ClipsDescendants)
function C.ripple(btn, x, y)
	if C.reduceMotion then
		return
	end
	local ap, as = btn.AbsolutePosition, btn.AbsoluteSize
	local s = C.uiScale or 1
	local d = math.min(math.max(as.X, as.Y) / s * 1.6, 180)
	local r = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset((x - ap.X) / s, (y - ap.Y) / s),
		Size = UDim2.fromOffset(4, 4),
		BackgroundColor3 = C.theme.text,
		BackgroundTransparency = 0.82,
		ZIndex = 5,
		Parent = btn,
	})
	corner(r, d)
	C.tween(r, { Size = UDim2.fromOffset(d, d), BackgroundTransparency = 1 }, 0.5)
	task.delay(0.55, function()
		pcall(function()
			r:Destroy()
		end)
	end)
end

---------------------------------------------------------------- icons
-- Lucide sprites (lucide-roblox, 48px cells), taken from the user's own RenVersal / BobHeadDown sources
local SPRITES = {
["skip-forward"]={16898613777,98,820},
["skip-back"]={16898613777,147,771},
["shuffle"]={16898613777,257,869},
["repeat"]={16898613699,820,710},
["repeat-1"]={16898613699,918,612},
["list-plus"]={16898613509,661,967},
["list-music"]={16898613509,771,857},
["volume-2"]={16898613869,771,808},
["volume-x"]={16898613869,710,869},
["minimize-2"]={16898613613,967,0},
["maximize-2"]={16898613613,820,514},
["headphones"]={16898613509,306,869},
["audio-lines"]={16898612629,355,967},
["mic-vocal"]={16898613613,869,563},
["message-circle"]={16898613613,563,820},
["bot"]={16898612819,869,98},
["gauge"]={16898613353,771,955},
["timer"]={16898613869,918,0},
["disc-3"]={16898613044,771,857},
["music-2"]={16898613613,404,869},
["ellipsis"]={16898613353,771,49},
["book-open"]={16898612819,820,355},
["x-circle"]={16898613869,771,955},
["circle-help"]={16898613044,820,257},
	["anchor"] = { 16898612629, 306, 869 },
	["apple"] = { 16898612629, 563, 869 },
	["arrow-left"] = { 16898612629, 98, 918 },
	["arrow-right"] = { 16898612629, 453, 820 },
	["battery"] = { 16898612629, 967, 857 },
	["battery-charging"] = { 16898612629, 771, 955 },
	["battery-full"] = { 16898612629, 967, 808 },
	["battery-low"] = { 16898612629, 918, 857 },
	["battery-medium"] = { 16898612629, 869, 906 },
	["battery-warning"] = { 16898612629, 820, 955 },
	["bird"] = { 16898612819, 869, 0 },
	["bomb"] = { 16898612819, 257, 869 },
	["building-2"] = { 16898612819, 967, 514 },
	["check"] = { 16898612819, 710, 869 },
	["cherry"] = { 16898612819, 612, 967 },
	["chevron-down"] = { 16898612819, 196, 918 },
	["chevron-right"] = { 16898612819, 869, 759 },
	["chevron-up"] = { 16898612819, 710, 918 },
	["circle-check"] = { 16898612819, 869, 955 },
	["circle-dot"] = { 16898613044, 514, 771 },
	["citrus"] = { 16898613044, 306, 820 },
	["cloud-snow"] = { 16898613044, 98, 869 },
	["coins"] = { 16898613044, 869, 612 },
	["copy"] = { 16898613044, 918, 612 },
	["crosshair"] = { 16898613044, 453, 869 },
	["diamond"] = { 16898613044, 196, 918 },
	["dot"] = { 16898613044, 918, 808 },
	["droplet"] = { 16898613044, 820, 955 },
	["eye"] = { 16898613353, 771, 563 },
	["fast-forward"] = { 16898613353, 820, 49 },
	["feather"] = { 16898613353, 771, 98 },
	["flame"] = { 16898613353, 967, 306 },
	["flower"] = { 16898613353, 820, 710 },
	["flower-2"] = { 16898613353, 869, 661 },
	["gamepad-2"] = { 16898613353, 710, 967 },
	["gem"] = { 16898613353, 918, 857 },
	["ghost"] = { 16898613353, 869, 906 },
	["globe"] = { 16898613509, 771, 563 },
	["grape"] = { 16898613509, 820, 49 },
	["hammer"] = { 16898613509, 306, 820 },
	["hand"] = { 16898613509, 563, 820 },
	["heart"] = { 16898613509, 661, 771 },
	["home"] = { 16898613509, 820, 147 },
	["info"] = { 16898613509, 612, 869 },
	["laptop"] = { 16898613509, 563, 967 },
	["layout-grid"] = { 16898613509, 918, 404 },
	["loader-circle"] = { 16898613509, 771, 906 },
	["lock"] = { 16898613509, 918, 857 },
	["lock-open"] = { 16898613509, 967, 808 },
	["map-pin"] = { 16898613613, 820, 257 },
	["minus"] = { 16898613613, 771, 196 },
	["moon"] = { 16898613613, 306, 918 },
	["mountain"] = { 16898613613, 869, 612 },
	["move"] = { 16898613613, 453, 820 },
	["music"] = { 16898613613, 967, 563 },
	["orbit"] = { 16898613613, 967, 612 },
	["package"] = { 16898613613, 918, 196 },
	["palette"] = { 16898613613, 453, 918 },
	["party-popper"] = { 16898613613, 918, 955 },
	["pause"] = { 16898613699, 0, 771 },
	["pin"] = { 16898613699, 918, 0 },
	["play"] = { 16898613699, 918, 257 },
	["plug-zap"] = { 16898613699, 771, 404 },
	["plus"] = { 16898613699, 257, 918 },
	["radiation"] = { 16898613699, 771, 453 },
	["refresh-cw"] = { 16898613699, 404, 869 },
	["rocket"] = { 16898613699, 918, 147 },
	["satellite"] = { 16898613699, 147, 967 },
	["save"] = { 16898613699, 918, 453 },
	["scan-search"] = { 16898613699, 710, 918 },
	["search"] = { 16898613699, 918, 857 },
	["server"] = { 16898613777, 771, 0 },
	["settings"] = { 16898613777, 771, 257 },
	["shirt"] = { 16898613777, 98, 771 },
	["shopping-bag"] = { 16898613777, 49, 820 },
	["shopping-cart"] = { 16898613777, 869, 257 },
	["skull"] = { 16898613777, 49, 869 },
	["sliders-horizontal"] = { 16898613777, 820, 355 },
	["sparkle"] = { 16898613777, 967, 0 },
	["sparkles"] = { 16898613777, 918, 49 },
	["square"] = { 16898613777, 869, 710 },
	["square-check"] = { 16898613777, 563, 918 },
	["star"] = { 16898613777, 967, 147 },
	["star-off"] = { 16898613777, 612, 967 },
	["sun"] = { 16898613777, 967, 453 },
	["sword"] = { 16898613777, 710, 967 },
	["thumbs-up"] = { 16898613869, 771, 355 },
	["tornado"] = { 16898613869, 771, 147 },
	["trash-2"] = { 16898613869, 257, 918 },
	["triangle-alert"] = { 16898613869, 967, 0 },
	["tv"] = { 16898613869, 98, 869 },
	["users"] = { 16898613869, 967, 98 },
	["wand-sparkles"] = { 16898613869, 453, 918 },
	["waves"] = { 16898613869, 820, 808 },
	["wind"] = { 16898613869, 820, 857 },
	["x"] = { 16898613869, 869, 906 },
	["zap"] = { 16898613869, 918, 906 },
}
C.SPRITES = SPRITES

