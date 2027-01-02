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
	end
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)

	-- the big board is the same frame moved onto its own full screen layer
	local screen
	local function setBig(on)
		if on and not screen then
			screen = Instance.new("ScreenGui")
			screen.Name, screen.ResetOnSpawn, screen.DisplayOrder, screen.ZIndexBehavior = "RVchess", false, 900, Enum.ZIndexBehavior.Sibling
			screen:SetAttribute("_cb20ce54", true)
			screen.Parent = (gethui and gethui()) or game:GetService("CoreGui")
			local dim = mk("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = RGB(10, 12, 16), BackgroundTransparency = 0.04, Text = "", AutoButtonColor = false, Modal = true }, screen)
			root.Position, root.Size = UDim2.fromOffset(10, 8), UDim2.new(1, -20, 1, -16)
			root.Parent = dim
		elseif not on and screen then
			root.Position, root.Size = UDim2.new(), UDim2.fromScale(1, 1)
			root.Parent = pg
			screen:Destroy()
			screen = nil
		end
		task.defer(fit)
	end

	local cells = {}
	local function drawPiece(holder, p)
		for _, c in ipairs(holder:GetChildren()) do c:Destroy() end
		if p == 0 then return end
		if art then
			mk("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = art, ImageRectSize = Vector2.new(128, 128), ImageRectOffset = Vector2.new((math.abs(p) - 1) * 128, p > 0 and 0 or 128), ZIndex = 2 }, holder)
			return
		end
		local look = LOOK[p > 0 and 1 or -1]
		-- outline pass (parts a bit bigger), then the fill on top, so overlaps leave no seams
		for pass = 1, 2 do
			local grow = pass == 1 and 4 or 0
			for _, v in ipairs(SHAPES[math.abs(p)]) do
				local x, y, w, h, round, turn
				if v[1] == "c" then x, y, w, h, round = v[2], v[3], v[4] * 2 + grow * 2, v[4] * 2 + grow * 2, 0.5
				elseif v[1] == "d" then x, y, w, h, round, turn = v[2], v[3], v[4] * 0.75 + grow * 2, v[4] * 0.75 + grow * 2, 0.14, 45
				else x, y, w, h = v[2] + v[4] / 2, v[3] + v[5] / 2, v[4] + grow * 2, v[5] + grow * 2 round = math.min(v[6] / math.min(v[4], v[5]), 0.5) end
				local f = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(x / 100, y / 100), Size = UDim2.fromScale(w / 100, h / 100), BorderSizePixel = 0, BackgroundColor3 = pass == 1 and look.line or look.fill, Rotation = turn or 0, ZIndex = pass + 1 }, holder)
				mk("UICorner", { CornerRadius = UDim.new(round, 0) }, f)
			end
		end
	end

	-- a round grade badge
	local function badge(parent, tag, size)
		local t = TAGS[tag]
		local b = mk("Frame", { Size = UDim2.fromOffset(size, size), BackgroundColor3 = t[2], BorderSizePixel = 0, ZIndex = 8 }, parent)
		mk("UICorner", { CornerRadius = UDim.new(0.5, 0) }, b)
		mk("UIStroke", { Color = RGB(255, 255, 255), Thickness = 1.4 }, b)
		local ic = t[4] and H.icon and H.icon(b, t[4], math.floor(size * 0.62))
		if ic then
			ic.AnchorPoint, ic.Position, ic.ZIndex = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), 9
		else
			mk("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = math.floor(size * 0.58), TextColor3 = RGB(255, 255, 255), Text = t[3] or t[1]:sub(1, 1), ZIndex = 9 }, b)
		end
		return b
	end
	local mark
	local function showBadge(tag, square)
		if mark then mark:Destroy() mark = nil end
		if not tag then return end
		local v = mine == 1 and square or 65 - square
		local r, c = (v - 1) // 8, (v - 1) % 8
		mark = badge(board, tag, 20)
		mark.AnchorPoint = Vector2.new(0.5, 0.5)
		mark.Position = UDim2.new(math.min((c + 1) / 8, 0.95), 0, math.max(r / 8, 0.05), 0)
	end

	local status, info
	local function sq(i) return string.char(97 + (i - 1) % 8) .. (8 - (i - 1) // 8) end
	-- "1. Pawn e4, Pawn e5  2. Knight f3"
	local function writeMoves()
		if not moveList then return end
		local out, at = {}, view or #past
		for k, p in ipairs(past) do
			local m = p.m
			local from = p.s.b[m.from]
			local text = (KINDS[math.abs(from)] or "Piece") .. (p.s.b[m.to] ~= 0 and " x" or " ") .. sq(m.to)
			if math.abs(from) == 6 and math.abs(m.to - m.from) == 2 then text = m.to > m.from and "O-O" or "O-O-O" end
			if (m.promo or 0) > 0 then text = text .. "=" .. KINDS[m.promo] end
			if k == at then text = '<font color="#f7be50"><b>' .. text .. "</b></font>" end
			out[#out + 1] = (k % 2 == 1 and ((k + 1) // 2 .. ". ") or "") .. text .. (k % 2 == 1 and "," or "  ")
		end
		local joined = table.concat(out, " ")
		moveList.Text = joined ~= "" and joined or "Moves appear here"
		if not view then moveScroll.CanvasPosition = Vector2.new(0, 100000) end
	end
	local function paint()
		-- what is on the board: the live game, or an earlier ply while stepping back
		local real, lastMove = s, last
		local s, last = s, last
		if view and past[view + 1] then
			s = past[view + 1].s
			last = view > 0 and past[view].m or nil
		end
		local check = E.inCheck(s) and table.find(s.b, 6 * s.turn) or nil
		for v = 1, 64 do
			local c = cells[v]
			local i = mine == 1 and v or 65 - v
			local dark = (((v - 1) // 8) + ((v - 1) % 8)) % 2 == 1
			local col = dark and DARK or LIGHT
			if last and (last.from == i or last.to == i) then col = LAST end
			if premove and (premove.from == i or premove.to == i) then col = PRE end
			if picked == i then col = PICK end
			if check == i then col = CHECK end
			c.btn.BackgroundColor3 = col
			if c.shown ~= s.b[i] then c.shown = s.b[i] drawPiece(c.holder, s.b[i]) end
			local hit = targets and targets[i]
			c.dot.Visible = hit ~= nil and s.b[i] == 0
			c.ring.Enabled = hit ~= nil and s.b[i] ~= 0
			c.rank.Text = (v - 1) % 8 == 0 and tostring(8 - (i - 1) // 8) or ""
			c.file.Text = (v - 1) // 8 == 7 and string.char(97 + (i - 1) % 8) or ""
			c.rank.TextColor3 = dark and LIGHT or DARK
			c.file.TextColor3 = dark and LIGHT or DARK
		end
		writeMoves()
		syncUI()
	end
	local function say(t) status.Text = (U and U.friendly) and U.friendly(t) or t end
	local function kings() return table.find(s.b, 6) ~= nil and table.find(s.b, -6) ~= nil end
	local function turnText()
		if free then return "Free moves: drag rules are off" end
		if vsAI then return s.turn == mine and "Your move" or "Computer is thinking..." end
		return (s.turn == 1 and "White" or "Black") .. " to move"
	end

	local function settle()
		if free then over = false say(turnText()) return nil end
		if not kings() then over = true say("A king is gone, game over") return "gone" end
		local res = E.result(s)
		if not res and (keys[E.key(s)] or 0) >= 3 then res = "repeat" end
		over = res ~= nil
		if res == "mate" then
			local winner = -s.turn
			if vsAI then
				say(winner == mine and "Checkmate, you win!" or "Checkmate, you lose")
				H.sfx(winner == mine and "win" or "bad", 0.8)
			else
				say("Checkmate, " .. (winner == 1 and "White" or "Black") .. " wins")
				H.sfx("win", 0.8)
			end
		elseif res then
			say(({ stalemate = "Stalemate, draw", fifty = "Draw: 50 moves", material = "Draw: not enough pieces", ["repeat"] = "Draw: same position 3 times" })[res])
		else
			say((E.inCheck(s) and "Check! " or "") .. turnText())
		end
		return res
	end

	-- finished matches are kept so they can be analysed later
	local function record(result)
		if custom or free or #past == 0 then return end
		local mv = {}
		for k, p in ipairs(past) do mv[k] = p.m.from .. "." .. p.m.to .. "." .. (p.m.promo or 0) end
		local log = H.store()
		recId = recId or (os.time() .. "-" .. math.random(100000, 999999))
		for k = #log, 1, -1 do if log[k].id == recId then table.remove(log, k) end end
		table.insert(log, 1, { id = recId, t = os.time(), r = result, vs = vsAI and elo or 0, side = mine, mv = table.concat(mv, " ") })
		while #log > 30 do table.remove(log) end
		H.save()
		renderLog()
	end
	local function resultText(res)
		if res == "mate" then
			if vsAI then return -s.turn == mine and "Win" or "Loss" end
			return -s.turn == 1 and "White won" or "Black won"
		end
		return "Draw"
	end

	local function choose(i)
		picked, targets = i, {}
		for _, m in ipairs(E.moves(s, i)) do
			if not targets[m.to] or m.promo == 5 then targets[m.to] = m end
		end
	end

	-- a small list to pick from, shown over the board
	local function chooser(title, options, done)
		if pickBox then pickBox:Destroy() end
		local dim = mk("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = RGB(8, 10, 14), BackgroundTransparency = 0.3, Text = "", AutoButtonColor = false, ZIndex = 30 }, board)
		pickBox = dim
		local n = #options + 1
		local card = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0.72, 0, 0, 22 + #options * 28), BackgroundColor3 = RGB(24, 27, 35), BorderSizePixel = 0, ZIndex = 31 }, dim)
		corner(card, 10)
		mk("TextLabel", { Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Text = title, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = RGB(240, 242, 246), ZIndex = 32 }, card)
		for k, o in ipairs(options) do
			local b = mk("TextButton", { Position = UDim2.fromOffset(6, 20 + (k - 1) * 28), Size = UDim2.new(1, -12, 0, 25), BackgroundColor3 = RGB(42, 47, 59), Text = o[1], Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = RGB(240, 242, 246), ZIndex = 32, AutoButtonColor = false }, card)
			corner(b, 7)
			b.MouseButton1Click:Connect(function() H.click() dim:Destroy() pickBox = nil done(o[2]) end)
		end
		dim.MouseButton1Click:Connect(function() dim:Destroy() pickBox = nil paint() end)
	end

	local think
	local function play(m)
		past[#past + 1] = { s = s, last = last, m = m }
		s = E.apply(s, m)
		last = m
		local k = E.key(s)
		keys[k] = (keys[k] or 0) + 1
		local keep = picked
		picked, targets, view = nil, nil, nil
		info.Text = "Last: " .. sq(m.from) .. " to " .. sq(m.to)
		H.sfx("tick", 0.6)
		local res = settle()
		if res then record(resultText(res)) end
		local mineTurn = vsAI and not free and s.turn == mine
		if over then premove = nil end
		-- a piece picked while waiting stays picked
		if mineTurn and not over and not premove and keep and s.b[keep] * mine > 0 then choose(keep) end
		paint()
		if not over and vsAI and not free and s.turn ~= mine then think() end
		if mineTurn and premove and not over then
			local pm, mineGen, position = premove, gen, s
			task.delay(0.12, function()
				if gen ~= mineGen or s ~= position or premove ~= pm or not H.alive() then return end
				premove = nil
				for _, x in ipairs(E.moves(s, pm.from)) do
					if x.to == pm.to and (not x.promo or x.promo == (autoPiece() > 0 and autoPiece() or 5)) then return play(x) end
				end
				say("Premove cancelled, your move")
				paint()
			end)
		end
	end

	think = function()
		gen += 1
		local mineGen, position = gen, s
		thinking = true
		task.spawn(function()
			task.wait(0.25)
			local mark = os.clock()
			local ok, m = pcall(E.pick, position, elo, function()
				if os.clock() - mark > 0.006 then task.wait() mark = os.clock() end
				if gen ~= mineGen or not H.alive() then error("stop") end
			end)
			if gen ~= mineGen or not H.alive() then return end
			thinking = false
			if ok and m then play(m) end
		end)
	end

	local saved, summary, anaButton
	local function closeReview()
		if not review then return end
		review = nil
		showBadge(nil)
		status.TextColor3 = select(2, H.theme())
		if summary then summary:Destroy() summary = nil end
		s, last, mine = saved.s, saved.last, saved.mine
		picked, targets = nil, nil
	end
	local function showPly(i)
		local n = #review.list
		review.at = math.clamp(i, 1, n)
		local g = review.list[review.at]
		s = E.apply(g.before, g.m)
		last, picked = g.m, nil
		targets = nil
		paint()
		showBadge(g.tag, g.m.to)
		local side = g.before.turn == 1 and "White" or "Black"
		say(string.format("%d/%d %s %s-%s: %s", review.at, n, side, E.square(g.m.from), E.square(g.m.to), TAGS[g.tag][1]))
		status.TextColor3 = TAGS[g.tag][2]
		info.Text = (g.best and g.loss > 10) and ("Better: " .. E.square(g.best.from) .. " to " .. E.square(g.best.to)) or ""
	end
	local function showSummary(panel)
		if summary then summary:Destroy() end
		summary = mk("Frame", { Size = UDim2.new(1, -4, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 20 }, panel)
		mk("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, summary)
		local _, txt = H.theme()
		local acc, num, count = { 0, 0 }, { 0, 0 }, {}
		for _, g in ipairs(review.list) do
			local k = g.before.turn == 1 and 1 or 2
			acc[k] += 100 * math.exp(-math.min(g.loss, 600) / 140)
			num[k] += 1
			count[g.tag] = count[g.tag] or { 0, 0 }
			count[g.tag][k] += 1
		end
		local function pct(k) return num[k] > 0 and math.floor(acc[k] / num[k] + 0.5) or 0 end
		local head = H.lab(summary, "Accuracy  W " .. pct(1) .. "  B " .. pct(2), 11, Enum.Font.GothamBold, txt, nil, UDim2.new(1, 0, 0, 18))
		head.LayoutOrder = 0
		for i, tag in ipairs(ORDER) do
			local c = count[tag]
			if c then
				local row = mk("Frame", { Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, LayoutOrder = i }, summary)
				badge(row, tag, 16).Position = UDim2.fromOffset(1, 1)
				H.lab(row, TAGS[tag][1] .. "  " .. c[1] .. " / " .. c[2], 10, Enum.Font.GothamMedium, txt, UDim2.fromOffset(23, 0), UDim2.new(1, -23, 1, 0))
			end
		end
	end
	local function inProgress()
		return not over and #past > 0 and not custom
	end
	local function analyze(panel, entry)
		if analyzing then return end
		if inProgress() then say("Finish or resign this match first") return end
		closeReview()
		-- rebuild the match from its moves
		local hist, pos = {}, E.new()
		for from, to, pr in tostring(entry.mv):gmatch("(%d+)%.(%d+)%.(%d+)") do
			from, to, pr = tonumber(from), tonumber(to), tonumber(pr)
			local found
			for _, x in ipairs(E.moves(pos, from)) do
				if x.to == to and (x.promo or 0) == pr then found = x break end
			end
			if not found then break end
			hist[#hist + 1] = { before = pos, m = found }
			pos = E.apply(pos, found)
		end
		if #hist == 0 then say("That match cannot be read") return end
		stopThink()
		local mineGen = gen
		thinking, analyzing = true, true
		picked, targets = nil, nil
		paint()
		task.spawn(function()
			local mark = os.clock()
			local function breathe()
				if os.clock() - mark > 0.006 then task.wait() mark = os.clock() end
				if gen ~= mineGen or not H.alive() then error("stop") end
			end
			local ok = pcall(function()
				local line, book = {}, true
				for i, g in ipairs(hist) do
					say("Analyzing " .. i .. "/" .. #hist)
					line[#line + 1] = E.square(g.m.from) .. E.square(g.m.to)
					book = book and E.inBook(line)
					g.tag, g.loss, g.best = E.grade(g.before, g.m, E.rank(g.before, 2, breathe), book)
					breathe()
				end
			end)
			if gen ~= mineGen or not H.alive() then return end
			thinking, analyzing = false, false
			if not ok then say("Analysis failed") paint() return end
			saved = { s = s, last = last, mine = mine }
			mine = entry.side or 1
			review = { at = 1, list = hist }
			showSummary(panel)
			showPly(1)
		end)
	end

	local function castleBits(b)
		local c = 0
		if b[61] == 6 and b[64] == 4 then c += 1 end
		if b[61] == 6 and b[57] == 4 then c += 2 end
		if b[5] == -6 and b[8] == -4 then c += 4 end
		if b[5] == -6 and b[1] == -4 then c += 8 end
		return c
	end
	local function keepUnfinished()
		closeReview()
		if not over and #past >= 4 then record("Unfinished") end
	end
	local function newGame()
		closeReview()
		stopThink()
		recId = nil
		custom, free, editing = false, false, false
		s, past, keys, picked, targets, last, over, thinking = E.new(), {}, {}, nil, nil, nil, false, false
		keys[E.key(s)] = 1
		info.Text = ""
		say(turnText())
		paint()
		if vsAI and mine == -1 then think() end
	end

	local function canPremove()
		return vsAI and not free and not editing and not over and not review and not analyzing and s.turn ~= mine
	end
	local function tap(v, dragged)
		if view then view = nil say(over and "Back to the final position" or turnText()) paint() return end
		local i = mine == 1 and v or 65 - v
		if editing then
			s.b[i] = brush
			paint()
			return
		end
		if free then
			if review or thinking then return end
			if picked and picked ~= i then
				-- any piece to any square
				local b = table.clone(s.b)
				b[i], b[picked] = b[picked], 0
				past[#past + 1] = { s = s, last = last, m = { from = picked, to = i } }
				last = { from = picked, to = i }
				s = { b = b, turn = -s.turn, castle = castleBits(b), ep = 0, half = 0 }
				picked, targets = nil, nil
				keys[E.key(s)] = (keys[E.key(s)] or 0) + 1
				H.sfx("tick", 0.6)
			else
				picked = (picked ~= i and s.b[i] ~= 0) and i or nil
			end
			paint()
			return
		end
		if canPremove() then
			local own = s.b[i] * mine > 0
			targets = nil
			if picked and picked ~= i and (dragged or not own) then
				premove, picked = { from = picked, to = i }, nil
				say("Premove set, tap an empty square to cancel")
			elseif own then
				picked, premove = (picked ~= i or dragged) and i or nil, nil
			else
				picked, premove = nil, nil
			end
			paint()
			return
		end
		if review or over or thinking or (vsAI and s.turn ~= mine) then return end
		local move = targets and targets[i]
		if move and move.promo then
			local from, choices = move.from, {}
			for _, x in ipairs(E.moves(s, from)) do
				if x.to == i and x.promo then choices[x.promo] = x end
			end
			if choices[autoPiece()] then return play(choices[autoPiece()]) end
			local position, mineGen = s, gen
			chooser("Promote to", { { "Queen", 5 }, { "Knight", 2 }, { "Rook", 4 }, { "Bishop", 3 } }, function(kind)
				if s == position and gen == mineGen and choices[kind] then play(choices[kind]) end
			end)
			return
		end
		if move then return play(move) end
		picked, targets = nil, nil
		if not dragged and s.b[i] * s.turn > 0 then choose(i) end
		paint()
	end

	for v = 1, 64 do
		local r, c = (v - 1) // 8, (v - 1) % 8
		local btn = mk("TextButton", { Position = UDim2.fromScale(c / 8, r / 8), Size = UDim2.fromScale(1 / 8, 1 / 8), BorderSizePixel = 0, BackgroundColor3 = LIGHT, Text = "", AutoButtonColor = false }, board)
		local holder = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 2 }, btn)
		local dot = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.28, 0.28), BackgroundColor3 = RGB(20, 24, 30), BackgroundTransparency = 0.6, BorderSizePixel = 0, Visible = false, ZIndex = 4 }, btn)
		mk("UICorner", { CornerRadius = UDim.new(0.5, 0) }, dot)
		local ring = mk("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = PICK, Thickness = 3, Enabled = false }, btn)
		local rank = mk("TextLabel", { Position = UDim2.fromOffset(2, 0), Size = UDim2.new(0, 12, 0, 11), BackgroundTransparency = 1, Text = "", Font = Enum.Font.GothamBold, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5 }, btn)
		local file = mk("TextLabel", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -2, 1, 0), Size = UDim2.new(0, 12, 0, 11), BackgroundTransparency = 1, Text = "", Font = Enum.Font.GothamBold, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 5 }, btn)
		cells[v] = { btn = btn, holder = holder, dot = dot, ring = ring, rank = rank, file = file, shown = 0 }
		btn.MouseButton1Click:Connect(function()
			if (drag and drag.moved) or os.clock() - lastDrag < 0.15 then return end
			tap(v)
		end)
		btn.InputBegan:Connect(function(input)
			local kind = input.UserInputType
			if drag or (kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch) then return end
			local i = mine == 1 and v or 65 - v
			local p = s.b[i]
			if p == 0 or review or analyzing or view or pickBox then return end
			if not (editing or free) then
				if over then return end
				local side = vsAI and mine or s.turn
				if p * side <= 0 then return end
			end
			drag = { v = v, i = i, p = p, start = input.Position, input = input, moved = false }
		end)
	end

	local UIS = game:GetService("UserInputService")
	local function endDrag()
		local d = drag
		drag = nil
		if not d then return end
		if d.ghost then d.ghost:Destroy() end
		cells[d.v].holder.Visible = true
		for _, f in ipairs(d.frozen or {}) do f.ScrollingEnabled = true end
		return d
	end
	local conns = {}
	conns[1] = UIS.InputChanged:Connect(function(input)
		local d = drag
		if not d then return end
		local touch = d.input.UserInputType == Enum.UserInputType.Touch
		if (touch and input ~= d.input) or (not touch and input.UserInputType ~= Enum.UserInputType.MouseMovement) then return end
		local delta = input.Position - d.start
		if not d.moved then
			if delta.Magnitude < 8 then return end
			d.moved = true
			if picked ~= d.i and not editing then
				picked, targets = nil, nil
				if canPremove() then tap(d.v)
				elseif free then tap(d.v)
				elseif not thinking and (not vsAI or s.turn == mine) then choose(d.i) paint() end
			end
			d.ghost = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromScale(0.155, 0.155), BackgroundTransparency = 1, ZIndex = 20 }, board)
			drawPiece(d.ghost, d.p)
			cells[d.v].holder.Visible = false
			d.frozen = {}
			local up = board.Parent
			while up and not up:IsA("LayerCollector") do
				if up:IsA("ScrollingFrame") and up.ScrollingEnabled then up.ScrollingEnabled = false d.frozen[#d.frozen + 1] = up end
				up = up.Parent
			end
		end
		-- the dragged piece starts on its square and follows the finger
		local size = board.AbsoluteSize
		local x = ((d.v - 1) % 8 + 0.5) / 8 + delta.X / size.X
		local y = ((d.v - 1) // 8 + 0.5) / 8 + delta.Y / size.Y
		d.x, d.y = x, y
		d.ghost.Position = UDim2.fromScale(x, y)
	end)
	conns[2] = UIS.InputEnded:Connect(function(input)
		local d = drag
		if not d then return end
		local touch = d.input.UserInputType == Enum.UserInputType.Touch
		if (touch and input ~= d.input) or (not touch and input.UserInputType ~= Enum.UserInputType.MouseButton1) then return end
		endDrag()
		if not d.moved then return end
		lastDrag = os.clock()
		local x, y = d.x, d.y
		if not x or x < 0 or x >= 1 or y < 0 or y >= 1 then paint() return end
		local v2 = math.floor(y * 8) * 8 + math.floor(x * 8) + 1
		if v2 == d.v then paint() return end
		if editing then
			local to = mine == 1 and v2 or 65 - v2
			s.b[to], s.b[d.i] = s.b[d.i], 0
			paint()
		else
			tap(v2, true)
		end
	end)
	root.Destroying:Connect(function() endDrag() for _, c in ipairs(conns) do c:Disconnect() end end)

	local surf2, txt, dim = H.theme()
	status = H.lab(panel, "", 12, Enum.Font.GothamBold, txt, nil, UDim2.new(1, -4, 0, 34))
	status.TextWrapped, status.LayoutOrder = true, 1
	info = H.lab(panel, "", 10, Enum.Font.Gotham, dim, nil, UDim2.new(1, -4, 0, 14))
	info.LayoutOrder = 2
	local grid = mk("Frame", { Size = UDim2.new(1, -4, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 3 }, panel)
	mk("UIGridLayout", { CellSize = UDim2.new(0.5, -3, 0, 28), CellPadding = UDim2.fromOffset(5, 5), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
	local buttons = {}
	local function button(order, label, fn)
		local b = mk("TextButton", { Size = UDim2.new(1, -4, 0, 28), BackgroundColor3 = surf2, Text = label(), Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = txt, AutoButtonColor = false, LayoutOrder = order, TextWrapped = true }, grid)
		corner(b, 8)
		buttons[#buttons + 1] = b
		b.MouseButton1Click:Connect(function()
			H.click()
			fn()
			b.Text = label()
		end)
		return b
	end
	button(3, function() return "New game" end, function() keepUnfinished() newGame() end)
	local function step(by)
		if review or #past == 0 then return end
		local at = math.clamp((view or #past) + by, 0, #past)
		view = at < #past and at or nil
		picked, targets = nil, nil
		say(view and ("Move " .. view .. " of " .. #past) or (over and "Final position" or turnText()))
		paint()
	end
	local backB = button(4, function() return "Step back" end, function() step(-1) end)
	local fwdB = button(6, function() return "Step forward" end, function() step(1) end)
	button(5, function() return vsAI and "Mode: vs computer" or "Mode: 2 players" end, function() keepUnfinished() vsAI = not vsAI newGame() end)
	local eloRow = mk("Frame", { Size = UDim2.new(1, -4, 0, 28), BackgroundColor3 = surf2, LayoutOrder = 6 }, grid)
	corner(eloRow, 8)
	buttons[#buttons + 1] = eloRow
	local eloText = H.lab(eloRow, "Bot Elo " .. elo, 10, Enum.Font.GothamBold, txt, UDim2.fromOffset(28, 0), UDim2.new(1, -56, 1, 0))
	eloText.TextXAlignment = Enum.TextXAlignment.Center
	for _, d in ipairs({ -100, 100 }) do
		local b = mk("TextButton", { AnchorPoint = Vector2.new(d > 0 and 1 or 0, 0), Position = UDim2.fromScale(d > 0 and 1 or 0, 0), Size = UDim2.fromOffset(28, 28), BackgroundTransparency = 1, Text = d > 0 and "+" or "-", Font = Enum.Font.GothamBlack, TextSize = 16, TextColor3 = txt }, eloRow)
		buttons[#buttons + 1] = b
		b.MouseButton1Click:Connect(function()
			H.click()
			elo = math.clamp(elo + d, 300, 2000)
			eloText.Text = "Bot Elo " .. elo
		end)
	end
	button(7, function() return "Side: " .. (mine == 1 and "White" or "Black") end, function() keepUnfinished() mine = -mine newGame() end)
	local autoB
	local function autoText() return "Auto promote: " .. (autoPiece() > 0 and KINDS[autoPiece()] or "Off") end
	autoB = button(8, autoText, function()
		chooser("Auto promote", { { "Off", 0 }, { "Queen", 5 }, { "Knight", 2 }, { "Rook", 4 }, { "Bishop", 3 } }, function(kind)
			H.auto(kind)
			autoB.Text = autoText()
			paint()
		end)
	end)
	local resign = button(9, function() return "Resign" end, function()
		if over or custom or free or #past == 0 then return end
		stopThink()
		over, picked, targets = true, nil, nil
		say(vsAI and "You resigned" or ((s.turn == 1 and "White" or "Black") .. " resigned"))
		record("Resigned")
		paint()
	end)
	anaButton = button(2, function() return review and "Close analysis" or "Analyze this match" end, function()
		if review then
			closeReview()
			settle()
			if vsAI and not free and not over and s.turn ~= mine then think() end
			paint()
		else
			local log = H.store()
			for _, e in ipairs(log) do if e.id == recId then return analyze(panel, e) end end
		end
	end)
	local prevB = button(10, function() return "Previous move" end, function() if review then showPly(review.at - 1) end end)
	local nextB = button(11, function() return "Next move" end, function() if review then showPly(review.at + 1) end end)
	syncUI = function()
		anaButton.Visible = review ~= nil or (over == true and recId ~= nil and not custom)
		anaButton.Text = review and "Close analysis" or "Analyze this match"
		prevB.Visible, nextB.Visible = review ~= nil, review ~= nil
		resign.Visible = not over and not review and not custom and #past > 0
		backB.Visible, fwdB.Visible = not review and #past > 0, not review and #past > 0
	end
	button(12, function() return screen and "Close big board" or "Big board" end, function() setBig(not screen) end)
	button(13, function() return free and "Free moves: On" or "Free moves: Off" end, function()
		closeReview()
		stopThink()
		picked, targets = nil, nil
		free = not free
		if free then custom = true end
		settle()
		paint()
		if not free and vsAI and not over and s.turn ~= mine then think() end
	end)

	-- position editor: pick a piece below, then tap squares
	local editor = mk("Frame", { Size = UDim2.new(1, -4, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 4, Visible = false }, panel)
	mk("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, editor)
	local tray = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1 }, editor)
	mk("UIGridLayout", { CellSize = UDim2.fromOffset(30, 30), CellPadding = UDim2.fromOffset(4, 4), SortOrder = Enum.SortOrder.LayoutOrder }, tray)
	local marks = {}
	for n, p in ipairs({ 1, 2, 3, 4, 5, 6, -1, -2, -3, -4, -5, -6, 0 }) do
		local b = mk("TextButton", { BackgroundColor3 = DARK, Text = p == 0 and "X" or "", Font = Enum.Font.GothamBlack, TextSize = 14, TextColor3 = RGB(255, 255, 255), AutoButtonColor = false, LayoutOrder = n }, tray)
		corner(b, 6)
		drawPiece(mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, b), p)
		marks[p] = mk("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = PICK, Thickness = 2.5, Enabled = p == brush }, b)
		b.MouseButton1Click:Connect(function()
			H.click()
			marks[brush].Enabled = false
			brush = p
			marks[p].Enabled = true
		end)
	end
	local row = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2 }, editor)
	mk("UIGridLayout", { CellSize = UDim2.new(0.5, -3, 0, 26), CellPadding = UDim2.fromOffset(5, 5), SortOrder = Enum.SortOrder.LayoutOrder }, row)
	local function small(order, label, fn)
		local b = mk("TextButton", { BackgroundColor3 = surf2, Text = label(), Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = txt, AutoButtonColor = false, LayoutOrder = order }, row)
		corner(b, 8)
		buttons[#buttons + 1] = b
		b.MouseButton1Click:Connect(function() H.click() fn() b.Text = label() end)
	end
	small(1, function() return "Clear board" end, function() for i = 1, 64 do s.b[i] = 0 end paint() end)
	small(2, function() return "Start position" end, function() s.b = E.new().b paint() end)
	small(3, function() return "To move: " .. (s and s.turn == -1 and "Black" or "White") end, function() s.turn = -s.turn end)
	button(14, function() return editing and "Done editing" or "Edit board" end, function()
		closeReview()
		stopThink()
		picked, targets = nil, nil
		editing = not editing
		editor.Visible = editing
		if editing then
			s = { b = table.clone(s.b), turn = s.turn, castle = 0, ep = 0, half = 0 }
			custom, over, last = true, false, nil
			say("Pick a piece, then tap squares")
		else
			s.castle = castleBits(s.b)
			past, keys = {}, {}
			keys[E.key(s)] = 1
			if not settle() and vsAI and not free and s.turn ~= mine then think() end
		end
		paint()
	end)
	local logBox = mk("Frame", { Size = UDim2.new(1, -4, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 30 }, panel)
	mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, logBox)
	local armed = 0
	renderLog = function()
		for _, c in ipairs(logBox:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
		local a, b, c = H.theme()
		local log = H.store()
		H.lab(logBox, "Match history", 11, Enum.Font.GothamBold, b, nil, UDim2.new(1, 0, 0, 20)).LayoutOrder = 0
		if #log == 0 then
			H.lab(logBox, "Finished matches appear here", 10, Enum.Font.Gotham, c, nil, UDim2.new(1, 0, 0, 16)).LayoutOrder = 1
			return
		end
		local TONE = { Win = RGB(122, 196, 98), Loss = RGB(226, 98, 86), Resigned = RGB(226, 98, 86), Draw = RGB(214, 190, 110) }
		for k, e in ipairs(log) do
			local row = mk("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = a, BorderSizePixel = 0, LayoutOrder = k }, logBox)
			corner(row, 8)
			local _, plies = tostring(e.mv):gsub("%S+", "")
			H.lab(row, tostring(e.r), 10, Enum.Font.GothamBold, TONE[e.r] or b, UDim2.fromOffset(8, 2), UDim2.new(1, -74, 0, 15))
			H.lab(row, ((e.vs or 0) > 0 and ("Bot " .. e.vs) or "2 players") .. ", " .. math.ceil(plies / 2) .. " moves, " .. os.date("%d %b %H:%M", e.t), 9, Enum.Font.Gotham, c, UDim2.fromOffset(8, 17), UDim2.new(1, -74, 0, 14))
			local go = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0), Size = UDim2.fromOffset(62, 24), BackgroundColor3 = RGB(91, 126, 116), Text = "Analyze", Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = RGB(255, 255, 255), AutoButtonColor = false }, row)
			corner(go, 7)
			go.MouseButton1Click:Connect(function() H.click() analyze(panel, e) end)
		end
		local wipe = mk("TextButton", { Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = a, Text = "Clear history", Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = RGB(226, 98, 86), AutoButtonColor = false, LayoutOrder = 100 }, logBox)
		corner(wipe, 8)
		wipe.MouseButton1Click:Connect(function()
			H.click()
			if os.clock() - armed > 3 then armed = os.clock() wipe.Text = "Tap again to clear" return end
			armed = 0
			table.clear(log)
			H.save()
			renderLog()
		end)
	end
	renderLog()
	H.restyle(function()
		local a, b, c = H.theme()
		status.TextColor3, info.TextColor3 = b, c
		renderLog()
		for _, x in ipairs(buttons) do x.BackgroundColor3 = a if x:IsA("TextButton") then x.TextColor3 = b end end
	end)
	fit()
	newGame()
	return { tap = tap, state = function() return s, over end }
end

-- Errors go to the developer only (once per message); players are not shown the details
__rvT1_1.reported = {}
function __rvT1_1.report(where, err)
	local text = tostring(where) .. ": " .. tostring(err)
	if __rvT1_1.reported[text] then return end
	__rvT1_1.reported[text] = true
	warn("[RenVersal] " .. tostring(where) .. " had a problem")
	task.spawn(function()
		local full = "v" .. tostring(__rvCrash.ver) .. " " .. text
		for _ = 1, 90 do
			if __rvT1_1.errReport then pcall(__rvT1_1.errReport, full) return end
			task.wait(1)
		end
	end)
end
function __rvT1_1.guard(where, fn, ...)
	local args = table.pack(...)
	local out = table.pack(xpcall(function() return fn(table.unpack(args, 1, args.n)) end, function(e) return tostring(e) .. "\n" .. debug.traceback() end))
	if out[1] then return true, table.unpack(out, 2, out.n) end
	__rvT1_1.report(where, out[2])
	return false
end

-- Custom backgrounds: picture, GIF, or a sprite sheet (many frames in one picture, shown one by one)
function __rvT1_1.sheetGrid(text)
	local c, r = tostring(text or ""):match("^%s*(%d+)%s*[xX]%s*(%d+)")
	c, r = tonumber(c), tonumber(r)
	if not c or c < 1 or r < 1 or c * r > 400 then return nil end
	local n = tonumber(tostring(text):match("^%s*%d+%s*[xX]%s*%d+%s*[xX]%s*(%d+)"))
	local fps = tonumber(tostring(text):match("@%s*(%d+)")) or 12
	return { cols = c, rows = r, frames = math.clamp(n or c * r, 1, c * r), fps = math.clamp(fps, 1, 30) }
end
function __rvT1_1.backdrop(host, E)
	local B = { token = 0 }
	local holder
	function B.clear()
		B.token += 1
		if holder then holder:Destroy() holder = nil end
	end
	function B.set(src, gridText, done)
		B.clear()
		src = tostring(src or ""):match("^%s*(.-)%s*$")
		if src == "" then return end
		local my = B.token
		local function tell(ok, why) if done then done(ok, why) end end
		task.spawn(function()
			local ok, err = pcall(function()
				local gca = getcustomasset or getsynasset
				local grid = __rvT1_1.sheetGrid(gridText)
				local image, gif
				if src:match("^%d+$") then image = "rbxassetid://" .. src
				elseif src:match("^rbxassetid://%d+$") then image = src
				else
					assert(src:find("^https://"), "use an asset id or an https link")
					assert(writefile and gca, "this executor cannot load files")
					local body = __rvT1_1.TRfetch(src)
					assert(type(body) == "string" and #body > 100 and #body < 8e6, "the link did not answer")
					local ext = body:sub(1, 3) == "GIF" and "gif" or (body:sub(2, 4) == "PNG" and "png" or (body:sub(1, 2) == "\255\216" and "jpg" or nil))
					assert(ext, "not a PNG, JPG or GIF")
					if makefolder then pcall(makefolder, "RenVersal") pcall(makefolder, "RenVersal/bg") end
					local key = 5381
					for i = 1, #src do key = (key * 33 + src:byte(i)) % 4294967296 end
					local base = string.format("RenVersal/bg/%08x", key)
					if ext == "gif" then
						local G = E.gif and E.gif()
						assert(G and buffer, "this executor cannot decode GIF")
						local g = G.decode(body, 300, 300, G.breathe)
						G.thin(g, 60)
						local sheets = G.sheets(g, G.breathe, 1024)
						local assets = {}
						for k, sh in ipairs(sheets) do
							writefile(base .. "_" .. k .. ".png", sh.png)
							assets[k] = gca(base .. "_" .. k .. ".png")
						end
						gif = { assets = assets, frames = g.frames, w = g.w, h = g.h }
					else
						writefile(base .. "." .. ext, body)
						image = gca(base .. "." .. ext)
					end
				end
				if my ~= B.token or not host.Parent then return end
				holder = Instance.new("Frame")
				holder.Name, holder.Size, holder.BackgroundTransparency, holder.ClipsDescendants = "rvBackdrop", UDim2.fromScale(1, 1), 1, true
				holder.ZIndex = E.z or 1
				Instance.new("UICorner", holder).CornerRadius = UDim.new(0, E.radius or 12)
				holder.Parent = host
				local mine = holder
				local function img(a)
					local im = Instance.new("ImageLabel")
					im.BackgroundTransparency, im.Size, im.Image = 1, UDim2.fromScale(1, 1), a
					im.ImageTransparency = E.fade or 0
					im.Parent = mine
					return im
				end
				tell(true)
				if gif then
					local layers = {}
					for i, a in ipairs(gif.assets) do
						layers[i] = img(a)
						layers[i].ImageRectSize = Vector2.new(gif.w, gif.h)
						layers[i].ImageTransparency = 1
					end
					local i, shown = 1, nil
					while mine.Parent and my == B.token do
						local f = gif.frames[i]
						if shown and shown ~= f.sheet then layers[shown].ImageTransparency = 1 end
						shown = f.sheet
						layers[shown].ImageRectOffset = Vector2.new(f.x, f.y)
						layers[shown].ImageTransparency = E.fade or 0
						task.wait(math.max(f.delay, 1 / 30))
						i = i % #gif.frames + 1
					end
				elseif grid then
					-- the picture is made cols x rows times the box and slid one cell at a time
					local im = img(image)
					im.Size = UDim2.fromScale(grid.cols, grid.rows)
					local start = os.clock()
					while mine.Parent and my == B.token do
						local n = math.floor((os.clock() - start) * grid.fps) % grid.frames
						im.Position = UDim2.fromScale(-(n % grid.cols), -(n // grid.cols))
						task.wait()
					end
				else
					img(image).ScaleType = Enum.ScaleType.Crop
				end
			end)
			if not ok then tell(false, tostring(err):sub(-90)) end
		end)
	end
	return B
end
-- Profile extras: card background, your own name and badge (only you see it), copy an avatar
function __rvT1_1.spoofText(t, real, fake)
	local plain = (t:gsub("<[^>]->", ""))
	if plain == real.display then return fake.display end
	if plain == real.name then return fake.name ~= real.name and fake.name or t end
	if plain == "@" .. real.name then return fake.name ~= real.name and ("@" .. fake.name) or t end
	local function swap(s, from, to)
		local i, j = s:find(from, 1, true)
		if not i then return s end
		return s:sub(1, i - 1) .. to .. s:sub(j + 1)
	end
	-- chat line or card header: only the name part changes, never the message
	if plain:sub(1, #real.display + 1) == real.display .. ":" then return swap(t, real.display, fake.display) end
	if plain:sub(1, #real.name + 1) == real.name .. ":" then return swap(t, real.name, fake.name) end
	if plain == real.display .. " (@" .. real.name .. ")" then
		return swap(swap(t, "@" .. real.name, "@" .. fake.name), real.display, fake.display)
	end
	return t
end

function __rvT1_1.spoofer(lp, skip)
	local S = { on = false, conns = {}, orig = setmetatable({}, { __mode = "k" }), wrote = setmetatable({}, { __mode = "k" }) }
	local real, fake
	local function add(c) S.conns[#S.conns + 1] = c end
	local function apply(o)
		if not (o:IsA("TextLabel") or o:IsA("TextButton")) then return end
		if skip and o:IsDescendantOf(skip) then return end
		local function fix()
			if not S.on then return end
			local t = o.Text
			if t == S.wrote[o] then return end
			local n = __rvT1_1.spoofText(t, real, fake)
			if n ~= t then
				S.orig[o], S.wrote[o] = t, n
				o.Text = n
			end
		end
		fix()
		add(o:GetPropertyChangedSignal("Text"):Connect(fix))
	end
	local function watch(root)
		pcall(function()
			for _, d in ipairs(root:GetDescendants()) do pcall(apply, d) end
			add(root.DescendantAdded:Connect(function(d) if S.on then pcall(apply, d) end end))
		end)
	end
	local function character(ch)
		if not ch then return end
		task.spawn(function()
			local hum = ch:WaitForChild("Humanoid", 10)
			if hum and S.on then
				hum.DisplayName = fake.display
				watch(ch)
			end
		end)
	end
	function S.stop()
		S.on = false
		for _, c in ipairs(S.conns) do pcall(function() c:Disconnect() end) end
		S.conns = {}
		for o, t in pairs(S.orig) do pcall(function() o.Text = t end) end
		table.clear(S.orig)
		table.clear(S.wrote)
		pcall(function() lp.Character:FindFirstChildOfClass("Humanoid").DisplayName = lp.DisplayName end)
	end
	function S.start(display, name, verified)
		S.stop()
		real = { display = lp.DisplayName, name = lp.Name }
		display = display ~= "" and display or (name ~= "" and name or real.display)
		-- U+E000 is the verified glyph in Roblox fonts
		fake = { display = verified and (display .. " " .. utf8.char(0xE000)) or display, name = name ~= "" and name or real.name }
		S.on = true
		watch(lp:FindFirstChildOfClass("PlayerGui"))
		pcall(function() watch(game:GetService("CoreGui")) end)
		add(lp.CharacterAdded:Connect(character))
		character(lp.Character)
		return fake
	end
	return S
end

-- "123" is a user id, anything else a username
function __rvT1_1.findUser(Players, text)
	text = (tostring(text or ""):gsub("^%s+", ""):gsub("%s+$", ""):gsub("^@", ""))
	if text == "" then return nil, "Type a username or a user id" end
	local id = text:match("^%d+$") and tonumber(text)
	if not id then
		local ok, r = pcall(function() return Players:GetUserIdFromNameAsync(text) end)
		if not ok or not r then return nil, "No player with that username" end
		id = r
	end
	local name
	local ok, r = pcall(function() return Players:GetNameFromUserIdAsync(id) end)
	if ok then name = r end
	if not name then return nil, "No player with that id" end
	return id, name
end

function __rvT1_1.emojiSet()
	local list = {
		{"\u{1F600}","grin happy senyum"}, {"\u{1F603}","smile happy senang"}, {"\u{1F604}","laugh smile ketawa"}, {"\u{1F601}","beam grin nyengir"},
		{"\u{1F606}","laughing haha ngakak"}, {"\u{1F605}","sweat smile keringat"}, {"\u{1F923}","rofl guling ngakak"}, {"\u{1F602}","joy tears nangis ketawa"},
		{"\u{1F642}","slight smile senyum"}, {"\u{1F609}","wink kedip"}, {"\u{1F60A}","blush malu senang"}, {"\u{1F607}","angel malaikat"},
		{"\u{1F970}","love hearts sayang"}, {"\u{1F60D}","heart eyes suka cinta"}, {"\u{1F929}","star struck kagum"}, {"\u{1F618}","kiss cium"},
		{"\u{1F60B}","yum enak"}, {"\u{1F61B}","tongue lidah"}, {"\u{1F61C}","wink tongue jahil"}, {"\u{1F92A}","crazy gila"},
		{"\u{1F917}","hug peluk"}, {"\u{1F92D}","oops tutup mulut"}, {"\u{1F92B}","shush diam"}, {"\u{1F914}","think mikir hmm"},
		{"\u{1F910}","zipper bungkam"}, {"\u{1F928}","raised eyebrow curiga"}, {"\u{1F610}","neutral datar"}, {"\u{1F611}","expressionless"},
		{"\u{1F636}","no mouth bisu"}, {"\u{1F60F}","smirk sinis"}, {"\u{1F612}","unamused males"}, {"\u{1F644}","eye roll"},
		{"\u{1F62C}","grimace meringis"}, {"\u{1F60C}","relieved lega"}, {"\u{1F614}","pensive sedih"}, {"\u{1F62A}","sleepy ngantuk"},
		{"\u{1F634}","sleeping tidur"}, {"\u{1F637}","mask masker"}, {"\u{1F912}","thermometer sakit"}, {"\u{1F92E}","vomit muntah"},
		{"\u{1F975}","hot panas"}, {"\u{1F976}","cold dingin"}, {"\u{1F974}","woozy pusing"}, {"\u{1F635}","dizzy"},
		{"\u{1F92F}","exploding head kaget"}, {"\u{1F920}","cowboy"}, {"\u{1F973}","party pesta"}, {"\u{1F60E}","cool sunglasses keren"},
		{"\u{1F913}","nerd kutu buku"}, {"\u{1F9D0}","monocle selidik"}, {"\u{1F615}","confused bingung"}, {"\u{1F641}","frown murung"},
		{"\u{1F62E}","wow open mouth kaget"}, {"\u{1F62F}","hushed"}, {"\u{1F632}","astonished terkejut"}, {"\u{1F633}","flushed malu"},
		{"\u{1F97A}","pleading memohon"}, {"\u{1F626}","frowning"}, {"\u{1F628}","fearful takut"}, {"\u{1F630}","anxious cemas"},
		{"\u{1F625}","sad relieved"}, {"\u{1F622}","cry sedih nangis"}, {"\u{1F62D}","sob nangis kencang"}, {"\u{1F631}","scream teriak"},
		{"\u{1F616}","confounded"}, {"\u{1F623}","persevere"}, {"\u{1F61E}","disappointed kecewa"}, {"\u{1F613}","downcast"},
		{"\u{1F629}","weary capek"}, {"\u{1F62B}","tired lelah"}, {"\u{1F971}","yawn menguap"}, {"\u{1F624}","triumph kesal"},
		{"\u{1F621}","pout marah"}, {"\u{1F620}","angry marah"}, {"\u{1F92C}","swear umpat"}, {"\u{1F608}","devil setan"},
		{"\u{1F47F}","imp"}, {"\u{1F480}","skull mati tengkorak"}, {"\u{1F4A9}","poop"}, {"\u{1F921}","clown badut"},
		{"\u{1F47B}","ghost hantu"}, {"\u{1F47D}","alien"}, {"\u{1F916}","robot"}, {"\u{1F63A}","cat kucing"},
		{"\u{1F648}","see no evil monyet"}, {"\u{1F649}","hear no evil"}, {"\u{1F64A}","speak no evil"}, {"\u{1F44D}","like thumbs up jempol ok"},
		{"\u{1F44E}","dislike thumbs down"}, {"\u{1F44C}","ok hand sip"}, {"\u{1F90C}","pinched"}, {"\u{1F90F}","pinching kecil"},
		{"\u{270C}\u{FE0F}","victory peace"}, {"\u{1F91E}","fingers crossed semoga"}, {"\u{1F91F}","love you"}, {"\u{1F918}","rock metal"},
		{"\u{1F919}","call me"}, {"\u{1F448}","left kiri"}, {"\u{1F449}","right kanan"}, {"\u{1F446}","up atas"},
		{"\u{1F447}","down bawah"}, {"\u{261D}\u{FE0F}","point"}, {"\u{270B}","stop hand"}, {"\u{1F44B}","wave dadah halo"},
		{"\u{1F91A}","back hand"}, {"\u{1F590}\u{FE0F}","five"}, {"\u{1F596}","vulcan"}, {"\u{1F44F}","clap tepuk tangan"},
		{"\u{1F64C}","raise hands hore"}, {"\u{1F450}","open hands"}, {"\u{1F932}","palms doa"}, {"\u{1F91D}","handshake salam"},
		{"\u{1F64F}","pray please makasih mohon"}, {"\u{270D}\u{FE0F}","write tulis"}, {"\u{1F4AA}","muscle kuat"}, {"\u{1F440}","eyes mata lihat"},
		{"\u{1F9E0}","brain otak pintar"}, {"\u{2764}\u{FE0F}","heart love merah cinta"}, {"\u{1F9E1}","orange heart"}, {"\u{1F49B}","yellow heart"},
		{"\u{1F49A}","green heart"}, {"\u{1F499}","blue heart"}, {"\u{1F49C}","purple heart"}, {"\u{1F5A4}","black heart"},
		{"\u{1F90D}","white heart"}, {"\u{1F494}","broken heart patah hati"}, {"\u{1F495}","two hearts"}, {"\u{1F49E}","revolving hearts"},
		{"\u{1F493}","beating heart"}, {"\u{1F496}","sparkling heart"}, {"\u{1F498}","cupid"}, {"\u{1F4AF}","hundred seratus"},
		{"\u{1F525}","fire api mantap"}, {"\u{2728}","sparkles kilau"}, {"\u{2B50}","star bintang"}, {"\u{1F31F}","glowing star"},
		{"\u{26A1}","lightning petir"}, {"\u{1F4A5}","boom ledakan"}, {"\u{1F4A2}","anger"}, {"\u{1F4A6}","sweat"},
		{"\u{1F4A8}","dash"}, {"\u{1F4A4}","zzz tidur"}, {"\u{1F389}","tada party selamat"}, {"\u{1F38A}","confetti"},
		{"\u{1F381}","gift hadiah"}, {"\u{1F382}","cake ultah"}, {"\u{1F3C6}","trophy juara"}, {"\u{1F947}","gold medal"},
		{"\u{1F3AE}","game"}, {"\u{1F579}\u{FE0F}","joystick"}, {"\u{1F3B5}","music musik"}, {"\u{1F3B6}","notes lagu"},
		{"\u{1F3A4}","mic nyanyi"}, {"\u{1F3AF}","target"}, {"\u{1F680}","rocket roket"}, {"\u{1F4A1}","idea ide"},
		{"\u{1F4B0}","money uang"}, {"\u{1F4B8}","money fly"}, {"\u{1F451}","crown raja mahkota"}, {"\u{1F48E}","gem premium"},
		{"\u{1F514}","bell notif"}, {"\u{1F4CC}","pin"}, {"\u{2705}","check benar ya"}, {"\u{274C}","cross salah tidak"},
		{"\u{2753}","question tanya"}, {"\u{2757}","exclamation"}, {"\u{26A0}\u{FE0F}","warning awas"}, {"\u{1F6AB}","forbidden dilarang"},
		{"\u{1F4F7}","camera foto"}, {"\u{1F4F1}","phone hp"}, {"\u{1F4BB}","laptop"}, {"\u{1F512}","lock kunci"},
		{"\u{1F511}","key"}, {"\u{1F6E0}\u{FE0F}","tools alat"}, {"\u{1F5FF}","moai batu"}, {"\u{1F35C}","noodle mie"},
		{"\u{1F354}","burger"}, {"\u{1F355}","pizza"}, {"\u{2615}","coffee kopi"}, {"\u{1F34E}","apple"},
		{"\u{1F308}","rainbow pelangi"}, {"\u{1F319}","moon bulan malam"}, {"\u{2600}\u{FE0F}","sun matahari"}, {"\u{1F327}\u{FE0F}","rain hujan"},
		{"\u{1F436}","dog anjing"}, {"\u{1F431}","cat face"}, {"\u{1F438}","frog kodok"}, {"\u{1F414}","chicken ayam"},
		{"\u{1F410}","goat"}, {"\u{1F984}","unicorn"}, {"\u{1F339}","rose mawar"}
	}
	local known = {}
	for _, x in ipairs(list) do known[x[1]] = true end
	-- reactions saved by 4.89 are numbers 1..6
	local old = { "\u{1F44D}", "\u{2764}\u{FE0F}", "\u{1F602}", "\u{1F62E}", "\u{1F622}", "\u{1F525}" }
	local function norm(v)
		if type(v) == "number" then return old[v] end
		return (type(v) == "string" and known[v]) and v or nil
	end
	return list, old, norm
end

-- decode "\104\116" / "\x68" escapes and string.char(...) constants (works offline)
function __rvT1_1.plainStrings(code)
	local function ch(n)
		n = tonumber(n)
		if n and n >= 32 and n < 127 and n ~= 34 and n ~= 39 and n ~= 92 then return string.char(n) end
		return nil
	end
	local function inner(body)
		body = body:gsub("\\(\\?)", function(second)
			if second == "\\" then return "\1\1" end
			return "\\"
		end)
		body = body:gsub("\\x(%x%x)", function(h) return ch(tonumber(h, 16)) end)
		body = body:gsub("\\(%d%d?%d?)", function(d) return ch(d) end)
		return (body:gsub("\1\1", "\\\\"))
	end
	code = code:gsub('"([^"\n]*)"', function(b) return '"' .. inner(b) .. '"' end)
	code = code:gsub("'([^'\n]*)'", function(b) return "'" .. inner(b) .. "'" end)
	code = code:gsub("string%.char%s*%(([%d%s,]+)%)", function(args)
		local out = {}
		for n in args:gmatch("%d+") do
			local c = ch(n)
			if not c then return nil end
			out[#out + 1] = c
		end
		return '"' .. table.concat(out) .. '"'
	end)
	return code
end

function __rvT1_1.findLinks(text)
	local out, seen = {}, {}
	for url in tostring(text or ""):gmatch("https?://[^%s\"'<>`%(%)%[%]{},;|\\^]+") do
		url = url:gsub("%.+$", "")
		if not seen[url] and #url > 10 and #out < 40 then
			seen[url] = true
			out[#out + 1] = url
		end
	end
	return out
end

-- RichText preview with links coloured
function __rvT1_1.paintLinks(text)
	local function safe(s) return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;")) end
	local out, from = {}, 1
	while true do
		local a, b = text:find("https?://[^%s\"'<>`%(%)%[%]{},;|\\^]+", from)
		if not a then break end
		out[#out + 1] = safe(text:sub(from, a - 1))
		out[#out + 1] = '<font color="#5EE6FF"><u>' .. safe(text:sub(a, b)) .. "</u></font>"
		from = b + 1
	end
	out[#out + 1] = safe(text:sub(from))
	return table.concat(out)
end

-- creator only pages inside the Premium panel: link bypass and deobfuscator
function __rvT1_1.creatorPages(E)
	local mk, lab, corner = E.mk, E.lab, E.corner
	local Http = game:GetService("HttpService")
	local CYAN, GOLD = Color3.fromRGB(94, 230, 255), Color3.fromRGB(247, 210, 130)
	local function copy(t, note)
		local put = setclipboard or toclipboard
		if put and pcall(put, t) then E.say(note or "Copied.") else E.say("Clipboard is not supported by this executor.") end
	end
	local function page()
		local p = mk("ScrollingFrame", { Size = UDim2.new(1, 0, 1, -108), Position = UDim2.fromOffset(0, 108), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), Visible = false }, E.parent)
		local l = mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, p)
		l:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() p.CanvasSize = UDim2.fromOffset(0, l.AbsoluteContentSize.Y + 16) end)
		return p
	end
	local n = 0
	local function order() n += 1 return n end
	local function row(p, h)
		return mk("Frame", { Size = UDim2.new(1, -6, 0, h), BackgroundTransparency = 1, LayoutOrder = order() }, p)
	end
	local function button(parent, text, x, w, col, fn)
		local b = mk("TextButton", { Position = UDim2.new(x, x > 0 and 3 or 0, 0, 0), Size = UDim2.new(w, -3, 1, 0), BackgroundColor3 = col or E.SURF2, Text = text, Font = E.FONTB, TextSize = 11, TextColor3 = col and E.INK or E.TXT, AutoButtonColor = false }, parent)
		corner(b, 9)
		b.MouseButton1Click:Connect(fn)
		return b
	end
	local function field(p, h, placeholder, multi)
		local t = mk("TextBox", { Size = UDim2.new(1, -6, 0, h), LayoutOrder = order(), BackgroundColor3 = E.SURF, Text = "", PlaceholderText = placeholder, PlaceholderColor3 = E.DIM, TextColor3 = E.TXT,
			Font = multi and Enum.Font.RobotoMono or E.FONT, TextSize = 11, ClearTextOnFocus = false, MultiLine = multi or false, TextWrapped = multi or false, ClipsDescendants = true,
			TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = multi and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center }, p)
		corner(t, 9)
		mk("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, multi and 6 or 0) }, t)
		return t
	end
	local function note(p, text, h)
		local l = lab(p, text, 11, E.FONT, E.DIM, nil, UDim2.new(1, -6, 0, h or 30))
		l.TextWrapped = true
		l.LayoutOrder = order()
		return l
	end

	-- ===== link bypass =====
	local bp = page()
	do
		local BASE = "https://api.bypass.lat/bypass/free/"
		local KINDS = { { "Linkvertise", "linkvertise" }, { "Link-Unlock", "link-unlock" }, { "Rekonise", "rekonise" }, { "Link4Sub", "link4sub" },
			{ "Subnise", "subnise" }, { "BoostyLink", "boostylink" }, { "bstshrt", "bstshrt" }, { "Sub2s", "sub2s" },
			{ "LinkUnlocker", "linkunlocker" }, { "Mboost", "mboost" }, { "Sub4Unlock", "sub4unlock" }, { "ScriptPastebin", "scriptpastebin" } }
		note(bp, "Ad link bypass. Pick the service, paste the link, press Bypass.", 18)
		local grid = row(bp, 92)
		mk("UIGridLayout", { CellSize = UDim2.new(0.25, -4, 0, 27), CellPadding = UDim2.fromOffset(4, 4), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
		local kind, result, busy, chips = KINDS[1][2], nil, false, {}
		local function style()
			for k, b in pairs(chips) do
				b.BackgroundColor3 = k == kind and CYAN or E.SURF2
				b.TextColor3 = k == kind and E.INK or E.TXT
			end
		end
		for i, k in ipairs(KINDS) do
			local b = mk("TextButton", { LayoutOrder = i, BackgroundColor3 = E.SURF2, Text = k[1], Font = E.FONTB, TextSize = 10, TextColor3 = E.TXT, AutoButtonColor = false }, grid)
			corner(b, 8)
			chips[k[2]] = b
			b.MouseButton1Click:Connect(function() kind = k[2] style() end)
		end
		style()
		local link = field(bp, 30, "https://...")
		local btns = row(bp, 30)
		local out = note(bp, "No result yet.", 70)
		out.TextYAlignment = Enum.TextYAlignment.Top
		-- the answer layout is not documented: look for the usual field names, else show it raw
		local function found(v, depth)
			if type(v) ~= "table" or depth > 3 then return nil end
			for _, f in ipairs({ "result", "bypassed", "destination", "url", "link", "key", "content" }) do
				if type(v[f]) == "string" and v[f] ~= "" then return v[f] end
			end
			for _, x in pairs(v) do
				local r = found(x, depth + 1)
				if r then return r end
			end
			return nil
		end
		button(btns, "Bypass", 0, 0.5, CYAN, function()
			if busy then return end
			local u = link.Text:gsub("%s", "")
			if not u:find("^https?://") then out.Text = "Paste a full link first." return end
			busy, result = true, nil
			out.Text = "Working..."
			task.spawn(function()
				local body = __rvT1_1.TRfetch(BASE .. kind .. "?url=" .. Http:UrlEncode(u))
				busy = false
				if type(body) ~= "string" then out.Text = "No answer from the server." return end
				local ok, d = pcall(Http.JSONDecode, Http, body)
				result = ok and found(d, 1) or nil
				out.Text = result and ("Result: " .. result:sub(1, 300)) or ("Answer: " .. body:sub(1, 300))
				result = result or body
			end)
		end)
		button(btns, "Copy result", 0.5, 0.5, nil, function()
			if result then copy(result) end
		end)
	end

	-- ===== deobfuscator =====
	local dp = page()
	do
		-- Synx API (documented by the owner): POST multipart, field "file", header X-Api-Key.
		-- answer: { engine, code, ms, pasteUrl, filename }
		local API = { url = "https://synx.dpdns.org/api/v1/deobfuscate", key = E.apiKey }
		local tabs, cur, seq = {}, nil, 0
		local bar = mk("ScrollingFrame", { Size = UDim2.new(1, -6, 0, 26), LayoutOrder = order(), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0, ScrollingDirection = Enum.ScrollingDirection.X, CanvasSize = UDim2.new() }, dp)
		mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, bar)
		local input = field(dp, 86, "Paste code here, or a link and press Fetch link", true)
		local r1, r2 = row(dp, 28), row(dp, 28)
		local status = note(dp, "", 30)
		local outBox = mk("ScrollingFrame", { Size = UDim2.new(1, -6, 0, 150), LayoutOrder = order(), BackgroundColor3 = E.SURF, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new() }, dp)
		corner(outBox, 9)
		local outL = mk("TextLabel", { Position = UDim2.fromOffset(8, 6), Size = UDim2.new(1, -18, 0, 0), BackgroundTransparency = 1, RichText = true, Text = "", Font = Enum.Font.RobotoMono, TextSize = 11, TextColor3 = E.TXT, TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top }, outBox)
		note(dp, "Links found (blue). Copy one, or open it in a new tab to deobfuscate it too.", 30).TextColor3 = CYAN
		local links = mk("Frame", { Size = UDim2.new(1, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = order() }, dp)
		mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, links)
		local refresh, newTab, fetch

		local function clip(s, max)
			if #s <= max then return s end
			return s:sub(1, max)
		end
		local function show()
			local t = tabs[cur]
			if not t then return end
			t.shown = clip(t.src, 12000)
			input.Text = t.shown
			local body = t.out or t.src
			local prev = clip(body, 5000)
			if #body > 5000 then prev = prev .. "\n... (" .. #body .. " characters, use Copy for everything)" end
			outL.Text = __rvT1_1.paintLinks(prev)
			local h = 140
			pcall(function()
				h = game:GetService("TextService"):GetTextSize(prev, 11, Enum.Font.RobotoMono, Vector2.new(math.max(100, outBox.AbsoluteSize.X - 18), 1e6)).Y
			end)
			outL.Size = UDim2.new(1, -18, 0, h + 8)
			outBox.CanvasSize = UDim2.fromOffset(0, h + 20)
			outBox.CanvasPosition = Vector2.new(0, 0)
			status.Text = t.note or (#t.src > 12000 and "Large file: the box shows the first 12000 characters." or "")
			for _, c in ipairs(links:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
			for i, url in ipairs(__rvT1_1.findLinks((t.paste and (t.paste .. "\n") or "") .. body)) do
				local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 26), LayoutOrder = i, BackgroundColor3 = E.SURF }, links)
				corner(f, 8)
				local l = lab(f, url, 10, Enum.Font.RobotoMono, CYAN, UDim2.fromOffset(8, 0), UDim2.new(1, -130, 1, 0))
				l.TextTruncate = Enum.TextTruncate.AtEnd
				local function mini(text, x, col, fn)
					local b = mk("TextButton", { Position = UDim2.new(1, x, 0, 3), Size = UDim2.fromOffset(56, 20), BackgroundColor3 = col, Text = text, Font = E.FONTB, TextSize = 10, TextColor3 = E.INK, AutoButtonColor = false }, f)
					corner(b, 7)
					b.MouseButton1Click:Connect(fn)
				end
				mini("Copy", -118, CYAN, function() copy(url, "Link copied.") end)
				mini("Open", -60, GOLD, function() newTab("") fetch(url) end)
			end
		end
		refresh = function()
			for _, c in ipairs(bar:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
			local x = 0
			for i, t in ipairs(tabs) do
				local b = mk("TextButton", { Size = UDim2.fromOffset(58, 24), LayoutOrder = i, BackgroundColor3 = i == cur and GOLD or E.SURF2, Text = t.name, Font = E.FONTB, TextSize = 11, TextColor3 = i == cur and E.INK or E.TXT, AutoButtonColor = false }, bar)
				corner(b, 8)
				b.MouseButton1Click:Connect(function() cur = i refresh() end)
				x += 62
			end
			local function side(text, o, fn)
				local b = mk("TextButton", { Size = UDim2.fromOffset(30, 24), LayoutOrder = o, BackgroundColor3 = E.SURF2, Text = text, Font = E.FONTB, TextSize = 14, TextColor3 = E.TXT, AutoButtonColor = false }, bar)
				corner(b, 8)
				b.MouseButton1Click:Connect(fn)
				x += 34
			end
			side("+", 100, function() newTab("") end)
			side("x", 101, function()
				table.remove(tabs, cur)
				if #tabs == 0 then newTab("") return end
				cur = math.min(cur, #tabs)
				refresh()
			end)
			bar.CanvasSize = UDim2.fromOffset(x, 0)
			show()
		end
		newTab = function(src)
			if #tabs >= 8 then E.say("Close a tab first (8 at most).") return end
			seq += 1
			tabs[#tabs + 1] = { name = "Tab " .. seq, src = src or "" }
			cur = #tabs
			refresh()
		end
		fetch = function(url)
			local t = tabs[cur]
			if not t then return end
			t.src, t.out, t.paste, t.note = url, nil, nil, "Downloading..."
			show()
			task.spawn(function()
				local body = __rvT1_1.TRfetch(url)
				if type(body) == "string" and body ~= "" and #body < 3e6 then
					t.src, t.note = body, "Downloaded " .. #body .. " characters."
				else
					t.note = "Could not download that link."
				end
				if tabs[cur] == t then show() end
			end)
		end
		local function typed()
			local t = tabs[cur]
			if t and input.Text ~= t.shown then t.src, t.out, t.paste, t.note = input.Text, nil, nil, nil return true end
			return false
		end
		input.FocusLost:Connect(function() if typed() then show() end end)
		button(r1, "Fetch link", 0, 0.34, nil, function()
			typed()
			local u = tabs[cur] and tabs[cur].src:match("https?://[^%s\"']+")
			if u then fetch(u) else status.Text = "Put a link in the box first." end
		end)
		button(r1, "Decode strings", 0.34, 0.33, CYAN, function()
			typed()
			local t = tabs[cur]
			if not t or t.src == "" then status.Text = "Nothing to decode yet." return end
			local out = __rvT1_1.plainStrings(t.src)
			t.out, t.note = out, out == t.src and "No escaped strings found." or "Escapes and string.char calls decoded."
			show()
		end)
		local busy = false
		button(r1, "Synx deobf", 0.67, 0.33, GOLD, function()
			typed()
			local t = tabs[cur]
			local req = (syn and syn.request) or request or http_request or (http and http.request)
			if not t or busy then return end
			if not req then status.Text = "This executor has no request function." return end
			if t.src == "" then status.Text = "Paste code or a link first." return end
			busy = true
			status.Text = "Deobfuscating with Synx..."
			task.spawn(function()
				local ok, err = pcall(function()
					local source = t.src
					-- a tab holding only a link: download the script behind it first
					local link = source:match("^%s*(https?://%S+)%s*$")
					if link then
						source = __rvT1_1.TRfetch(link)
						assert(type(source) == "string", "could not download that link")
					end
					local edge = "----rvsynx" .. tostring(math.random(100000000, 999999999))
					local body = "--" .. edge .. "\r\n"
						.. 'Content-Disposition: form-data; name="file"; filename="script.lua"\r\n'
						.. "Content-Type: application/octet-stream\r\n\r\n"
						.. source .. "\r\n--" .. edge .. "--\r\n"
					local r = req({ Url = API.url, Method = "POST", Body = body,
						Headers = { ["X-Api-Key"] = API.key, ["Content-Type"] = "multipart/form-data; boundary=" .. edge } })
					assert(type(r) == "table", "no answer")
					local good, d = pcall(Http.JSONDecode, Http, r.Body or "")
					if good and type(d) == "table" and type(d.code) == "string" then
						t.out = d.code
						t.paste = type(d.pasteUrl) == "string" and d.pasteUrl or nil
						t.note = "Done: " .. tostring(d.engine or "unknown engine") .. " in " .. tostring(d.ms or "?") .. " ms."
					else
						t.note = "Synx HTTP " .. tostring(r.StatusCode) .. ": " .. tostring(r.Body):sub(1, 160)
					end
				end)
				busy = false
				if not ok then t.note = "Failed: " .. tostring(err):sub(-120) end
				if tabs[cur] == t then show() end
			end)
		end)
		button(r2, "Copy output", 0, 0.5, nil, function()
			local t = tabs[cur]
			if t then copy(t.out or t.src) end
		end)
		button(r2, "Clear tab", 0.5, 0.5, nil, function()
			local t = tabs[cur]
			if t then t.src, t.out, t.paste, t.note = "", nil, nil, nil show() end
		end)
		newTab("")
	end
	return { Bypass = bp, Deobf = dp }
end

-- R6 movement styles (idle + walk pairs). IDs and speeds from public FE scripts (Energize, Psycho).
function __rvT1_1.r6Styles(E)
	local mk, corner = E.mk, E.corner
	E.state.r6Styles = type(E.state.r6Styles) == "table" and E.state.r6Styles or {}
	-- idle { id, weight, speed }, walk { id, weight, speed }
	local BUILT = {
		{ "Psycho", { 33796059, 1, 100 }, { 184574340, 0.5, 40 } },
		{ "Energizer", { 27432691, 1, 30 }, { 259438880, 1, 30 } },
		{ "Levitate", { 313762630, 1, 1 }, { 313762630, 1, 1 } },
		{ "Float Sit", { 179224234, 1, 1 }, { 179224234, 1, 1 } },
		{ "Head Loop", { 35154961, 1, 100 }, { 35154961, 1, 100 } },
		{ "Spinner", { 188632011, 1, 2 }, { 136801964, 1, 1 } },
		{ "Slasher", { 204295235, 1, 1 }, { 218504594, 1, 1 } },
		{ "Crawler", { 182724289, 1, 1 }, { 282574440, 1, 1 } },
		{ "Dino", { 182724289, 1, 1 }, { 204328711, 1, 1 } },
		{ "Dancer", { 429730430, 1, 1 }, { 429703734, 1, 1 } },
	}
	local style, tracks, hum, playing = nil, {}, nil, nil
	local function stop()
		for _, t in pairs(tracks) do pcall(function() t:Stop(0.15) end) end
		tracks, hum, playing = {}, nil, nil
	end
	local box = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = E.order, Visible = false }, E.parent)
	mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, box)
	local head = E.lab(box, "R6 STYLES (tap to use, tap again to stop). Roblox has no R6 animation packs in the store.", 10, E.FONTB, E.DIM, nil, UDim2.new(1, 0, 0, 28))
	head.TextWrapped, head.LayoutOrder = true, 1
	local grid = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2 }, box)
	mk("UIGridLayout", { CellSize = UDim2.new(0.3333, -4, 0, 30), CellPadding = UDim2.fromOffset(4, 4), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
	local TINT = { Color3.fromRGB(255, 107, 129), Color3.fromRGB(255, 190, 92), Color3.fromRGB(96, 224, 170), Color3.fromRGB(92, 200, 255), Color3.fromRGB(178, 160, 255) }
	local buttons = {}
	local function paint()
		for name, b in pairs(buttons) do
			local on = style and style[1] == name
			b.btn.BackgroundColor3 = on and b.tint or E.SURF2
			b.btn.TextColor3 = on and E.INK or E.TXT
		end
	end
	local function add(i, s)
		local tint = TINT[(i - 1) % #TINT + 1]
		local b = mk("TextButton", { LayoutOrder = i, BackgroundColor3 = E.SURF2, Text = s[1], Font = E.FONTB, TextSize = 11, TextColor3 = E.TXT, AutoButtonColor = false }, grid)
		corner(b, 9)
		buttons[s[1]] = { btn = b, tint = tint }
		b.MouseButton1Click:Connect(function()
			E.click()
			local same = style and style[1] == s[1]
			stop()
			if E.stopOne then E.stopOne() end
			style = (not same) and s or nil
			paint()
			E.say(style and ("R6 style: " .. s[1]) or "R6 style off.")
		end)
	end
	local count = 0
	for _, s in ipairs(BUILT) do count += 1 add(count, s) end
	for _, c in ipairs(E.state.r6Styles) do
		if type(c) == "table" and type(c.name) == "string" and tonumber(c.idle) and tonumber(c.walk) then
			count += 1
			add(count, { c.name, { tonumber(c.idle), 1, 1 }, { tonumber(c.walk), 1, 1 } })
		end
	end
	local function field(order, hint)
		local t = mk("TextBox", { Size = UDim2.new(1, 0, 0, 28), LayoutOrder = order, BackgroundColor3 = E.SURF, Text = "", PlaceholderText = hint, PlaceholderColor3 = E.DIM, TextColor3 = E.TXT, Font = E.FONT, TextSize = 11, ClearTextOnFocus = false }, box)
		corner(t, 9)
		return t
	end
	local nameBox = field(3, "Your style name")
	local idleBox = field(4, "Idle animation ID (the Capture tab records IDs from any script)")
	local walkBox = field(5, "Walk animation ID")
	local save = mk("TextButton", { Size = UDim2.new(1, 0, 0, 28), LayoutOrder = 6, BackgroundColor3 = Color3.fromRGB(92, 200, 255), Text = "Save my style", Font = E.FONTB, TextSize = 11, TextColor3 = E.INK, AutoButtonColor = false }, box)
	corner(save, 9)
	save.MouseButton1Click:Connect(function()
		E.click()
		local name, idle, walk = nameBox.Text:sub(1, 16), idleBox.Text:match("%d+"), walkBox.Text:match("%d+")
		if name == "" or not (idle and walk) then E.say("Fill the name and both IDs.") return end
		if buttons[name] then E.say("That name is taken.") return end
		table.insert(E.state.r6Styles, { name = name, idle = idle, walk = walk })
		E.save()
		count += 1
		add(count, { name, { tonumber(idle), 1, 1 }, { tonumber(walk), 1, 1 } })
	end)
	-- emote buttons from the two public scripts (same ids, speed and loop as the originals)
	local one, oneName, oneBtn = nil, nil, nil
	local function stopOne()
		if one then pcall(function() one:Stop(0.15) end) pcall(function() one:Destroy() end) end
		if oneBtn then oneBtn.BackgroundColor3, oneBtn.TextColor3 = E.SURF2, E.TXT end
		one, oneName, oneBtn = nil, nil, nil
	end
	E.stopOne = stopOne
	local function scriptGroup(order, title, list)
		local t = E.lab(box, title, 11, E.FONTB, E.TXT, nil, UDim2.new(1, 0, 0, 20))
		t.LayoutOrder = order
		local g = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = order + 1 }, box)
		mk("UIGridLayout", { CellSize = UDim2.new(0.3333, -4, 0, 30), CellPadding = UDim2.fromOffset(4, 4), SortOrder = Enum.SortOrder.LayoutOrder }, g)
		for i, e in ipairs(list) do
			local name, key = e[1], title .. e[1]
			local b = mk("TextButton", { LayoutOrder = i, BackgroundColor3 = E.SURF2, Text = name, Font = E.FONTB, TextSize = 10, TextColor3 = E.TXT, AutoButtonColor = false }, g)
			corner(b, 9)
			b.MouseButton1Click:Connect(function()
				E.click()
				local same = oneName == key
				stopOne()
				if same then E.say(name .. " off.") return end
				local ch = E.player.Character
				local h = ch and ch:FindFirstChildOfClass("Humanoid")
				if not h or h.RigType ~= Enum.HumanoidRigType.R6 then E.say("This needs an R6 character.") return end
				if style then stop() style = nil paint() end
				local a = Instance.new("Animation")
				a.AnimationId = "rbxassetid://" .. e[2]
				local ok, tr = pcall(function() return h:LoadAnimation(a) end)
				if not (ok and tr) then E.say("This game blocked " .. name .. ".") return end
				tr.Priority = Enum.AnimationPriority.Action
				tr.Looped = e[6]
				tr:Play(e[3], e[4], e[5])
				one, oneName, oneBtn = tr, key, b
				b.BackgroundColor3, b.TextColor3 = E.TXT, E.INK
				E.say(name .. " on.")
			end)
		end
	end
	scriptGroup(7, "ENERGIZE SCRIPT (" .. #(E.list or {}) .. ")", E.list or {})
	scriptGroup(9, "PSYCHO SCRIPT (2)", { { "Psycho Idle", 33796059, 0.1, 1, 1e8, true }, { "Psycho Walk", 184574340, 0.1, 0.5, 40, true } })
	local function sync() box.Visible = E.shown() end
	for _, b in ipairs(E.buttons) do b.MouseButton1Click:Connect(sync) end
	sync()
	local function load(h, spec)
		local a = Instance.new("Animation")
		a.AnimationId = "rbxassetid://" .. spec[1]
		local ok, t = pcall(function() return h:LoadAnimation(a) end)
		if not (ok and t) then return nil end
		t.Priority = Enum.AnimationPriority.Action
		t.Looped = true
		return t
	end
	E.bind(game:GetService("RunService").Heartbeat, function()
		if not style then return end
		local ch = E.player.Character
		local h = ch and ch:FindFirstChildOfClass("Humanoid")
		if not h or h.Health <= 0 or h.RigType ~= Enum.HumanoidRigType.R6 then
			if hum then stop() end
			return
		end
		if h ~= hum then
			stop()
			hum = h
			tracks.idle, tracks.walk = load(h, style[2]), load(h, style[3])
		end
		local want = h.MoveDirection.Magnitude > 0.1 and "walk" or "idle"
		if want ~= playing then
			local old, new = playing and tracks[playing], tracks[want]
			playing = want
			local spec = want == "walk" and style[3] or style[2]
			if old then old:Stop(0.1) end
			if new then
				new:Play(0.1, spec[2], 1)
				new:AdjustSpeed(spec[3])
			end
		end
	end)
end

function __rvT1_1.identity(E)
	local win, prof, lp, Players, card, C = E.win, E.tab, E.lp, E.Players, E.card, E.C
	local Http = game:GetService("HttpService")
	local FILE = "RenVersal/profile.json"
	local saved = {}
	pcall(function() saved = Http:JSONDecode(readfile(FILE)) end)
	if type(saved) ~= "table" then saved = {} end
	local function save()
		pcall(function() makefolder("RenVersal") end)
		pcall(function() writefile(FILE, Http:JSONEncode(saved)) end)
	end
	local function say(title, text, kind) win:Notify({ Title = title, Text = text, Type = kind or "good", Duration = 3 }) end

	local sp = __rvT1_1.spoofer(lp, win.gui)
	local function refresh()
		if saved.on or saved.verified then
			local f = sp.start(saved.on and saved.display or "", saved.on and saved.name or "", saved.verified == true)
			E.nameLabel.Text, E.userLabel.Text = f.display, "@" .. f.name
		else
			sp.stop()
			E.nameLabel.Text, E.userLabel.Text = lp.DisplayName, "@" .. lp.Name
		end
	end
	if win.maid then win.maid:Add(function() sp.stop() end) end

	local who = prof:AddSection({ Title = "Custom name", Icon = "user" })
	who:AddInput({ Name = "Display name", Placeholder = "leave empty to keep yours", Default = saved.display or "", Callback = function(v) saved.display = tostring(v or "") save() end })
	who:AddInput({ Name = "Username", Placeholder = "leave empty to keep yours", Default = saved.name or "", Callback = function(v) saved.name = tostring(v or "") save() end })
	who:AddToggle({ Name = "Verified badge", Description = "Visual only. Only you can see it", Default = saved.verified == true, Callback = function(v) saved.verified = v save() refresh() end })
	who:AddToggle({ Name = "Use custom name", Description = "Changes names on your screen only", Default = saved.on == true, Callback = function(v) saved.on = v save() refresh() end })
	who:AddButtons({ { Name = "Apply", Icon = "check", Callback = function()
		save()
		if saved.on then refresh() say("Custom name", "Updated.") else say("Custom name", "Turn on Use custom name first.", "warn") end
	end } })

	local av = prof:AddSection({ Title = "Copy avatar", Icon = "users" })
	local box = av:AddCustom(70)
	local pic = C.new("ImageLabel", { Size = UDim2.fromOffset(66, 66), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, Image = "rbxthumb://type=AvatarHeadShot&id=" .. lp.UserId .. "&w=150&h=150", Parent = box })
	local info = C.label(box, "Type a username or user id", 12, "muted", { Position = UDim2.fromOffset(76, 0), Size = UDim2.new(1, -78, 1, 0), TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left })
	local query, busy = "", false
	local function copyAvatar(put)
		if busy then return end
		busy = true
		info.Text = "Looking up..."
		task.spawn(function()
			local id, name = __rvT1_1.findUser(Players, query)
			if not id then
				info.Text = name
			else
				pic.Image = "rbxthumb://type=AvatarHeadShot&id=" .. id .. "&w=150&h=150"
				info.Text = "@" .. name .. "  ID " .. id
				if put then
					local U = E.getU()
					local ok, why = false, "Avatar tools are still loading"
					if U and (U.ccatCopyAvatar or U.avatarApply) then
						local ran, a, b = pcall(U.ccatCopyAvatar or U.avatarApply, id, name)
						if ran then ok, why = a, b else ok, why = false, a end
					end
					say("Copy avatar", ok and ("Wearing @" .. name) or tostring(why), ok and "good" or "bad")
				end
			end
			busy = false
		end)
	end
	av:AddInput({ Name = "Player", Placeholder = "username or user id", Callback = function(v, enter)
		query = tostring(v or "")
		if enter then copyAvatar(false) end
	end })
	av:AddButtons({
		{ Name = "Copy avatar", Icon = "check", Callback = function() copyAvatar(true) end },
		{ Name = "My avatar", Icon = "x", Callback = function()
			local U = E.getU()
			if not U then return say("Copy avatar", "Avatar tools are still loading", "warn") end
			pcall(function()
				if U.ccat and U.ccat.on and U.ccat.on.copy then U.ccatUnequip("copy") else U.avatarRestore() end
			end)
			say("Copy avatar", "Back to your own avatar.")
		end },
	})

	local bgs = prof:AddSection({ Title = "Card background", Icon = "palette" })
	local back = __rvT1_1.backdrop(card, { z = 0, radius = 12, fade = 0.55, gif = function() return __rvT1_1.gifLib end })
	local src = bgs:AddInput({ Name = "Image", Placeholder = "asset id or https link (png, jpg, gif)", Default = saved.bg or "" })
	local grid = bgs:AddInput({ Name = "Sprite grid", Placeholder = "only for sprite sheets: 7x7x48@12", Default = saved.grid or "" })
	local function useBack(tell)
		saved.bg, saved.grid = src.Value, grid.Value
		save()
		back.set(src.Value, grid.Value, function(ok, why)
			if tell then say(ok and "Background set" or "Background failed", ok and "Card updated." or tostring(why), ok and "good" or "bad") end
		end)
	end
	bgs:AddButtons({
		{ Name = "Apply", Icon = "check", Callback = function() useBack(true) end },
		{ Name = "Clear", Icon = "x", Callback = function() src:Set("", true) grid:Set("", true) useBack(true) end },
	})
	if (saved.bg or "") ~= "" then useBack(false) end
	refresh()
end

-- Music extras (4.69): synced lyrics, spectrum bars, library, sound effects
function __rvT1_1.lyricTools()
	local L = {}
	local function trim(s) return (tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", "")) end
	L.trim = trim
	local NOISE = { "official", "audio", "video", "lyric", "visuali", "prod", "remaster", "explicit", "clean", "hq", "hd", "4k", "free dl", "download", "feat", "ft.", "ft ", "with ", "bass boost", "8d", "mv" }
	-- "Artist - Title (Official Video)" -> title, artist
	function L.clean(title, artist)
		title, artist = tostring(title or ""), tostring(artist or "")
		local left, right = title:match("^(.-)%s+%-%s+(.+)$")
		if left and trim(left) ~= "" then artist, title = left, right end
		local function drop(inner)
			local low = inner:lower()
			for _, w in ipairs(NOISE) do if low:find(w, 1, true) then return "" end end
			return nil
		end
		title = title:gsub("%s*%b()", drop):gsub("%s*%b[]", drop)
		title = title:gsub("%s+[fF][eE]?[aA]?[tT]%.?%s.*$", "")
		artist = artist:gsub("%s*%b()", ""):gsub("%s*%-%s*[Tt]opic$", ""):gsub("VEVO$", "")
		return trim(title), trim(artist)
	end
	-- slowed / sped up uploads: look up the original and stretch its times
	function L.edit(title)
		local low = " " .. tostring(title):lower():gsub("[%p]", " ") .. " "
		local kind
		for _, w in ipairs({ " slowed ", " slow and reverb ", " slow reverb " }) do if low:find(w, 1, true) then kind = "slowed" end end
		for _, w in ipairs({ " sped up ", " speed up ", " spedup ", " nightcore ", " sped " }) do if low:find(w, 1, true) then kind = "sped" end end
		if not kind then return nil, title end
		local function drop(inner)
			local x = inner:lower()
			return (x:find("slow") or x:find("sped") or x:find("speed") or x:find("reverb") or x:find("nightcore")) and "" or nil
		end
		local base = tostring(title):gsub("%s*%b()", drop):gsub("%s*%b[]", drop)
		local lb, cut = base:lower(), nil
		for _, w in ipairs({ "slowed", "sped", "speed", "nightcore", "slow" }) do
			local at = lb:find("[%s%-|~+]+" .. w .. "%f[%W]")
			if at and (not cut or at < cut) then cut = at end
		end
		if cut then base = base:sub(1, cut - 1) end
		return kind, trim((base:gsub("[%s%-|~,+]+$", "")))
	end
	local function stamp(t)
		local m, s, f = t:match("^(%d+):(%d+)[%.:]?(%d*)$")
		if not m then return nil end
		return tonumber(m) * 60 + tonumber(s) + (f ~= "" and tonumber(f) / 10 ^ #f or 0)
	end
	function L.parseLrc(text)
		local out = {}
		for raw in (tostring(text or "") .. "\n"):gmatch("([^\r\n]*)\r?\n") do
			local times, rest = {}, raw
			while true do
				local tag, after = rest:match("^%s*%[([%d:%.]+)%](.*)$")
				if not tag then break end
				local t = stamp(tag)
				if t then times[#times + 1] = t end
				rest = after
			end
			-- enhanced files carry a time before every word: keep them
			local words
			if #times == 1 and rest:find("<%d+:[%d%.]+>") then
				words = {}
				for tg, w in rest:gmatch("<([%d:%.]+)>([^<]*)") do
					local at = stamp(tg)
					if at then
						local prev = words[#words]
						if prev and not prev.e then prev.e = at end
						if trim(w) ~= "" then words[#words + 1] = { t = at, w = w } end
					end
				end
				if #words == 0 then words = nil end
			end
			rest = trim((rest:gsub("<[%d:%.]+>", "")))
			for _, t in ipairs(times) do out[#out + 1] = { t = t, text = rest, words = words } end
		end
		table.sort(out, function(a, b) return a.t < b.t end)
		return out
	end
	-- NetEase word timing: [start,len](start,len,0)word...
	function L.parseYrc(text)
		local out = {}
		for raw in (tostring(text or "") .. "\n"):gmatch("([^\r\n]*)\r?\n") do
			local ls, rest = raw:match("^%[(%d+),%d+%](.*)$")
			if ls then
				local words, at = {}, 1
				while true do
					local s, e, ws, wd = rest:find("%((%d+),(%d+),%-?%d+%)", at)
					if not s then break end
					local nextAt = rest:find("%(%d+,%d+,%-?%d+%)", e + 1)
					local w = rest:sub(e + 1, (nextAt or #rest + 1) - 1)
					if w ~= "" then words[#words + 1] = { t = tonumber(ws) / 1000, e = (tonumber(ws) + tonumber(wd)) / 1000, w = w } end
					if not nextAt then break end
					at = nextAt
				end
				if #words > 0 then
					local parts = {}
					for i, w in ipairs(words) do parts[i] = w.w end
					out[#out + 1] = { t = tonumber(ls) / 1000, text = trim(table.concat(parts)), words = words }
				end
			end
		end
		table.sort(out, function(a, b) return a.t < b.t end)
		return out
	end
	function L.stretch(lines, r)
		for _, l in ipairs(lines) do
			l.t *= r
			for _, w in ipairs(l.words or {}) do w.t *= r w.e *= r end
		end
	end
	-- index of the line being sung at time t (0 before the first one)
	function L.at(lines, t)
		if not lines or #lines == 0 or t < lines[1].t then return 0 end
		local lo, hi = 1, #lines
		while lo < hi do
			local mid = (lo + hi + 1) // 2
			if lines[mid].t <= t then lo = mid else hi = mid - 1 end
		end
		return lo
	end
	local ESC = { ["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;", ["'"] = "&apos;" }
	function L.escape(s) return (tostring(s or ""):gsub("[&<>\"']", ESC)) end
	-- words already sung bright, the rest faded
	function L.markup(line, t, sung, ahead)
		if not line.words then return L.escape(line.text) end
		local out = {}
		for _, w in ipairs(line.words) do
			out[#out + 1] = '<font color="' .. (w.t <= t and sung or ahead) .. '">' .. L.escape(w.w) .. "</font>"
		end
		return table.concat(out)
	end
	local function plain(s) return (tostring(s or ""):lower():gsub("%b()", ""):gsub("[%p%s]", "")) end
	function L.same(a, b)
		local x, y = plain(a), plain(b)
		if x == "" or y == "" then return false end
		return x == y or (#y >= 4 and x:find(y, 1, true) ~= nil) or (#x >= 4 and y:find(x, 1, true) ~= nil)
	end
	-- best LRCLIB answer: right title, timed words first, then closest length
	function L.pick(list, title, artist, length)
		local best, score
		for _, it in ipairs(type(list) == "table" and list or {}) do
			if type(it) == "table" and L.same(it.trackName, title) then
				local synced = type(it.syncedLyrics) == "string" and it.syncedLyrics ~= ""
				local text = type(it.plainLyrics) == "string" and it.plainLyrics ~= ""
				if synced or text or it.instrumental then
					local off = (length and length > 0 and tonumber(it.duration)) and math.abs(it.duration - length) or 30
					local who = artist == "" or L.same(it.artistName, artist)
					if who or off <= 2 then
						local s = (synced and 1000 or 0) + (who and 300 or 0) - math.min(off, 250)
						if not score or s > score then best, score = it, s end
					end
				end
			end
		end
		return best
	end
	-- every way an upload name can be read: "Artist - Song", "Song - Artist", song only
	function L.candidates(rawTitle, rawArtist)
		local out, seen = {}, {}
		local function add(t, a)
			t, a = trim(t), trim(a)
			local k = plain(t) .. "/" .. plain(a)
			if t ~= "" and not seen[k] then seen[k] = true out[#out + 1] = { title = t, artist = a } end
		end
		local t, a = L.clean(rawTitle, rawArtist)
		add(t, a)
		local bare = tostring(rawTitle or ""):gsub("%b()", ""):gsub("%b[]", "")
		local left, right = bare:match("^(.-)%s+[%-|]%s+(.+)$")
		if left then
			local l, r = L.clean(left, ""), L.clean(right, "")
			add(l, r)
			add(r, l)
			add(l, "")
			add(r, "")
		end
		add(t, "")
		return out
	end
	-- true when a good part of the text is Hangul, Chinese, Japanese or Cyrillic
	function L.foreign(text)
		text = tostring(text or ""):gsub("%[[^%]\n]*%]", ""):gsub("%([%d,]+%)", "")
		local other = 0
		for _ in text:gmatch("[\208-\209\227-\237][\128-\191]+") do other += 1 end
		local _, latin = text:gsub("%a", "")
		return other > 0 and other / (other + latin) > 0.12
	end
	-- accept a result when the song name matches and the artist is named anywhere in the upload
	function L.pickLoose(list, cands, raw, length)
		local hay = plain(raw)
		local wantLatin = not L.foreign(raw)
		local best, score
		for _, it in ipairs(type(list) == "table" and list or {}) do
			if type(it) == "table" then
				local synced = type(it.syncedLyrics) == "string" and it.syncedLyrics ~= ""
				local text = type(it.plainLyrics) == "string" and it.plainLyrics ~= ""
				local named = false
				for _, c in ipairs(cands) do if L.same(it.trackName, c.title) then named = true end end
				if named and (synced or text or it.instrumental) then
					local off = (length and length > 0 and tonumber(it.duration)) and math.abs(it.duration - length) or 60
					local an = plain(it.artistName)
					local who = #an >= 3 and hay:find(an, 1, true) ~= nil
					for _, c in ipairs(cands) do if c.artist ~= "" and L.same(it.artistName, c.artist) then who = true end end
					if who or off <= 3 then
						local v = (synced and 1000 or 0) + (who and 300 or 0) - math.min(off, 250)
						if wantLatin and L.foreign(it.syncedLyrics or it.plainLyrics) then v -= 600 end
						if not score or v > score then best, score = it, v end
					end
				end
			end
		end
		return best
	end
	-- word times: the real ones, or (line timing only) spread over the line by word length
	-- letters only, so spaces and punctuation do not take singing time
	local function letters(text) return #(tostring(text):gsub("[%s%p]", "")) end
	-- drops the credit lines some files open with
	function L.tidy(lines)
		for i = #lines, 1, -1 do
			local t = lines[i].text or ""
			if t:find("^[^%w]*[\128-\255]+%s*:") or t:find("\228\189\156\232\175\141") or t:find("\228\189\156\230\155\178") then table.remove(lines, i) end
		end
		return lines
	end
	-- syllables of one word: vowel groups for Latin text, one per character for Hangul and Chinese or Japanese
	local function syllables(w)
		local n = select(2, w:gsub("[aeiouyAEIOUY]+", ""))
		for _ in w:gmatch("[\227-\237][\128-\191][\128-\191]") do n += 1 end
		for _ in w:gmatch("[\208-\209][\128-\191]") do n += 0.4 end
		if n == 0 then n = math.max(1, letters(w) / 3) end
		return n
	end
	local function lineSyllables(text)
		local n = 0
		for w in tostring(text):gmatch("%S+") do n += syllables(w) end
		return n
	end
	-- how fast this song is sung: seconds per syllable, from its own line times
	function L.rate(lines)
		local got = {}
		for i = 1, #lines - 1 do
			local n, gap = lineSyllables(lines[i].text), lines[i + 1].t - lines[i].t
			if n >= 3 and gap > 0.4 and gap < 12 then got[#got + 1] = gap / n end
		end
		if #got < 4 then return 0.28 end
		table.sort(got)
		-- the lower part of the list: long gaps are pauses, not slow singing
		return math.clamp(got[math.max(1, math.floor(#got * 0.35))], 0.14, 0.55)
	end
	function L.words(line, nextT, rate)
		if line.words then return line.words end
		if line.guess then return line.guess end
		rate = rate or 0.28
		local parts, sing, pause, total = {}, {}, {}, 0
		for w in tostring(line.text):gmatch("%S+%s*") do parts[#parts + 1] = w end
		for i, w in ipairs(parts) do
			sing[i] = syllables(w) + 0.15 + (i == #parts and 0.6 or 0)
			pause[i] = (i < #parts and w:find("[,;:%.!%?]%s*$")) and 0.8 or 0
			total += sing[i] + pause[i]
		end
		local gap = math.max((nextT or line.t + 8) - line.t, 0.2)
		local span = math.max(math.min(gap - 0.05, total * rate), 0.15)
		local out, used = {}, 0
		for i, w in ipairs(parts) do
			local at = line.t + span * used / math.max(total, 1)
			out[i] = { t = at, e = at + span * sing[i] / math.max(total, 1), w = w }
			used += sing[i] + pause[i]
		end
		line.guess = out
		return out
	end
	-- sung words bright, the word being sung fills letter by letter
	function L.karaoke(words, t, sung, now, ahead)
		local out = {}
		local function paint(col, s)
			if s ~= "" then out[#out + 1] = '<font color="' .. col .. '">' .. L.escape(s) .. "</font>" end
		end
		for i, w in ipairs(words) do
			local stop = w.e or (words[i + 1] and words[i + 1].t) or w.t + 0.4
			if t < w.t then paint(ahead, w.w)
			elseif t >= stop then paint(sung, w.w)
			else
				local body = w.w:match("^(.-)%s*$")
				local chars = {}
				for ch in body:gmatch(utf8.charpattern) do chars[#chars + 1] = ch end
				local k = math.clamp(math.ceil((t - w.t) / math.max(stop - w.t, 0.05) * #chars), 1, math.max(#chars, 1))
				paint(now, table.concat(chars, "", 1, math.min(k, #chars)))
				paint(ahead, table.concat(chars, "", k + 1) .. w.w:sub(#body + 1))
			end
		end
		return table.concat(out)
	end
	return L
end

function __rvT1_1.musicPlus(E)
	local win, C, tab, P, cfg, state = E.win, E.C, E.tab, E.P, E.cfg, E.state
	local new, corner, save, fetch, json, fmt = C.new, C.corner, E.save, E.fetch, E.json, E.fmt
	local Http = game:GetService("HttpService")
	local RS = game:GetService("RunService")
	local UIS = game:GetService("UserInputService")
	local SoundService = game:GetService("SoundService")
	local maid = win.maid
	local Ly = __rvT1_1.lyricTools()
	P._ly = Ly
	local ROOT = "RenVersal/music"
	local LYR = ROOT .. "/lyrics"
	local API = {}
	local function alive() return not win._dead end
	local function mkdir(p) if makefolder and isfolder and not isfolder(p) then pcall(makefolder, p) end end
	mkdir("RenVersal") mkdir(ROOT) mkdir(LYR)

	-- ------------------------------------------------------------ library file
	local lib = { liked = {}, lists = {}, recent = {}, shift = {}, session = {} }
	pcall(function()
		if isfile and isfile(ROOT .. "/library.json") then
			local t = json(readfile(ROOT .. "/library.json"))
			for k, v in pairs(type(t) == "table" and t or {}) do if lib[k] and type(v) == "table" then lib[k] = v end end
		end
	end)
	local libAt = 0
	local function saveLib()
		libAt += 1
		local mine = libAt
		task.delay(1, function()
			if mine == libAt and writefile then pcall(function() writefile(ROOT .. "/library.json", Http:JSONEncode(lib)) end) end
		end)
	end
	local function compact(t)
		return { key = t.key, id = t.id, title = t.title, artist = t.artist, source = t.source, duration = t.duration, art = t.art,
			url = t.url, path = t.path, sound = t.sound, playable = t.playable, permalink = t.permalink, media = t.media, auth = t.auth }
	end
	local function findKey(list, key)
		for i, t in ipairs(list) do if t.key == key then return i end end
		return nil
	end

	-- ------------------------------------------------------------ colours (from the cover, else teal to amber)
	local BASE = { Color3.fromRGB(35, 211, 190), Color3.fromRGB(77, 163, 255), Color3.fromRGB(255, 182, 72) }
	local tint = BASE
	local painters = {}
	local function seqOf(cols) return ColorSequence.new({ ColorSequenceKeypoint.new(0, cols[1]), ColorSequenceKeypoint.new(0.55, cols[2]), ColorSequenceKeypoint.new(1, cols[3]) }) end
	local base = nil
	local function retint(cols)
		tint = cols
		for _, f in ipairs(painters) do pcall(f, cols) end
	end
	local function shades(c)
		local h, s, v = c:ToHSV()
		s, v = math.max(s, 0.55), math.max(v, 0.85)
		return { Color3.fromHSV((h - 0.08) % 1, s, v), Color3.fromHSV(h, s * 0.85, 1), Color3.fromHSV((h + 0.1) % 1, s * 0.7, 1) }
	end
	local tintCache = {}
	local function coverTint(track)
		base = nil
		if not (cfg.tint and track and track.art and U and U.gif) then return retint(BASE) end
		if tintCache[track.key] then base = tintCache[track.key].base return retint(tintCache[track.key]) end
		retint(BASE)
		task.spawn(function()
			-- Roblox cannot read JPEG pixels, so an image proxy shrinks the cover to a tiny GIF
			local code, body = fetch("https://images.weserv.nl/?url=" .. Http:UrlEncode(track.art) .. "&w=8&h=8&fit=cover&output=gif")
			if code ~= 200 or not body or body:sub(1, 3) ~= "GIF" then return end
			local ok, g = pcall(U.gif.decode, body, 8, 1)
			if not ok or not g or not g.frames[1] then return end
			local px, r, gg, b, n = g.frames[1].px, 0, 0, 0, 0
			for i = 0, g.w * g.h - 1 do
				local cr, cg, cb = buffer.readu8(px, i * 4), buffer.readu8(px, i * 4 + 1), buffer.readu8(px, i * 4 + 2)
				local w = (math.max(cr, cg, cb) - math.min(cr, cg, cb)) + 4
				r += cr * w gg += cg * w b += cb * w n += w
			end
			if n == 0 then return end
			local c = Color3.fromRGB(r // n, gg // n, b // n)
			tintCache[track.key] = shades(c)
			tintCache[track.key].base = c
			if P.now == track then base = c retint(tintCache[track.key]) end
		end)
	end

	-- card colours: the cover darkened for the back, lightened for bars and the word being sung
	local pal, palFor = nil, false
	function API.palette()
		local key = base or BASE
		if palFor == key then return pal end
		palFor = key
		local c = base or Color3.fromRGB(40, 120, 130)
		local h, s = c:ToHSV()
		if s < 0.12 then
			pal = { back = Color3.fromRGB(46, 48, 56), low = Color3.fromRGB(14, 15, 19), accent = Color3.fromRGB(236, 240, 248), now = Color3.fromRGB(255, 206, 110) }
		else
			pal = { back = Color3.fromHSV(h, math.min(s * 0.8, 0.66), 0.3), low = Color3.fromHSV(h, math.min(s * 0.85, 0.7), 0.09),
				accent = Color3.fromHSV(h, math.clamp(s * 0.8, 0.34, 0.66), 1), now = Color3.fromHSV((h + 0.12) % 1, 0.5, 1) }
		end
		return pal
	end

	-- ------------------------------------------------------------ spectrum bars
	-- shaped from the loudness of the song (Roblox gives no frequency data for a Sound)
	local barSets = {}
	local function makeBars(parent, count, props)
		local f = new("Frame", props)
		f.BackgroundTransparency = 1
		f.Parent = parent
		local set = { frame = f, bars = {}, level = {} }
		for i = 1, count do
			local b = new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new((i - 1) / count, 1, 1, 0), Size = UDim2.new(1 / count, -2, 0, 2), BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0, Parent = f })
			corner(b, 2)
			set.bars[i], set.level[i] = b, 0
		end
		painters[#painters + 1] = function(cols)
			local s = seqOf(cols)
			for i, b in ipairs(set.bars) do
				local at = (i - 1) / math.max(count - 1, 1)
				b.BackgroundColor3 = at < 0.55 and cols[1]:Lerp(cols[2], at / 0.55) or cols[2]:Lerp(cols[3], (at - 0.55) / 0.45)
			end
			return s
		end
		painters[#painters](tint)
		barSets[#barSets + 1] = set
		return set
	end
	local peak, clock = 40, 0
	local function stepBars(dt)
		clock += dt
		local raw = P.loudness()
		peak = math.max(raw, peak - dt * 60, 40)
		local level = math.clamp(raw / peak, 0, 1)
		for _, set in ipairs(barSets) do
			local f = set.frame
			if cfg.bars and f.Visible and f.Parent and (set.showing == nil or set.showing()) then
				local n, h = #set.bars, f.Size.Y.Offset
				for i, b in ipairs(set.bars) do
					local at = (i - 1) / n
					local shape = 1 - at * 0.45 + math.sin(at * 9 + clock * 2.1) * 0.08
					local wob = math.clamp(math.noise(i * 0.61, clock * (3 + at * 5)) * 1.6 + 0.62, 0.08, 1)
					local goal = level ^ 1.6 * shape * wob
					local cur = set.level[i]
					cur += (goal - cur) * math.min(dt * (goal > cur and 28 or 9), 1)
					set.level[i] = cur
					b.Size = UDim2.new(1 / n, -2, 0, math.max(2, math.floor(cur * h)))
				end
			end
		end
	end

	-- ------------------------------------------------------------ lyrics: look up
	local entries, current = {}, nil
	local lyricsChanged = function() end
	local BROWSER = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0 Safari/537.36"
	local function netease(url)
		local send = (type(request) == "function" and request) or (type(http_request) == "function" and http_request) or (syn and syn.request)
		if not send then return nil end
		local ok, r = pcall(send, { Url = "https://music.163.com" .. url, Method = "GET", Headers = { ["User-Agent"] = BROWSER, Referer = "https://music.163.com/" } })
		return ok and type(r) == "table" and r.StatusCode == 200 and json(r.Body) or nil
	end
	local function lrclib(query)
		local code, body = fetch("https://lrclib.net/api/search?" .. query)
		return code == 200 and json(body) or nil
	end
	local function lookup(cands, raw, length)
		local q = function(x) return Http:UrlEncode(x) end
		local hit
		local wantLatin = not Ly.foreign(raw)
		local function fits(text) return not (wantLatin and Ly.foreign(text)) end
		local function try(query)
			local got = Ly.pickLoose(lrclib(query), cands, raw, length)
			if got and (not hit or (type(got.syncedLyrics) == "string" and got.syncedLyrics ~= "")) then hit = got end
			return hit and type(hit.syncedLyrics) == "string" and hit.syncedLyrics ~= "" and fits(hit.syncedLyrics)
		end
		local done = false
		for i = 1, math.min(#cands, 4) do
			local c = cands[i]
			done = try("track_name=" .. q(c.title) .. (c.artist ~= "" and ("&artist_name=" .. q(c.artist)) or ""))
			if done then break end
		end
		if not done then done = try("q=" .. q(cands[1].title .. " " .. cands[1].artist)) end
		if not done then done = try("q=" .. q((raw:gsub("%b()", ""):gsub("%b[]", ""):gsub("[%-|]", " ")))) end
		-- a synced hit in another script is still better than nothing
		local synced = hit and type(hit.syncedLyrics) == "string" and hit.syncedLyrics ~= ""
		local lined = synced and { kind = "lines", lrc = hit.syncedLyrics, from = "LRCLIB", length = hit.duration } or nil
		-- NetEase has word by word timing for many songs; it wins when it is the same recording
		for i = 1, math.min(#cands, 2) do
			local c = cands[i]
			local found = netease("/api/cloudsearch/pc?s=" .. q(c.title .. " " .. c.artist) .. "&type=1&limit=8")
			local songs = found and type(found.result) == "table" and found.result.songs
			local looked = 0
			for _, song in ipairs(type(songs) == "table" and songs or {}) do
				if looked >= 5 then break end
				local d = tonumber(song.dt) and song.dt / 1000 or 0
				local who = false
				for _, ar in ipairs(type(song.ar) == "table" and song.ar or {}) do
					for _, k in ipairs(cands) do if k.artist ~= "" and Ly.same(ar.name, k.artist) then who = true end end
				end
				local off = (length and length > 0) and math.abs(d - length) or 60
				if Ly.same(song.name, c.title) and (who or off <= 3) then
					looked += 1
					local j = netease("/api/song/lyric/v1?id=" .. tostring(song.id) .. "&lv=1&yv=1")
					if j then
						if type(j.yrc) == "table" and type(j.yrc.lyric) == "string" and #Ly.parseYrc(j.yrc.lyric) > 0 and (not lined or off <= 4) and (fits(j.yrc.lyric) or not lined or not fits(lined.lrc)) then return { kind = "words", yrc = j.yrc.lyric, from = "NetEase", length = d } end
						if type(j.lrc) == "table" and type(j.lrc.lyric) == "string" and #Ly.parseLrc(j.lrc.lyric) > 2 then if lined then return lined end return { kind = "lines", lrc = j.lrc.lyric, from = "NetEase", length = d } end
					end
				end
			end
		end
		if lined then return lined end
		if hit and hit.instrumental then return { kind = "instrumental", from = "LRCLIB" } end
		if hit and type(hit.plainLyrics) == "string" then return { kind = "plain", plain = hit.plainLyrics, from = "LRCLIB" } end
		return { kind = "none" }
	end
	local manual = {}
	local function wantLyrics(track, again)
		if not (track and cfg.lyrics) or track.source == "roblox" then
			current = track and { key = track.key, kind = "none", lines = {} } or nil
			return lyricsChanged()
		end
		local key = track.key
		if entries[key] and not again then current = entries[key] return lyricsChanged() end
		current = { key = key, kind = "loading", lines = {} }
		entries[key] = current
		lyricsChanged()
		local entry = current
		task.spawn(function()
			local ok, err = pcall(function()
				local path = LYR .. "/" .. (tostring(key):gsub("[^%w]", "")) .. "_4.json"
				local kept
				if not again and isfile and isfile(path) then kept = json(readfile(path)) end
				local kind, base = Ly.edit(track.title)
				local raw = base
				local cands = Ly.candidates(base, track.artist)
				if manual[key] then
					raw = manual[key]
					cands = Ly.candidates(manual[key], "")
				end
				local length = tonumber(P.length()) or 0
				if length <= 0 then length = tonumber(track.duration) or 0 end
				if not kept then
					kept = lookup(cands, raw, not kind and length or nil)
					if kept.kind ~= "none" and writefile then pcall(writefile, path, Http:JSONEncode(kept)) end
				end
				entry.from = kept.from and (kept.from .. (kept.kind == "words" and ", word timed" or (kept.kind == "lines" and ", words estimated" or ""))) or nil
				entry.kind = kept.kind
				if kept.kind == "words" then entry.lines = Ly.parseYrc(kept.yrc)
				elseif kept.kind == "lines" then entry.lines = Ly.parseLrc(kept.lrc)
				elseif kept.kind == "plain" then
					entry.lines = {}
					for raw in (kept.plain .. "\n"):gmatch("([^\r\n]*)\r?\n") do entry.lines[#entry.lines + 1] = { t = 0, text = raw } end
				else entry.lines = {} end
				entry.timed = kept.kind == "words" or kept.kind == "lines"
				if entry.timed then Ly.tidy(entry.lines) end
				if kind and entry.timed then
					local r = (length > 0 and tonumber(kept.length) and kept.length > 0) and length / kept.length or nil
					if r and ((kind == "slowed" and r >= 1.03 and r <= 1.8) or (kind == "sped" and r >= 0.55 and r <= 0.97)) then
						Ly.stretch(entry.lines, r)
					else
						entry.timed = false
					end
				end
			end)
			if not ok then entry.kind, entry.lines = "none", {} warn("[RV lyrics] " .. tostring(err)) end
			if current == entry then lyricsChanged() end
		end)
	end
	local function lyricTime()
		return P.position() + (tonumber(cfg.lyrShift) or 0) / 1000 + (current and tonumber(lib.shift[current.key]) or 0)
	end

	-- ------------------------------------------------------------ now playing extras
	local paintHeartTab = function() end
	function API.liked() return P.now and findKey(lib.liked, P.now.key) ~= nil end
	function API.toggleLike(t)
		t = t or P.now
		if not t then return end
		local at = findKey(lib.liked, t.key)
		if at then table.remove(lib.liked, at) else table.insert(lib.liked, 1, compact(t)) end
		saveLib()
		API.paintHeart()
		if API.paintLiked then API.paintLiked() end
	end
	function API.paintHeart() paintHeartTab() end
	function API.now(card)
		local heart = new("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -2, 0, 46), Size = UDim2.fromOffset(28, 26), Text = "", BackgroundTransparency = 1, AutoButtonColor = false, Parent = card })
		local ic = C.icon(heart, "heart", 18, "muted")
		ic.AnchorPoint, ic.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
		paintHeartTab = function()
			if ic:IsA("ImageLabel") then ic.ImageColor3 = API.liked() and Color3.fromRGB(255, 92, 122) or C.theme.muted end
		end
		heart.MouseButton1Click:Connect(function() API.toggleLike() end)
		paintHeartTab()
	end

	function API.lists() return lib.lists end
	function API.addToList(index)
		local t = P.now
		if not t then return end
		local l = lib.lists[index or 0]
		if not l then
			l = { name = "Playlist " .. (#lib.lists + 1), tracks = {} }
			table.insert(lib.lists, 1, l)
		end
		if not findKey(l.tracks, t.key) then table.insert(l.tracks, compact(t)) end
		saveLib()
		if API.paintLists then API.paintLists() end
		win:Notify({ Title = "Playlists", Text = "Added to " .. l.name, Type = "good", Duration = 1.8 })
	end
	function API.enqueue(t, nextUp)
		if not t then return end
		table.insert(P.queue, nextUp and math.min(P.index + 1, #P.queue + 1) or #P.queue + 1, table.clone(t))
		E.changed("queue")
		win:Notify({ Title = nextUp and "Plays next" or "Added to queue", Text = t.title, Type = "good", Duration = 1.6 })
	end

	-- ------------------------------------------------------------ lyrics for the card and the capsule
	-- returns { state, note, lines = { prev, cur, next }, words, t }
	function API.view()
		local e = current
		if not e then return { state = "idle", note = "Play a song to see its words" } end
		if e.kind == "loading" then return { state = "note", note = "Looking for the words..." } end
		if e.kind == "none" then return { state = "note", note = cfg.lyrics and "Words not found. Tap the mic to search by name" or "Lyrics are off" } end
		if e.kind == "instrumental" then return { state = "note", note = "Instrumental" } end
		local lines = e.lines
		if #lines == 0 then return { state = "note", note = "Words not found. Tap the mic to search by name" } end
		local t, i = lyricTime(), 0
		if e.timed then
			i = Ly.at(lines, t)
		else
			local len = P.length()
			i = len > 0 and math.clamp(math.floor(P.position() / len * #lines) + 1, 1, #lines) or 1
		end
		local function near(from, step)
			local k = from
			while k >= 1 and k <= #lines do
				if lines[k].text ~= "" then return lines[k], k end
				k += step
			end
		end
		if e.timed then
			local first = near(1, 1)
			if first and t < first.t then
				return { state = "timed", prev = "", cur = "\226\153\170  \226\153\170  \226\153\170", next = first.text, t = t, intro = true, from = e.from }
			end
		end
		local cur = lines[i]
		local prev = near(i - 1, -1)
		local nxt = near(i + 1, 1)
		local words
		if e.timed and cur and cur.text ~= "" then
			e.rate = e.rate or Ly.rate(lines)
			words = Ly.words(cur, lines[i + 1] and lines[i + 1].t, e.rate)
		end
		return { state = e.timed and "timed" or "plain", prev = prev and prev.text or "", cur = cur and cur.text or "", next = nxt and nxt.text or "", words = words, t = t,
			start = cur and cur.t, from = e.from }
	end
	-- "a line starts right now": move this song's timing so the nearest line starts at this moment
	function API.syncHere(first)
		local e = current
		if not (e and e.timed) then
			win:Notify({ Title = "Lyrics timing", Text = "This song has no timed lyrics", Type = "warn", Duration = 2 })
			return
		end
		local lt, best, gapBest = lyricTime(), nil, nil
		for _, l in ipairs(e.lines) do
			if l.text ~= "" then
				local d = math.abs(l.t - lt)
				if not gapBest or d < gapBest then best, gapBest = l, d end
				if first then break end
			end
		end
		if not best then return end
		lib.shift[e.key] = (tonumber(lib.shift[e.key]) or 0) + (best.t - lt)
		saveLib()
		win:Notify({ Title = "Lyrics synced", Text = best.text:sub(1, 60), Type = "good", Duration = 1.8 })
	end
	function API.seekLine(dir)
		local e = current
		if not (e and e.timed) then return end
		local k = math.clamp(Ly.at(e.lines, lyricTime()) + dir, 1, #e.lines)
		task.spawn(P.seekTo, math.max(e.lines[k].t - (tonumber(cfg.lyrShift) or 0) / 1000 - (tonumber(lib.shift[e.key]) or 0), 0))
	end
	function API.findWords(text)
		if not P.now then return end
		text = Ly.trim(text)
		manual[P.now.key] = text ~= "" and text or nil
		wantLyrics(P.now, true)
	end
	API.bars = function(parent, count, props, showing)
		local set = makeBars(parent, count, props)
		set.showing = showing
		return set
	end

	function API.lyrics()
		local sec = tab:AddSection({ Title = "Lyrics", Icon = "message-circle" })
		local function nudge(by)
			if not current then return end
			lib.shift[current.key] = (tonumber(lib.shift[current.key]) or 0) + by
			saveLib()
			win:Notify({ Title = "Lyrics timing", Text = string.format("%+.1f s for this song", lib.shift[current.key]), Type = "good", Duration = 1.4 })
		end
		sec:AddToggle({ Name = "Lyrics", Description = "Shown in the floating player and the top capsule (LRCLIB, NetEase)", Default = cfg.lyrics, Callback = function(v) cfg.lyrics = v save() if P.now then wantLyrics(P.now) end end })
		sec:AddInput({ Name = "Wrong or missing words", Placeholder = "artist - song, then enter", Callback = function(v, enter) if enter then API.findWords(tostring(v or "")) end end })
		sec:AddButtons({
			{ Name = "Sooner", Callback = function() nudge(0.1) end },
			{ Name = "Later", Callback = function() nudge(-0.1) end },
			{ Name = "Find again", Icon = "search", Callback = function() if P.now then wantLyrics(P.now, true) end end },
		})
		sec:AddLabel("Off time? Press the button the moment you hear a line begin (or tap the lyric in the floating player).", "muted")
		sec:AddButtons({
			{ Name = "Line starts now", Icon = "check", Callback = function() API.syncHere(false) end },
			{ Name = "First line now", Callback = function() API.syncHere(true) end },
		})
		sec:AddSlider({ Name = "Lyrics timing", Min = -2000, Max = 2000, Step = 100, Default = cfg.lyrShift, Suffix = " ms", Callback = function(v) cfg.lyrShift = v save() end })
	end

	-- ------------------------------------------------------------ liked, playlists, played lately
	function API.library()
		local function listView(sec, height, items, onDrop, empty)
			local holder = sec:AddCustom(height)
			local sf = new("ScrollingFrame", { Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3, BackgroundTransparency = 1, BorderSizePixel = 0, Parent = holder })
			C.list(sf, 4)
			local note = C.label(holder, "", 12, "dim", { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center })
			return function()
				for _, c in ipairs(sf:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
				local all = items()
				note.Text = #all == 0 and empty or ""
				for i, it in ipairs(all) do
					if i > 60 then break end
					local r = new("Frame", { Size = UDim2.new(1, -4, 0, 40), BackgroundTransparency = 0, LayoutOrder = i, Parent = sf })
					C.bind(r, "BackgroundColor3", "surface2")
					corner(r, 10)
					C.label(r, tostring(it.title or it.name), 12, "text", { Position = UDim2.fromOffset(10, 3), Size = UDim2.new(1, -88, 0, 18), Font = Enum.Font.GothamMedium, TextTruncate = Enum.TextTruncate.AtEnd })
					C.label(r, it.tracks and (#it.tracks .. " songs") or tostring(it.artist or ""), 11, "muted", { Position = UDim2.fromOffset(10, 21), Size = UDim2.new(1, -88, 0, 15), TextTruncate = Enum.TextTruncate.AtEnd })
					local function mini(x, icon)
						local b = new("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, x, 0.5, 0), Size = UDim2.fromOffset(30, 28), Text = "", BackgroundTransparency = 0, AutoButtonColor = false, Parent = r })
						C.bind(b, "BackgroundColor3", "surface3")
						corner(b, 8)
						local g = C.icon(b, icon, 14, "text")
						g.AnchorPoint, g.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
						return b
					end
					mini(-42, "play").MouseButton1Click:Connect(function()
						if it.tracks then
							table.clear(P.queue)
							for _, t in ipairs(it.tracks) do P.queue[#P.queue + 1] = table.clone(t) end
							P.index = 1
							if P.queue[1] then P.play(P.queue[1], true) end
							E.changed("queue")
						else
							P.play(table.clone(it))
						end
					end)
					if onDrop then mini(-6, "x").MouseButton1Click:Connect(function() onDrop(i) end) end
				end
			end
		end

		local sL = tab:AddSection({ Title = "Liked", Icon = "heart" })
		API.paintLiked = listView(sL, 170, function() return lib.liked end, function(i) table.remove(lib.liked, i) saveLib() API.paintLiked() API.paintHeart() end, "Tap the heart on a song to keep it here")
		sL:AddButtons({ { Name = "Play all liked", Icon = "play", Callback = function()
			if #lib.liked == 0 then return end
			table.clear(P.queue)
			for _, t in ipairs(lib.liked) do P.queue[#P.queue + 1] = table.clone(t) end
			P.index = 1
			P.play(P.queue[1], true)
			E.changed("queue")
		end } })
		API.paintLiked()

		local sP = tab:AddSection({ Title = "Playlists", Icon = "list" })
		local name = ""
		sP:AddInput({ Name = "Playlist name", Placeholder = "Night drive", Callback = function(v) name = tostring(v or "") end })
		local paintLists
		sP:AddButtons({ { Name = "Save queue as playlist", Icon = "plus", Callback = function()
			if #P.queue == 0 then return win:Notify({ Title = "Playlists", Text = "The queue is empty", Type = "warn", Duration = 2 }) end
			local n = Ly.trim(name) ~= "" and Ly.trim(name):sub(1, 40) or ("Playlist " .. (#lib.lists + 1))
			local tracks = {}
			for i, t in ipairs(P.queue) do if i <= 100 then tracks[i] = compact(t) end end
			table.insert(lib.lists, 1, { name = n, tracks = tracks })
			saveLib()
			paintLists()
		end } })
		paintLists = listView(sP, 150, function() return lib.lists end, function(i) table.remove(lib.lists, i) saveLib() paintLists() end, "No playlists yet")
		paintLists()
		API.paintLists = paintLists

		local sH = tab:AddSection({ Title = "Played lately", Icon = "list" })
		API.paintRecent = listView(sH, 170, function() return lib.recent end, nil, "Nothing played yet")
		API.paintRecent()
	end

	__rvT1_1.rvMusic = P
	-- ------------------------------------------------------------ sound effects and player options
	local group = Instance.new("SoundGroup")
	group.Name = "RVMusic"
	group.Parent = SoundService
	local eq = Instance.new("EqualizerSoundEffect") eq.Parent = group
	local comp = Instance.new("CompressorSoundEffect") comp.Parent = group
	local pitch = Instance.new("PitchShiftSoundEffect") pitch.Parent = group
	local verb = Instance.new("ReverbSoundEffect") verb.Parent = group
	for _, v in ipairs(P.voices) do v.sound.SoundGroup = group end
	local function effects()
		eq.LowGain, eq.MidGain, eq.HighGain = cfg.bass, cfg.mid, cfg.treble
		eq.Enabled = cfg.bass ~= 0 or cfg.mid ~= 0 or cfg.treble ~= 0
		comp.Threshold, comp.Ratio, comp.GainMakeup = -20, 4, 6
		comp.Enabled = cfg.even
		local rate = math.clamp(tonumber(cfg.speed) or 1, 0.5, 2)
		pitch.Octave = math.clamp(1 / rate, 0.5, 2)
		pitch.Enabled = cfg.keepPitch and math.abs(rate - 1) > 0.01
		verb.DecayTime = 2.2
		verb.DryLevel = 0
		verb.WetLevel = -30 + cfg.reverb * 0.3
		verb.Enabled = cfg.reverb > 0
	end
	effects()

	-- game volume: scale every sound that is not ours, and put it back afterwards
	local kept = setmetatable({}, { __mode = "k" })
	local quietConn = {}
	local function gameLevel() return cfg.muteGame and 0 or math.clamp(cfg.gameVol, 0, 100) / 100 end
	local function touch(s)
		if not s:IsA("Sound") or s:IsDescendantOf(win.gui) or s.SoundGroup == group then return end
		if kept[s] == nil then kept[s] = s.Volume end
		s.Volume = kept[s] * gameLevel()
	end
	local function restoreGame()
		for _, c in ipairs(quietConn) do c:Disconnect() end
		quietConn = {}
		for s, v in pairs(kept) do pcall(function() s.Volume = v end) end
		table.clear(kept)
	end
	local function quiet()
		if gameLevel() >= 1 then return restoreGame() end
		for _, root in ipairs({ workspace, SoundService }) do
			for _, d in ipairs(root:GetDescendants()) do pcall(touch, d) end
		end
		if #quietConn == 0 then
			for _, root in ipairs({ workspace, SoundService }) do
				quietConn[#quietConn + 1] = root.DescendantAdded:Connect(function(d) pcall(touch, d) end)
			end
		end
	end

	function __rvT1_1.gameSound(vol, mute)
		if vol then cfg.gameVol, cfg.muteGame = vol, false end
		if mute ~= nil then cfg.muteGame = mute end
		save()
		quiet()
		return cfg.gameVol, cfg.muteGame
	end

	function API.sound()
		local s = tab:AddSection({ Title = "Sound", Icon = "sliders-horizontal" })
		local function slider(label, key, lo, hi, step, suffix, after)
			s:AddSlider({ Name = label, Min = lo, Max = hi, Step = step, Default = cfg[key], Suffix = suffix, Callback = function(v) cfg[key] = v save() ;(after or effects)() end })
		end
		slider("Bass", "bass", -10, 10, 1, " dB")
		slider("Middle", "mid", -10, 10, 1, " dB")
		slider("Treble", "treble", -10, 10, 1, " dB")
		slider("Echo", "reverb", 0, 100, 5, "%")
		slider("Crossfade", "fade", 0, 10, 1, " s", function() end)
		slider("Game volume", "gameVol", 0, 100, 5, "%", quiet)
		s:AddToggle({ Name = "Mute the game", Description = "Only the music is heard", Default = cfg.muteGame, Callback = function(v) cfg.muteGame = v save() quiet() end })
		s:AddToggle({ Name = "Keep the pitch", Description = "Faster or slower without the voice going high or low", Default = cfg.keepPitch, Callback = function(v) cfg.keepPitch = v save() effects() end })
		s:AddToggle({ Name = "Even loudness", Description = "Quiet and loud songs end up closer", Default = cfg.even, Callback = function(v) cfg.even = v save() effects() end })
		local l = tab:AddSection({ Title = "Player look", Icon = "sparkles" })
		l:AddToggle({ Name = "Spectrum bars", Description = "Move with the loudness of the song", Default = cfg.bars, Callback = function(v)
			cfg.bars = v save()
			for _, set in ipairs(barSets) do set.frame.Visible = v end
		end })
		for _, set in ipairs(barSets) do set.frame.Visible = cfg.bars end
		l:AddToggle({ Name = "Music in the top capsule", Description = "While a song plays the capsule shows the song, bars and the line being sung", Default = cfg.island, Callback = function(v) cfg.island = v save() end })
		l:AddToggle({ Name = "Cover colour", Description = "Bars and words take the colour of the cover (uses images.weserv.nl)", Default = cfg.tint, Callback = function(v) cfg.tint = v save() coverTint(P.now) end })
		l:AddToggle({ Name = "Show each new song", Default = cfg.announce, Callback = function(v) cfg.announce = v save() end })
		l:AddToggle({ Name = "Pick up where you were", Description = "The queue and the song come back next time", Default = cfg.resume, Callback = function(v) cfg.resume = v save() end })
		l:AddToggle({ Name = "Music hotkeys", Description = "[ previous, ] next, \\ play or pause", Default = cfg.keys, Callback = function(v) cfg.keys = v save() end })
		quiet()
	end

	-- ------------------------------------------------------------ island, session, loop
	function API.start()
		if cfg.resume and type(lib.session.queue) == "table" and #lib.session.queue > 0 then
			for _, t in ipairs(lib.session.queue) do P.queue[#P.queue + 1] = table.clone(t) end
			P.index = math.clamp(tonumber(lib.session.index) or 1, 1, #P.queue)
			P.now = P.queue[P.index]
			P.resumeKey, P.resumeAt = P.now.key, tonumber(lib.session.at) or 0
			E.changed("queue")
			E.changed("track")
		end

		local seen, last, saveT, faded = nil, 0, 0, nil
		maid:Add(RS.Heartbeat:Connect(function(dt)
			if not alive() then return end
			stepBars(dt)
			last += dt
			if last < 0.05 then return end
			last = 0
			local t = P.now
			if (t and t.key) ~= seen then
				seen = t and t.key
				faded = nil
				wantLyrics(t)
				coverTint(t)
				API.paintHeart()
				if t and P.state ~= "idle" then
					local at = findKey(lib.recent, t.key)
					if at then table.remove(lib.recent, at) end
					table.insert(lib.recent, 1, compact(t))
					while #lib.recent > 40 do table.remove(lib.recent) end
					saveLib()
					if API.paintRecent then API.paintRecent() end
					if cfg.announce then win:Notify({ Title = "Now playing", Text = t.title, Type = "good", Duration = 2 }) end
				end
			end
			-- crossfade into the next song
			if cfg.fade > 0 and P.state == "playing" and t and faded ~= t.key and (cfg.autoNext or cfg.rep == "All") then
				local len, pos = P.length(), P.position()
				if len > cfg.fade * 3 and len - pos <= cfg.fade and pos > 1 then
					faded = t.key
					P.xfade = cfg.fade
					P.next(true)
				end
			end
			effects()
			saveT += 0.05
			if saveT > 5 then
				saveT = 0
				if cfg.resume and t and P.state == "playing" then
					local q = {}
					for i, x in ipairs(P.queue) do if i <= 60 then q[i] = compact(x) end end
					lib.session = { queue = q, index = P.index, at = math.floor(P.position()) }
					saveLib()
				end
			end
		end))
		maid:Add(UIS.InputBegan:Connect(function(i, typing)
			if typing or not cfg.keys or not alive() then return end
			if i.KeyCode == Enum.KeyCode.BackSlash then P.toggle()
			elseif i.KeyCode == Enum.KeyCode.RightBracket then P.next(false)
			elseif i.KeyCode == Enum.KeyCode.LeftBracket then P.previous() end
		end))
		maid:Add(function()
			restoreGame()
			pcall(function() group:Destroy() end)
		end)
	end
	return API
end

-- Floating player card (cover colours, bars under the timeline, 3-line lyrics) and the music capsule
function __rvT1_1.playerCard(E)
	local win, C, P, cfg, save, fmt, plus, changed, artImg = E.win, E.C, E.P, E.cfg, E.save, E.fmt, E.plus, E.changed, E.artImg
	local new, corner = C.new, C.corner
	local RS = game:GetService("RunService")
	local maid = win.maid
	local WHITE = Color3.new(1, 1, 1)
	local FONT, BOLD, HEAVY = Enum.Font.GothamMedium, Enum.Font.GothamBold, Enum.Font.GothamBlack
	local SRC = { au = "Audius", sc = "SoundCloud", roblox = "Roblox audio", file = "Your files", link = "Link", jm = "Jamendo", dz = "Deezer preview", mi = "MyInstants", tn = "Tuna", ov = "Openverse", es = "Epidemic Sound", sp = "Spotify", ap = "Apple Music" }
	local W, H, BS = 248, 404, 40
	-- phones keep the compact card; bigger screens get a bigger one
	local function fitK(V)
		local short = math.min(V.X, V.Y)
		if short <= 500 then return math.clamp((V.Y - 16) / H * 0.75, 0.45, 0.6) end
		return math.clamp(short / 1000, 0.8, 1.2)
	end

	local function txt(parent, size, font, props)
		local l = new("TextLabel", { BackgroundTransparency = 1, BorderSizePixel = 0, Font = font, TextSize = size, TextColor3 = WHITE, Text = "", TextXAlignment = Enum.TextXAlignment.Left })
		for k, v in pairs(props) do l[k] = v end
		l.Parent = parent
		return l
	end
	-- a bare icon that dims under the finger
	local function iconBtn(parent, name, size, x, y, box, run)
		local b = new("TextButton", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(box, box), Text = "", BackgroundTransparency = 1, AutoButtonColor = false, Parent = parent })
		local h = { btn = b, size = size, color = WHITE, name = nil }
		function h.set(n, color, fade)
			if color then h.color = color end
			if n ~= h.name then
				if h.ic then h.ic:Destroy() end
				h.name = n
				h.ic = C.icon(b, n, size, WHITE)
				h.ic.AnchorPoint, h.ic.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
			end
			if h.ic:IsA("ImageLabel") then h.ic.ImageColor3 = h.color h.ic.ImageTransparency = fade or 0 end
		end
		h.set(name)
		b.MouseButton1Down:Connect(function() if h.ic:IsA("ImageLabel") then h.ic.ImageTransparency = 0.45 end end)
		b.MouseButton1Up:Connect(function() if h.ic:IsA("ImageLabel") then h.ic.ImageTransparency = 0 end end)
		b.MouseButton1Click:Connect(function()
			if C.sfx then C.sfx("click") end
			run()
		end)
		return h
	end

	local function fpos(V) return 14, math.max(8, math.floor((V.Y - H) / 2)) end
	local fl = win:AddFloating({ Size = Vector2.new(W, H), Default = fpos })
	local fm = win:AddFloating({ Size = Vector2.new(BS, BS), Default = fpos })
	fl.frame.Visible, fm.frame.Visible = false, false
	do
		local V = win:_viewport()
		local bk = math.min(V.X, V.Y) <= 500 and 1 or math.clamp(math.min(V.X, V.Y) / 700, 1.2, 1.7)
		fm.k = bk
		new("UIScale", { Scale = bk, Parent = fm.frame })
	end
	local card = fl.frame
	corner(card, 24)
	card.BackgroundColor3, card.BackgroundTransparency = WHITE, 0.02
	local backG = new("UIGradient", { Rotation = 90, Parent = card })
	local rim = new("UIStroke", { Color = WHITE, Thickness = 1.2, Transparency = 0.72, Parent = card })
	local scale = new("UIScale", { Parent = card })

	local art = new("ImageLabel", { Position = UDim2.fromOffset(12, 12), Size = UDim2.fromOffset(58, 58), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.6, ScaleType = Enum.ScaleType.Crop, Parent = card })
	corner(art, 14)
	local tTitle = txt(card, 14, BOLD, { Position = UDim2.fromOffset(80, 14), Size = UDim2.fromOffset(W - 90, 18), TextTruncate = Enum.TextTruncate.AtEnd })
	local tArtist = txt(card, 12, FONT, { Position = UDim2.fromOffset(80, 34), Size = UDim2.fromOffset(W - 90, 16), TextTruncate = Enum.TextTruncate.AtEnd, TextTransparency = 0.28 })
	local tSrc = txt(card, 10, FONT, { Position = UDim2.fromOffset(80, 52), Size = UDim2.fromOffset(W - 90, 14), TextTransparency = 0.5 })
	local setMini
	-- cover, title and artist area: a tap shrinks to the bubble (the drag code only calls onTap when the finger did not move)
	local downY
	card.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then downY = i.Position.Y end
	end)
	fl.onTap = function()
		if downY and downY - card.AbsolutePosition.Y <= 74 * scale.Scale then
			if C.sfx then C.sfx("click") end
			setMini(true)
		end
		downY = nil
	end

	-- timeline, then the bars right under it
	local bar = new("Frame", { Position = UDim2.fromOffset(12, 84), Size = UDim2.fromOffset(W - 24, 5), BackgroundColor3 = WHITE, BackgroundTransparency = 0.82, Parent = card })
	corner(bar, 3)
	local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 0, Parent = bar })
	corner(fill, 3)
	local knob = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(11, 11), BackgroundColor3 = WHITE, BackgroundTransparency = 0, Parent = bar })
	corner(knob, 6)
	local seek = new("TextButton", { Position = UDim2.fromOffset(12, 74), Size = UDim2.fromOffset(W - 24, 26), Text = "", BackgroundTransparency = 1, AutoButtonColor = false, Parent = card })
	seek.InputBegan:Connect(function(i)
		if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
		local len, wdt = P.length(), seek.AbsoluteSize.X
		if len <= 0 or wdt <= 0 then return end
		task.spawn(P.seekTo, math.clamp((i.Position.X - seek.AbsolutePosition.X) / wdt, 0, 1) * len)
	end)
	local tPos = txt(card, 10, FONT, { Position = UDim2.fromOffset(12, 94), Size = UDim2.fromOffset(50, 14), TextTransparency = 0.3 })
	local tLen = txt(card, 10, FONT, { Position = UDim2.fromOffset(W - 62, 94), Size = UDim2.fromOffset(50, 14), TextTransparency = 0.3, TextXAlignment = Enum.TextXAlignment.Right })
	local cardBars = plus.bars(card, 40, { Position = UDim2.fromOffset(12, 110), Size = UDim2.fromOffset(W - 24, 34) }, function() return card.Visible end)

	-- transport
	local SPDS = { 0.75, 1, 1.25, 1.5, 2 }
	local speed = new("TextButton", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(28, 170), Size = UDim2.fromOffset(36, 26), Font = BOLD, TextSize = 12, TextColor3 = WHITE, BackgroundColor3 = WHITE, BackgroundTransparency = 0.88, AutoButtonColor = false, Parent = card })
	corner(speed, 13)
	speed.MouseButton1Click:Connect(function()
		local ix = 2
		for i, v in ipairs(SPDS) do if v == (tonumber(cfg.speed) or 1) then ix = i end end
		cfg.speed = SPDS[ix % #SPDS + 1]
		save()
	end)
	iconBtn(card, "skip-back", 24, W / 2 - 52, 170, 40, function() P.previous() end)
	local disc = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(W / 2, 170), Size = UDim2.fromOffset(46, 46), BackgroundColor3 = WHITE, BackgroundTransparency = 0, Parent = card })
	corner(disc, 23)
	local play = iconBtn(card, "play", 20, W / 2, 170, 46, function() P.toggle() end)
	iconBtn(card, "skip-forward", 24, W / 2 + 52, 170, 40, function() P.next(false) end)
	local rep = iconBtn(card, "repeat", 18, W - 28, 170, 32, function()
		cfg.rep = cfg.rep == "Off" and "All" or (cfg.rep == "All" and "One" or "Off")
		save()
		changed("mode")
	end)

	-- second row: shuffle, like, add to playlist, queue, lyrics search
	local view = "words"
	local showView
	local shuf = iconBtn(card, "shuffle", 18, 30, 214, 32, function() cfg.shuffle = not cfg.shuffle P.bag = nil save() changed("mode") end)
	local like = iconBtn(card, "heart", 18, 77, 214, 32, function() plus.toggleLike() end)
	local add = iconBtn(card, "list-plus", 18, 124, 214, 32, function() showView(view == "lists" and "words" or "lists") end)
	local que = iconBtn(card, "list-music", 18, 171, 214, 32, function() showView(view == "queue" and "words" or "queue") end)
	local mic = iconBtn(card, "mic-vocal", 18, 218, 214, 32, function() showView(view == "find" and "words" or "find") end)

	-- volume
	local vIcon = iconBtn(card, "volume-2", 14, 20, 240, 20, function()
		if cfg.vol > 0 then cfg.volBefore = cfg.vol cfg.vol = 0 else cfg.vol = cfg.volBefore or 60 end
		save()
	end)
	local vBar = new("Frame", { Position = UDim2.fromOffset(34, 238), Size = UDim2.fromOffset(W - 46, 4), BackgroundColor3 = WHITE, BackgroundTransparency = 0.82, Parent = card })
	corner(vBar, 2)
	local vFill = new("Frame", { Size = UDim2.fromScale(0.6, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 0.15, Parent = vBar })
	corner(vFill, 2)
	local vHit = new("TextButton", { Position = UDim2.fromOffset(34, 228), Size = UDim2.fromOffset(W - 46, 24), Text = "", BackgroundTransparency = 1, AutoButtonColor = false, Parent = card })
	vHit.InputBegan:Connect(function(i)
		if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
		cfg.vol = math.floor(math.clamp((i.Position.X - vHit.AbsolutePosition.X) / math.max(vHit.AbsoluteSize.X, 1), 0, 1) * 100 + 0.5)
		save()
	end)

	-- the big area: three lines of lyrics, or a list in their place
	local panel = new("Frame", { Position = UDim2.fromOffset(8, 256), Size = UDim2.fromOffset(W - 16, H - 264), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.68, ClipsDescendants = true, Parent = card })
	corner(panel, 16)
	local words = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = panel })
	local function line(y, h, size, font, fade)
		local l = txt(words, size, font, { Position = UDim2.fromOffset(10, y), Size = UDim2.new(1, -20, 0, h), TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd, RichText = true, TextTransparency = fade })
		return l
	end
	local lPrev = line(6, 30, 12, FONT, 0.55)
	local lCur = line(40, 62, 19, HEAVY, 0)
	local lNext = line(108, 30, 13, FONT, 0.4)
	new("UITextSizeConstraint", { MaxTextSize = 19, MinTextSize = 12, Parent = lCur })
	lCur.TextScaled = true
	new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = lCur.ZIndex + 1, Parent = lCur }).Activated:Connect(function() plus.syncHere(false) end)
	local hitUp = new("TextButton", { Size = UDim2.new(1, 0, 0, 38), Text = "", BackgroundTransparency = 1, Parent = words })
	local hitDown = new("TextButton", { Position = UDim2.new(0, 0, 1, -38), Size = UDim2.new(1, 0, 0, 38), Text = "", BackgroundTransparency = 1, Parent = words })
	hitUp.MouseButton1Click:Connect(function() plus.seekLine(-1) end)
	hitDown.MouseButton1Click:Connect(function() plus.seekLine(1) end)

	local listF = new("ScrollingFrame", { Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 1, -12), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 2, BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, Parent = panel })
	C.list(listF, 4)
	local function row(order, label, sub, run)
		local b = new("TextButton", { Size = UDim2.new(1, -4, 0, sub and 34 or 28), Text = "", BackgroundColor3 = WHITE, BackgroundTransparency = 0.9, AutoButtonColor = false, LayoutOrder = order, Parent = listF })
		corner(b, 9)
		txt(b, 12, BOLD, { Position = UDim2.fromOffset(9, sub and 2 or 0), Size = UDim2.new(1, -16, 0, sub and 17 or 28), Text = label, TextTruncate = Enum.TextTruncate.AtEnd })
		if sub then txt(b, 10, FONT, { Position = UDim2.fromOffset(9, 18), Size = UDim2.new(1, -16, 0, 13), Text = sub, TextTransparency = 0.4, TextTruncate = Enum.TextTruncate.AtEnd }) end
		b.MouseButton1Click:Connect(run)
		return b
	end
	showView = function(v)
		view = v
		words.Visible = v == "words"
		listF.Visible = v ~= "words"
		for _, c in ipairs(listF:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
		listF.CanvasPosition = Vector2.new(0, 0)
		if v == "queue" then
			local n = 0
			for i = math.max(P.index, 1), #P.queue do
				if n >= 30 then break end
				n += 1
				local t = P.queue[i]
				row(i, (i == P.index and "Now: " or "") .. t.title, t.artist, function() P.index = i P.play(t, true) showView("words") end)
			end
			if n == 0 then row(1, "The queue is empty", nil, function() showView("words") end) end
		elseif v == "lists" then
			row(0, "Play this next", nil, function() plus.enqueue(P.now, true) showView("words") end)
			row(1, "Add to the queue", nil, function() plus.enqueue(P.now) showView("words") end)
			row(2, "New playlist with this song", nil, function() plus.addToList(nil) showView("words") end)
			for i, l in ipairs(plus.lists()) do
				row(2 + i, "Add to " .. l.name, #l.tracks .. " songs", function() plus.addToList(i) showView("words") end)
			end
		elseif v == "find" then
			local box = new("TextBox", { Size = UDim2.new(1, -4, 0, 30), BackgroundColor3 = WHITE, BackgroundTransparency = 0.86, Font = FONT, TextSize = 12, TextColor3 = WHITE, PlaceholderText = "artist - song", Text = P.now and P.now.title or "", ClearTextOnFocus = false, LayoutOrder = 1, Parent = listF })
			corner(box, 9)
			row(2, "Search the words", nil, function() plus.findWords(box.Text) showView("words") end)
			row(3, "Back", nil, function() showView("words") end)
		end
	end

	-- the round bubble
	local bArt = new("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(34, 34), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.4, ScaleType = Enum.ScaleType.Crop, Parent = fm.frame })
	corner(bArt, 17)
	corner(fm.frame, BS // 2)
	fm.frame.BackgroundColor3, fm.frame.BackgroundTransparency = Color3.fromRGB(14, 15, 19), 0
	local bRim = new("UIStroke", { Color = WHITE, Thickness = 2, Transparency = 0.2, Parent = fm.frame })

	local cardPlaced = false
	setMini = function(m)
		cfg.mini = m and true or false
		local V = win:_viewport()
		if cfg.mini then
			if cfg.bubX >= 0 then fm:SetPos(math.clamp(cfg.bubX, 0, V.X - BS), math.clamp(cfg.bubY, 0, V.Y - BS))
			else fm:SetPos(14, math.floor(V.Y * 0.62)) end
		elseif cardPlaced and cfg.cardX >= 0 then
			fl:SetPos(math.clamp(cfg.cardX, 0, math.max(0, V.X - 60)), math.clamp(cfg.cardY, 0, math.max(0, V.Y - 60)))
		else
			local k = fitK(V)
			scale.Scale, fl.k = k, k
			fl:SetPos(14, math.floor((V.Y - H * k) / 2))
			cardPlaced = true
		end
		save()
	end
	fm.onTap = function() setMini(false) end

	-- the small player rows used on other tabs
	local minis = {}
	function P.addMini(sec)
		local m = sec:AddCustom(62)
		local r = {}
		r.title = C.label(m, "Nothing playing", 13, "text", { Position = UDim2.fromOffset(2, 4), Size = UDim2.new(1, -150, 0, 18), Font = FONT, TextTruncate = Enum.TextTruncate.AtEnd })
		r.sub = C.label(m, "Open the Music tab to pick something", 11, "muted", { Position = UDim2.fromOffset(2, 24), Size = UDim2.new(1, -150, 0, 16), TextTruncate = Enum.TextTruncate.AtEnd })
		local function mb(x, icon, w, run)
			local b = new("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, x, 0, 6), Size = UDim2.fromOffset(w or 34, 30), Text = "", BackgroundTransparency = 0, AutoButtonColor = false, Parent = m })
			C.bind(b, "BackgroundColor3", "surface2")
			corner(b, 9)
			local ic = C.icon(b, icon, 16, "text")
			ic.AnchorPoint, ic.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
			b.MouseButton1Click:Connect(run)
			return b, ic
		end
		mb(-2, "skip-forward", 34, function() P.next(false) end)
		r.playBtn = mb(-42, "play", 44, function() P.toggle() end)
		mb(-92, "skip-back", 34, function() P.previous() end)
		r.icon = r.playBtn:FindFirstChildOfClass("ImageLabel")
		r.shown = "play"
		local ln = new("Frame", { Position = UDim2.new(0, 2, 1, -10), Size = UDim2.new(1, -4, 0, 3), BackgroundTransparency = 0, Parent = m })
		C.bind(ln, "BackgroundColor3", "surface3")
		corner(ln, 2)
		r.fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 0, Parent = ln })
		corner(r.fill, 2)
		minis[#minis + 1] = r
	end

	-- the top capsule while a song plays: cover, name, bars, the line being sung
	local mz
	local CW, CH = 270, 34
	local function capsule()
		local hf = __rvT1_1.hudFloat
		if not hf then return nil end
		if mz and mz.root.Parent then return hf end
		local root = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 0, Visible = false, Active = false, ZIndex = 8, Parent = hf.frame })
		corner(root, CH // 2)
		local g = new("UIGradient", { Parent = root })
		local pic = new("ImageLabel", { Position = UDim2.fromOffset(32, 5), Size = UDim2.fromOffset(24, 24), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.5, ScaleType = Enum.ScaleType.Crop, ZIndex = 9, Parent = root })
		corner(pic, 12)
		if C.logo then
			local lg = C.logo(root, 24)
			lg.AnchorPoint, lg.Position = Vector2.new(0, 0.5), UDim2.new(0, 4, 0.5, 0)
			lg.ZIndex = 9
		end
		local bars = plus.bars(root, 5, { Position = UDim2.fromOffset(61, 9), Size = UDim2.fromOffset(20, 16), ZIndex = 9 }, function() return root.Visible end)
		local name = txt(root, 9, FONT, { Position = UDim2.fromOffset(86, 2), Size = UDim2.fromOffset(CW - 98, 12), TextTransparency = 0.3, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 9 })
		local lyr = txt(root, 12, HEAVY, { Position = UDim2.fromOffset(86, 14), Size = UDim2.fromOffset(CW - 98, 17), RichText = true, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 9 })
		mz = { root = root, g = g, pic = pic, name = name, lyr = lyr, bars = bars }
		return hf
	end
	local function capsuleStep(on, v, pal)
		local hf = capsule()
		if not hf then return end
		local want = on and cfg.island and P.state == "playing" and hf.frame.Visible
		if want then
			if not mz.root.Visible then
				mz.root.Visible = true
				__rvT1_1.hudMusic = true
				local cx = hf.x + hf.frame.AbsoluteSize.X / 2
				local V = win:_viewport()
				CW = math.clamp(__rvT1_1.hudSize or CW, 250, 340)
				mz.name.Size, mz.lyr.Size = UDim2.fromOffset(CW - 98, 12), UDim2.fromOffset(CW - 98, 17)
				hf:SetSize(Vector2.new(CW, CH))
				hf:SetPos(math.clamp(cx - CW * (hf.k or 1) / 2, 4, math.max(4, V.X - CW * (hf.k or 1) - 4)), hf.y)
			end
			mz.g.Color = ColorSequence.new(pal.back, pal.low)
			mz.pic.Image = art.Image
			mz.pic.Rotation = (mz.pic.Rotation + 3) % 360
			mz.name.Text = P.now.title .. "  -  " .. P.now.artist
			if v.words then
				mz.lyr.Text = P._ly.karaoke(v.words, v.t, "#ffffff", "#" .. pal.now:ToHex(), "#8b909c")
			else
				mz.lyr.Text = P._ly.escape(v.cur and v.cur ~= "" and v.cur or P.now.title)
			end
		elseif mz.root.Visible then
			mz.root.Visible = false
			__rvT1_1.hudMusic = false
		end
	end

	local acc, spin, lastKey, lastPal, lastIndex = 0, 0, nil, nil, nil
	local placed = false
	local function refresh()
		local on = P.now ~= nil and P.state ~= "idle"
		local showCard = cfg.floater and on and not cfg.mini
		if fm.frame.Visible and (fm.x ~= cfg.bubX or fm.y ~= cfg.bubY) then cfg.bubX, cfg.bubY = fm.x, fm.y save() end
		if card.Visible and (fl.x ~= cfg.cardX or fl.y ~= cfg.cardY) then cfg.cardX, cfg.cardY = fl.x, fl.y save() end
		if not placed and on then
			placed = true
			setMini(cfg.mini)
		end
		card.Visible = showCard == true
		fm.frame.Visible = (cfg.floater and on and cfg.mini) == true
		local tr = P.now
		local pal = plus.palette()
		local v = plus.view()
		if pal ~= lastPal then
			lastPal = pal
			backG.Color = ColorSequence.new(pal.back, pal.low)
			rim.Color, bRim.Color, fill.BackgroundColor3, knob.BackgroundColor3, vFill.BackgroundColor3, disc.BackgroundColor3 = pal.accent, pal.accent, pal.accent, pal.accent, pal.accent, pal.accent
		end
		if tr and lastKey ~= tr.key then
			lastKey = tr.key
			art.Image, bArt.Image = "", ""
			if view ~= "words" then showView("words") end
		end
		if tr and art.Image ~= artImg.Image and artImg.Image ~= "" then art.Image, bArt.Image = artImg.Image, artImg.Image end
		local len, pos = P.length(), P.position()
		local f = len > 0 and math.clamp(pos / len, 0, 1) or 0
		local playing = P.state == "playing" or P.state == "loading"
		if showCard then
			local V = win:_viewport()
			scale.Scale = fitK(V)
			if fl.k ~= scale.Scale then
				fl.k = scale.Scale
				fl:SetPos(fl.x, fl.y)
			end
			tTitle.Text = tr.title
			tArtist.Text = tr.artist
			tSrc.Text = (SRC[tr.source or ""] or "") .. (P.state == "loading" and "  -  loading" or "")
			tPos.Text = fmt(pos)
			tLen.Text = len > 0 and fmt(len) or "--:--"
			fill.Size = UDim2.fromScale(f, 1)
			knob.Position = UDim2.fromScale(f, 0.5)
			play.set(playing and "pause" or "play", pal.low)
			local sp = tonumber(cfg.speed) or 1
			speed.Text = (sp == math.floor(sp) and tostring(math.floor(sp)) or tostring(sp)) .. "x"
			speed.TextColor3 = sp ~= 1 and pal.accent or WHITE
			rep.set(cfg.rep == "One" and "repeat-1" or "repeat", cfg.rep ~= "Off" and pal.accent or WHITE, cfg.rep == "Off" and 0.45 or 0)
			shuf.set("shuffle", cfg.shuffle and pal.accent or WHITE, cfg.shuffle and 0 or 0.45)
			like.set("heart", plus.liked() and Color3.fromRGB(255, 92, 122) or WHITE, plus.liked() and 0 or 0.45)
			add.set("list-plus", view == "lists" and pal.accent or WHITE)
			que.set("list-music", view == "queue" and pal.accent or WHITE)
			mic.set("mic-vocal", view == "find" and pal.accent or WHITE)
			vIcon.set(cfg.vol > 0 and "volume-2" or "volume-x", WHITE, 0.3)
			vFill.Size = UDim2.fromScale(math.clamp((cfg.vol or 0) / 100, 0, 1), 1)
			if view == "words" then
				if v.state == "timed" or v.state == "plain" then
					lPrev.Text = P._ly.escape(v.prev)
					lNext.Text = P._ly.escape(v.next)
					if v.words then
						lCur.Text = P._ly.karaoke(v.words, v.t, "#ffffff", "#" .. pal.now:ToHex(), "#8b909c")
					else
						lCur.Text = P._ly.escape(v.cur ~= "" and v.cur or "...")
					end
					lCur.TextColor3 = WHITE
				else
					lPrev.Text, lNext.Text = "", v.state == "plain" and "Not synced" or ""
					lCur.Text = P._ly.escape(v.note)
				end
			elseif view == "queue" and lastIndex ~= P.index then
				showView("queue")
			end
			lastIndex = P.index
		end
		if fm.frame.Visible then
			spin = playing and (spin + 4) % 360 or spin
			bArt.Rotation = spin
		end
		capsuleStep(on, v, pal)
		local want = playing and "pause" or "play"
		for _, r in ipairs(minis) do
			r.title.Text = tr and tr.title or "Nothing playing"
			r.sub.Text = tr and (tr.artist .. (P.state == "loading" and "  -  loading" or "")) or "Open the Music tab to pick something"
			r.fill.Size = UDim2.fromScale(f, 1)
			if r.shown ~= want then
				r.shown = want
				if r.icon then r.icon:Destroy() end
				r.icon = C.icon(r.playBtn, want, 16, "text")
				r.icon.AnchorPoint, r.icon.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
			end
		end
	end
	maid:Add(RS.Heartbeat:Connect(function(dt)
		if win._dead then return end
		acc += dt
		if acc < 0.045 then return end
		acc = 0
		refresh()
	end))
	maid:Add(function() __rvT1_1.hudMusic = false end)
	return { refresh = refresh, setMini = setMini, show = showView, card = card, capsule = capsuleStep }
end

-- More places to find music and sounds. Field names follow each service's documentation.
function __rvT1_1.sources(E)
	local fetch, json, enc, send = E.fetch, E.json, E.enc, E.send
	local S = {}
	local function get(url)
		local code, body = fetch(url)
		if code ~= 200 then return nil, "answered " .. tostring(code) end
		local d = json(body)
		if type(d) ~= "table" then return nil, "sent something that is not data" end
		return d
	end
	local function str(v, fallback) return (type(v) == "string" and v ~= "") and v or fallback end

	-- Jamendo: full songs, needs your own free client id (devportal.jamendo.com)
	function S.jamendo(q, id, artist)
		if not id or id == "" then return nil, "Paste your Jamendo client id first (free at devportal.jamendo.com)" end
		local url = "https://api.jamendo.com/v3.0/tracks/?client_id=" .. enc(id) .. "&format=json&limit=60&imagesize=300"
		url ..= artist and ("&artist_name=" .. enc(artist)) or (q == "" and "&order=popularity_week" or ("&search=" .. enc(q)))
		local d, why = get(url)
		if not d then return nil, "Jamendo " .. why end
		if type(d.headers) == "table" and d.headers.status == "failed" then return nil, "Jamendo: " .. tostring(d.headers.error_message) end
		local out = {}
		for _, t in ipairs(type(d.results) == "table" and d.results or {}) do
			if str(t.audio) then
				out[#out + 1] = { source = "jm", key = "jm_" .. tostring(t.id), id = t.id, title = str(t.name, "?"), artist = str(t.artist_name, "Jamendo"),
					duration = tonumber(t.duration) or 0, art = str(t.image) or str(t.album_image), url = t.audio, playable = true }
			end
		end
		return out
	end

	-- Deezer: the public API only gives 30 second previews
	function S.deezer(q)
		local d, why = get("https://api.deezer.com/" .. (q == "" and "chart/0/tracks?limit=50" or ("search?limit=60&q=" .. enc(q))))
		if not d then return nil, "Deezer " .. why end
		local out = {}
		for _, t in ipairs(type(d.data) == "table" and d.data or {}) do
			if str(t.preview) then
				out[#out + 1] = { source = "dz", key = "dz_" .. string.format("%.0f", tonumber(t.id) or 0), id = t.id, title = str(t.title, "?"),
					artist = type(t.artist) == "table" and str(t.artist.name, "Deezer") or "Deezer", duration = 30,
					art = type(t.album) == "table" and str(t.album.cover_medium) or nil, url = t.preview, playable = true, short = true }
			end
		end
		return out
	end

	-- MyInstants sound buttons, through community APIs that share one answer shape
	local MI = { "https://myinstants-api.vercel.app", "https://myinstants-api.page.gd" }
	function S.myinstants(q)
		local path = q == "" and "/trending?q=id" or ("/search?q=" .. enc(q))
		local last = "did not answer"
		for _, host in ipairs(MI) do
			local d, why = get(host .. path)
			if d and type(d.data) == "table" then
				local out = {}
				for _, t in ipairs(d.data) do
					local mp3 = type(t) == "table" and str(t.mp3)
					if mp3 and mp3:find("^https://") then
						out[#out + 1] = { source = "mi", key = "mi_" .. (tostring(t.id):gsub("[^%w]", "")), id = t.id, title = str(t.title, "Sound"), artist = "MyInstants",
							duration = 0, url = mp3, playable = true }
					end
				end
				return out
			end
			last = why or last
		end
		return nil, "MyInstants " .. last
	end

	-- extra sound effects. No search API there, so popular and tag pages are read and matched by title
	local tnCache = {}
	local function unhtml(t)
		return (t:gsub("&#x27;", "'"):gsub("&#39;", "'"):gsub("&quot;", '"'):gsub("&lt;", "<"):gsub("&gt;", ">"):gsub("&amp;", "&"))
	end
	function S.tuna(q)
		local BASE = "https://tuna.voicemod.net"
		local words, slug = {}, q:lower():gsub("[^%w]+", "-"):gsub("^%-+", ""):gsub("%-+$", "")
		for w in q:lower():gmatch("%S+") do words[#words + 1] = w end
		local pages = { "/sounds/", "/sounds/2/", "/sounds/tag/memes/" }
		if slug ~= "" then table.insert(pages, 1, "/sounds/tag/" .. slug .. "/") end
		local ids, seen, tagged = {}, {}, {}
		for _, path in ipairs(pages) do
			local code, body = fetch(BASE .. path)
			if code == 200 and type(body) == "string" then
				for id in body:gmatch("/sound/(%x+%-%x+%-%x+%-%x+%-%x+)") do
					if not seen[id] then
						seen[id] = true
						if slug ~= "" and path == pages[1] then tagged[id] = true end
						ids[#ids + 1] = id
					end
				end
			end
			if #ids >= 36 then break end
		end
		if #ids == 0 then return nil, "Tuna did not answer" end
		local total, left = math.min(#ids, 36), 0
		for i = 1, total do
			local id = ids[i]
			if tnCache[id] == nil then
				left += 1
				task.spawn(function()
					pcall(function()
						local code, body = fetch(BASE .. "/sound/" .. id)
						if code ~= 200 or type(body) ~= "string" then return end
						body = body:gsub("\\/", "/")
						local link = body:match("https://content%-storage%.voicemod%.net/[%w%-_%.]+")
						local title = body:match("<title[^>]*>([^<]+)</title>")
						if not link or not title then return end
						title = unhtml((title:gsub("%s*Meme Sound Effect.*$", ""):gsub("%s*[|%-]%s*Tuna.*$", "")))
						tnCache[id] = { source = "tn", key = "tn_" .. id:gsub("%-", ""), id = id, title = title, artist = "Tuna", duration = 0, url = link, playable = true }
					end)
					left -= 1
				end)
			end
		end
		local t0 = os.clock()
		while left > 0 and os.clock() - t0 < 8 do task.wait(0.1) end
		local out = {}
		for i = 1, total do
			local it = tnCache[ids[i]]
			if it then
				local ok = true
				if not tagged[ids[i]] then
					local low = it.title:lower()
					for _, w in ipairs(words) do if not low:find(w, 1, true) then ok = false break end end
				end
				if ok then out[#out + 1] = it end
			end
		end
		return out
	end

	-- Openverse: openly licensed audio, no key
	function S.openverse(q)
		local d, why = get("https://api.openverse.org/v1/audio/?page_size=20&q=" .. enc(q == "" and "music" or q))
		if not d then return nil, "Openverse " .. why end
		local out = {}
		for _, t in ipairs(type(d.results) == "table" and d.results or {}) do
			if str(t.url) then
				out[#out + 1] = { source = "ov", key = "ov_" .. (tostring(t.id):gsub("[^%w]", "")), id = t.id, title = str(t.title, "?"), artist = str(t.creator, "Openverse"),
					duration = math.floor((tonumber(t.duration) or 0) / 1000), art = str(t.thumbnail), url = t.url, playable = true }
			end
		end
		return out
	end
	-- songs by one artist. Each service gets its own artist filter where its docs have one
	function S.byName(items, q)
		local out, want = {}, q:lower()
		for _, t in ipairs(items) do
			if tostring(t.artist):lower():find(want, 1, true) then out[#out + 1] = t end
		end
		return out
	end
	function S.artist(src, q, x)
		local items, why
		if src == "Audius" then return x.audius(q)
		elseif src == "Jamendo" then items, why = S.jamendo("", x.jamendo, q)
		elseif src == "Deezer" then items, why = S.deezer('artist:"' .. q .. '"')
		elseif src == "Openverse" then items, why = S.openverse(q)
		elseif src == "Tuna" then items, why = S.tuna(q)
		elseif src == "Epidemic Sound" then items, why = S.epidemic(q, x.epidemic)
		elseif src == "Spotify" then items, why = S.spotify('artist:"' .. q .. '"', x.spotify)
		elseif src == "Apple Music" then items, why = S.apple(q, x.apple, true)
		elseif src == "Roblox audio" then items, why = x.roblox(q)
		else items, why = x.soundcloud(q) end
		if not items then return nil, why end
		local mine = S.byName(items, q)
		if #mine == 0 and #items > 0 then return {}, "No song by that artist here. Try Audius or Deezer" end
		return mine
	end

	-- calls that need headers
	local function call(url, headers, method, body)
		if not send then return nil, "needs an executor with request()" end
		local ok, r = pcall(send, { Url = url, Method = method or "GET", Headers = headers, Body = body })
		if not ok or type(r) ~= "table" then return nil, "did not answer" end
		if r.StatusCode ~= 200 then return nil, "answered " .. tostring(r.StatusCode) end
		local d = json(r.Body)
		if type(d) ~= "table" then return nil, "sent something that is not data" end
		return d
	end
	local function names(list)
		local out = {}
		for _, a in ipairs(type(list) == "table" and list or {}) do
			local n = type(a) == "table" and a.name or a
			if type(n) == "string" then out[#out + 1] = n end
		end
		return table.concat(out, ", ")
	end

	-- Epidemic Sound partner API: bearer key, then one download link per song
	local EPI = "https://partner-content-api.epidemicsound.com/v0/tracks/"
	function S.epidemic(q, key)
		if not key or key == "" then return nil, "Paste your Epidemic Sound API key first" end
		local d, why = call(EPI .. "search?limit=50&term=" .. enc(q == "" and "pop" or q), { Authorization = "Bearer " .. key })
		if not d then return nil, "Epidemic Sound " .. why end
		local out = {}
		for _, t in ipairs(type(d.tracks) == "table" and d.tracks or {}) do
			local art = type(t.images) == "table" and (t.images.M or t.images.default or t.images.S) or nil
			out[#out + 1] = { source = "es", key = "es_" .. (tostring(t.id):gsub("[^%w]", "")), id = tostring(t.id), title = str(t.title, "?"),
				artist = str(names(t.mainArtists), "Epidemic Sound"), duration = tonumber(t.length) or 0, art = str(art), playable = true }
		end
		return out
	end
	function S.epidemicLink(id, key)
		local d, why = call(EPI .. enc(id) .. "/download?format=mp3", { Authorization = "Bearer " .. tostring(key) })
		if not d then return nil, "Epidemic Sound " .. why end
		if not str(d.url) then return nil, "Epidemic Sound sent no link" end
		return d.url
	end

	-- Spotify and Apple Music only give the song list; the sound is found on a free source when played
	local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	local function b64(data)
		local out = {}
		for i = 1, #data, 3 do
			local a, b, c = data:byte(i, i + 2)
			local n = a * 65536 + (b or 0) * 256 + (c or 0)
			local function ch(shift) local k = (n // shift) % 64 return B64:sub(k + 1, k + 1) end
			out[#out + 1] = ch(262144) .. ch(4096) .. (b and ch(64) or "=") .. (c and ch(1) or "=")
		end
		return table.concat(out)
	end
	local spot = { cred = nil, token = nil, till = 0 }
	function S.spotify(q, cred)
		if not cred or cred == "" then return nil, "Paste your Spotify client id:secret (or an access token) first" end
		if q == "" then return nil, "Type something to search Spotify" end
		local token = cred
		if cred:find(":", 1, true) then
			if spot.cred ~= cred or os.time() >= spot.till then
				local d, why = call("https://accounts.spotify.com/api/token", { Authorization = "Basic " .. b64(cred), ["Content-Type"] = "application/x-www-form-urlencoded" }, "POST", "grant_type=client_credentials")
				if not d or not str(d.access_token) then return nil, "Spotify sign in " .. (why or "failed") end
				spot.cred, spot.token, spot.till = cred, d.access_token, os.time() + (tonumber(d.expires_in) or 3600) - 60
			end
			token = spot.token
		end
		local d, why = call("https://api.spotify.com/v1/search?type=track&limit=30&q=" .. enc(q), { Authorization = "Bearer " .. token })
		if not d then return nil, "Spotify " .. why end
		local out = {}
		for _, t in ipairs(type(d.tracks) == "table" and type(d.tracks.items) == "table" and d.tracks.items or {}) do
			local art = type(t.album) == "table" and type(t.album.images) == "table" and t.album.images[2]
			out[#out + 1] = { source = "sp", key = "sp_" .. (tostring(t.id):gsub("[^%w]", "")), id = t.id, title = str(t.name, "?"),
				artist = str(names(t.artists), "Spotify"), duration = math.floor((tonumber(t.duration_ms) or 0) / 1000), art = type(art) == "table" and str(art.url) or nil, playable = true }
		end
		return out
	end
	-- Apple Music with a developer token, or the public iTunes search without one
	function S.apple(q, token, artist)
		if q == "" then return nil, "Type something to search Apple Music" end
		local out = {}
		local function add(id, title, artist, ms, art)
			out[#out + 1] = { source = "ap", key = "ap_" .. (tostring(id):gsub("[^%w]", "")), id = id, title = str(title, "?"), artist = str(artist, "Apple Music"),
				duration = math.floor((tonumber(ms) or 0) / 1000), art = art, playable = true }
		end
		if token and token ~= "" then
			local d, why = call("https://api.music.apple.com/v1/catalog/us/search?types=songs&limit=25&term=" .. enc(q), { Authorization = "Bearer " .. token })
			if not d then return nil, "Apple Music " .. why end
			local songs = type(d.results) == "table" and type(d.results.songs) == "table" and d.results.songs.data
			for _, t in ipairs(type(songs) == "table" and songs or {}) do
				local a = type(t.attributes) == "table" and t.attributes or {}
				local art = type(a.artwork) == "table" and str(a.artwork.url)
				add(t.id, a.name, a.artistName, a.durationInMillis, art and (art:gsub("{w}", "300"):gsub("{h}", "300")) or nil)
			end
		else
			local d, why = get("https://itunes.apple.com/search?media=music&limit=40&term=" .. enc(q) .. (artist and "&attribute=artistTerm" or ""))
			if not d then return nil, "Apple Music " .. why end
			for _, t in ipairs(type(d.results) == "table" and d.results or {}) do
				add(t.trackId, t.trackName, t.artistName, t.trackTimeMillis, str(t.artworkUrl100))
			end
		end
		return out
	end
	return S
end

-- Music tab for RenVersal (4.40): Audius, SoundCloud, Roblox audio, files, links; queue; UI sounds.
-- Sources, stream handling and the AAC piece player follow BasedHub 1.0.0 (build 20261217.1813).
function __rvT1_1.musicTab(win, C, T, state, U)
	local Http = game:GetService("HttpService")
	local RS = game:GetService("RunService")
	local UIS = game:GetService("UserInputService")
	local Content = game:GetService("ContentProvider")
	local maid = win.maid
	maid:Add(function() if __rvT1_1.bgHold then pcall(__rvT1_1.bgHold, false) end end)
	local new, corner, pad, list = C.new, C.corner, C.pad, C.list

	local ROOT, CACHE = "RenVersal/music", "RenVersal/music/cache"
	local UA = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0 Safari/537.36"
	local APP = "RENVERSAL"
	local wf, rf, isf, mkf, isd, lsf, dlf = writefile, readfile, isfile, makefolder, isfolder, listfiles, delfile
	local gca = getcustomasset or getsynasset
	local canFile = (wf and gca and isf and rf) and true or false

	-- ------------------------------------------------------------ small helpers
	local function mkdir(p)
		if mkf and not (isd and isd(p)) then pcall(mkf, p) end
	end
	local function json(text)
		if type(text) ~= "string" then return nil end
		local ok, v = pcall(Http.JSONDecode, Http, text)
		return ok and v or nil
	end
	local function enc(t) return Http:UrlEncode(tostring(t or "")) end
	local function tok() return string.format("%06x", math.random(0, 0xFFFFFF)) end
	local function clean(s) return (string.gsub(tostring(s), "[^%w_]", "")) end
	local function fmt(sec)
		sec = math.max(0, math.floor(tonumber(sec) or 0))
		return string.format("%d:%02d", sec // 60, sec % 60)
	end
	local function fetch(url)
		local send = (type(request) == "function" and request) or (type(http_request) == "function" and http_request) or (syn and syn.request) or nil
		if send then
			local ok, r = pcall(send, { Url = url, Method = "GET", Headers = { ["User-Agent"] = UA } })
			if ok and type(r) == "table" and (r.StatusCode or 0) >= 200 and r.StatusCode < 300 and type(r.Body) == "string" and #r.Body > 0 then return r.StatusCode, r.Body end
			-- some PC executors reject custom headers or mangle the reply: try the plain game request
			local ok2, b2 = pcall(game.HttpGet, game, url)
			if ok2 and type(b2) == "string" and #b2 > 0 then return 200, b2 end
			if ok and type(r) == "table" then return r.StatusCode or 0, r.Body end
			return -1, nil
		end
		local ok, body = pcall(game.HttpGet, game, url)
		return ok and 200 or -1, ok and body or nil
	end
	local function writeBin(path, data)
		if not wf then return false end
		if pcall(wf, path, data) then return true end
		mkdir("RenVersal") mkdir(ROOT) mkdir(CACHE)
		return (pcall(wf, path, data))
	end
	local function exists(path)
		if not isf then return false end
		local ok, r = pcall(isf, path)
		return ok and r == true
	end
	local assets = {}
	local function asset(path)
		if assets[path] then return assets[path] end
		if not gca or not exists(path) then return nil end
		local ok, id = pcall(gca, path)
		if ok and id then assets[path] = id return id end
		return nil
	end

	if canFile then
		mkdir("RenVersal")
		mkdir(ROOT)
		mkdir(CACHE)
		-- the cache is a convenience: past 80 files it is emptied at start
		if lsf and dlf then
			pcall(function()
				local files = lsf(CACHE)
				if #files > 80 then
					for _, f in ipairs(files) do pcall(dlf, f) end
				end
			end)
		end
	end

	-- ------------------------------------------------------------ settings (own file; never part of RV's save)
	local cfg = { vol = 60, floater = true, mini = false, src = "Audius", shuffle = false, rep = "Off", autoplay = false, autoNext = false, speed = 1, hist = {}, hq = {}, sndClick = true, sndTab = true, sndWin = true, jamendoId = "", spotId = "", appleTok = "", epiKey = "", bubX = -1, bubY = -1, cardX = -1, cardY = -1, volBefore = 60, lyrics = true, lyrShift = 0, island = true, bars = true, tint = true, announce = true, resume = true, keys = false, bass = 0, mid = 0, treble = 0, reverb = 0, fade = 0, gameVol = 100, muteGame = false, keepPitch = false, even = false }
	do
		if canFile and exists(ROOT .. "/settings.json") then
			local ok, t = pcall(function() return json(rf(ROOT .. "/settings.json")) end)
			if ok and type(t) == "table" then
				for k, v in pairs(t) do
					if cfg[k] ~= nil and type(v) == type(cfg[k]) then cfg[k] = v end
				end
			end
		end
	end
	local saveAt = 0
	local function save()
		saveAt = os.clock()
		local mine = saveAt
		task.delay(0.8, function()
			if mine ~= saveAt or not canFile then return end
			pcall(wf, ROOT .. "/settings.json", Http:JSONEncode(cfg))
		end)
	end

	-- ------------------------------------------------------------ UI sounds (tab change, click, window)
	local SND = {
		click = { "click", 1, 1, "sndClick" }, on = { "on", 1, 1, "sndClick" }, off = { "off", 1, 1, "sndClick" },
		tab = { "rbxassetid://1180994874", 0.8, 1, "sndTab" },
		open = { "rbxassetid://255881176", 0.8, 0.9, "sndWin" },
		close = { "rbxassetid://255881176", 0.8, 0.7, "sndWin" },
	}
	local pool, lastAt = {}, {}
	local function sfx(name)
		local d = SND[name]
		if not d or not cfg[d[4]] then return end
		local vol = tonumber(state.volClick) or 0.7
		if vol <= 0 then return end
		local now = os.clock()
		if lastAt[name] and now - lastAt[name] < 0.04 then return end
		lastAt[name] = now
		local s = pool[name]
		if not s then
			local asset = d[1]
			if not asset:find("://") then asset = __rvT1_1.custom(asset) end
			if not asset then return end
			s = Instance.new("Sound")
			s.SoundId = asset
			s.Parent = win.gui
			pool[name] = s
			task.spawn(function() pcall(Content.PreloadAsync, Content, { s }) end)
		end
		s.Volume = math.clamp(d[2] * vol * (d[4] == "sndClick" and 2.2 or 1), 0, 3)
		s.PlaybackSpeed = d[3]
		s.TimePosition = 0
		s:Play()
	end
	-- a press on any visible button of the window clicks
	local GuiService = game:GetService("GuiService")
	local function buttonAt(pos)
		local gui = win.gui
		local p = pos
		if gui.IgnoreGuiInset then
			local ok, ins = pcall(GuiService.GetGuiInset, GuiService)
			if ok and ins then p = pos + ins end
		end
		for _, d in ipairs(gui:GetDescendants()) do
			if d:IsA("GuiButton") then
				local a, s = d.AbsolutePosition, d.AbsoluteSize
				if s.X > 0 and p.X >= a.X and p.X <= a.X + s.X and p.Y >= a.Y and p.Y <= a.Y + s.Y then
					local vis, o = true, d
					while o and o ~= gui do
						if o:IsA("GuiObject") and not o.Visible then vis = false break end
						o = o.Parent
					end
					if vis then return d end
				end
			end
		end
	end
	maid:Add(UIS.InputBegan:Connect(function(input)
		if win._dead or (win.state ~= "open" and win.state ~= "orb") then return end
		local t = input.UserInputType
		if t ~= Enum.UserInputType.MouseButton1 and t ~= Enum.UserInputType.Touch then return end
		local ok, hit = pcall(buttonAt, Vector2.new(input.Position.X, input.Position.Y))
		if ok and hit and not hit:GetAttribute("rvToggle") then sfx("click") end
	end))
	C.sfx = function(name)
		if win._dead then return end
		pcall(sfx, name)
	end

	-- ------------------------------------------------------------ sources
	local SC = { id = nil, at = 0 }
	local function scId(fresh)
		if SC.id and not fresh and os.time() - SC.at < 12 * 3600 then return SC.id end
		if canFile and not fresh and exists(ROOT .. "/soundcloud.json") then
			local ok, saved = pcall(function() return json(rf(ROOT .. "/soundcloud.json")) end)
			if ok and type(saved) == "table" and type(saved.id) == "string" and os.time() - (saved.at or 0) < 12 * 3600 then
				SC.id, SC.at = saved.id, saved.at
				return SC.id
			end
		end
		local code, html = fetch("https://soundcloud.com/")
		if code ~= 200 or not html then return nil end
		local scripts = {}
		for src in string.gmatch(html, '<script crossorigin src="(https://a%-v2%.sndcdn%.com/assets/[^"]+%.js)"') do scripts[#scripts + 1] = src end
		for i = #scripts, 1, -1 do
			local _, js = fetch(scripts[i])
			local id = js and (string.match(js, 'client_id:"([%w%-_]+)"') or string.match(js, "client_id=([%w%-_]+)"))
			if id then
				SC.id, SC.at = id, os.time()
				if canFile then pcall(wf, ROOT .. "/soundcloud.json", Http:JSONEncode({ id = id, at = SC.at })) end
				return id
			end
		end
		return nil
	end
	local function scGet(url)
		local id = scId(false)
		if not id then return nil, "SoundCloud could not be reached" end
		local sep = string.find(url, "?", 1, true) and "&" or "?"
		local code, body = fetch(url .. sep .. "client_id=" .. id)
		if code == 401 or code == 403 then
			id = scId(true)
			if not id then return nil, "SoundCloud refused the key" end
			code, body = fetch(url .. sep .. "client_id=" .. id)
		end
		if code ~= 200 then return nil, "SoundCloud said " .. tostring(code) end
		return body
	end
	local function scTrack(t)
		local media = type(t.media) == "table" and t.media.transcodings or {}
		local playable = false
		for _, tr in ipairs(media) do
			local mime = tostring(tr.format and tr.format.mime_type or "")
			if string.find(mime, "audio/mpeg", 1, true) or string.find(mime, "mp4a", 1, true) then playable = true end
		end
		local art = t.artwork_url or (type(t.user) == "table" and t.user.avatar_url) or nil
		if type(art) == "string" then art = (string.gsub(art, "%-large%.", "-t300x300.")) else art = nil end
		return { source = "sc", key = "sc_" .. tostring(t.id), id = t.id, title = tostring(t.title or "?"),
			artist = tostring(type(t.user) == "table" and t.user.username or "SoundCloud"),
			duration = math.floor((t.full_duration or t.duration or 0) / 1000), art = art, auth = t.track_authorization,
			playable = playable and t.policy ~= "BLOCK", raw = media }
	end
	function SC.search(q)
		local body, why = scGet("https://api-v2.soundcloud.com/search/tracks?q=" .. enc(q) .. "&limit=60&offset=0&linked_partitioning=1")
		if not body then return nil, why end
		local data, out = json(body), {}
		for _, t in ipairs(type(data) == "table" and data.collection or {}) do out[#out + 1] = scTrack(t) end
		return out
	end
	function SC.related(id)
		local data, out = json((scGet("https://api-v2.soundcloud.com/tracks/" .. tostring(id) .. "/related?limit=20"))), {}
		for _, t in ipairs(type(data) == "table" and data.collection or {}) do
			local tr = scTrack(t)
			if tr.playable then out[#out + 1] = tr end
		end
		return out
	end
	local function playlist(url, text)
		local function join(rel)
			if string.find(rel, "^https?://") then return rel end
			if string.sub(rel, 1, 1) == "/" then return (string.match(url, "^(https?://[^/]+)") or "") .. rel end
			return (string.match(url, "^(https?://.*/)") or "") .. rel
		end
		local init = string.match(text, '#EXT%-X%-MAP:[^\r\n]*URI="([^"]+)"')
		local urls = {}
		for line in string.gmatch(text, "[^\r\n]+") do
			line = string.match(line, "^%s*(.-)%s*$")
			if line ~= "" and string.sub(line, 1, 1) ~= "#" then urls[#urls + 1] = join(line) end
		end
		return init and join(init) or nil, urls
	end
	function SC.stream(track)
		local mp3, hlsMp3, aac
		for _, tr in ipairs(track.raw or {}) do
			local mime = tostring(tr.format and tr.format.mime_type or "")
			local proto = tostring(tr.format and tr.format.protocol or "")
			local isMp3 = string.find(mime, "audio/mpeg", 1, true) ~= nil
			if proto == "progressive" and isMp3 then mp3 = mp3 or tr.url
			elseif proto == "hls" and isMp3 then hlsMp3 = hlsMp3 or tr.url
			elseif proto == "hls" and string.find(mime, "mp4a", 1, true) then aac = aac or tr.url end
		end
		local function resolve(url)
			local extra = track.auth and ((string.find(url, "?", 1, true) and "&" or "?") .. "track_authorization=" .. track.auth) or ""
			local data = json((scGet(url .. extra)))
			return type(data) == "table" and data.url or nil
		end
		if mp3 then local d = resolve(mp3) if d then return { mp3 = d } end end
		if hlsMp3 then local u = resolve(hlsMp3) if u then return { hls = u } end end
		if aac then local u = resolve(aac) if u then return { hls = u, aac = true } end end
		return nil, "SoundCloud has no stream for this one"
	end

	local AU = {}
	local function auHost()
		if AU.host then return AU.host end
		local _, body = fetch("https://api.audius.co")
		local data = json(body)
		local l = type(data) == "table" and data.data
		AU.host = type(l) == "table" and #l > 0 and l[math.random(#l)] or "https://api.audius.co"
		return AU.host
	end
	local function auTrack(t)
		local art = type(t.artwork) == "table" and (t.artwork["480x480"] or t.artwork["150x150"]) or nil
		return { source = "au", key = "au_" .. tostring(t.id), id = t.id, title = tostring(t.title or "?"),
			artist = tostring(type(t.user) == "table" and t.user.name or "Audius"),
			duration = tonumber(t.duration) or 0, art = art, playable = t.is_streamable ~= false }
	end
	local function auList(path)
		local code, body = fetch(auHost() .. path)
		if code ~= 200 then AU.host = nil return nil, "Audius said " .. tostring(code) end
		local data, out = json(body), {}
		for _, t in ipairs(type(data) == "table" and data.data or {}) do out[#out + 1] = auTrack(t) end
		return out
	end
	function AU.search(q) return auList("/v1/tracks/search?query=" .. enc(q) .. "&limit=60&app_name=" .. APP) end
	function AU.trending() return auList("/v1/tracks/trending?limit=60&app_name=" .. APP) end
	-- the artist's own page: find the account, then its songs
	function AU.artist(q)
		local code, body = fetch(auHost() .. "/v1/users/search?query=" .. enc(q) .. "&app_name=" .. APP)
		if code ~= 200 then AU.host = nil return nil, "Audius said " .. tostring(code) end
		local d = json(body)
		local best
		for _, u in ipairs(type(d) == "table" and d.data or {}) do
			if (u.track_count or 0) > 0 then
				local exact = tostring(u.name):lower() == q:lower() or tostring(u.handle):lower() == q:lower()
				if exact then best = u break end
				best = best or u
			end
		end
		if not best then return {}, "No artist with that name on Audius" end
		return auList("/v1/users/" .. enc(tostring(best.id)) .. "/tracks?limit=60&app_name=" .. APP)
	end

	-- Roblox audio: toolbox search (same endpoints as RV's old Audio tool), plays by asset id
	local RA = {}
	local function jsonGet(url)
		local code, body = fetch(url)
		if code ~= 200 then
			local alt = string.gsub(url, "^https://apis%.roblox%.com", "https://apis.roproxy.com")
			if alt ~= url then code, body = fetch(alt) end
		end
		return code == 200 and json(body) or nil
	end
	function RA.search(q)
		local d = jsonGet("https://apis.roblox.com/toolbox-service/v1/marketplace/3?keyword=" .. enc(q) .. "&num=60&pageNumber=1")
		if not (d and type(d.data) == "table") then return nil, "Roblox audio search is blocked here. Paste an id below instead." end
		local ids = {}
		for _, x in ipairs(d.data) do ids[#ids + 1] = tostring(x.id) end
		if #ids == 0 then return {} end
		local det = jsonGet("https://apis.roblox.com/toolbox-service/v1/items/details?assetIds=" .. table.concat(ids, ","))
		local by = {}
		for _, x in ipairs(type(det) == "table" and type(det.data) == "table" and det.data or {}) do
			local a = x.asset or x
			if type(a) == "table" and a.id then
				local ad = a.audioDetails or x.audioDetails
				if type(ad) ~= "table" then ad = {} end
				by[tostring(a.id)] = { name = a.name, by = type(x.creator) == "table" and x.creator.name or nil, dur = tonumber(ad.durationSeconds or ad.duration or a.duration) }
			end
		end
		local out = {}
		for _, id in ipairs(ids) do
			local m = by[id] or {}
			out[#out + 1] = { source = "roblox", key = "rbx_" .. id, id = id, title = tostring(m.name or ("Audio " .. id)), artist = tostring(m.by or "Roblox"),
				duration = math.floor(m.dur or 0), sound = "rbxassetid://" .. id, playable = true }
		end
		return out
	end

	local AUDIO = { mp3 = true, ogg = true, wav = true, flac = true }
	local function myFiles()
		local out = {}
		if not (lsf and canFile) then return out end
		local ok, files = pcall(lsf, ROOT)
		for _, path in ipairs(ok and files or {}) do
			local name, ext = string.match(path, "([^/\\]+)%.(%w+)$")
			if name and AUDIO[string.lower(ext)] then
				out[#out + 1] = { source = "file", key = "file_" .. clean(name), title = name, artist = "Your files", duration = 0, path = path, playable = true }
			end
		end
		return out
	end
	local function fromText(text)
		text = string.match(tostring(text or ""), "^%s*(.-)%s*$")
		local id = string.match(text, "rbxassetid://(%d+)") or string.match(text, "[?&]id=(%d+)") or string.match(text, "^(%d+)$")
		if id then
			return { source = "roblox", key = "rbx_" .. id, title = "Roblox audio " .. id, artist = "Roblox", duration = 0, sound = "rbxassetid://" .. id, playable = true }
		end
		if string.find(text, "^https?://") then
			local name = string.match(text, "([^/%?]+)%.%w+%f[%?%z]") or "Link"
			return { source = "link", key = "link_" .. clean(string.sub(text, -40)), title = name, artist = "Link", duration = 0, url = text, playable = true }
		end
		return nil
	end

	local SRCS = __rvT1_1.sources({ fetch = fetch, json = json, enc = enc,
		send = (type(request) == "function" and request) or (type(http_request) == "function" and http_request) or (syn and syn.request) or nil })

	-- ------------------------------------------------------------ getting a song ready (one job per song)
	local AAC
	local jobs = {}
	local function fail(job, why) job.failed, job.why = true, why or "it would not play" end
	local function fileJob(job, data, ext)
		local path = CACHE .. "/" .. clean(job.track.key) .. "_" .. tok() .. ext
		if not writeBin(path, data) then return fail(job, "the file could not be written") end
		local id = asset(path)
		if not id then return fail(job, "the file would not load") end
		job.kind, job.asset, job.done, job.ready = "file", id, true, true
	end
	local function cached(job)
		local key = clean(job.track.key)
		if not (lsf and canFile) then return false end
		local ok, files = pcall(lsf, CACHE)
		for _, f in ipairs(ok and files or {}) do
			local name = string.match(f, "([^/\\]+)$") or ""
			if string.sub(name, 1, #key + 1) == key .. "_" and string.find(name, "%.%w+$") then
				local id = asset(f)
				if id then job.kind, job.asset, job.done, job.ready = "file", id, true, true return true end
			end
		end
		local info = exists(CACHE .. "/" .. key .. "/info.json") and json(rf(CACHE .. "/" .. key .. "/info.json"))
		if type(info) == "table" and type(info.pieces) == "table" and #info.pieces > 0 then
			for i, p in ipairs(info.pieces) do
				local id = asset(CACHE .. "/" .. key .. "/" .. p.name)
				if not id then table.clear(job.pieces) return false end
				job.pieces[i] = { asset = id, start = p.start, own = p.own, file = p.file, last = p.last }
			end
			job.kind, job.done, job.ready, job.total = "pieces", true, true, info.total
			return true
		end
		return false
	end
	local converting
	local function convert(job, url)
		if not AAC then
			local ok, mod = pcall(__rvT1_1.AACMod)
			if not ok then return fail(job, "AAC decoder failed to start") end
			AAC = mod
		end
		local code, text = fetch(url)
		if code ~= 200 or not text then return fail(job, "the stream would not open") end
		if string.find(text, "#EXT-X-KEY", 1, true) then return fail(job, "this one is protected (DRM)") end
		local init, urls = playlist(url, text)
		if not init or #urls == 0 then return fail(job, "the stream is empty") end
		local _, head = fetch(init)
		if not head then return fail(job, "the stream would not open") end
		if converting and converting ~= job and not converting.foreground then converting.cancelled = true end
		while converting and converting ~= job and not job.cancelled do task.wait(0.1) end
		if job.cancelled then return fail(job, "cancelled") end
		converting = job
		local parts, nextUrl, active, broken = {}, 1, 0, false
		task.spawn(function()
			while nextUrl <= #urls and not broken and not job.cancelled do
				while active >= 4 do task.wait() end
				local i = nextUrl
				nextUrl += 1
				active += 1
				task.spawn(function()
					local body
					for _ = 1, 3 do
						local c, data = fetch(urls[i])
						if c == 200 and data and #data > 0 then body = data break end
						task.wait(0.4)
					end
					if body then parts[i] = body else broken = true end
					active -= 1
				end)
			end
		end)
		local key = clean(job.track.key)
		local folder = CACHE .. "/" .. key
		mkdir(folder)
		local stamp, kept = tok(), {}
		job.kind = "pieces"
		local total = math.max(job.track.duration or 0, 1)
		local ok, why, info = AAC.stream(head, {
			piece = 12, firstPiece = 6, overlap = 0.3,
			first = job.foreground and 0.03 or 0.006, budget = 0.006,
			segment = function(i)
				if i > #urls then return nil end
				while parts[i] == nil and not broken and not job.cancelled do task.wait() end
				local body = parts[i]
				parts[i] = false
				return body or nil
			end,
			cancelled = function() return job.cancelled == true end,
			progress = function(sec) job.phase, job.fraction = "Converting", math.clamp(sec / total, 0, 1) end,
			onPiece = function(i, wav, start, own, file, last)
				local name = "p" .. i .. "_" .. stamp .. ".wav"
				writeBin(folder .. "/" .. name, wav)
				job.pieces[i] = { asset = asset(folder .. "/" .. name), start = start, own = own, file = file, last = last }
				kept[i] = { name = name, start = start, own = own, file = file, last = last }
				job.ready = true
			end,
		})
		if converting == job then converting = nil end
		if not ok then
			if broken then why = "a part of the stream failed" end
			return fail(job, why)
		end
		pcall(wf, folder .. "/info.json", Http:JSONEncode({ v = 1, pieces = kept, total = info.seconds }))
		job.total, job.done = info.seconds, true
	end
	local function run(job)
		local track = job.track
		if track.sound then job.kind, job.asset, job.done, job.ready = "file", track.sound, true, true return end
		if not canFile then return fail(job, "this executor has no writefile / getcustomasset") end
		if track.source == "file" then
			local id = asset(track.path)
			if not id then return fail(job, "the file would not load") end
			job.kind, job.asset, job.done, job.ready = "file", id, true, true
			return
		end
		if cached(job) then return end
		job.phase = "Downloading"
		if track.source == "es" then
			local link, why = SRCS.epidemicLink(track.id, __rvT1_1.epiKey and __rvT1_1.epiKey() or cfg.epiKey)
			if not link then return fail(job, why) end
			local code, body = fetch(link)
			if code ~= 200 or not body or #body < 512 then return fail(job, "the download failed") end
			return fileJob(job, body, ".mp3")
		elseif track.source == "sp" or track.source == "ap" then
			-- find the same song on a free source: Audius (full), else a Deezer preview
			local function plain(s) return (tostring(s):lower():gsub("%b()", ""):gsub("%b[]", ""):gsub("[^%w\128-\255]", "")) end
			local want, who = plain(track.title), plain((tostring(track.artist):match("^[^,]+")))
			local function same(t)
				local a, b = plain(t.title), plain(t.artist)
				return a:find(want, 1, true) ~= nil and (a:find(who, 1, true) ~= nil or b:find(who, 1, true) ~= nil or who:find(b, 1, true) ~= nil)
			end
			local okA, found = pcall(AU.search, track.title .. " " .. (tostring(track.artist):match("^[^,]+") or ""))
			for _, t in ipairs(okA and type(found) == "table" and found or {}) do
				if same(t) then
					local code, body = fetch(auHost() .. "/v1/tracks/" .. tostring(t.id) .. "/stream?app_name=" .. APP)
					if code == 200 and body and #body > 1000 then return fileJob(job, body, ".mp3") end
				end
			end
			for _, t in ipairs(SRCS.deezer(track.title .. " " .. (tostring(track.artist):match("^[^,]+") or "")) or {}) do
				if same(t) then
					local code, body = fetch(t.url)
					if code == 200 and body and #body > 512 then return fileJob(job, body, ".mp3") end
				end
			end
			return fail(job, "no free copy of this song was found")
		end
		if track.source == "tn" then
			local code, body = fetch(track.url)
			if code ~= 200 or not body or #body < 512 then return fail(job, "the download failed") end
			local m = string.sub(body, 1, 4)
			local ext = m == "OggS" and ".ogg" or m == "RIFF" and ".wav" or m == "fLaC" and ".flac" or (m:sub(1, 3) == "ID3" or m:byte(1) == 255) and ".mp3" or nil
			if not ext then return fail(job, "that file is not a playable sound") end
			return fileJob(job, body, ext)
		end
		if track.source == "link" or track.source == "jm" or track.source == "dz" or track.source == "mi" or track.source == "ov" then
			local code, body = fetch(track.url)
			if code ~= 200 or not body or #body < 512 then return fail(job, "the link did not answer") end
			local m = string.sub(body, 1, 4)
			return fileJob(job, body, m == "OggS" and ".ogg" or (m == "RIFF" and ".wav" or (m == "fLaC" and ".flac" or ".mp3")))
		elseif track.source == "au" then
			local code, body = fetch(auHost() .. "/v1/tracks/" .. tostring(track.id) .. "/stream?app_name=" .. APP)
			if code ~= 200 or not body or #body < 1000 then AU.host = nil return fail(job, "Audius would not stream it") end
			return fileJob(job, body, ".mp3")
		elseif track.source == "sc" then
			local stream, why = SC.stream(track)
			if not stream then return fail(job, why) end
			if stream.mp3 then
				local code, body = fetch(stream.mp3)
				if code ~= 200 or not body then return fail(job, "the download failed") end
				return fileJob(job, body, ".mp3")
			end
			if not stream.aac then
				local code, text = fetch(stream.hls)
				if code ~= 200 or not text then return fail(job, "the stream would not open") end
				local _, urls = playlist(stream.hls, text)
				local all = {}
				for i, u in ipairs(urls) do
					local c, data = fetch(u)
					if c ~= 200 or not data then return fail(job, "a part of the stream failed") end
					all[i] = data
					job.phase, job.fraction = "Downloading", i / #urls
				end
				return fileJob(job, table.concat(all), ".mp3")
			end
			return convert(job, stream.hls)
		end
		return fail(job, "no source")
	end
	local function jobFor(track, foreground)
		local job = jobs[track.key]
		if job and not job.failed and not job.cancelled then
			if foreground then job.foreground = true end
			return job
		end
		job = { track = track, pieces = {}, phase = "Getting it ready", fraction = 0, foreground = foreground }
		jobs[track.key] = job
		task.spawn(function()
			local ok, err = pcall(run, job)
			if not ok then fail(job, tostring(err)) end
			if job.failed then jobs[track.key] = nil end
		end)
		return job
	end

	-- ------------------------------------------------------------ the player: two voices, pieces chained on their overlap
	local P = { queue = {}, index = 0, now = nil, state = "idle", status = "", results = {}, token = 0 }
	local voices = {}
	for i = 1, 2 do
		local s = Instance.new("Sound")
		s.Name = "Voice" .. i
		-- some PC executors never load or play a sound kept inside their hidden gui
		s.Parent = game:GetService("SoundService")
		maid:Add(s)
		voices[i] = { sound = s, gain = 0 }
	end
	local deck = { main = nil, nextV = nil, piece = 0, job = nil, mode = nil, waiting = false }
	local ui = {} -- filled by the tab below
	local function changed(what)
		if what == "state" and U and __rvT1_1.bgHold then
			-- RV's old backsound waits while a song is playing
			pcall(__rvT1_1.bgHold, P.state == "playing" or P.state == "loading")
		end
		if ui.refresh then ui.refresh(what) end
	end
	local function say(t) P.status = (U and U.friendly) and U.friendly(t or "") or t or "" changed("status") end
	local function volume() return math.clamp((cfg.vol or 60) / 100, 0, 1) end
	local function fade(v, to, dur, stop) v.fade = { from = v.gain, to = to, t = 0, dur = math.max(dur, 0.01), stop = stop } end
	local function freeVoice()
		for _, v in ipairs(voices) do
			if v ~= deck.main and v ~= deck.nextV and not v.fade and not v.sound.IsPlaying then return v end
		end
		for _, v in ipairs(voices) do
			if v ~= deck.main and v ~= deck.nextV then v.fade = nil v.sound:Stop() return v end
		end
	end
	local function stopAll(sec)
		for _, v in ipairs(voices) do
			if v.sound.IsPlaying then
				if sec and sec > 0 then fade(v, 0, sec, true) else v.fade = nil v.sound:Stop() end
			end
		end
		deck.main, deck.nextV, deck.waiting = nil, nil, false
	end
	P.voices = voices
	function P.loudness()
		local m = deck.main
		return m and m.sound.IsPlaying and m.sound.PlaybackLoudness or 0
	end
	function P.position()
		local m = deck.main
		if not m then return 0 end
		if deck.mode == "pieces" then
			local p = deck.job and deck.job.pieces[deck.piece]
			return (p and p.start or 0) + m.sound.TimePosition
		end
		return m.sound.TimePosition
	end
	function P.length()
		local job = deck.job
		if deck.mode == "pieces" then return (job and job.done and job.total) or (P.now and P.now.duration) or 0 end
		local m = deck.main
		if m and m.sound.TimeLength > 0 then return m.sound.TimeLength end
		return (P.now and P.now.duration) or 0
	end
	local nextTrack
	local function begin(track, job, voice, offset)
		local old = deck.main
		deck.job, deck.mode = job, job.kind
		deck.piece = job.kind == "pieces" and (job.startPiece or 1) or 0
		job.startPiece = nil
		deck.main, deck.nextV, deck.waiting = voice, nil, false
		voice.sound.PlaybackSpeed = 1
		voice.sound.TimePosition = offset or 0
		voice.sound:Play()
		voice.gain = 0
		fade(voice, 1, P.fadeIn or 0.08)
		P.fadeIn = nil
		if old and old ~= voice and old.sound.IsPlaying then fade(old, 0, 0.12, true) end
		P.state = "playing"
		say("")
		changed("state")
	end
	function P.waitLoad(s, limit, alive)
		task.spawn(pcall, Content.PreloadAsync, Content, { s })
		local t0, poked, vol = os.clock(), false, s.Volume
		while not (s.IsLoaded or s.TimeLength > 0) and os.clock() - t0 < limit and alive() do
			-- a few executors only start loading once Play is called
			if not poked and os.clock() - t0 > 2 then
				poked = true
				s.Volume = 0
				pcall(s.Play, s)
			end
			task.wait(0.05)
		end
		if poked then pcall(s.Stop, s) s.Volume = vol end
		return s.IsLoaded or s.TimeLength > 0
	end
	local function startJob(track, job, offset)
		P.token += 1
		local mine = P.token
		task.spawn(function()
			while not (job.ready or job.failed) and mine == P.token do
				say(string.format("%s%s", job.phase or "Getting it ready", (job.fraction or 0) > 0 and string.format(" %d%%", math.floor(job.fraction * 100)) or "..."))
				task.wait(0.15)
			end
			if mine ~= P.token then return end
			if job.failed then
				P.state = "error"
				say("Could not play: " .. tostring(job.why))
				changed("state")
				task.delay(1.8, function()
					if mine == P.token and P.state == "error" and #P.queue > P.index then P.next(true) end
				end)
				return
			end
			local voice = freeVoice()
			local first, at = job.asset, offset or 0
			if job.kind == "pieces" then
				local k = 1
				if at > 0 then
					for i, p in ipairs(job.pieces) do if at < p.start + p.own then k = i break end end
				end
				first, at = job.pieces[k].asset, math.max(at - job.pieces[k].start, 0)
				job.startPiece = k
			end
			voice.sound.SoundId = first
			local loaded = P.waitLoad(voice.sound, 14, function() return mine == P.token end)
			if mine ~= P.token then return end
			if not loaded then
				P.state = "error"
				say("The sound would not load. Type ;musictest")
				changed("state")
				return
			end
			begin(track, job, voice, at)
		end)
	end
	local function advanceIndex(track)
		for i, t in ipairs(P.queue) do if t == track then P.index = i return end end
	end
	function P.play(track, fromQueue)
		if not track or track.playable == false then return end
		if not fromQueue then
			local at = math.max(P.index + 1, 1)
			table.insert(P.queue, at, track)
			P.index = at
		end
		P.now = track
		pcall(function()
			local h = cfg.hist
			h[#h + 1] = { a = tostring(track.artist or ""), t = tostring(track.title or ""), s = tostring(track.source or "") }
			while #h > 60 do table.remove(h, 1) end
			save()
		end)
		P.state = "loading"
		local xf = P.xfade
		P.xfade, P.fadeIn = nil, xf
		stopAll(xf or 0.15)
		deck.job = nil
		changed("track")
		local from = P.resumeKey == track.key and P.resumeAt or 0
		P.resumeKey = nil
		startJob(track, jobFor(track, true), from)
		-- the next one is made ready while this one plays
		task.delay(2, function()
			local nt = nextTrack and nextTrack()
			if nt and nt ~= P.now and nt.source ~= "file" and not nt.sound and not jobs[nt.key] and P.now == track then jobFor(nt, false) end
		end)
	end
	nextTrack = function()
		local n = #P.queue
		if cfg.rep == "One" and P.now then return P.now end
		if n == 0 then return (cfg.rep == "All") and P.now or nil end
		if cfg.shuffle and n > 1 then
			if not (P.bag and P.queue[P.bag] and P.bag ~= P.index) then
				repeat P.bag = math.random(n) until P.bag ~= P.index
			end
			return P.queue[P.bag]
		end
		if P.index + 1 <= n then return P.queue[P.index + 1] end
		if cfg.rep == "All" then return P.queue[1] end
		return nil
	end
	local autoBusy = false
	function P.next(auto)
		local nt = nextTrack()
		P.bag = nil
		if nt and nt == P.now and not auto then nt = P.queue[P.index + 1] or (cfg.rep ~= "Off" and P.queue[1]) or nil end
		if nt then
			if nt == P.now and auto then
				P.seekTo(0)
				-- an ended sound does not restart by itself
				task.delay(0.15, function()
					local m = deck.main
					if m and m.sound and P.now == nt and not m.sound.IsPlaying and P.state ~= "paused" and P.state ~= "idle" then
						pcall(function() m.sound.TimePosition = 0 m.sound:Play() end)
						P.state = "playing"
						changed("state")
					end
				end)
				return
			end
			advanceIndex(nt)
			return P.play(nt, true)
		end
		if auto and cfg.autoplay and P.now and not autoBusy then
			autoBusy = true
			local last = P.now
			task.spawn(function()
				local more
				if last.source == "sc" and last.id then more = SC.related(last.id) end
				if not more or #more == 0 then
					local after = false
					more = {}
					for _, t in ipairs(P.results) do
						if after and t.playable ~= false then more[#more + 1] = t end
						if t.key == last.key then after = true end
					end
				end
				autoBusy = false
				if #more == 0 then P.state = "idle" changed("state") return end
				for i = 1, math.min(#more, 10) do P.queue[#P.queue + 1] = more[i] end
				changed("queue")
				P.index += 1
				P.play(P.queue[P.index], true)
			end)
			return
		end
		P.state = "idle"
		stopAll(0.3)
		changed("state")
	end
	function P.previous()
		if P.position() > 4 then return P.seekTo(0) end
		if P.index > 1 then
			P.index -= 1
			P.play(P.queue[P.index], true)
		else
			P.seekTo(0)
		end
	end
	function P.toggle()
		if not deck.main or not P.now then
			local first = P.now or P.queue[math.max(P.index, 1)] or P.results[1]
			if first and P.state ~= "loading" then
				if table.find(P.queue, first) then advanceIndex(first) P.play(first, true) else P.play(first) end
			end
			return
		end
		if P.state == "playing" then
			for _, v in ipairs(voices) do if v.sound.IsPlaying then v.sound:Pause() v.paused = true end end
			P.state = "paused"
		elseif P.state == "paused" then
			for _, v in ipairs(voices) do if v.paused then v.sound:Resume() v.paused = nil end end
			P.state = "playing"
		end
		changed("state")
	end
	function P.stop()
		P.token += 1
		stopAll(0.2)
		P.state = "idle"
		say("")
		changed("state")
	end
	function P.seekTo(sec)
		local m = deck.main
		if not m then return end
		sec = math.max(0, sec)
		if deck.mode ~= "pieces" then
			m.sound.TimePosition = math.min(sec, math.max(m.sound.TimeLength - 0.05, 0))
			return
		end
		local job = deck.job
		local k
		for i, p in ipairs(job.pieces) do if sec < p.start + p.own then k = i break end end
		k = k or #job.pieces
		local p = job.pieces[k]
		local v = freeVoice()
		v.sound.SoundId = p.asset
		if not P.waitLoad(v.sound, 6, function() return true end) then return end
		for _, o in ipairs(voices) do if o ~= v and o.sound.IsPlaying then o.fade = nil o.sound:Stop() end end
		deck.nextV, deck.waiting = nil, false
		v.sound.TimePosition = math.clamp(sec - p.start, 0, math.max(p.file - 0.05, 0))
		v.sound:Play()
		v.gain, v.fade = 1, nil
		deck.main, deck.piece = v, k
		if P.state == "paused" then v.sound:Pause() v.paused = true end
	end
	P.enqueue = function(track, playNext)
		if playNext then table.insert(P.queue, math.max(P.index + 1, 1), track) else P.queue[#P.queue + 1] = track end
		changed("queue")
	end
	local function onEnded(voice)
		if voice ~= deck.main or P.state ~= "playing" then return end
		if deck.mode == "pieces" then
			local p = deck.job and deck.job.pieces[deck.piece]
			if p and not p.last then
				-- ran out before the next piece was ready: wait for it
				deck.waiting = true
				say("Buffering...")
				return
			end
		end
		if cfg.rep == "One" or cfg.rep == "All" or cfg.autoNext == true then
			P.next(true)
		else
			P.stop()
			say("Finished - pick the next song or turn on Auto next")
		end
	end
	for _, v in ipairs(voices) do
		local voice = v
		maid:Add(v.sound.Ended:Connect(function() pcall(onEnded, voice) end))
	end
	maid:Add(RS.Heartbeat:Connect(function(dt)
		if win._dead then return end
		local goal = volume() * 0.9
		for _, v in ipairs(voices) do
			local f = v.fade
			if f then
				f.t += dt
				local p = math.clamp(f.t / f.dur, 0, 1)
				v.gain = f.from + (f.to - f.from) * p
				if p >= 1 then v.fade = nil if f.stop then v.sound:Stop() end end
			end
			local vol = v.gain * goal
			if v.sound.Volume ~= vol then v.sound.Volume = vol end
			local spd = math.clamp(tonumber(cfg.speed) or 1, 0.5, 2)
			if v.sound.PlaybackSpeed ~= spd then v.sound.PlaybackSpeed = spd end
		end
		if P.state ~= "playing" or not deck.main then return end
		if deck.mode == "pieces" then
			local job = deck.job
			local p, q = job.pieces[deck.piece], job.pieces[deck.piece + 1]
			if q and not deck.nextV then
				local v = freeVoice()
				if v then v.sound.SoundId = q.asset deck.nextV = v end
			end
			local nv = deck.nextV
			if p and q and nv and nv.sound.IsLoaded then
				if deck.waiting then
					nv.sound.TimePosition = math.max(0, p.file - p.own)
					nv.sound:Play()
					nv.gain, nv.fade = 1, nil
					deck.main, deck.nextV, deck.piece, deck.waiting = nv, nil, deck.piece + 1, false
					say("")
				elseif deck.main.sound.TimePosition >= p.own then
					local left = math.clamp(p.file - deck.main.sound.TimePosition, 0.02, 0.1)
					nv.sound.TimePosition = deck.main.sound.TimePosition - p.own
					nv.sound:Play()
					nv.gain = 0
					fade(nv, 1, left)
					fade(deck.main, 0, left, true)
					deck.main, deck.nextV, deck.piece = nv, nil, deck.piece + 1
				end
			end
		end
	end))
	maid:Add(function()
		P.token += 1
		for _, v in ipairs(voices) do pcall(function() v.sound:Stop() v.sound:Destroy() end) end
		for _, s in pairs(pool) do pcall(function() s:Destroy() end) end
		C.sfx = nil
	end)

	-- ------------------------------------------------------------ the tab
	local tab = win:AddTab({ Name = "Music", Icon = "music" })
	local th = C.theme
	local TX = Enum.TextXAlignment
	local ART = {}
	local function loadArt(track, img, ph)
		if not (track.art and canFile) then return end
		task.spawn(function()
			local key = clean(track.key)
			local path = ROOT .. "/art_" .. key .. ".jpg"
			if not exists(path) then
				local code, body = fetch(track.art)
				if code ~= 200 or not body or #body < 200 then return end
				if not writeBin(path, body) then return end
			end
			local id = asset(path)
			if id and P.now == track and img.Parent then
				img.Image = id
				if ph then ph.Visible = false end
			end
		end)
	end

	-- now playing -------------------------------------------------
	local sNow = tab:AddSection({ Title = "Now playing", Icon = "music" })
	local card = sNow:AddCustom(168)
	local plus = __rvT1_1.musicPlus({ win = win, C = C, tab = tab, P = P, cfg = cfg, state = state, save = save, fetch = fetch, json = json, fmt = fmt, changed = changed })
	local artF = new("Frame", { Position = UDim2.fromOffset(2, 4), Size = UDim2.fromOffset(104, 104), BackgroundTransparency = 0, Parent = card })
	C.bind(artF, "BackgroundColor3", "surface3")
	corner(artF, 14)
	C.hair(artF)
	local artPh = C.icon(artF, "music", 30, "dim")
	artPh.AnchorPoint, artPh.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	local artImg = new("ImageLabel", { Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Crop, BackgroundTransparency = 1, Parent = artF })
	corner(artImg, 14)
	local lTitle = C.label(card, "Nothing playing", 16, "text", { Position = UDim2.fromOffset(120, 6), Size = UDim2.new(1, -124, 0, 22), Font = Enum.Font.GothamBold, TextTruncate = Enum.TextTruncate.AtEnd })
	local lArtist = C.label(card, "Search a song below, or paste a Roblox id", 12, "muted", { Position = UDim2.fromOffset(120, 30), Size = UDim2.new(1, -124, 0, 18), TextTruncate = Enum.TextTruncate.AtEnd })
	local lStatus = C.label(card, "", 11, "dim", { Position = UDim2.fromOffset(120, 50), Size = UDim2.new(1, -158, 0, 16), TextTruncate = Enum.TextTruncate.AtEnd })

	-- transport
	local function tbtn(x, txt, w)
		local b = new("TextButton", { Position = UDim2.fromOffset(x, 74), Size = UDim2.fromOffset(w or 40, 34), Text = txt, Font = Enum.Font.GothamBold, TextSize = 15, BackgroundTransparency = 0, AutoButtonColor = false, Parent = card })
		C.bind(b, "BackgroundColor3", "surface2")
		C.bind(b, "TextColor3", "text")
		corner(b, 10)
		C.hair(b)
		b.MouseEnter:Connect(function() C.tween(b, { BackgroundColor3 = C.theme.surface3 }, 0.12) end)
		b.MouseLeave:Connect(function() C.tween(b, { BackgroundColor3 = C.theme.surface2 }, 0.12) end)
		return b
	end
	local bPrev = tbtn(120, "|<")
	local bPlay = tbtn(166, "", 56)
	local playIcon = C.icon(bPlay, "play", 18, "text")
	playIcon.AnchorPoint, playIcon.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	local bNext = tbtn(228, ">|")
	local bShuf = tbtn(278, "Shuffle", 70)
	local bRep = tbtn(354, "Repeat: Off", 96)
	bShuf.TextSize, bRep.TextSize = 11, 11
	bPrev.MouseButton1Click:Connect(function() P.previous() end)
	bNext.MouseButton1Click:Connect(function() P.next(false) end)
	bPlay.MouseButton1Click:Connect(function() P.toggle() end)
	bShuf.MouseButton1Click:Connect(function() cfg.shuffle = not cfg.shuffle P.bag = nil save() changed("mode") end)
	bRep.MouseButton1Click:Connect(function()
		cfg.rep = cfg.rep == "Off" and "All" or (cfg.rep == "All" and "One" or "Off")
		save()
		changed("mode")
	end)

	-- progress
	local lCur = C.label(card, "0:00", 11, "muted", { Position = UDim2.fromOffset(2, 122), Size = UDim2.fromOffset(40, 14), Font = Enum.Font.RobotoMono })
	local lLen = C.label(card, "0:00", 11, "muted", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -2, 0, 122), Size = UDim2.fromOffset(40, 14), TextXAlignment = TX.Right, Font = Enum.Font.RobotoMono })
	local seekHit = new("TextButton", { Position = UDim2.fromOffset(0, 138), Size = UDim2.new(1, 0, 0, 24), Text = "", AutoButtonColor = false, Parent = card })
	local track = new("Frame", { Position = UDim2.new(0, 2, 0.5, -3), Size = UDim2.new(1, -4, 0, 6), BackgroundTransparency = 0, Parent = seekHit })
	C.bind(track, "BackgroundColor3", "surface3")
	corner(track, 3)
	local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0, Parent = track })
	corner(fill, 3)
	C.accentGrad(fill, 0)
	local knob = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(12, 12), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0, ZIndex = 3, Parent = track })
	corner(knob, 6)
	local seeking = false
	local function seekFrom(x)
		local len = P.length()
		if len <= 0 then return end
		local a, w = track.AbsolutePosition.X, math.max(track.AbsoluteSize.X, 1)
		local f = math.clamp((x - a) / w, 0, 1)
		fill.Size = UDim2.fromScale(f, 1)
		knob.Position = UDim2.new(f, 0, 0.5, 0)
		return f * len
	end
	local target
	seekHit.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			seeking = true
			target = seekFrom(i.Position.X)
		end
	end)
	maid:Add(UIS.InputChanged:Connect(function(i)
		if seeking and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			target = seekFrom(i.Position.X) or target
		end
	end))
	maid:Add(UIS.InputEnded:Connect(function(i)
		if seeking and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
			seeking = false
			if target then task.spawn(P.seekTo, target) end
		end
	end))

	local lastKey
	function ui.refresh(what)
		if win._dead then return end
		local tr = P.now
		if what == "track" or what == "state" or what == "status" then
			lTitle.Text = tr and tr.title or "Nothing playing"
			lArtist.Text = tr and (tr.artist .. "  ·  " .. ({ au = "Audius", sc = "SoundCloud", roblox = "Roblox audio", file = "Your files", link = "Link", jm = "Jamendo", dz = "Deezer preview", mi = "MyInstants", tn = "Tuna", ov = "Openverse", es = "Epidemic Sound", sp = "Spotify", ap = "Apple Music" })[tr.source or ""] or "") or "Search a song below, or paste a Roblox id"
			local st = P.state == "error" and P.status or (P.state == "loading" and (P.status ~= "" and P.status or "Getting it ready...") or P.status)
			lStatus.Text = st or ""
			if tr and lastKey ~= tr.key then
				lastKey = tr.key
				artImg.Image = ""
				artPh.Visible = true
				loadArt(tr, artImg, artPh)
			elseif not tr then
				lastKey = nil
				artImg.Image = ""
				artPh.Visible = true
			end
		end
		bShuf.TextColor3 = cfg.shuffle and Color3.new(1, 1, 1) or C.theme.muted
		bShuf.BackgroundColor3 = cfg.shuffle and C.theme.surface3 or C.theme.surface2
		bRep.Text = "Repeat: " .. cfg.rep
		bRep.TextColor3 = cfg.rep ~= "Off" and Color3.new(1, 1, 1) or C.theme.muted
		bRep.BackgroundColor3 = cfg.rep ~= "Off" and C.theme.surface3 or C.theme.surface2
		if ui.paintQueue and (what == "queue" or what == "track") then ui.paintQueue() end
	end
	-- play / pause glyph: swap the icon when the state changes
	local shown
	local function paintPlay()
		local want = (P.state == "playing" or P.state == "loading") and "pause" or "play"
		if shown == want then return end
		shown = want
		if playIcon then playIcon:Destroy() end
		playIcon = C.icon(bPlay, want, 18, "text")
		playIcon.AnchorPoint, playIcon.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	end
	maid:Add(RS.Heartbeat:Connect(function()
		if win._dead or not tab.page.Visible then return end
		paintPlay()
		if not seeking then
			local len = P.length()
			local pos = P.position()
			local f = len > 0 and math.clamp(pos / len, 0, 1) or 0
			fill.Size = UDim2.fromScale(f, 1)
			knob.Position = UDim2.new(f, 0, 0.5, 0)
			lCur.Text = fmt(pos)
			lLen.Text = fmt(len)
		else
			lCur.Text = fmt(target or 0)
		end
	end))

	plus.now(card)
	plus.lyrics()

	-- search -------------------------------------------------------
	local sFind = tab:AddSection({ Title = "Find music", Icon = "search" })
	local SOURCES = { "Audius", "SoundCloud", "Jamendo", "Deezer", "Openverse", "Tuna", "Epidemic Sound", "Spotify", "Apple Music", "Roblox audio", "Your files" }
	if not table.find(SOURCES, cfg.src) then cfg.src = "Audius" end
	local epiKey
	do
		local K = { 229, 213, 163, 139, 113, 84, 55, 224, 247, 161, 155, 97, 89, 62, 182, 210, 181, 182, 109, 73, 33, 231, 205, 227, 146, 92, 39, 21, 252, 246, 146, 188, 73, 40, 24, 198, 225, 151, 174, 74, 31, 85, 160, 231, 171, 110, 108 }
		local t = {}
		for i, v in ipairs(K) do t[i] = string.char(bit32.bxor(v, (i * 37 + 91) % 256)) end
		epiKey = function() return cfg.epiKey ~= "" and cfg.epiKey or table.concat(t) end
	end
	local fields = {}
	local function showFields()
		for src, f in pairs(fields) do if f.row then f.row.Visible = cfg.src == src end end
	end
	local ddSrc = sFind:AddDropdown({ Name = "Source", Options = SOURCES, Default = cfg.src, Callback = function(v) cfg.src = v save() showFields() end })
	local function field(src, key, name, hint)
		local f
		f = sFind:AddInput({ Name = name, Placeholder = cfg[key] ~= "" and "saved - paste to replace" or hint, Callback = function(v)
			v = tostring(v or ""):gsub("%s", "")
			if v == "" then return end
			cfg[key] = v
			save()
			f:Set("", true)
		end })
		fields[src] = f
	end
	__rvT1_1.epiKey = epiKey
	field("Jamendo", "jamendoId", "Jamendo client id", "free at devportal.jamendo.com")
	field("Spotify", "spotId", "Your Spotify API", "client id:secret")
	field("Apple Music", "appleTok", "Your Apple Music API", "developer token (optional)")
	field("Epidemic Sound", "epiKey", "Epidemic Sound API", "built in, paste to use yours")
	showFields()
	local query = ""
	local resList
	local searching = false
	local byArtist = false
	local function showResults(items, label)
		P.results = items or {}
		if resList then resList.set(P.results, label) end
	end
	local function doSearch(trending)
		if searching then return end
		local src = cfg.src
		if not canFile and src ~= "Your files" and src ~= "Roblox audio" then
			return win:Notify({ Title = "Music", Text = "This executor has no writefile / getcustomasset, so streamed songs cannot play. Roblox ids still do.", Type = "warn", Duration = 4 })
		end
		searching = true
		if not trending and query ~= "" then
			local hq = cfg.hq
			for i = #hq, 1, -1 do if hq[i] == query then table.remove(hq, i) end end
			hq[#hq + 1] = query
			while #hq > 8 do table.remove(hq, 1) end
			save()
		end
		if resList then resList.note("Searching...") end
		task.spawn(function()
			local items, why
			if byArtist and not trending and query ~= "" and src ~= "Your files" then
				items, why = SRCS.artist(src, query, { audius = AU.artist, roblox = RA.search, soundcloud = SC.search,
					jamendo = cfg.jamendoId, epidemic = epiKey(), spotify = cfg.spotId, apple = cfg.appleTok })
			elseif src == "Your files" then
				items = myFiles()
				if #items == 0 then why = "No audio files in workspace/RenVersal/music (.mp3 .ogg .wav .flac)" end
			elseif src == "Roblox audio" then
				if query == "" then why = "Type something to search Roblox audio" else items, why = RA.search(query) end
			elseif src == "Jamendo" then
				items, why = SRCS.jamendo(query, cfg.jamendoId)
			elseif src == "Deezer" then
				items, why = SRCS.deezer(query)
			elseif src == "Openverse" then
				items, why = SRCS.openverse(query)
			elseif src == "Tuna" then
				items, why = SRCS.tuna(query)
			elseif src == "Epidemic Sound" then
				items, why = SRCS.epidemic(query, epiKey())
			elseif src == "Spotify" then
				items, why = SRCS.spotify(query, cfg.spotId)
			elseif src == "Apple Music" then
				items, why = SRCS.apple(query, cfg.appleTok)
			elseif src == "Audius" then
				if trending or query == "" then items, why = AU.trending() else items, why = AU.search(query) end
			else
				if query == "" then why = "Type something to search SoundCloud" else items, why = SC.search(query) end
			end
			searching = false
			if win._dead then return end
			if not items then return resList.note(why or "Nothing came back") end
			if #items == 0 then return resList.note(why or "No results") end
			showResults(items)
		end)
	end
	-- "For you": built from what was played / searched (Audius has no recommendation call, so similar songs come from searching those artists and queries) + trending
	local function forYou(quiet)
		if searching or not canFile then return end
		searching = true
		if resList and not quiet then resList.note("Building your feed...") end
		task.spawn(function()
			local lists, played = {}, {}
			for _, h in ipairs(cfg.hist) do played[(h.t or ""):lower()] = true end
			local cnt, order = {}, {}
			local n = #cfg.hist
			for i = n, 1, -1 do
				local a = cfg.hist[i].a
				if a ~= "" then
					if not cnt[a] then cnt[a] = 0 order[#order + 1] = a end
					cnt[a] = cnt[a] + 1 + i / math.max(n, 1)
				end
			end
			table.sort(order, function(x, y) return cnt[x] > cnt[y] end)
			for i = 1, math.min(2, #order) do
				local okS, it = pcall(AU.search, order[i])
				if okS and type(it) == "table" then lists[#lists + 1] = it end
			end
			for i = #cfg.hq, math.max(#cfg.hq - 1, 1), -1 do
				local okS, it = pcall(AU.search, cfg.hq[i])
				if okS and type(it) == "table" then lists[#lists + 1] = it end
			end
			local okT, tr = pcall(AU.trending)
			if okT and type(tr) == "table" then lists[#lists + 1] = tr end
			local pool, seen = {}, {}
			local ix = 1
			local more = true
			while more and #pool < 40 do
				more = false
				for _, l in ipairs(lists) do
					local it = l[ix]
					if it then
						more = true
						local k = it.key or (tostring(it.title) .. tostring(it.artist))
						if not seen[k] and not played[tostring(it.title or ""):lower()] then seen[k] = true pool[#pool + 1] = it end
					end
				end
				ix = ix + 1
			end
			searching = false
			if win._dead then return end
			if #pool == 0 then if resList then resList.note("Nothing to suggest yet. Search or play something first.") end return end
			showResults(pool, "For you")
		end)
	end
	sFind:AddInput({ Name = "Search", Placeholder = "song, artist...", Callback = function(v, enter)
		query = tostring(v or "")
		if enter then doSearch(false) end
	end })
	sFind:AddSegmented({ Name = "Search by", Options = { "Song", "Artist" }, Default = "Song" }).Changed:Connect(function(v) byArtist = v == "Artist" end)
	sFind:AddButtons({
		{ Name = "Search", Icon = "search", Callback = function() doSearch(false) end },
		{ Name = "For you", Icon = "sparkles", Callback = function() cfg.src = "Audius" pcall(function() ddSrc:Set("Audius", true) end) forYou(false) end },
		{ Name = "Trending (Audius)", Icon = "flame", Callback = function() cfg.src = "Audius" pcall(function() ddSrc:Set("Audius", true) end) doSearch(true) end },
	})
	task.defer(function()
		task.wait(2)
		if not win._dead and cfg.src == "Audius" then forYou(false) end
	end)

	-- a scrolling list of rows (results / queue)
	local function makeList(sec, height, rowBuilder)
		local holder = sec:AddCustom(height)
		local sf = new("ScrollingFrame", { Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3, ScrollingDirection = Enum.ScrollingDirection.Y, Parent = holder })
		C.bind(sf, "ScrollBarImageColor3", "muted")
		list(sf, 4)
		local noteL = C.label(holder, "", 12, "dim", { Size = UDim2.fromScale(1, 1), TextXAlignment = TX.Center, TextWrapped = true })
		local api = {}
		function api.note(t)
			for _, c in ipairs(sf:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
			noteL.Text = t or ""
		end
		function api.set(items, emptyText)
			for _, c in ipairs(sf:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
			noteL.Text = #items == 0 and (emptyText or "Empty") or ""
			for i, t in ipairs(items) do rowBuilder(sf, t, i) end
		end
		return api
	end
	local function rowBase(parent, order)
		local r = new("Frame", { Size = UDim2.new(1, -4, 0, 42), BackgroundTransparency = 0, LayoutOrder = order, Parent = parent })
		C.bind(r, "BackgroundColor3", "surface2")
		corner(r, 10)
		C.hair(r)
		return r
	end
	local function miniBtn(parent, x, txt, w)
		local b = new("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, x, 0.5, 0), Size = UDim2.fromOffset(w or 30, 28), Text = txt, Font = Enum.Font.GothamBold, TextSize = 13, BackgroundTransparency = 0, AutoButtonColor = false, Parent = parent })
		C.bind(b, "BackgroundColor3", "surface3")
		C.bind(b, "TextColor3", "text")
		corner(b, 8)
		b.MouseEnter:Connect(function() C.tween(b, { BackgroundColor3 = C.theme.acc1 }, 0.12) end)
		b.MouseLeave:Connect(function() C.tween(b, { BackgroundColor3 = C.theme.surface3 }, 0.12) end)
		return b
	end
	local function rowLabels(r, t, rightPad)
		C.label(r, t.title, 12, "text", { Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -rightPad, 0, 18), Font = Enum.Font.GothamMedium, TextTruncate = Enum.TextTruncate.AtEnd })
		local sub = t.artist .. (t.duration and t.duration > 0 and ("  ·  " .. fmt(t.duration)) or "") .. (t.playable == false and "  ·  not playable" or "")
		C.label(r, sub, 11, "muted", { Position = UDim2.fromOffset(10, 22), Size = UDim2.new(1, -rightPad, 0, 16), TextTruncate = Enum.TextTruncate.AtEnd })
	end

	local sRes = tab:AddSection({ Title = "Results", Icon = "list" })
	resList = makeList(sRes, 250, function(parent, t, i)
		local r = rowBase(parent, i)
		rowLabels(r, t, 156)
		local ba = miniBtn(r, -114, "", 30)
		local ai = C.icon(ba, "user", 15, "text")
		ai.AnchorPoint, ai.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
		ba.MouseButton1Click:Connect(function()
			query = (tostring(t.artist):match("^[^,]+") or "")
			local was = byArtist
			byArtist = true
			doSearch(false)
			byArtist = was
		end)
		local bp = miniBtn(r, -6, ">", 30)
		local bq = miniBtn(r, -42, "+", 30)
		local bh = miniBtn(r, -78, "", 30)
		local hi = C.icon(bh, "heart", 15, "text")
		hi.AnchorPoint, hi.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
		bh.MouseButton1Click:Connect(function()
			plus.toggleLike(t)
			win:Notify({ Title = "Liked", Text = t.title, Type = "good", Duration = 1.2 })
		end)
		bp.MouseButton1Click:Connect(function() P.play(t) end)
		bq.MouseButton1Click:Connect(function()
			P.enqueue(t, false)
			win:Notify({ Title = "Queued", Text = t.title, Type = "good", Duration = 1.4 })
		end)
		if t.playable == false then r.BackgroundTransparency = 0.5 end
	end)
	resList.note("Search above, or press Trending")

	-- link / id ------------------------------------------------------
	local sLink = tab:AddSection({ Title = "Roblox audio, link or file", Icon = "plus" })
	local linkText = ""
	sLink:AddInput({ Name = "Id or URL", Placeholder = "rbxassetid://123456 · 123456 · https://…mp3", Callback = function(v, enter)
		linkText = tostring(v or "")
		if enter then
			local t = fromText(linkText)
			if t then P.play(t) end
		end
	end })
	sLink:AddButtons({
		{ Name = "Play", Icon = "play", Callback = function()
			local t = fromText(linkText)
			if not t then return win:Notify({ Title = "Music", Text = "Not an asset id or a link", Type = "warn", Duration = 2 }) end
			P.play(t)
		end },
		{ Name = "Add to queue", Icon = "plus", Callback = function()
			local t = fromText(linkText)
			if not t then return win:Notify({ Title = "Music", Text = "Not an asset id or a link", Type = "warn", Duration = 2 }) end
			P.enqueue(t, false)
			win:Notify({ Title = "Queued", Text = t.title, Type = "good", Duration = 1.4 })
		end },
	})

	-- URL test --------------------------------------------------------
	if __rvCrash.creators[game:GetService("Players").LocalPlayer.UserId] then
	local sUrl = tab:AddSection({ Title = "URL link test", Icon = "link" })
	local testUrl = ""
	sUrl:AddInput({ Name = "Audio URL", Placeholder = "https://...mp3 (test only)", Callback = function(v) testUrl = tostring(v or "") end })
	sUrl:AddButtons({
		{ Name = "Check and play", Icon = "play", Callback = function()
			local u = testUrl:match("^%s*(.-)%s*$")
			if not u:find("^https?://") then return win:Notify({ Title = "URL test", Text = "Paste a link that starts with http", Type = "warn", Duration = 2 }) end
			task.spawn(function()
				local okF, code, body = pcall(fetch, u)
				if not okF or code ~= 200 or not body then return win:Notify({ Title = "URL test", Text = "The link answered " .. tostring(okF and code or "nothing"), Type = "bad", Duration = 3 }) end
				local m4 = string.sub(body, 1, 4)
				local kind = m4 == "OggS" and "ogg" or (m4 == "RIFF" and "wav" or (m4 == "fLaC" and "flac" or ((string.sub(body, 1, 3) == "ID3" or string.byte(body, 1) == 255) and "mp3" or "unknown")))
				win:Notify({ Title = "URL test", Text = string.format("200 OK, %.0f KB, %s", #body / 1024, kind), Type = kind == "unknown" and "warn" or "good", Duration = 3 })
				local t = fromText(u)
				if t then P.play(t) end
			end)
		end },
		{ Name = "Play notif sound", Icon = "bell", Callback = function()
			local f = __rvT1_1.notifSound
			if f then pcall(f, 1) end
		end },
	})
	end

	-- queue -----------------------------------------------------------
	local sQ = tab:AddSection({ Title = "Queue", Icon = "list" })
	local qList = makeList(sQ, 190, function(parent, t, i)
		local r = rowBase(parent, i)
		rowLabels(r, t, 84)
		if P.queue[P.index] == t then
			local bar = new("Frame", { Position = UDim2.fromOffset(0, 8), Size = UDim2.fromOffset(3, 26), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0, Parent = r })
			corner(bar, 2)
		end
		local bx = miniBtn(r, -6, "x", 30)
		local bg = miniBtn(r, -42, ">", 30)
		bg.MouseButton1Click:Connect(function() P.index = i P.play(t, true) end)
		bx.MouseButton1Click:Connect(function()
			table.remove(P.queue, i)
			if i <= P.index then P.index = math.max(P.index - 1, 0) end
			changed("queue")
		end)
	end)
	function ui.paintQueue() qList.set(P.queue, "The queue is empty. Press + on a song.") end
	ui.paintQueue()
	sQ:AddButtons({ { Name = "Clear queue", Icon = "trash-2", Callback = function()
		local cur = P.now
		table.clear(P.queue)
		P.index = 0
		if cur and P.state ~= "idle" then P.queue[1] = cur P.index = 1 end
		changed("queue")
	end } })

	-- playback + sounds --------------------------------------------------
	local sPb = tab:AddSection({ Title = "Playback", Icon = "sliders-horizontal" })
	sPb:AddSlider({ Name = "Music volume", Min = 0, Max = 100, Step = 1, Default = cfg.vol, Callback = function(v) cfg.vol = v save() end })
	sPb:AddToggle({ Name = "Auto next", Description = "Off: a song ends and stops. On: the queue moves to the next song by itself", Default = cfg.autoNext == true, Callback = function(v) cfg.autoNext = v and true or false save() end })
	sPb:AddDropdown({ Name = "Speed", Options = { "0.75x", "1x", "1.25x", "1.5x", "2x" }, Default = (tostring(tonumber(cfg.speed) or 1)):gsub("%.0$", "") .. "x", Callback = function(v) cfg.speed = tonumber((tostring(v):gsub("x", ""))) or 1 save() end })
	sPb:AddToggle({ Name = "Keep going", Description = "When the queue ends, play more like the last song", Default = cfg.autoplay, Callback = function(v) cfg.autoplay = v save() end })
	local sUi = tab:AddSection({ Title = "Interface sounds", Icon = "sparkles" })
	sUi:AddToggle({ Name = "Click", Description = "Soft click on every button", Default = cfg.sndClick, Callback = function(v) cfg.sndClick = v save() if v then sfx("click") end end })
	sUi:AddToggle({ Name = "Tab change", Default = cfg.sndTab, Callback = function(v) cfg.sndTab = v save() end })
	sUi:AddToggle({ Name = "Window open / close", Default = cfg.sndWin, Callback = function(v) cfg.sndWin = v save() end })

	sPb:AddToggle({ Name = "Floating player", Description = "Draggable player card. Minus tucks it into a bubble, tap the bubble to open it again", Default = cfg.floater, Callback = function(v) cfg.floater = v save() end })

	__rvT1_1.guard("player card", __rvT1_1.playerCard, { win = win, C = C, P = P, cfg = cfg, save = save, fmt = fmt, plus = plus, changed = changed, artImg = artImg })

	-- the Music tab sits right after Dashboard
	pcall(function()
		for i, t in ipairs(win.tabs) do t.btn.LayoutOrder = i * 2 end
		for i, t in ipairs(win.tabs) do
			if t.name == "Dashboard" then tab.btn.LayoutOrder = i * 2 + 1 break end
		end
	end)
	plus.library()
	plus.sound()
	plus.start()
	ui.refresh("track")
	P.cfg = cfg
	P.tab = tab
	P._search = doSearch
	P._query = function(v) query = v end
	P._sfx = sfx
	return P
end

-- emote / animation by asset id: resolved once (GetObjects), tracks cached per Animator
__rvT1_1.emoteCache = {}
function __rvT1_1.loadEmote(hum, id)
	id = string.format("%.0f", tonumber(id) or 0)
	local animator = hum:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = hum
	end
	local ent = __rvT1_1.emoteCache[id]
	if not ent then
		local anim
		pcall(function()
			local ok, objs = pcall(game.GetObjects, game, "rbxassetid://" .. id)
			local o = ok and type(objs) == "table" and objs[1]
			if o then
				if o:IsA("Animation") then
					anim = o
				elseif o:IsA("KeyframeSequence") then
					anim = Instance.new("Animation")
					anim.AnimationId = game:GetService("KeyframeSequenceProvider"):RegisterKeyframeSequence(o)
				else
					anim = o:FindFirstChildWhichIsA("Animation", true)
				end
			end
		end)
		if not anim then
			anim = Instance.new("Animation")
			anim.AnimationId = "rbxassetid://" .. id
		end
		ent = { anim = anim, tracks = setmetatable({}, { __mode = "k" }) }
		__rvT1_1.emoteCache[id] = ent
	end
	local function track()
		local tr = ent.tracks[animator]
		if not tr then
			tr = animator:LoadAnimation(ent.anim)
			ent.tracks[animator] = tr
		end
		return tr
	end
	local tr = track()
	local t0 = os.clock()
	while tr.Length == 0 and os.clock() - t0 < 0.7 do task.wait() end
	if tr.Length == 0 and not ent.direct then
		-- not usable as it is: try the plain asset id
		ent.direct = true
		local a2 = Instance.new("Animation")
		a2.AnimationId = "rbxassetid://" .. id
		ent.anim, ent.tracks = a2, setmetatable({}, { __mode = "k" })
		tr = track()
		t0 = os.clock()
		while tr.Length == 0 and os.clock() - t0 < 0.7 do task.wait() end
	end
	return tr
end

-- star = favourite (moves to the top), grey text = recently used, time per tab is counted
function __rvT1_1.tabExtras(w, C, U, state)
	state.favTabs = type(state.favTabs) == "table" and state.favTabs or {}
	state.tabHist = type(state.tabHist) == "table" and state.tabHist or {}
	state.tabTime = type(state.tabTime) == "table" and state.tabTime or {}
	local lp = game:GetService("Players").LocalPlayer
	local rows = {}
	local LABEL = { "Last used", "2nd last", "3rd last" }
	local SHADE = { Color3.fromRGB(205, 208, 214), Color3.fromRGB(150, 154, 162), Color3.fromRGB(108, 112, 120) }
	local cur = w.activeTab and w.activeTab.name
	local function save() if U.saveSoon then pcall(U.saveSoon) end end
	local function paint()
		local rank, n = {}, 0
		for _, name in ipairs(state.tabHist) do
			if name ~= cur and not rank[name] and rows[name] and n < 3 then
				n = n + 1
				rank[name] = n
			end
		end
		for name, r in pairs(rows) do
			local tab, fav = r.tab, state.favTabs[name] == true
			local open = tab.label.Visible
			local base = ({ Dashboard = 1, Tools = 2, Music = 3, Utilities = 4 })[name] or (r.order + 10)
			if type(state.tabOrder) == "table" and #state.tabOrder > 0 then base = table.find(state.tabOrder, name) or (100 + r.order) end
			local order = fav and (base - 1000) or base
			if tab.pinTop then order = -2000 end
			if tab.btn.LayoutOrder ~= order then tab.btn.LayoutOrder = order end
			r.star.Visible = open
			r.icon.ImageColor3 = fav and Color3.fromRGB(255, 205, 60) or C.theme.muted
			r.icon.ImageTransparency = fav and 0 or 0.55
			local k = open and rank[name] or nil
			r.sub.Visible = k ~= nil
			if k then r.sub.Text, r.sub.TextColor3 = LABEL[k], SHADE[k] end
			if open then tab.label.Size = k and UDim2.new(1, -68, 0, 20) or UDim2.new(1, -68, 1, 0) end
		end
	end
	local UIS = game:GetService("UserInputService")
	local Tween = game:GetService("TweenService")
	local hold
	local function glide(o, goal, t)
		Tween:Create(o, TweenInfo.new(t or 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal):Play()
	end
	local function beginDrag(h)
		local list = h.tab.btn.Parent
		local layout = list and list:FindFirstChildOfClass("UIListLayout")
		if not layout then return end
		local scale = (w.uiscale and w.uiscale.Scale) or 1
		local items = {}
		for _, t in ipairs(w.tabs) do
			if t.btn.Parent == list and t.btn.Visible then items[#items + 1] = t end
		end
		table.sort(items, function(a, b) return a.btn.LayoutOrder < b.btn.LayoutOrder end)
		local pad = list:FindFirstChildOfClass("UIPadding")
		local px, py = pad and pad.PaddingLeft.Offset or 0, pad and pad.PaddingTop.Offset or 0
		local canvas = list:IsA("ScrollingFrame") and list.CanvasPosition or Vector2.new(0, 0)
		local slots = {}
		for i, t in ipairs(items) do
			local d = (t.btn.AbsolutePosition - list.AbsolutePosition) / scale + canvas
			slots[i] = Vector2.new(d.X - px, d.Y - py)
		end
		h.items, h.slots, h.layout, h.list, h.scale = items, slots, layout, list, scale
		h.at = table.find(items, h.tab)
		if not h.at then return end
		h.from, h.dragging, h.tab.dragging = slots[h.at], true, true
		h.first = (items[1].pinTop and 2) or 1
		h.scroll = list:IsA("ScrollingFrame") and list.ScrollingEnabled
		if list:IsA("ScrollingFrame") then list.ScrollingEnabled = false end
		layout.Parent = nil
		for i, t in ipairs(items) do t.btn.Position = UDim2.fromOffset(slots[i].X, slots[i].Y) end
		h.tab.btn.ZIndex = 10
	end
	local function release()
		local h = hold
		hold = nil
		if not h then return end
		h.fill:Destroy()
		if not h.dragging then return end
		glide(h.tab.btn, { Position = UDim2.fromOffset(h.slots[h.at].X, h.slots[h.at].Y) })
		task.delay(0.18, function()
			local order = {}
			for i, t in ipairs(h.items) do order[i] = t.name t.btn.LayoutOrder = i end
			state.tabOrder = order
			h.tab.btn.ZIndex = 1
			h.layout.Parent = h.list
			if h.scroll then h.list.ScrollingEnabled = true end
			h.tab.dragging = nil
			save()
			paint()
		end)
	end
	local conns = {
		UIS.InputChanged:Connect(function(input)
			local h = hold
			if not h then return end
			local touch = h.input.UserInputType == Enum.UserInputType.Touch
			if (touch and input ~= h.input) or (not touch and input.UserInputType ~= Enum.UserInputType.MouseMovement) then return end
			local delta = input.Position - h.start
			if not h.dragging then
				if delta.Magnitude > 12 then release() end
				return
			end
			local at = h.from + Vector2.new(delta.X, delta.Y) / h.scale
			h.tab.btn.Position = UDim2.fromOffset(at.X, at.Y)
			local best, dist = h.at, math.huge
			for i = h.first, #h.slots do
				local d = (h.slots[i] - at).Magnitude
				if d < dist then best, dist = i, d end
			end
			if best ~= h.at then
				table.remove(h.items, h.at)
				table.insert(h.items, best, h.tab)
				h.at = best
				for i, t in ipairs(h.items) do
					if t ~= h.tab then glide(t.btn, { Position = UDim2.fromOffset(h.slots[i].X, h.slots[i].Y) }) end
				end
			end
		end),
		UIS.InputEnded:Connect(function(input)
			local h = hold
			if h and (input == h.input or (h.input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1)) then release() end
		end),
	}
	local function watchHold(tab)
		tab.btn.InputBegan:Connect(function(input)
			local kind = input.UserInputType
			if hold or tab.pinTop or (kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch) then return end
			local fill = Instance.new("Frame")
			fill.Size, fill.BorderSizePixel, fill.BackgroundColor3, fill.BackgroundTransparency, fill.ZIndex = UDim2.new(0, 0, 1, 0), 0, Color3.fromRGB(150, 155, 165), 0.7, 0
			local cr = Instance.new("UICorner")
			cr.CornerRadius = UDim.new(0, 10)
			cr.Parent = fill
			fill.Parent = tab.btn
			local h = { tab = tab, input = input, start = input.Position, fill = fill }
			hold = h
			Tween:Create(fill, TweenInfo.new(1, Enum.EasingStyle.Linear), { Size = UDim2.new(1, 0, 1, 0) }):Play()
			task.delay(1, function() if hold == h then beginDrag(h) end end)
		end)
	end
	local function add(tab, idx)
		if rows[tab.name] then return end
		watchHold(tab)
		local h = math.max(tab.btn.Size.Y.Offset, 32)
		local star = Instance.new("TextButton")
		star.AnchorPoint, star.Position, star.Size = Vector2.new(1, 0.5), UDim2.new(1, -4, 0.5, 0), UDim2.fromOffset(24, 24)
		star.BackgroundTransparency, star.Text, star.AutoButtonColor, star.ZIndex = 1, "", false, 5
		star.Parent = tab.btn
		local icon = C.icon(star, "star", 14, "muted", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
		icon.ZIndex = 6
		local sub = Instance.new("TextLabel")
		sub.Position, sub.Size = UDim2.fromOffset(40, h - 14), UDim2.new(1, -68, 0, 11)
		sub.BackgroundTransparency, sub.Font, sub.TextSize, sub.Visible = 1, Enum.Font.Gotham, 9, false
		sub.TextXAlignment, sub.Parent = Enum.TextXAlignment.Left, tab.btn
		rows[tab.name] = { tab = tab, order = idx, star = star, icon = icon, sub = sub }
		star.MouseButton1Click:Connect(function()
			state.favTabs[tab.name] = (not state.favTabs[tab.name]) or nil
			save()
			paint()
		end)
	end
	task.spawn(function()
		local tick, lastUp = 0, os.clock() - 30
		while not w._dead and not __rvT1_1.tornDown do
			for idx, tab in ipairs(w.tabs) do
				if tab.btn.Visible then add(tab, idx) end
			end
			local now = w.activeTab and w.activeTab.name
			if now ~= cur then
				if cur then
					local old = table.find(state.tabHist, cur)
					if old then table.remove(state.tabHist, old) end
					table.insert(state.tabHist, 1, cur)
					while #state.tabHist > 6 do table.remove(state.tabHist) end
					save()
				end
				cur = now
			end
			paint()
			tick = tick + 1
			if tick % 4 == 0 and cur and w.state == "open" then
				state.tabTime[cur] = (tonumber(state.tabTime[cur]) or 0) + 1
				if tick % 120 == 0 then save() end
			end
			-- totals are shared so the creator can see which tabs matter
			if os.clock() - lastUp > 45 and U.usagePut and not U.offline then
				lastUp = os.clock()
				task.spawn(function() pcall(U.usagePut, lp.UserId, state.tabTime) end)
			end
			task.wait(0.25)
		end
		for _, c in ipairs(conns) do c:Disconnect() end
	end)
end

function __rvT1_1.velaShell(T, U, state)
	local C = __rvT1_1.ChiaroLib
	C.LogoImage = (((getgenv and getgenv()) or _G).__rvLogo or "rbxassetid://106917090788608")
	C.PrefW, C.PrefH, C.FitW, C.FitH = 830, 440, 830, 440
	C.clean = false
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local Market = game:GetService("MarketplaceService")
	local UIS = game:GetService("UserInputService")
	local lp = Players.LocalPlayer
	local win, hubUI
	local undo, rvTabs = {}, {}

	local function mount(tab, frame)
		undo[#undo + 1] = { frame, frame.Parent, frame.Position, frame.Size, frame.Visible }
		tab.holder.Visible = false
		-- RV pages scroll on their own; a self-sizing canvas would collapse a scale-sized child
		tab.page.AutomaticCanvasSize = Enum.AutomaticSize.None
		tab.page.CanvasSize = UDim2.new()
		tab.page.ScrollingEnabled = false
		frame.Parent = tab.page
		frame.Position = UDim2.fromOffset(10, 6)
		frame.Size = UDim2.new(1, -20, 1, -12)
		frame.Visible = true
		frame:GetPropertyChangedSignal("Visible"):Connect(function()
			if not frame.Visible then frame.Visible = true end
		end)
	end
	local function title(s)
		s = tostring(s or "Creator")
		return s:sub(1, 1):upper() .. s:sub(2):lower()
	end
	local function rvTab(name, icon, frame)
		local t = win:AddTab({ Name = name, Icon = icon })
		rvTabs[name] = t
		mount(t, frame)
		return t
	end

	-- SoftHub catalog as its own tab (equip + purchase prompt come from that program) ------
	local function catalogTab()
		local cat = win:AddTab({ Name = "Catalog", Icon = "shopping-bag" })
		local holder = Instance.new("Frame")
		holder.BackgroundTransparency = 1
		mount(cat, holder)
		rvTabs.Catalog = cat
		local hb, hc = Instance.new("Frame"), Instance.new("Frame")
		for _, f in ipairs({ hb, hc }) do
			f.BackgroundTransparency, f.Visible, f.Size, f.Parent = 1, false, UDim2.fromScale(1, 1), holder
		end
		local tryTab = win:AddTab({ Name = "Players", Icon = "users" })
		rvTabs.Players = tryTab
		-- the program has two roots: "bob" (home tiles) and "copier" (player list, view); both live in this tab
		local pb = Instance.new("Frame")
		pb.BackgroundTransparency = 1
		hb.Parent, hc.Parent = pb, pb
		hb.Visible, hc.Visible = true, false
		mount(tryTab, pb)
		local curPl = "bob"
		local handlers
		local host = {
			holders = { bob = hb, copier = hc, catalog = holder },
			accent = Color3.fromRGB(236, 236, 240),
			area = function()
				local sc = (win.uiscale and win.uiscale.Scale) or 1
				if sc <= 0 then sc = 1 end
				local a = holder.AbsoluteSize
				return Vector2.new(a.X / sc, a.Y / sc)
			end,
			active = function()
				if win.state ~= "open" then return nil end
				if win.activeTab == cat then return "catalog" end
				if win.activeTab == tryTab then return curPl end
				return nil
			end,
			minimized = function() return win.state ~= "open" end,
			select = function(tab)
				if tab == "catalog" then
					cat:Select()
				elseif tab == "bob" or tab == "copier" then
					curPl = tab
					hb.Visible, hc.Visible = tab == "bob", tab == "copier"
					tryTab:Select()
				end
			end,
			setHidden = function(h) if h then win:Minimize() else win:Open() end end,
			card = function(f)
				f.BackgroundColor3, f.BackgroundTransparency = Color3.fromRGB(20, 20, 22), 0
				local cr = Instance.new("UICorner")
				cr.CornerRadius = UDim.new(0, 12)
				cr.Parent = f
				local sk = Instance.new("UIStroke")
				sk.Color, sk.Transparency, sk.Thickness = Color3.new(1, 1, 1), 0.9, 1
				sk.Parent = f
			end,
			bind = function(h) handlers = h end,
			closed = function() end,
		}
		task.spawn(function()
			local okC, eC = pcall(__rvT1_1.SoftCatalog, host)
			if not okC then
				warn("[RenVersal] catalog: " .. tostring(eC))
				win:Notify({ Title = "Catalog failed to start", Text = tostring(eC):sub(1, 120), Type = "bad", Duration = 5 })
			end
		end)
		task.delay(8, function()
			local n = 0
			for _, d in ipairs(holder:GetDescendants()) do
				n = n + 1
				if n > 40 then break end
			end
			local a = host.area()
			print(string.format("[RenVersal] catalog: area %dx%d, uiscale %.2f, objects>=%d", a.X, a.Y, (win.uiscale and win.uiscale.Scale) or 1, n))
			if n < 20 then
				win:Notify({ Title = "Catalog looks empty", Text = string.format("area %dx%d, %d objects", a.X, a.Y, n), Type = "warn", Duration = 8 })
			end
		end)
		local lastSel
		local function sel()
			local nm
			if win.state == "open" then
				if win.activeTab == cat then nm = "catalog" elseif win.activeTab == tryTab then nm = curPl end
			end
			if nm ~= lastSel and handlers then
				lastSel = nm
				pcall(handlers.selected, nm)
			end
		end
		for _, hf in ipairs({ holder, hb, hc }) do
			hf:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				if handlers then pcall(handlers.resized) end
			end)
		end
		if win.uiscale then
			win.uiscale:GetPropertyChangedSignal("Scale"):Connect(function()
				if handlers then pcall(handlers.resized) end
			end)
		end
		-- purchase notifications
		local function done(kind, id, ok)
			if ok then
				local nm = kind
				pcall(function() nm = Market:GetProductInfo(id, kind == "Bundle" and Enum.InfoType.Bundle or Enum.InfoType.Asset).Name end)
				win:Notify({ Title = "Purchase complete", Text = tostring(nm), Type = "good", Duration = 4 })
			else
				win:Notify({ Title = "Purchase cancelled", Text = "Nothing was bought.", Type = "warn", Duration = 3 })
			end
		end
		pcall(function()
			win.maid:Add(Market.PromptPurchaseFinished:Connect(function(p, id, ok) if p == lp then done("Item", id, ok) end end))
		end)
		pcall(function()
			win.maid:Add(Market.PromptBundlePurchaseFinished:Connect(function(p, id, ok) if p == lp then done("Bundle", id, ok) end end))
		end)
		return sel
	end


	-- live 3D preview for kill effects: the player's own character as a dummy, drag to look around.
	-- It mirrors the effect's real parts (BaseParts only; particles/beams/screen effects do not render in a ViewportFrame).
	local function fxPreview()
		local right, fold = T.fxRight, __rvT1_1.fxFolderRef
		if not (right and fold and T.pageFx and __rvT1_1.previewFx) then return end
		local H = 150
		local box = Instance.new("Frame")
		box.Position, box.Size, box.ClipsDescendants = UDim2.fromOffset(422, 34), UDim2.new(1, -428, 0, H), true
		box.BackgroundColor3, box.BorderSizePixel, box.Parent = C.theme.surface2, 0, T.pageFx
		C.corner(box, 12)
		C.rim(box, 1)
		right.Position = UDim2.fromOffset(422, 34 + H + 6)
		right.Size = UDim2.new(1, -422, 1, -(34 + H + 6))
		local function sync() box.Visible = right.Visible end
		right:GetPropertyChangedSignal("Visible"):Connect(sync)
		sync()
		local vp = Instance.new("ViewportFrame")
		vp.Size, vp.BackgroundTransparency, vp.Ambient, vp.LightColor, vp.Parent = UDim2.fromScale(1, 1), 1, Color3.fromRGB(150, 150, 158), Color3.new(1, 1, 1), box
		vp.LightDirection = Vector3.new(-0.4, -0.8, -0.5)
		local cam = Instance.new("Camera")
		cam.FieldOfView, vp.CurrentCamera, cam.Parent = 55, cam, vp
		local mirror = Instance.new("Folder")
		mirror.Parent = vp
		local note = C.label(box, "Drag to look around", 10, "dim", { Position = UDim2.fromOffset(8, 4), Size = UDim2.new(1, -16, 0, 12), Font = Enum.Font.RobotoMono })
		note.TextXAlignment = Enum.TextXAlignment.Left
		local function chip(txt, x, cb)
			local b = Instance.new("TextButton")
			b.AnchorPoint, b.Position, b.Size = Vector2.new(1, 1), UDim2.new(1, x, 1, -6), UDim2.fromOffset(txt == "Play" and 44 or 24, 22)
			b.BackgroundColor3, b.BackgroundTransparency, b.Text, b.Font, b.TextSize = C.theme.surface, 0.1, txt, Enum.Font.RobotoMono, 12
			b.TextColor3, b.AutoButtonColor, b.Parent = C.theme.text, true, box
			C.corner(b, 8)
			b.MouseButton1Click:Connect(cb)
			return b
		end
		local yaw, pitch, dist, drag, track = 0.6, 0.18, 15, false, nil
		local dummy, curChar
		local function buildDummy()
			local ch = lp.Character
			if ch == curChar and dummy and dummy.Parent then return end
			if dummy then dummy:Destroy() dummy = nil end
			curChar = ch
			if not ch then return end
			local ok, c = pcall(function() ch.Archivable = true return ch:Clone() end)
			if not ok or not c then return end
			for _, d in ipairs(c:GetDescendants()) do
				if d:IsA("BaseScript") or d:IsA("Sound") then d:Destroy() end
			end
			for _, d in ipairs(c:GetDescendants()) do
				if d:IsA("BasePart") then d.Anchored = true end
			end
			local hum = c:FindFirstChildOfClass("Humanoid")
			if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end
			pcall(function() c:PivotTo(CFrame.new(0, 0, 0)) end)
			c.Parent = vp
			dummy = c
		end
		local origin, activeUntil, clones = nil, 0, {}
		local function clearClones()
			for r, c in pairs(clones) do c:Destroy() clones[r] = nil end
		end
		T.fxPreviewPlay = function()
			local ok, P = pcall(__rvT1_1.previewFx)
			if ok and P then
				origin = P
				clearClones()
				activeUntil = os.clock() + 12
			end
		end
		chip("Play", -6, function() T.fxPreviewPlay() end)
		chip("+", -56, function() dist = math.max(6, dist - 2) end)
		chip("-", -84, function() dist = math.min(40, dist + 2) end)
		vp.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				drag, track = true, i
			end
		end)
		win.maid:Add(UIS.InputEnded:Connect(function(i)
			if i == track or (drag and i.UserInputType == Enum.UserInputType.MouseButton1 and track and track.UserInputType == Enum.UserInputType.MouseButton1) then drag, track = false, nil end
		end))
		win.maid:Add(UIS.InputChanged:Connect(function(i)
			if not drag then return end
			if (i.UserInputType == Enum.UserInputType.MouseMovement and track.UserInputType == Enum.UserInputType.MouseButton1) or i == track then
				yaw = yaw - i.Delta.X * 0.012
				pitch = math.clamp(pitch + i.Delta.Y * 0.008, -0.6, 1.2)
			end
		end))
		win.maid:Add(RunService.RenderStepped:Connect(function(dt)
			if not box.Visible or win.state ~= "open" or win.activeTab ~= rvTabs.Effects then return end
			buildDummy()
			if not drag then yaw = yaw + dt * 0.35 end
			local target = Vector3.new(0, 0.5, 0)
			cam.CFrame = CFrame.lookAt(target + CFrame.Angles(0, yaw, 0) * CFrame.Angles(-pitch, 0, 0) * Vector3.new(0, 0, dist), target)
			if origin and os.clock() < activeUntil then
				local seen, n = {}, 0
				for _, d in ipairs(fold:GetDescendants()) do
					if d:IsA("BasePart") and (not d.Parent or d.Parent.Name ~= "FXDummy") and (d.Position - origin).Magnitude < 70 then
						n = n + 1
						if n > 260 then break end
						seen[d] = true
						local c = clones[d]
						if not c then
							local ok, cl = pcall(function() return d:Clone() end)
							if ok and cl then
								for _, k in ipairs(cl:GetChildren()) do
									if not k:IsA("DataModelMesh") then k:Destroy() end
								end
								cl.Anchored, cl.CanCollide = true, false
								cl.Parent = mirror
								clones[d] = cl
								c = cl
							end
						end
						if c then
							c.CFrame, c.Size, c.Color, c.Transparency, c.Material = d.CFrame - origin, d.Size, d.Color, d.Transparency, d.Material
						end
					end
				end
				for r, c in pairs(clones) do
					if not seen[r] then c:Destroy() clones[r] = nil end
				end
			elseif next(clones) then
				clearClones()
			end
		end))
	end

	local selCatalog
	local GOLD, GOLD2 = Color3.fromRGB(226, 187, 104), Color3.fromRGB(247, 226, 168)
	local function nearWhite(c) return c.R > 0.93 and c.G > 0.93 and c.B > 0.93 end
	local function goldify(root)
		for _, d in ipairs(root:GetDescendants()) do
			if d:IsA("UIStroke") and nearWhite(d.Color) then
				d.Color = GOLD
			elseif d:IsA("GuiButton") and d.BackgroundTransparency < 0.5 and nearWhite(d.BackgroundColor3) then
				d.BackgroundColor3 = GOLD
				if d:IsA("TextButton") then d.TextColor3 = Color3.fromRGB(34, 25, 8) end
			elseif d:IsA("TextLabel") and nearWhite(d.TextColor3) and d.TextSize >= 13 then
				d.TextColor3 = GOLD2
			end
		end
	end
	local function makeCreatorTab()
		local crHost = Instance.new("Frame")
		crHost.BackgroundTransparency = 1
		T.crName = title((T.tabNames or {})[4])
		T.crTab = rvTab(T.crName, "gem", crHost)
		T.crTab.pinTop = true -- premium always stays first
		T.crHost = crHost
		local st = Instance.new("UIStroke")
		st.Color, st.Thickness, st.Transparency = GOLD, 1, 0.5
		st.Parent = T.crTab.btn
		local pend = false
		crHost.DescendantAdded:Connect(function()
			if pend then return end
			pend = true
			task.delay(0.25, function()
				pend = false
				pcall(goldify, crHost)
			end)
		end)
	end
	local function paintCreatorTab()
		local t = T.crTab
		if not (t and t.btn) then return end
		for _, d in ipairs(t.btn:GetDescendants()) do
			if d:IsA("TextLabel") then d.TextColor3 = GOLD2
			elseif d:IsA("ImageLabel") then d.ImageColor3 = GOLD end
		end
		local b4 = T.tabBtns and T.tabBtns[4]
		local allowed = b4 ~= nil and b4.Visible == true
		if t.btn.Visible ~= allowed then
			t.btn.Visible = allowed
			if not allowed and win.activeTab == t then
				for _, x in ipairs(win.tabs) do
					if x.name == "Dashboard" then x:Select() break end
				end
			end
		end
	end

	-- Dashboard blocks (called by the hub right after the Live tiles) -------------------------
	local function copyTxt(txt, label)
		pcall(function() (setclipboard or toclipboard)(txt) end)
		win:Notify({ Title = label, Text = "Copied to clipboard.", Type = "good", Duration = 3 })
	end
	local function dashLive(home, ui)
		local cfg = T.cfg or {}
		local lat = (ui and ui.meSec) or home:AddSection({ Title = "Latency", Icon = "signal" })
		T.dashFps = lat:AddChart({ Title = "FPS", Height = 96, Points = 90, Step = 0.5, Unit = " fps", Min = 0,
			Series = { { Name = "FPS", Color = "s1" } }, Refs = { { Value = 60, Label = "60", Color = "good", Include = true } } })
		T.dashPing = lat:AddChart({ Title = "Ping", Height = 96, Points = 90, Step = 0.5, Unit = " ms", Min = 0,
			Series = { { Name = "Ping", Color = "s2" } }, Refs = { { Value = 100, Label = "100", Color = "warn", Include = false } } })
		local cr = home:AddSection({ Title = "Creator", Icon = "user", Half = true })
		cr:AddStat({ Name = "Made by", Value = cfg.USERNAME or "Nendra_052", Mono = false })
		cr:AddStat({ Name = "Version", Value = tostring(cfg.VERSION or "") })
		cr:AddButtons({
			{ Name = "Discord", Icon = "copy", Callback = function() copyTxt(cfg.DISCORD or "", "Discord invite") end },
			{ Name = "Community", Icon = "users", Callback = function() copyTxt(cfg.COMMUNITY_URL or "", "Community link") end },
		})
		local ex = home:AddSection({ Title = "Premium", Icon = "gem", Half = true })
		T.dashExStat = ex:AddStat({ Name = "Status", Value = "Locked", Mono = false })
		local function viaCard(fnName)
			local fn = T[fnName]
			if not fn then
				pcall(T.renderCreator)
				fn = T[fnName]
			end
			if fn then pcall(fn) else win:Notify({ Title = "Premium", Text = "Not ready yet, try again in a moment.", Type = "warn", Duration = 3 }) end
		end
		ex:AddButtons({
			{ Name = "Get Exclusive", Icon = "gem", Callback = function()
				if T.isExcl and T.isExcl() then
					win:Notify({ Title = "Premium", Text = "Already unlocked.", Type = "good", Duration = 3 })
				else
					viaCard("exclBuy")
				end
			end },
			{ Name = "Verify", Icon = "refresh-cw", Callback = function() viaCard("exclVerify") end },
		})
		T.exclMsg = function(t) win:Notify({ Title = "Premium", Text = tostring(t):sub(1, 140), Type = "info", Duration = 5 }) end
		task.delay(3, function()
			if not T.exclBuy then pcall(T.renderCreator) end
		end)
	end
	local teed = false
	local function pollDash()
		local ex = T.isExcl and T.isExcl()
		if T.dashExStat then
			T.dashExStat:Set(ex and "Unlocked" or "Locked", ex and "good" or "warn")
		end
		local u = hubUI
		if u and u.tierL then
			local want = ex and "Premium tier. All exclusive features are unlocked." or "Free tier. Upgrade to Premium to access exclusive features."
			if u.tierL.Text ~= want then u.tierL.Text = want end
		end
		if not teed and u and u.fpsChart and u.pingChart and T.dashFps then
			teed = true
			local function tee(src, dst, fmt)
				local old = src.Push
				src.Push = function(self, i, v)
					old(self, i, v)
					pcall(function()
						dst:Push(1, v)
						dst:SetValue(string.format(fmt, v))
						dst:Render()
					end)
				end
			end
			tee(u.fpsChart, T.dashFps, "%.0f")
			tee(u.pingChart, T.dashPing, "%.0f ms")
		end
	end

	local function addRV(home)
		pcall(fxPreview)
		if T.pageTools then rvTab("Tools", "sliders-horizontal", T.pageTools) end
		selCatalog = catalogTab()
		local ICON = {
			General = "settings", Config = "save", Hotkey = "gamepad-2", Commands = "zap", Presets = "layout-grid",
			Targets = "crosshair", Audio = "music", ["Custom SFX"] = "waves", Appearance = "palette",
			Utilities = "hammer", World = "globe",
		}
		local nav = T.NAV_LABEL or {}
		for _, n in ipairs({ "General", "Config", "Hotkey", "Commands", "Presets", "Targets", "Custom SFX", "Utilities", "World" }) do
			local f, b = T.subs[n], T.navBtns[n]
			if f and not (b and b.Visible == false) then rvTab(nav[n] or n, ICON[n] or "settings", f) end
		end
	end

	local ok, err = pcall(function()
		win = __rvT1_1.ChiaroHubRun(C, {
			onWin = function(w)
				win = w
				pcall(function() _G.__rvProg(96) end)
				pcall(makeCreatorTab)
			end,
			dashLive = function(h, ui) pcall(dashLive, h, ui) end,
			afterHome = function(w, ui)
				hubUI = ui
				local home
				for _, t in ipairs(w.tabs) do
					if t.name == "Dashboard" then home = t break end
				end
				home = home or w.tabs[2] or w.tabs[1]
				addRV(home)
			end,
			destroy = function() pcall(T.askDestroy) end,
			done = function(w, ui)
				-- no duplicate tabs: RV's Effects and Appearance live inside the hub's Effects and Colors tabs
				local function hubTab(nm)
					for _, t in ipairs(w.tabs) do
						if t.name == nm then return t end
					end
				end
				local function embed(tab, frame, ttl, icon, h)
					if not (tab and frame) then return end
					local sec = tab:AddSection({ Title = ttl, Icon = icon })
					sec.frame.LayoutOrder = -1
					local card = sec:AddCustom(h)
					frame.Parent, frame.Position, frame.Size, frame.Visible = card, UDim2.new(), UDim2.fromScale(1, 1), true
					frame:GetPropertyChangedSignal("Visible"):Connect(function()
						if not frame.Visible then frame.Visible = true end
					end)
					return sec
				end
				local fxT, colT = hubTab("Effects"), hubTab("Theme")
				pcall(function() _G.__rvProg(99) end)
				pcall(__rvT1_1.httpSpy, hubTab("Tools"), w)
				-- errors shown in the menu are kept plain for normal users
				pcall(function()
					local oldNotify = w.Notify
					w.Notify = function(self, o)
						if type(o) == "table" and o.Text and U.friendly then o.Text = U.friendly(o.Text) end
						return oldNotify(self, o)
					end
				end)
				pcall(function()
					local set = hubTab("Settings")
					if not set then return end
					local sec = set:AddSection({ Title = "Gameplay", Icon = "shield" })
					sec:AddToggle({ Name = "Anti gameplay paused", Description = "Hides the gameplay paused screen", Default = state.antiPause ~= false, Callback = function(v)
						state.antiPause = v and true or false
						if U.saveSoon then pcall(U.saveSoon) end
						__rvT1_1.antiPause(state.antiPause)
					end })
					if CONFIG.CREATORS[lp.UserId] then
						sec:AddToggle({ Name = "View errors as a user", Description = "Creator only: shows the plain error messages", Default = state.viewAsUser == true, Callback = function(v)
							state.viewAsUser = v and true or false
							if U.saveSoon then pcall(U.saveSoon) end
						end })
					end
				end)
				task.spawn(function()
					while not w._dead and not __rvT1_1.tornDown do
						if state.antiPause ~= false then __rvT1_1.antiPause(true) end
						task.wait(1)
					end
					__rvT1_1.antiPause(false)
				end)
				pcall(__rvT1_1.tabExtras, w, C, U, state)
				local dash = hubTab("Dashboard")
				if dash then dash:Select() end
				-- one Dashboard: Profile and About live inside it
				pcall(function()
					if not dash then return end
					local prof = hubTab("Profile")
					if prof then
						for _, ch in ipairs(prof.holder:GetChildren()) do
							if ch:IsA("GuiObject") then
								ch.LayoutOrder = 1000 + ch.LayoutOrder
								ch.Parent = dash.holder
							end
						end
						for _, e in ipairs(w.index) do
							if e.tab == prof then e.tab = dash end
						end
						prof.btn.Visible = false
					end
					local cr = T.subs.Credits
					local s = cr and embed(dash, cr, "About", "info", 460)
					if s then s.frame.LayoutOrder = 2000 end
				end)
				-- image id resolver: plain asset, then thumbnail (works for Decals too), then GetObjects, then onFail
				U.resolveImg = function(im, id, onFail)
					task.spawn(function()
						local function loaded()
							local ok, v = pcall(function() return im.IsLoaded end)
							return ok and v
						end
						local function try(src)
							if not im.Parent then return true end
							im.Image = src
							local t0 = os.clock()
							while im.Parent and os.clock() - t0 < 3 do
								if loaded() then return true end
								task.wait(0.2)
							end
							return not im.Parent
						end
						if try("rbxassetid://" .. id) or try("rbxthumb://type=Asset&id=" .. id .. "&w=150&h=150") then return end
						local okg, objs = pcall(function() return game:GetObjects("rbxassetid://" .. id) end)
						if okg and type(objs) == "table" then
							for _, o in ipairs(objs) do
								local tx
								pcall(function() tx = (o:IsA("Decal") or o:IsA("Texture")) and o.Texture or (o:IsA("ImageLabel") and o.Image) or nil end)
								pcall(function() o:Destroy() end)
								if tx and tx ~= "" and try(tx) then return end
							end
						end
						if im.Parent and onFail then pcall(onFail) end
					end)
				end
				-- Chat lives in the Dashboard: card + floating panel + draggable bubble
				pcall(function()
					local pg = U.chatPage
					if not (dash and pg) then return end
					local sec = dash:AddSection({ Title = "Chat", Icon = "message-circle" })
					sec.frame.LayoutOrder = 1500
					sec:AddLabel("Let's talk with other players who are using RV.", "muted")
					local VV = w:_viewport()
					local PW, PH, PS = 256, math.min(440, math.max(300, VV.Y - 60)), 0.78
					local panel = w:AddFloating({ Size = Vector2.new(PW, PH), Default = function(V) return math.floor(V.X * 0.5 - PW / 2), math.floor(V.Y * 0.5 - PH / 2) end })
					panel.frame.Visible = false
					C.corner(panel.frame, 16)
					C.bind(panel.frame, "BackgroundColor3", "surface")
					C.hair(panel.frame)
					C.label(panel.frame, "RenVersal Chat", 13, "text", { Position = UDim2.fromOffset(14, 10), Size = UDim2.fromOffset(200, 20), Font = Enum.Font.GothamBold, NoTr = true })
					local xb = C.new("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 7), Size = UDim2.fromOffset(28, 26), Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Parent = panel.frame })
					C.icon(xb, "x", 15, "muted", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
					pg.Parent, pg.Position, pg.Size, pg.Visible = panel.frame, UDim2.fromOffset(10, 38), UDim2.fromOffset((PW - 20) / PS, (PH - 48) / PS), true
					do local us = Instance.new("UIScale") us.Scale = PS us.Parent = pg end
					pg:GetPropertyChangedSignal("Visible"):Connect(function() if not pg.Visible then pg.Visible = true end end)
					local bub = w:AddFloating({ Size = Vector2.new(46, 46), Default = function(V) return V.X - 70, math.floor(V.Y * 0.55) end })
					C.corner(bub.frame, 23)
					bub.frame.BackgroundColor3 = Color3.fromRGB(232, 238, 248)
					bub.frame.BackgroundTransparency = 0.04
					C.hair(bub.frame)
					pcall(function() C.new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(205, 214, 230)), Parent = bub.frame }) end)
					local ci = C.new("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(26, 26), BackgroundTransparency = 1, Image = "", ImageColor3 = Color3.fromRGB(20, 24, 34), ScaleType = Enum.ScaleType.Fit, Parent = bub.frame })
					local drawn = C.icon(bub.frame, "message-circle", 20, Color3.fromRGB(20, 24, 34), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Visible = false })
					U.resolveImg(ci, "78303329576865", function() ci:Destroy() drawn.Visible = true end)
					local badge = Instance.new("TextLabel")
					badge.AnchorPoint, badge.Position, badge.Size = Vector2.new(0.5, 0.5), UDim2.new(1, -6, 0, 6), UDim2.fromOffset(20, 20)
					badge.BackgroundColor3, badge.BorderSizePixel = Color3.fromRGB(240, 52, 68), 0
					badge.Font, badge.TextSize, badge.TextColor3 = Enum.Font.GothamBold, 11, Color3.new(1, 1, 1)
					badge.Text, badge.Visible, badge.ZIndex, badge.Parent = "", false, 20, bub.frame
					C.corner(badge, 10)
					local function setOpen(v)
						panel.frame.Visible = v
						U.chatOpen = v
						if v and U.chatSeenAll then pcall(U.chatSeenAll) end
					end
					U.openChat = function() setOpen(true) end
					U.mkIcon = function(parent, name, size, color, props) return C.icon(parent, name, size, color, props) end
					pcall(function()
						local ts = dash:AddSection({ Title = "RV tag", Icon = "gem" })
						ts.frame.LayoutOrder = 1510
						ts:AddToggle({ Name = "Show my country", Description = "Country only, shown in the Premium online list", Default = state.showCC ~= false, Callback = function(v)
							state.showCC = v and true or false
							saveSoon()
						end })
						ts:AddToggle({ Name = "Show my RV tag", Description = "The RV icon above your head. You see it, and so do other RV players", Default = state.tagMine ~= false, Callback = function(v)
							state.tagMine = v and true or false
							if U.saveSoon then pcall(U.saveSoon) end
							task.spawn(function() if U.presKick then pcall(U.presKick) end end)
						end })
						ts:AddToggle({ Name = "Show RV tags of other players", Description = "The RV icon above other RV players in this server", Default = state.rvTag ~= false, Callback = function(v)
							state.rvTag = v and true or false
							if U.saveSoon then pcall(U.saveSoon) end
							if not v and U.tagKill then pcall(U.tagKill) end
						end })
					end)
					U.chatBadge = function(n) badge.Visible = n > 0 badge.Text = n > 99 and "99+" or tostring(n) end
					xb.MouseButton1Click:Connect(function() setOpen(false) end)
					bub.onTap = function() setOpen(not panel.frame.Visible) end
					bub.frame.Visible = true
					sec:AddToggle({ Name = "Chat bubble", Description = "Draggable round button to open/close the chat", Default = true, Callback = function(v) bub.frame.Visible = v end })
					sec:AddButton({ Name = "Open chat", Icon = "message-circle", Callback = function() setOpen(not panel.frame.Visible) end })
				end)
				-- RV notices use the hub's own toast (small, themed, top corner) instead of the big Roblox notification
				pcall(function()
					local orig = U.toast
					if type(orig) ~= "function" or not w.Notify then return end
					local lastT, lastX = 0, ""
					U.toast = function(title, text, kind, buttons)
						if buttons then return orig(title, text, kind, buttons) end
						text = tostring(text or "")
						local now = os.clock()
						if (text == lastX and now - lastT < 6) or now - lastT < 1 then return end
						lastT, lastX = now, text
						pcall(function() if U.notifSound then U.notifSound(nil, title) end end)
						local ty = (kind == "bad" or kind == "error") and "bad" or ((kind == "good" or kind == "ok") and "good" or nil)
						pcall(function() w:Notify({ Title = tostring(title or "RenVersal"), Text = text:sub(1, 160), Type = ty, Duration = 4 }) end)
					end
				end)
				-- the old RV round open button never comes back while the Chiaro UI is running
				pcall(function()
					local ob = T.openBtn
					if not ob then return end
					ob.Visible = false
					ob:GetPropertyChangedSignal("Visible"):Connect(function() if ob.Visible then ob.Visible = false end end)
				end)
				-- the header X destroys the whole script (not only this window)
				pcall(function() w.Destroyed:Connect(function() if _G.__ccb20ce54 then pcall(_G.__ccb20ce54) end end) end)
				-- header: text "RenVersal" (no logo icon) + Discord icon that follows the theme text colour
				pcall(function()
					local hl = w.headerLogo
					if not (hl and hl.Parent) then return end
					hl.Visible = false pcall(function() hl.Image = "" end)
					local par = hl.Parent
					local tw = 70
					pcall(function() tw = game:GetService("TextService"):GetTextSize("RenVersal", 15, Enum.Font.GothamBold, Vector2.new(300, 20)).X end)
					local tl = C.label(par, "RenVersal", 15, "text", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.5, 0), Size = UDim2.fromOffset(tw + 2, 20), Font = Enum.Font.GothamBold, NoTr = true })
					local b = C.new("TextButton", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14 + tw + 2, 0.5, 0), Size = UDim2.fromOffset(24, 28), Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Parent = par })
					local im = C.new("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(22, 22), BackgroundTransparency = 1, Image = "", ScaleType = Enum.ScaleType.Fit, Parent = b })
					C.bind(im, "ImageColor3", "text")
					local tries = 0
					local function loadDc()
						U.resolveImg(im, "115850622101118", function()
							tries = tries + 1
							if tries < 6 and im.Parent then task.delay(3, loadDc) end
						end)
					end
					loadDc()
					b.MouseButton1Click:Connect(function() copyTxt((T.cfg or {}).DISCORD or "", "Discord invite") end)
					-- tier badge (Free / Premium) and, for the two creator accounts only, the Global switch
					local GOLDC = Color3.fromRGB(236, 200, 120)
					local xTier = 14 + tw + 2 + 24 + 4
					local tier = C.new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, xTier, 0.5, 0), Size = UDim2.fromOffset(40, 18), BackgroundColor3 = Color3.fromRGB(34, 34, 40), BackgroundTransparency = 0.3, Parent = par })
					C.corner(tier, 9)
					local tst = C.new("UIStroke", { Thickness = 1, Transparency = 0.35, Color = Color3.fromRGB(120, 120, 128), Parent = tier })
					local tlb = C.label(tier, "FREE", 9, "muted", { Size = UDim2.fromScale(1, 1), Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Center, NoTr = true })
					local gl
					if CONFIG.CREATORS and CONFIG.CREATORS[player.UserId] then
						gl = C.new("TextButton", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, xTier + 46, 0.5, 0), Size = UDim2.fromOffset(52, 18), Text = "Global", Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = Color3.fromRGB(91, 224, 138), BackgroundColor3 = Color3.fromRGB(26, 56, 38), BackgroundTransparency = 0.15, AutoButtonColor = false, Parent = par })
						C.corner(gl, 9)
						local gst = C.new("UIStroke", { Thickness = 1, Transparency = 0.4, Color = Color3.fromRGB(91, 224, 138), Parent = gl })
						local function paintG()
							local on = not U.offline
							gl.Text = on and "Global" or "Global off"
							gl.TextColor3 = on and Color3.fromRGB(91, 224, 138) or Color3.fromRGB(255, 170, 70)
							gl.BackgroundColor3 = on and Color3.fromRGB(26, 56, 38) or Color3.fromRGB(70, 46, 20)
							gst.Color = gl.TextColor3
							gl.Size = UDim2.fromOffset(on and 52 or 70, 18)
						end
						gl.MouseButton1Click:Connect(function()
							if U.setGlobal then U.setGlobal(U.offline == true) end
							paintG()
						end)
						paintG()
					end
					task.spawn(function()
						while par.Parent do
							local prem = false
							pcall(function() prem = (U.myTag and U.myTag() or "Free") ~= "Free" end)
							tlb.Text = prem and "PREMIUM" or "FREE"
							tlb.TextColor3 = prem and GOLDC or (C.theme.muted or Color3.fromRGB(150, 150, 158))
							tst.Color = prem and GOLDC or Color3.fromRGB(120, 120, 128)
							tier.Size = UDim2.fromOffset(prem and 62 or 40, 18)
							if gl then gl.Position = UDim2.new(0, xTier + (prem and 62 or 40) + 6, 0.5, 0) end
							task.wait(2)
						end
					end)
				end)
				if fxT and T.pageFx then
					-- the hub's own effect sections are dropped: this tab is RV's kill effects and auras only
					for i = #w.index, 1, -1 do
						if w.index[i].tab == fxT then table.remove(w.index, i) end
					end
					mount(fxT, T.pageFx)
				end
				rvTabs.Effects = fxT
				pcall(function()
					local gs = colT:AddSection({ Title = "Liquid glass", Icon = "droplet" })
					gs.frame.LayoutOrder = -30
					gs:AddToggle({ Name = "Liquid glass window", Description = "See-through glass with moving light and soft edges", Default = state.liquid ~= false, Callback = function(v)
						state.liquid = v and true or false
						C.glass = state.liquid
						if C.applyTheme then pcall(C.applyTheme) end
						if U.saveSoon then pcall(U.saveSoon) end
					end })
					C.glass = state.liquid ~= false
					if C.applyTheme then pcall(C.applyTheme) end
				end)
				embed(colT, T.subs.Appearance, "Crosshair and cursor", "crosshair", 380)
				rvTabs.Appearance = colT
				-- Music: one tab for the player and RV's background sound
				local okM, mP = __rvT1_1.guard("music tab", __rvT1_1.musicTab, w, C, T, state, U)
				if okM and mP then
					pcall(function()
						local msec = mP.tab:AddSection({ Title = "Background sound", Icon = "volume-2" })
						local card = msec:AddCustom(400)
						local fr = T.subs.Audio
						if fr then
							fr.Parent, fr.Position, fr.Size, fr.Visible = card, UDim2.new(), UDim2.fromScale(1, 1), true
							fr:GetPropertyChangedSignal("Visible"):Connect(function()
								if not fr.Visible then fr.Visible = true end
							end)
						end
					end)
					pcall(function()
						if dash then mP.addMini(dash:AddSection({ Title = "Now playing", Icon = "music" })) end
					end)
					rvTabs.Music = mP.tab
					rvTabs.Audio = mP.tab
				elseif not okM then
					warn("[RenVersal] music: " .. tostring(mP))
				end
				-- Quick: RV's "Fast" tool (gravity, zoom, radar, chat log...) lives in the Visuals tab, camera FOV is the hub's
				pcall(function()
					local qs = embed(hubTab("Visuals"), U.toolPages and U.toolPages.Fast, "Quick", "zap", 440)
					if qs then qs.frame.LayoutOrder = 50 end
				end)
				-- Combat: its own tab (kill all / triggerbot / silent aim, part silent aim, part search)
				pcall(function()
					local at = w:AddTab({ Name = "Animation", Icon = "activity" })
					local ok, why = pcall(U.animFinder, at)
					if not ok then warn("[RenVersal] animation finder: " .. tostring(why)) end
					local es = embed(at, U.toolPages and U.toolPages.Animation, "Emotes and styles", "zap", 560)
					if es then es.frame.LayoutOrder = 10 end
				end)
				pcall(function()
					local ct = w:AddTab({ Name = "Combat", Icon = "sword" })
					local at = hubTab("Aim")
					if at then ct.btn.LayoutOrder = at.btn.LayoutOrder end
					local PSA = U.PSA
					if PSA then
						local s = ct:AddSection({ Title = "Part Silent Aim", Icon = "crosshair" })
						s.frame.LayoutOrder = -3
						s:AddLabel("Your own shots go to the chosen part. Type a part or model name, or tap a part in the world.", "muted")
						local tg
						tg = s:AddToggle({ Name = "Enabled", Callback = function(v)
							if not PSA.enable(v) then
								tg:Set(false, true)
								w:Notify({ Title = "Part Silent Aim", Content = "Your executor has no hookmetamethod, so silent aim cannot run." })
							end
						end })
						local st
						s:AddInput({ Name = "Part name", Placeholder = "e.g. Head, Target, Core", Callback = function(v) PSA.setName(v) end })
						s:AddButtons({
							{ Name = "Tap to pick", Icon = "crosshair", Callback = function()
								PSA.picking = true
								st:Set("Tap a part...")
							end },
							{ Name = "Clear", Icon = "x", Callback = function() PSA.picking = false PSA.clear() st:Set("None") end },
						})
						s:AddSlider({ Name = "FOV radius", Min = 40, Max = 1000, Step = 10, Default = 220, Suffix = " px", Callback = function(v) PSA.fov = v end })
						s:AddSlider({ Name = "Hit chance", Min = 5, Max = 100, Step = 5, Default = 100, Suffix = " %", Callback = function(v) PSA.chance = v end })
						st = s:AddStat({ Name = "Target", Value = "None", Mono = false })
						PSA.onPick = function(p) st:Set(p and p.Name or "Nothing there, tap again") end
					end
					local cs = embed(ct, U.toolPages and U.toolPages.Combat, "Combat tools", "sword", 560)
					if cs then cs.frame.LayoutOrder = 10 end
				end)
				pcall(function()
-- GIF -> sprite sheets (PNG); Roblox cannot show a GIF by itself
local G = {}
local bb, bw, bfill, bcopy, bnew = buffer.readu8, buffer.writeu8, buffer.fill, buffer.copy, buffer.create

local function lzw(data, minSize, out, total, yield)
	local clear = bit32.lshift(1, minSize)
	local eoi = clear + 1
	local prefix, suffix, first, len = {}, {}, {}, {}
	for i = 0, clear - 1 do suffix[i], first[i], len[i] = i, i, 1 end
	local size, nextc, prev = minSize + 1, clear + 2, nil
	local acc, bits, p, n = 0, 0, 1, 0
	local dlen = #data
	local steps = 0
	while n < total do
		steps += 1
		if yield and steps % 1024 == 0 then yield() end
		while bits < size do
			if p > dlen then return n end
			acc = acc + string.byte(data, p) * 2 ^ bits
			bits += 8
			p += 1
		end
		local code = acc % (2 ^ size)
		acc = acc // (2 ^ size)
		bits -= size
		if code == clear then
			size, nextc, prev = minSize + 1, clear + 2, nil
		elseif code == eoi then
			break
		else
			if prev == nil then
				if code >= clear then return n end
			else
				if code > nextc then return n end
				if nextc < 4096 then
					prefix[nextc] = prev
					first[nextc] = first[prev]
					len[nextc] = len[prev] + 1
					suffix[nextc] = code == nextc and first[prev] or first[code]
					nextc += 1
					if nextc == 2 ^ size and size < 12 then size += 1 end
				end
			end
			local L = len[code]
			if not L then return n end
			local c = code
			for i = n + L - 1, n, -1 do
				if i < total then bw(out, i, suffix[c]) end
				c = prefix[c]
			end
			n += L
			prev = code
		end
	end
	return n
end

function G.decode(s, maxSide, maxFrames, yield, keep)
	assert(s:sub(1, 3) == "GIF", "not a GIF")
	local function u16(i) local a, b = string.byte(s, i, i + 1) return a + b * 256 end
	local w, h, pk = u16(7), u16(9), string.byte(s, 11)
	assert(w > 0 and h > 0 and w * h <= 1600 * 1600, "GIF is too big")
	local pos, gct = 14, nil
	if pk >= 128 then
		local n = 2 ^ (pk % 8 + 1)
		gct = pos
		pos += 3 * n
	end
	local k = math.min(1, maxSide / math.max(w, h))
	local fw, fh = math.max(1, math.floor(w * k)), math.max(1, math.floor(h * k))
	local canvas = bnew(w * h * 4)
	local frames = {}
	local delay, trans, disp = 0.1, nil, 0
	local function skipBlocks()
		while true do
			local n = string.byte(s, pos) or 0
			pos += 1
			if n == 0 then break end
			pos += n
		end
	end
	-- keep: how many frames to hold (at most two 1024 sheets), picked evenly over the whole GIF
	local total, seen = 0, 0
	if keep then
		keep = math.min(keep, 2 * (1024 // fw) * (1024 // fh))
		local p = pos
		local function skip()
			while true do
				local n = string.byte(s, p) or 0
				p += 1
				if n == 0 then break end
				p += n
			end
		end
		while p <= #s do
			local b = string.byte(s, p)
			p += 1
			if b == 0x21 then
				p += 1
				skip()
			elseif b == 0x2C then
				total += 1
				local f = string.byte(s, p + 8) or 0
				p += 9
				if f >= 128 then p += 3 * 2 ^ (f % 8 + 1) end
				p += 1
				skip()
			else
				break
			end
		end
	end
	while pos <= #s and #frames < maxFrames do
		local b = string.byte(s, pos)
		pos += 1
		if b == 0x21 then
			local label = string.byte(s, pos)
			pos += 1
			if label == 0xF9 then
				local f = string.byte(s, pos + 1)
				disp = math.floor(f / 4) % 8
				local d = u16(pos + 2) / 100
				delay = d < 0.02 and 0.1 or d
				trans = (f % 2 == 1) and string.byte(s, pos + 4) or nil
			end
			skipBlocks()
		elseif b == 0x2C then
			local x, y, iw, ih, f = u16(pos), u16(pos + 2), u16(pos + 4), u16(pos + 6), string.byte(s, pos + 8)
			pos += 9
			local ct = gct
			if f >= 128 then
				ct = pos
				pos += 3 * 2 ^ (f % 8 + 1)
			end
			local interlace = math.floor(f / 64) % 2 == 1
			local minSize = string.byte(s, pos)
			pos += 1
			local parts = {}
			while true do
				local n = string.byte(s, pos) or 0
				pos += 1
				if n == 0 then break end
				parts[#parts + 1] = s:sub(pos, pos + n - 1)
				pos += n
			end
			assert(ct and iw > 0 and ih > 0 and iw * ih <= 1600 * 1600, "bad GIF frame")
			local idx = bnew(iw * ih)
			local got = lzw(table.concat(parts), minSize, idx, iw * ih, yield)
			local save
			if disp == 3 then
				save = bnew(w * h * 4)
				bcopy(save, 0, canvas)
			end
			local rows = {}
			if interlace then
				for _, pass in ipairs({ { 0, 8 }, { 4, 8 }, { 2, 4 }, { 1, 2 } }) do
					for r = pass[1], ih - 1, pass[2] do rows[#rows + 1] = r end
				end
			end
			local pal = {}
			for row = 0, ih - 1 do
				if yield and row % 8 == 0 then yield() end
				local dy = y + (interlace and rows[row + 1] or row)
				if dy < h then
					for col = 0, iw - 1 do
						local at = row * iw + col
						if x + col < w and at < got then
							local v = bb(idx, at)
							if v ~= trans then
								local rgba = pal[v]
								if not rgba then
									local r, g, bl = string.byte(s, ct + v * 3, ct + v * 3 + 2)
									rgba = (r or 0) + (g or 0) * 256 + (bl or 0) * 65536 + 0xFF000000
									pal[v] = rgba
								end
								buffer.writeu32(canvas, (dy * w + x + col) * 4, rgba)
							end
						end
					end
				end
			end
			seen += 1
			if keep and total > keep and seen > 1 and (seen - 1) * keep // total == (seen - 2) * keep // total then
				frames[#frames].delay += delay
			else
				local small = bnew(fw * fh * 4)
				-- average 2x2 samples when shrinking, so edges do not sparkle
				local hx, hy = w / fw >= 1.5 and math.floor(w / fw / 2) or 0, h / fh >= 1.5 and math.floor(h / fh / 2) or 0
				local function mix(a, b) return bit32.rshift(bit32.band(a, 0xFEFEFEFE), 1) + bit32.rshift(bit32.band(b, 0xFEFEFEFE), 1) end
				for yy = 0, fh - 1 do
					if yield and yy % 8 == 0 then yield() end
					local sy = math.floor(yy * h / fh)
					local r0, r1 = sy * w, math.min(h - 1, sy + hy) * w
					for xx = 0, fw - 1 do
						local sx = math.floor(xx * w / fw)
						local px = buffer.readu32(canvas, (r0 + sx) * 4)
						if hx > 0 or hy > 0 then
							local sx2 = math.min(w - 1, sx + hx)
							px = mix(mix(px, buffer.readu32(canvas, (r0 + sx2) * 4)), mix(buffer.readu32(canvas, (r1 + sx) * 4), buffer.readu32(canvas, (r1 + sx2) * 4)))
						end
						buffer.writeu32(small, (yy * fw + xx) * 4, px)
					end
				end
				frames[#frames + 1] = { px = small, delay = delay }
			end
			if disp == 2 then
				for yy = y, math.min(y + ih, h) - 1 do
					if x < w then bfill(canvas, (yy * w + x) * 4, 0, math.min(iw, w - x) * 4) end
				end
			elseif disp == 3 and save then
				bcopy(canvas, 0, save)
			end
			delay, trans, disp = 0.1, nil, 0
			if yield then yield() end
		else
			break
		end
	end
	assert(#frames > 0, "no frames in this GIF")
	return { w = fw, h = fh, frames = frames }
end

local CRC = {}
for i = 0, 255 do
	local c = i
	for _ = 1, 8 do c = (c % 2 == 1) and bit32.bxor(0xEDB88320, bit32.rshift(c, 1)) or bit32.rshift(c, 1) end
	CRC[i] = c
end
local C1, C2, C3 = {}, {}, {}
for i = 0, 255 do
	C1[i] = bit32.bxor(bit32.rshift(CRC[i], 8), CRC[bit32.band(CRC[i], 255)])
	C2[i] = bit32.bxor(bit32.rshift(C1[i], 8), CRC[bit32.band(C1[i], 255)])
	C3[i] = bit32.bxor(bit32.rshift(C2[i], 8), CRC[bit32.band(C2[i], 255)])
end
local function be32(v)
	return string.char(bit32.extract(v, 24, 8), bit32.extract(v, 16, 8), bit32.extract(v, 8, 8), bit32.extract(v, 0, 8))
end
local function chunk(kind, data, yield)
	local d = kind .. data
	local db = buffer.fromstring(d)
	local c = 0xFFFFFFFF
	local n4 = #d - #d % 4
	for i = 0, n4 - 1, 4 do
		c = bit32.bxor(c, buffer.readu32(db, i))
		c = bit32.bxor(C3[bit32.band(c, 255)], C2[bit32.band(bit32.rshift(c, 8), 255)], C1[bit32.band(bit32.rshift(c, 16), 255)], CRC[bit32.rshift(c, 24)])
		if yield and i % 16384 == 0 then yield() end
	end
	for i = n4, #d - 1 do c = bit32.bxor(CRC[bit32.band(bit32.bxor(c, bb(db, i)), 255)], bit32.rshift(c, 8)) end
	return be32(#data) .. d .. be32(bit32.bxor(c, 0xFFFFFFFF))
end

-- RGBA buffer to PNG (stored deflate blocks). Uses a palette when 256 colours are enough
local function zpack(raw, rawLen, yield)
	local a, b = 1, 0
	for i = 0, rawLen - 1 do
		a += bb(raw, i)
		b += a
		if i % 4096 == 4095 then
			a %= 65521
			b %= 65521
			if yield then yield() end
		end
	end
	a %= 65521
	b %= 65521
	local parts = { "\120\1" }
	local at = 0
	while at < rawLen do
		local n = math.min(65535, rawLen - at)
		local last = (at + n == rawLen) and 1 or 0
		parts[#parts + 1] = string.char(last, n % 256, n // 256, (65535 - n) % 256, (65535 - n) // 256)
		parts[#parts + 1] = buffer.readstring(raw, at, n)
		at += n
	end
	parts[#parts + 1] = be32(b * 65536 + a)
	return table.concat(parts)
end

function G.png(px, w, h, yield)
	local map, plte, trns, n = {}, {}, {}, 0
	local len = h * (w + 1)
	local raw = bnew(len)
	local fits = true
	for y = 0, h - 1 do
		if yield and y % 16 == 0 then yield() end
		for x = 0, w - 1 do
			local v = buffer.readu32(px, (y * w + x) * 4)
			local k = map[v]
			if not k then
				if n == 256 then fits = false break end
				k = n
				map[v] = k
				n += 1
				plte[n] = string.char(v % 256, v // 256 % 256, v // 65536 % 256)
				trns[n] = string.char(v // 16777216 % 256)
			end
			bw(raw, y * (w + 1) + 1 + x, k)
		end
		if not fits then break end
	end
	local head, body = "\137PNG\r\n\26\10", nil
	if fits then
		body = chunk("IHDR", be32(w) .. be32(h) .. "\8\3\0\0\0") .. chunk("PLTE", table.concat(plte)) .. chunk("tRNS", table.concat(trns))
	else
		local row = w * 4
		len = h * (row + 1)
		raw = bnew(len)
		for y = 0, h - 1 do bcopy(raw, y * (row + 1) + 1, px, y * row, row) end
		body = chunk("IHDR", be32(w) .. be32(h) .. "\8\6\0\0\0")
	end
	return head .. body .. chunk("IDAT", zpack(raw, len, yield), yield) .. chunk("IEND", "")
end

-- frames packed into sheets of at most 1024 x 1024
function G.thin(g, max)
	if #g.frames <= max then return end
	local step, out = math.ceil(#g.frames / max), {}
	for i = 1, #g.frames, step do
		local f = g.frames[i]
		for j = i + 1, math.min(i + step - 1, #g.frames) do f.delay += g.frames[j].delay end
		out[#out + 1] = f
	end
	g.frames = out
end

function G.sheets(g, yield, side)
	local fw, fh = g.w, g.h
	local cols, rows = (side or 1024) // fw, (side or 1024) // fh
	local per = cols * rows
	local sheets = {}
	for first = 1, #g.frames, per do
		local n = math.min(per, #g.frames - first + 1)
		local c, r = math.min(cols, n), math.ceil(n / cols)
		local sw, sh = c * fw, r * fh
		local px = bnew(sw * sh * 4)
		for i = 0, n - 1 do
			local f = g.frames[first + i]
			local ox, oy = (i % cols) * fw, (i // cols) * fh
			for y = 0, fh - 1 do bcopy(px, ((oy + y) * sw + ox) * 4, f.px, y * fw * 4, fw * 4) end
			f.sheet, f.x, f.y = #sheets + 1, ox, oy
		end
		sheets[#sheets + 1] = { png = G.png(px, sw, sh, yield), w = sw, h = sh }
		if yield then yield() end
	end
	return sheets
end
U.gif = G
__rvT1_1.gifLib = G
local mark = os.clock()
function G.breathe()
	if os.clock() - mark > 0.005 then
		task.wait()
		mark = os.clock()
	end
end
function U.soundSearch(q, only)
	local hs = game:GetService("HttpService")
	local api = __rvT1_1.sources({ enc = function(x) return hs:UrlEncode(x) end,
		json = function(t) local ok, d = pcall(hs.JSONDecode, hs, t) return ok and d or nil end,
		fetch = function(u) local ok, b = pcall(__rvT1_1.TRfetch, u) if ok and type(b) == "string" then return 200, b end return 0 end })
	local lists, left = {}, 2
	local NAMES = { "MyInstants", "Tuna" }
	if only == "MyInstants" or only == "Tuna" then left = 1 end
	for i, fn in ipairs({ api.myinstants, api.tuna }) do
		if only == nil or only == "All" or only == NAMES[i] then task.spawn(function()
			local ok, items = pcall(fn, q)
			if ok and type(items) == "table" then lists[i] = items end
			left -= 1
		end) end
	end
	local t0 = os.clock()
	while left > 0 and os.clock() - t0 < 9 do task.wait(0.1) end
	local out = {}
	for ix = 1, 30 do
		for i = 1, 2 do
			local it = lists[i] and lists[i][ix]
			if it then it.from = NAMES[i] out[#out + 1] = it end
		end
	end
	if not lists[1] and not lists[2] then return nil, "Sound search failed" end
	return out
end
-- GIF for chat: Klipy search + inline animation
do
	local cache, busy = {}, false
	-- only these hosts load by themselves; any other link could be used to grab viewers' IPs
	function U.gifTrusted(link)
		local host = tostring(link):lower():match("^https://([%w%.%-]+)/")
		if not host then return false end
		for _, d in ipairs({ "klipy.com", "agentgif.com", "tenor.com", "myinstants.com", "voicemod.net", "giphy.com", "githubusercontent.com", "catbox.moe", "cdn.discordapp.com", "media.discordapp.net" }) do
			if host == d or host:sub(-#d - 1) == "." .. d then return true end
		end
		return false
	end
	local function metaPath(link)
		local key = 5381
		for i = 1, #link do key = (key * 33 + link:byte(i)) % 4294967296 end
		return string.format("RenVersal/gif/chat2_%08x", key)
	end
	-- a GIF that was opened before is ready at once: no download, no decoding
	local function fromDisk(link)
		local gca = getcustomasset or getsynasset
		if not (gca and isfile and readfile) then return nil end
		local ok, c = pcall(function()
			local base = metaPath(link)
			if not isfile(base .. ".json") then return nil end
			local m = HttpService:JSONDecode(readfile(base .. ".json"))
			if m.link ~= link then return nil end
			local assets = {}
			for k = 1, m.n do
				local p = base .. "_" .. k .. ".png"
				if not isfile(p) then return nil end
				assets[k] = gca(p)
			end
			return { assets = assets, frames = m.frames, w = m.w, h = m.h }
		end)
		return ok and c or nil
	end
	local quick = os.clock()
	local function hurry()
		if os.clock() - quick > 0.012 then
			task.wait()
			quick = os.clock()
		end
	end
	local function load(link, body)
		local gca = getcustomasset or getsynasset
		-- at most 2 sheets of 1024 (8 MB of texture) for one GIF
		local g = G.decode(body, 220, 600, hurry, 48)
		local sheets = G.sheets(g, hurry, 1024)
		if makefolder and isfolder then
			if not isfolder("RenVersal") then makefolder("RenVersal") end
			if not isfolder("RenVersal/gif") then makefolder("RenVersal/gif") end
		end
		local key = 5381
		for i = 1, #link do key = (key * 33 + link:byte(i)) % 4294967296 end
		local assets = {}
		for k, sh in ipairs(sheets) do
			local path = string.format("RenVersal/gif/chat2_%08x_%d.png", key, k)
			writefile(path, sh.png)
			assets[k] = gca(path)
			task.wait()
		end
		pcall(function()
			local frames = {}
			for i, f in ipairs(g.frames) do frames[i] = { sheet = f.sheet, x = f.x, y = f.y, delay = f.delay } end
			writefile(metaPath(link) .. ".json", HttpService:JSONEncode({ link = link, n = #assets, w = g.w, h = g.h, frames = frames }))
		end)
		return { assets = assets, frames = g.frames, w = g.w, h = g.h }
	end
	local function fit(box, w0, h0)
		local w = 220
		local h = w * h0 / w0
		if h > 240 then h, w = 240, 240 * w0 / h0 end
		box.Size, box.BackgroundTransparency, box.Text = UDim2.fromOffset(math.floor(w), math.floor(h)), 1, ""
	end
	-- show the first frame as a still picture while the rest is decoded
	local function firstFrame(box, link, body)
		local gca = getcustomasset or getsynasset
		local g = G.decode(body, 220, 1, hurry)
		local sh = G.sheets(g, hurry, 1024)[1]
		if makefolder and isfolder then
			if not isfolder("RenVersal") then makefolder("RenVersal") end
			if not isfolder("RenVersal/gif") then makefolder("RenVersal/gif") end
		end
		local path = metaPath(link) .. "_first.png"
		writefile(path, sh.png)
		if not box.Parent or box:FindFirstChild("rvFirst") then return end
		local im = Instance.new("ImageLabel")
		im.Name = "rvFirst"
		im.BackgroundTransparency = 1
		im.Size = UDim2.fromScale(1, 1)
		im.ScaleType = Enum.ScaleType.Fit
		im.ZIndex = (box.ZIndex or 1) + 1
		im.Image = gca(path)
		im.Parent = box
		if box:GetAttribute("rvFit") then fit(box, g.w, g.h) end
	end
	local function animate(box, c)
		local holder = Instance.new("Frame")
		holder.BackgroundTransparency = 1
		holder.AnchorPoint = Vector2.new(0.5, 0.5)
		holder.Position = UDim2.fromScale(0.5, 0.5)
		holder.Size = UDim2.fromScale(1, 1)
		holder.ZIndex = (box.ZIndex or 1) + 1
		local ar = Instance.new("UIAspectRatioConstraint")
		ar.AspectRatio = c.w / c.h
		ar.Parent = holder
		local layers = {}
		for i, a in ipairs(c.assets) do
			local im = Instance.new("ImageLabel")
			im.BackgroundTransparency = 1
			im.Size = UDim2.fromScale(1, 1)
			im.Image = a
			im.ImageRectSize = Vector2.new(c.w, c.h)
			im.ImageTransparency = 1
			im.ZIndex = holder.ZIndex
			im.Parent = holder
			layers[i] = im
		end
		holder.Parent = box
		local still = box:FindFirstChild("rvFirst")
		if still then still:Destroy() end
		if box:GetAttribute("rvFit") then
			fit(box, c.w, c.h)
			ar:Destroy()
		end
		-- picked by the clock, so a late frame never slows the whole GIF down
		local from, total = {}, 0
		for k, f in ipairs(c.frames) do from[k] = total total += f.delay end
		local i, last, shown, start = 1, nil, nil, os.clock()
		while holder.Parent do
			local t = (os.clock() - start) % total
			if from[i] > t then i = 1 end
			while i < #c.frames and from[i + 1] <= t do i += 1 end
			local f = c.frames[i]
			if f ~= last then
				if shown and shown ~= f.sheet then layers[shown].ImageTransparency = 1 end
				layers[f.sheet].ImageRectOffset = Vector2.new(f.x, f.y)
				layers[f.sheet].ImageTransparency = 0
				last, shown = f, f.sheet
			end
			task.wait()
		end
	end
	local function gifHash(link)
		local key = 5381
		for i = 1, #link do key = (key * 33 + link:byte(i)) % 4294967296 end
		return string.format("%08x", key)
	end
	function U.gifRaw(link) return "RenVersal/gif/raw_" .. gifHash(link) .. ".gif" end
	function U.gifThumbPath(thumb, png) return "RenVersal/klipy_" .. thumb:gsub("[^%w]", ""):sub(-40) .. (png and ".png" or ".jpg") end
	-- one small file at a time, so joining the game stays smooth
	function U.gifPrefetch()
		if not (writefile and isfile and makefolder) then return end
		pcall(makefolder, "RenVersal")
		pcall(makefolder, "RenVersal/gif")
		local function thumb(f)
			if not f.thumb or isfile(U.gifThumbPath(f.thumb)) or isfile(U.gifThumbPath(f.thumb, true)) then return end
			pcall(function()
				local data = __rvT1_1.TRfetch(f.thumb)
				local png = data and data:sub(1, 4) == "\137PNG"
				if data and (png or data:sub(1, 3) == "\255\216\255") then writefile(U.gifThumbPath(f.thumb, png), data) end
			end)
			task.wait(0.2)
		end
		local function full(link)
			if type(link) ~= "string" or not U.gifTrusted(link) or isfile(U.gifRaw(link)) then return end
			pcall(function()
				local body = __rvT1_1.TRfetch(link)
				if body and body:sub(1, 3) == "GIF" and #body <= 3e6 then writefile(U.gifRaw(link), body) end
			end)
			task.wait(0.4)
		end
		local list
		pcall(function() list = U.gifSearch("") end)
		if list and #list > 0 then
			U.gifHome, U.gifHomeAt = list, os.clock()
			for _, f in ipairs(list) do thumb(f) end
		end
		for _, f in ipairs(type(state.gifFav) == "table" and state.gifFav or {}) do thumb(f) full(f.link) end
		for i, f in ipairs(list or {}) do
			if i > 12 then break end
			full(f.link)
		end
	end
	task.delay(6, function() pcall(U.gifPrefetch) end)
	function U.gifShow(box, link, status)
		task.spawn(function()
			local ok = pcall(function()
				local c = cache[link]
				if not c then
					c = fromDisk(link)
					cache[link] = c
				end
				if not c then
					assert(writefile and (getcustomasset or getsynasset) and buffer, "executor cannot show GIF")
					local body
					pcall(function() if isfile(U.gifRaw(link)) then body = readfile(U.gifRaw(link)) end end)
					body = body or __rvT1_1.TRfetch(link)
					if body and body:sub(1, 1) == "<" then
						local direct = body:match("(https://media%d*%.tenor%.com/[%w_%-%./]+%.gif)")
						body = direct and __rvT1_1.TRfetch(direct) or nil
					end
					assert(body and body:sub(1, 3) == "GIF" and #body <= 6e6, "bad GIF")
					pcall(firstFrame, box, link, body)
					while busy and not cache[link] and box.Parent do task.wait(0.1) end
					if not box.Parent then return end
					c = cache[link]
					if not c then
						busy = true
						local good, res = pcall(load, link, body)
						busy = false
						assert(good, res)
						c, cache[link] = res, res
					end
				end
				if not box.Parent then return end
				if status then status.Text = "" end
				animate(box, c)
			end)
			if not ok and status and status.Parent then status.Text = "GIF failed, tap to copy the link" end
		end)
	end
	local K = { 241, 233, 157, 153, 66, 113, 40, 182, 210, 185, 165, 71, 69, 16, 242, 230, 157, 131, 126, 77, 86, 196, 237, 191, 151, 71, 38, 3, 212, 210, 130, 183, 104, 51, 62, 255, 197, 156, 146, 64, 62, 84, 171, 206, 187, 115, 117, 40, 10, 227, 238, 232, 53, 28, 122, 38, 253, 200, 129, 73, 79, 9, 31, 217 }
	function U.klipyApi(text, page)
		if not state.klipyId then
			state.klipyId = HttpService:GenerateGUID(false)
			if U.saveSoon then pcall(U.saveSoon) end
		end
		local args = "per_page=18&page=" .. (page or 1) .. "&customer_id=" .. HttpService:UrlEncode(state.klipyId)
		if text ~= "" then args = args .. "&q=" .. HttpService:UrlEncode(text) end
		local kind = text == "" and "trending" or "search"
		local proxy = tostring(CONFIG.KLIPY_PROXY or "")
		if proxy == "" then proxy = tostring(CONFIG.CHAT_URL or "") end
		if proxy ~= "" then return proxy:gsub("/+$", "") .. "/?klipy=" .. kind .. "&" .. args end
		local key = {}
		for i, v in ipairs(K) do key[i] = string.char(bit32.bxor(v, (i * 37 + 91) % 256)) end
		return "https://api.klipy.com/api/v1/" .. table.concat(key) .. "/gifs/" .. kind .. "?content_filter=high&format_filter=gif,jpg&" .. args
	end
	-- returns a list of { link, thumb } or nil, reason
	local function agentGifs(text)
		local q = tostring(text or "")
		local url = "https://agentgif.com/api/v1/" .. (#q >= 2 and ("search/?q=" .. HttpService:UrlEncode(q) .. "&page_size=12") or "gifs/?page_size=12")
		local out = {}
		pcall(function()
			local d = HttpService:JSONDecode(__rvT1_1.TRfetch(url))
			for _, it in ipairs(d.results or d) do
				local link = type(it) == "table" and it.gif_url
				if type(link) == "string" and #link <= 300 and link:find("^https://") and U.gifTrusted(link) then
					-- very large recordings are skipped, a phone cannot decode them
					if (tonumber(it.file_size_bytes) or 0) <= 3000000 then
						out[#out + 1] = { link = link, thumb = type(it.thumbnail_url) == "string" and it.thumbnail_url or nil }
					end
				end
			end
		end)
		return out
	end
	function U.gifSearch(text)
		local list, why, extra
		local done = 0
		task.spawn(function() pcall(function() list, why = U.klipy(text) end) done += 1 end)
		task.spawn(function() extra = #tostring(text or "") >= 2 and agentGifs(text) or {} done += 1 end)
		local t0 = os.clock()
		while done < 2 and os.clock() - t0 < 12 do task.wait(0.05) end
		local out, a, b = {}, list or {}, extra or {}
		for i = 1, math.max(#a, #b) do
			if a[i] then out[#out + 1] = a[i] end
			if i % 3 == 0 and b[i // 3] then out[#out + 1] = b[i // 3] end
		end
		if #a < 3 then for _, x in ipairs(b) do if not table.find(out, x) then out[#out + 1] = x end end end
		if #out == 0 and not list then return nil, why or "GIF search did not answer" end
		return out
	end
	function U.klipy(text, page)
		local api = U.klipyApi(text, page)
		local body = __rvT1_1.TRfetch(api)
		local ok, d = pcall(function() return HttpService:JSONDecode(body) end)
		if not (ok and type(d) == "table" and d.result ~= false) then return nil, "GIF search did not answer" end
		local items = d.data
		if type(items) == "table" and items.data then items = items.data end
		if type(items) ~= "table" then return nil, "GIF search did not answer" end
		local function pick(file, sizes, fmt)
			if type(file) ~= "table" then return nil end
			for _, k in ipairs(sizes) do
				local e = type(file[k]) == "table" and file[k][fmt]
				local link = type(e) == "table" and e.url or e
				if type(link) == "string" and #link <= 300 and link:find("^https://") then return link end
			end
		end
		local out = {}
		for _, it in ipairs(items) do
			local link = type(it) == "table" and pick(it.file, { "sm", "md", "xs" }, "gif")
			if link then out[#out + 1] = { link = link, thumb = pick(it.file, { "sm", "md", "xs" }, "jpg") } end
		end
		return out
	end
end
end)
				-- Link test: paste a raw link, see which step fails, and play it
				pcall(function()
					if not __rvCrash.creators[game:GetService("Players").LocalPlayer.UserId] then return end
					local lt = w:AddTab({ Name = "Link test", Icon = "link" })
					local s = lt:AddSection({ Title = "Raw link test", Icon = "link" })
					local url, lines, run = "", {}, 0
					s:AddLabel("GIF (Tenor page or file), RV video manifest, audio, image or webm. Every step is shown.", "muted")
					s:AddInput({ Name = "Link", Placeholder = "https://...", Callback = function(v) url = tostring(v or "") end })
					local out, card, media, view, status
					local function log(t)
						lines[#lines + 1] = t
						out:Set(table.concat(lines, "\n"))
						if status then status.Text = t end
					end
					local function stop()
						run += 1
						media, card, status = nil, nil, nil
						if view then view:Destroy() view = nil end
					end
					local function openViewer()
						view = tagged("ScreenGui")
						view.Name, view.ResetOnSpawn, view.DisplayOrder, view.IgnoreGuiInset = "rvLink", false, 1000, true
						view.Parent = (gethui and gethui()) or game:GetService("CoreGui")
						local box = C.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0.62, 0, 0.72, 0), BackgroundColor3 = Color3.fromRGB(14, 15, 20), Parent = view })
						C.corner(box, 26)
						C.new("UIStroke", { Color = Color3.fromRGB(45, 212, 191), Transparency = 0.5, Thickness = 1.2, Parent = box })
						card = C.new("Frame", { Position = UDim2.fromOffset(12, 12), Size = UDim2.new(1, -24, 1, -70), BackgroundColor3 = Color3.new(0, 0, 0), ClipsDescendants = true, Parent = box })
						C.corner(card, 18)
						status = C.new("TextLabel", { Position = UDim2.new(0, 16, 1, -50), Size = UDim2.new(1, -130, 0, 40), BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 12, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(230, 232, 240), Text = "Starting...", Parent = box })
						local x = C.new("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 1, -46), Size = UDim2.fromOffset(96, 34), BackgroundColor3 = Color3.fromRGB(36, 39, 50), Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Color3.new(1, 1, 1), Text = "Close", Parent = box })
						C.corner(x, 14)
						x.Activated:Connect(stop)
					end
					local function sniff(b)
						local h = b:sub(1, 12)
						if h:sub(1, 4) == "\137PNG" then return "image", "png" end
						if h:sub(1, 3) == "\255\216\255" then return "image", "jpg" end
						if h:sub(1, 3) == "GIF" then return "image", "gif" end
						if h:sub(1, 4) == "OggS" then return "audio", "ogg" end
						if h:sub(1, 4) == "RIFF" and h:sub(9, 12) == "WAVE" then return "audio", "wav" end
						if h:sub(1, 3) == "ID3" or (h:byte(1) == 255 and (h:byte(2) or 0) >= 224) then return "audio", "mp3" end
						if h:sub(1, 4) == "\26\69\223\163" then return "video", "webm" end
						if h:sub(5, 8) == "ftyp" then return "video", "mp4" end
						if h:match("^%s*{") then return "manifest", "json" end
						if h:match("^%s*<") then return "page", "html" end
						return "unknown", "bin"
					end
					local playGif, playFilm
					local function pageGif(html)
						local h = html:gsub("\\u002[Ff]", "/"):gsub("\\/", "/")
						return h:match('property="og:image"%s+content="(https://[^"]-%.gif)"')
							or h:match("(https://media%d*%.tenor%.com/[%w_%-%./]+%.gif)")
							or h:match('"(https://[^"%s]-%.gif)"')
					end
					local function hash(str)
						local v = 5381
						for i = 1, #str do v = (v * 33 + str:byte(i)) % 4294967296 end
						return string.format("%08x", v)
					end
					local function folder(path)
						if not (makefolder and isfolder) then return end
						local at = ""
						for part in path:gmatch("[^/]+") do
							at = at == "" and part or (at .. "/" .. part)
							if not isfolder(at) then makefolder(at) end
						end
					end
					-- frames live in sheets; one label per sheet stays loaded, so nothing flickers
					local function playSheets(assets, fw, fh, list, total, sound, my)
						local holder = C.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = card })
						C.new("UIAspectRatioConstraint", { AspectRatio = fw / fh, Parent = holder })
						local layers = {}
						for i, a in ipairs(assets) do
							layers[i] = C.new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = a, ImageRectSize = Vector2.new(fw, fh), ImageTransparency = 1, Parent = holder })
						end
						local t0 = os.clock()
						while my == run and holder.Parent and os.clock() - t0 < 8 do
							local ready = true
							for _, l in ipairs(layers) do if not l.IsLoaded then ready = false end end
							if ready then break end
							task.wait(0.1)
						end
						if my ~= run or not holder.Parent then return end
						for _, l in ipairs(layers) do if not l.IsLoaded then return log("4. Roblox did not load the frame images.") end end
						log(string.format("4. Playing %d frames, %.1f seconds, %dx%d.", #list, total, fw, fh))
						if sound then sound.Looped = true sound:Play() end
						local start, shown, i = os.clock(), nil, 1
						while my == run and holder.Parent do
							local t
							if sound and sound.IsPlaying and sound.TimeLength > 0 then t = sound.TimePosition % total
							else t = (os.clock() - start) % total end
							if list[i].from > t then i = 1 end
							while i < #list and list[i + 1].from <= t do i += 1 end
							local f = list[i]
							if f ~= shown then
								if shown and shown.sheet ~= f.sheet then layers[shown.sheet].ImageTransparency = 1 end
								layers[f.sheet].ImageRectOffset = Vector2.new(f.x, f.y)
								layers[f.sheet].ImageTransparency = 0
								shown = f
							end
							task.wait()
						end
					end
					function playGif(body, my)
						if not (U.gif and buffer) then return log("This executor cannot decode GIF (no buffer library).") end
						log("4. Decoding the GIF...")
						local gca = getcustomasset or getsynasset
						local ok, assets, list, total, fw, fh = pcall(function()
							local g = U.gif.decode(body, 280, 120, U.gif.breathe)
							local sheets = U.gif.sheets(g, U.gif.breathe)
							folder("RenVersal/gif")
							local key, a = hash(body), {}
							for k, sh in ipairs(sheets) do
								local path = "RenVersal/gif/" .. key .. "_" .. k .. ".png"
								writefile(path, sh.png)
								a[k] = gca(path)
							end
							local l, at = {}, 0
							for k, f in ipairs(g.frames) do
								l[k] = { sheet = f.sheet, x = f.x, y = f.y, from = at }
								at += f.delay
							end
							return a, l, at, g.w, g.h
						end)
						if my ~= run then return end
						if not ok then return log("GIF decode failed: " .. tostring(assets):sub(1, 140)) end
						return playSheets(assets, fw, fh, list, total, nil, my)
					end
					-- video made by rv_make_video.py: manifest.json + sheets + audio in one folder
					function playFilm(u, body, m, my)
						local gca = getcustomasset or getsynasset
						if not (writefile and gca) then return log("Your executor has no writefile or getcustomasset.") end
						local fw, fh, fps, frames, cols, rows = tonumber(m.w), tonumber(m.h), tonumber(m.fps), tonumber(m.frames), tonumber(m.cols), tonumber(m.rows)
						local good = fw and fh and fps and frames and cols and rows and type(m.sheets) == "table"
							and fw > 0 and fh > 0 and cols >= 1 and rows >= 1 and fw * cols <= 1024 and fh * rows <= 1024 and fps >= 1 and fps <= 30
							and frames >= 1 and frames <= 3600 and #m.sheets == math.ceil(frames / (cols * rows))
						if not good then return log("This manifest is damaged.") end
						local base = u:gsub("[?#].*$", ""):match("^(.*/)")
						local dir = "RenVersal/film/" .. hash(u .. body)
						folder(dir)
						local function fetch(name, magics)
							name = tostring(name)
							if not name:match("^[%w_%-]+%.%w+$") then return nil end
							local path = dir .. "/" .. name
							if not (isfile and isfile(path)) then
								local data = __rvT1_1.TRfetch(base .. name)
								if not data then return nil end
								local hit = false
								for _, mg in ipairs(magics) do if data:sub(1, #mg) == mg then hit = true end end
								if not hit then return nil end
								writefile(path, data)
							end
							return gca(path)
						end
						local assets = {}
						for k, name in ipairs(m.sheets) do
							log("Downloading sheet " .. k .. " of " .. #m.sheets)
							local a = fetch(name, { "\255\216\255", "\137PNG" })
							if my ~= run then return end
							if not a then return log("Could not download " .. tostring(name) .. ". Is the whole folder uploaded?") end
							assets[k] = a
						end
						local sound
						if type(m.audio) == "string" then
							local a = fetch(m.audio, { "OggS", "ID3" })
							if my ~= run then return end
							if a then sound = C.new("Sound", { SoundId = a, Volume = 0.7, Parent = card }) else log("Audio is missing, playing silently.") end
						end
						local per, list = cols * rows, {}
						for k = 0, frames - 1 do
							list[k + 1] = { sheet = k // per + 1, x = (k % cols) * fw, y = (k % per) // cols * fh, from = k / fps }
						end
						return playSheets(assets, fw, fh, list, frames / fps, sound, my)
					end
					local function test()
						stop()
						local my = run
						table.clear(lines)
						out:Set("")
						local u = url:match("^%s*(.-)%s*$")
						if not u:find("^https?://") then return log("Paste a link that starts with http.") end
						local srv = tostring(CONFIG.VIDEO_SERVER or ""):gsub("/+$", "")
						if u:find("youtube%.com/") or u:find("youtu%.be/") then
							if srv == "" then return log("A YouTube page is not a file. Set CONFIG.VIDEO_SERVER (rv_video_server.py with RV_YOUTUBE=1).") end
							log("YouTube link, asking your server...")
							local body = __rvT1_1.TRfetch(srv .. "/convert?key=" .. HttpService:UrlEncode(tostring(CONFIG.VIDEO_KEY or "")) .. "&url=" .. HttpService:UrlEncode(u))
							local ok, d = pcall(function() return HttpService:JSONDecode(body) end)
							if my ~= run then return end
							if not (ok and type(d) == "table" and d.manifest) then return log("Server could not convert it.") end
							log("Converted. Opening the player.")
							if U.filmOpen then U.filmOpen(d.manifest) end
							return
						end
						openViewer()
						my = run
						log("1. Downloading...")
						local body = __rvT1_1.TRfetch(u)
						if my ~= run then return end
						if not body then return log("Download failed. The link is dead, private or blocked.") end
						local kind, ext = sniff(body)
						log(string.format("2. Got %.0f KB, type %s", #body / 1024, ext))
						if kind == "page" then
							local direct = pageGif(body)
							if direct then
								log("Web page with a GIF, downloading the GIF...")
								u = direct
								body = __rvT1_1.TRfetch(u)
								if my ~= run then return end
								if not body then return log("Could not download the GIF from that page.") end
								kind, ext = sniff(body)
								log(string.format("2. Got %.0f KB, type %s", #body / 1024, ext))
							end
						end
						if kind == "page" then return log("This is a web page, not a raw file. Copy the raw link.") end
						if kind == "unknown" then return log("Unknown file type.") end
						if kind == "manifest" then
							local okJ, man = pcall(function() return HttpService:JSONDecode(body) end)
							if okJ and type(man) == "table" and man.rv == 2 then return playFilm(u, body, man, my) end
							stop() if U.filmOpen then U.filmOpen(u) end
							return
						end
						local gca = getcustomasset or getsynasset
						if not (writefile and gca) then return log("Your executor has no writefile or getcustomasset.") end
						local okA, asset = pcall(function()
							if makefolder and isfolder and not isfolder("RenVersal") then makefolder("RenVersal") end
							local path = "RenVersal/linktest_" .. os.time() .. "." .. ext
							writefile(path, body)
							return gca(path)
						end)
						if not okA then return log("3. Saving failed: " .. tostring(asset):sub(1, 120)) end
						log("3. Saved and registered.")
						if ext == "gif" then return playGif(body, my) end
						local okM, err = pcall(function()
							if kind == "image" then
								media = C.new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, Image = asset, Parent = card })
							elseif kind == "audio" then
								media = C.new("Sound", { SoundId = asset, Volume = 0.7, Parent = card })
							else
								media = C.new("VideoFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Video = asset, Volume = 0.7, Looped = false, Parent = card })
							end
						end)
						if not okM then return log("4. Roblox refused it: " .. tostring(err):sub(1, 120)) end
						local m, t0 = media, os.clock()
						while m.Parent and not m.IsLoaded and os.clock() - t0 < 8 do task.wait(0.2) end
						if my ~= run or not m.Parent then return end
						if not m.IsLoaded then
							log("4. Roblox did not load it after 8 seconds.")
							if ext == "mp4" then log("Local mp4 usually fails. Try a .webm file, or use the converter server.") end
							return
						end
						if kind == "image" then return log("4. Loaded.") end
						m:Play()
						log(string.format("4. Playing, %.1f seconds long.", m.TimeLength))
						task.wait(2)
						if my ~= run or not m.Parent then return end
						local size = kind == "video" and m.Resolution or nil
						local detail = size and string.format(", size %dx%d", size.X, size.Y) or ""
						if m.TimePosition <= 0 then
							log("5. Loaded but the time is not moving: this executor cannot decode this " .. ext .. detail)
						else
							log(string.format("5. OK, at %.1f s%s", m.TimePosition, detail))
						end
					end
					s:AddButtons({
						{ Name = "Test and play", Icon = "play", Callback = function()
							task.spawn(function()
								local ok, err = pcall(test)
								if not ok then log("Error: " .. tostring(err):sub(1, 180)) end
							end)
						end },
						{ Name = "Stop", Icon = "x", Callback = stop },
					})
					out = s:AddLabel("", "text")

				end)
				-- Server Finder: RV's server scanner (all servers, location check, low ping) inside the hub's Server tab
				pcall(function()
					local srv = hubTab("Server")
					if not (srv and U.hopScan and U.hs) then return end
					local sec = srv:AddSection({ Title = "Server Finder", Icon = "search" })
					sec.frame.LayoutOrder = -2
					local country = "?"
					pcall(function() country = game:GetService("LocalizationService"):GetCountryRegionForPlayerAsync(lp) end)
					local StatsS = game:GetService("Stats")
					local infoL = sec:AddLabel("", "muted")
					local statusL = sec:AddLabel("Pick your options and press Scan.", "text")
					local function pingNow()
						local v
						pcall(function() v = math.floor(StatsS.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5) end)
						return v
					end
					local function upInfo()
						local p = pingNow()
						infoL:Set("You: " .. tostring(country) .. "   |   " .. #game:GetService("Players"):GetPlayers() .. "/" .. game:GetService("Players").MaxPlayers .. " players   |   ping " .. (p and (p .. " ms") or "-"))
					end
					upInfo()
					sec:AddToggle({ Name = "Low ping only", Description = "Skips servers that are far away from you", Default = state.hopLow == true, Callback = function(v) state.hopLow = v and true or false if U.saveSoon then pcall(U.saveSoon) end end })
					local REG = U.REG or { "Auto (best ping)" }
					sec:AddDropdown({ Name = "Region", Options = REG, Default = REG[state.hopRegion or 1] or REG[1], Callback = function(v)
						for i, n in ipairs(REG) do if n == v then state.hopRegion = i end end
						if U.saveSoon then pcall(U.saveSoon) end
					end })
					sec:AddDropdown({ Name = "Server size", Options = { "Any size", "Small servers only" }, Default = state.hopMode == 2 and "Small servers only" or "Any size", Callback = function(v)
						state.hopMode = v == "Small servers only" and 2 or 1
						if U.saveSoon then pcall(U.saveSoon) end
					end })
					sec:AddSlider({ Name = "Max players (small servers)", Min = 1, Max = 60, Step = 1, Default = tonumber(state.hopMax) or 10, Callback = function(v)
						state.hopMax = tostring(math.floor(v + 0.5))
						if U.saveSoon then pcall(U.saveSoon) end
					end })
					sec:AddButtons({
						{ Name = "Scan", Icon = "search", Callback = function() upInfo() U.hopScan(false) end },
						{ Name = "Next 5", Icon = "refresh-cw", Callback = function() upInfo() U.hopScan(true) end },
						{ Name = "Stop", Icon = "x", Callback = function() U.hopStop() end },
					})
					local box = sec:AddCustom(10)
					C.new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = box })
					local function place(e)
						local g = e.geo
						if not g then return "Location not readable" end
						local p = {}
						if g.city and g.city ~= "" then p[#p + 1] = g.city end
						if g.regionName and g.regionName ~= "" and g.regionName ~= g.city then p[#p + 1] = g.regionName end
						if g.country and g.country ~= "" then p[#p + 1] = g.country end
						return table.concat(p, ", ")
					end
					local function render()
						if w and w._dead then return end
						for _, c in ipairs(box:GetChildren()) do
							if c:IsA("Frame") then c:Destroy() end
						end
						local items = U.hs.list or {}
						box.Size = UDim2.new(1, 0, 0, #items * 64)
						for i, e in ipairs(items) do
							local sv = e.sv
							local png = sv.ping and math.floor(sv.ping + 0.5)
							local key = (png and png <= 90) and "good" or ((png and png <= 160) and "warn" or "bad")
							local row = C.new("Frame", { Size = UDim2.new(1, 0, 0, 58), LayoutOrder = i, BackgroundTransparency = 0, ClipsDescendants = true, Parent = box })
							C.corner(row, 10)
							C.bind(row, "BackgroundColor3", "surface2")
							C.hair(row)
							local bar = C.new("Frame", { Size = UDim2.new(0, 3, 1, 0), BorderSizePixel = 0, Parent = row })
							C.bind(bar, "BackgroundColor3", key)
							C.label(row, "#" .. i .. "  " .. place(e), 12, "text", { Position = UDim2.fromOffset(14, 7), Size = UDim2.new(1, -100, 0, 18), Font = Enum.Font.GothamMedium, TextTruncate = Enum.TextTruncate.AtEnd })
							local parts = { sv.playing .. "/" .. sv.maxPlayers .. " players" }
							if png then parts[#parts + 1] = png .. " ms" end
							if sv.fps then parts[#parts + 1] = math.floor(sv.fps + 0.5) .. " fps" end
							if e.km then parts[#parts + 1] = math.floor(e.km + 0.5) .. " km" end
							local rg = e.reg and U.REG and U.REG[e.reg]
							if rg then parts[#parts + 1] = rg end
							C.label(row, table.concat(parts, "  -  "), 11, "muted", { Position = UDim2.fromOffset(14, 30), Size = UDim2.new(1, -100, 0, 16), TextTruncate = Enum.TextTruncate.AtEnd })
							local jb = C.new("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(66, 30), Text = "Join", Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = false, Parent = row })
							C.corner(jb, 9)
							C.bind(jb, "BackgroundColor3", "surface3")
							C.bind(jb, "TextColor3", "text")
							jb.MouseButton1Click:Connect(function() U.hopJoin(e) end)
						end
					end
					local old = U.hsUpd
					U.hsUpd = function()
						if old then pcall(old) end
						pcall(render)
					end
					render()
					task.spawn(function()
						local last
						while not (w and w._dead) do
							local s = U.hs.status
							if s and s ~= last then last = s statusL:Set(s) end
							upInfo()
							task.wait(1)
						end
					end)
				end)
				-- no white selection box when tapping buttons
				pcall(function()
					local GS = game:GetService("GuiService")
					local was = GS.AutoSelectGuiEnabled
					GS.AutoSelectGuiEnabled = false
					w.maid:Add(function() pcall(function() GS.AutoSelectGuiEnabled = was end) end)
					local function calm(d) if d:IsA("GuiButton") then d.Selectable = false end end
					for _, d in ipairs(w.gui:GetDescendants()) do calm(d) end
					w.maid:Add(w.gui.DescendantAdded:Connect(calm))
				end)
			end,
		})
	end)
	if not ok or not win then
		for _, u in ipairs(undo) do
			pcall(function()
				u[1].Parent, u[1].Position, u[1].Size, u[1].Visible = u[2], u[3], u[4], u[5]
			end)
		end
		pcall(function() if win then win:Destroy() end end)
		warn("[RenVersal] Chiaro shell failed, using the classic UI: " .. tostring(err))
		return
	end

	-- RV search: the Chiaro spotlight also lists RV's own tab contents (prefix first, then contains)
	local function indexRV()
		local seen = {}
		for _, e in ipairs(win.index) do seen[e.tab.name .. "/" .. e.name] = true end
		for name, tab in pairs(rvTabs) do
			local n = 0
			for _, d in ipairs(tab.page:GetDescendants()) do
				if (d:IsA("TextLabel") or d:IsA("TextButton")) and #d.Text >= 3 and #d.Text <= 42 and d.Text:find("%a") and not d.Text:find("[{<]") then
					local key = name .. "/" .. d.Text
					if not seen[key] then
						seen[key] = true
						n = n + 1
						win.index[#win.index + 1] = { name = d.Text, tab = tab, section = "", row = nil }
						if n >= 220 then break end
					end
				end
			end
		end
	end
	task.delay(3, function() if not win._dead then pcall(indexRV) end end)
	task.delay(20, function() if not win._dead then pcall(indexRV) end end)

	-- hooks the old UI code calls ------------------------------------------------
	local function openTab(name)
		local t = rvTabs[name]
		if t then
			t:Select()
			win:Open()
		end
	end
	T.setSub = function(nm) openTab(T.NAV_LABEL and T.NAV_LABEL[nm] or nm) end
	T.velaTab = function(i)
		local nm = ({ "Effects", "General", "Tools" })[i]
		if i == 4 then nm = T.crName end
		if nm then openTab(nm) end
	end
	T.velaOpen = function(open)
		if open then win:Open() else win:Minimize() end
	end

	-- old chrome stays alive (popups hang on it) but invisible
	local function capsule(f)
		if not f then return end
		pcall(function()
			f.BackgroundColor3, f.BackgroundTransparency = C.theme.surface2, 0.04
			for _, ch in ipairs(f:GetChildren()) do
				if ch:IsA("UIStroke") then ch.Color, ch.Transparency = Color3.new(1, 1, 1), 0.88 end
			end
			for _, d in ipairs(f:GetDescendants()) do
				if d:IsA("TextLabel") or d:IsA("TextButton") then d.Font = Enum.Font.RobotoMono end
			end
		end)
	end
	-- RV's own fps/ping/clock/weather capsules are parked out of sight (their loops keep running);
	-- their text is shown inside Chiaro's HUD capsule instead
	local sink = Instance.new("Frame")
	sink.BackgroundTransparency, sink.Visible, sink.Size, sink.Parent = 1, false, UDim2.new(), win.gui
	local TextSvc = game:GetService("TextService")
	local hudUp, floats = false, {}
	local function liveTexts(root)
		local out = {}
		if not root then return out end
		for _, d in ipairs(root:GetDescendants()) do
			if d:IsA("TextLabel") and d.Text ~= "" and d.Text ~= "--" then out[#out + 1] = d.Text end
		end
		return out
	end
	local function upgradeHud()
		__rvT1_1.hudCustom = function() return state.hudCX end
		__rvT1_1.hudReset = function() state.hudCX = nil if U.saveSoon then pcall(U.saveSoon) end end
		if hubUI then hubUI.onHudMoved = function(cx) local V = win:_viewport() state.hudCX = cx / math.max(1, V.X) if U.saveSoon then pcall(U.saveSoon) end end end
		local ui = hubUI
		local f = ui and ui.hudFloat
		if not f or hudUp then return end
		hudUp = true
		if ui.hudFps then ui.hudFps.Visible = false end
		if ui.hudPing then ui.hudPing.Visible = false end
		local mix = C.label(f.frame, "", 12, "text", { Position = UDim2.fromOffset(12, 0), Size = UDim2.fromOffset(200, 28), Font = Enum.Font.RobotoMono })
		mix.RichText = true
		mix.TextXAlignment = Enum.TextXAlignment.Left
		T.hudMix, T.hudW = mix, 0
		-- RV icon sits at the left end of the capsule
		mix.Position, mix.Size = UDim2.fromOffset(44, 0), UDim2.fromOffset(200, 34)
		if C.logo then
			local lg = C.logo(f.frame, 28)
			lg.AnchorPoint, lg.Position = Vector2.new(0, 0.5), UDim2.new(0, 4, 0.5, 0)
		end
		f:SetSize(Vector2.new(180, 34))
		do
			local wx = Instance.new("Frame")
			wx.BackgroundTransparency, wx.AnchorPoint, wx.Position, wx.Size, wx.Visible = 1, Vector2.new(1, 0.5), UDim2.new(1, -9, 0.5, 0), UDim2.fromOffset(22, 22), false
			wx.Parent = f.frame
			T.hudWx = wx
		end
		-- tiny hint for new users, one day only
		pcall(function()
			if not state.hintT0 then state.hintT0 = os.time() if U.saveSoon then pcall(U.saveSoon) end end
			if os.time() - state.hintT0 < 86400 then
				f.frame.ClipsDescendants = false
				local hint = C.label(f.frame, "click to open ui", 10, "muted", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, 4), Size = UDim2.fromOffset(120, 14), TextXAlignment = Enum.TextXAlignment.Center, NoTr = true })
				win.StateChanged:Connect(function(st) hint.Visible = (st ~= "open") end)
				hint.Visible = win.state ~= "open"
			end
		end)
		f:Show(true)
	end
	local function syncMinis()
		local api = U.miniApi
		if not api then return end
		for id, m in pairs(api.minis) do
			pcall(function() if m.f.Parent ~= sink then m.f.Parent = sink end end)
			local a = api.act[id]
			local fl = floats[id]
			if a and not fl then
				local h = api.hk(id)
				local n = 0
				for _ in pairs(floats) do n = n + 1 end
				local key = api.key(a)
				local txt = key and (a.label .. "  " .. (U.keyShow and U.keyShow(key) or key)) or a.label
				local w = TextSvc:GetTextSize(txt, 12, Enum.Font.RobotoMono, Vector2.new(400, 28)).X + 30
				local f = win:AddFloating({ Size = Vector2.new(w, 28), Default = function() return h.x or 14, h.y or (150 + n * 34) end })
				C.corner(f.frame, 14)
				C.bind(f.frame, "BackgroundColor3", "surface")
				local ring = Instance.new("UIStroke")
				ring.Thickness, ring.Parent = 1, f.frame
				__rvT1_1.spinStroke(ring)
				local dot = Instance.new("Frame")
				dot.Position, dot.Size, dot.Visible, dot.Parent = UDim2.new(0, 11, 0.5, -3), UDim2.fromOffset(6, 6), false, f.frame
				C.corner(dot, 6)
				local lbl = C.label(f.frame, txt, 12, "text", { Position = UDim2.fromOffset(14, 0), Size = UDim2.fromOffset(w - 22, 28), Font = Enum.Font.RobotoMono })
				f.onTap = function() api.run(a) end
				fl = { f = f, dot = dot, lbl = lbl, a = a, lx = f.x, ly = f.y }
				floats[id] = fl
			end
		end
		for id, fl in pairs(floats) do
			local live = api.minis[id] ~= nil
			fl.f.frame.Visible = live
			if live then
				local a = fl.a
				local good, dim = C.theme.good or Color3.fromRGB(91, 224, 138), C.theme.dim or Color3.fromRGB(120, 120, 128)
				local on = a.get and a.get() or false
				fl.dot.BackgroundColor3 = (not a.get) and (C.theme.muted or dim) or (on and good or dim)
				if fl.lbl then fl.lbl.TextTransparency = (a.get and not on) and 0.5 or 0 end
				if fl.f.x ~= fl.lx or fl.f.y ~= fl.ly then
					fl.lx, fl.ly = fl.f.x, fl.f.y
					local h = api.hk(id)
					h.x, h.y = fl.f.x, fl.f.y
					api.save()
				end
			end
		end
	end
	local hudCache, hudCacheT = {}, 0
	T.hudMirror = function()
		local mix = T.hudMix
		if not mix then return end
		local orb, hf = win.orb, hubUI and hubUI.hudFloat
		if orb and hf and hf.frame.Visible and orb.frame.Visible then orb.frame.Visible = false end
		if __rvT1_1.hudMusic then T.wasMusic = true return end
		if T.wasMusic then T.wasMusic = false mix.Text, T.hudTot = "", -1 end
		local now = os.clock()
		if now - hudCacheT > 1 then
			hudCacheT = now
			hudCache = {}
			pcall(function()
				local box, wx, W = U.wxBox, T.hudWx, U.wx
				if not wx then return end
				local on = false
				local sig = on and (tostring(W.code) .. tostring(W.isDay)) or "off"
				if sig ~= T.hudWxSig then
					T.hudWxSig = sig
					for _, c in ipairs(wx:GetChildren()) do c:Destroy() end
					wx.Visible = on and true or false
					if on then for _, c in ipairs(box:GetChildren()) do if c:IsA("GuiObject") then c:Clone().Parent = wx end end end
					mix.Text = ""
				end
			end)
			for _, root in ipairs({ T.hud, T.day }) do
				if root then
					for _, d in ipairs(root:GetDescendants()) do
						if d:IsA("TextLabel") then hudCache[#hudCache + 1] = d end
					end
				end
			end
		end
		local parts = {}
		for _, l in ipairs(hudCache) do
			local tx = l.Text
			if l.Parent and tx ~= "" and tx ~= "--" then parts[#parts + 1] = tx end
		end
		local rich = (table.concat(parts, "   "):gsub("%s+$", ""))
		if rich ~= mix.Text then mix.Text = rich end
		local w = math.ceil(TextSvc:GetTextSize((rich:gsub("<[^>]+>", "")), mix.TextSize, mix.Font, Vector2.new(2000, 100)).X) + 4
		local wxv = (T.hudWx and T.hudWx.Visible) and true or false
		local total = 44 + w + 10 + (wxv and 24 or 0)
		__rvT1_1.hudSize = total
		if math.abs(total - (T.hudTot or 0)) > 3 or wxv ~= T.hudWxv then
			local f = hubUI.hudFloat
			local first = (T.hudTot or 0) == 0
			local cx = f.x + f.frame.AbsoluteSize.X / 2
			local k = f.k or 1
			T.hudW, T.hudTot, T.hudWxv = w, total, wxv
			mix.Size = UDim2.fromOffset(w, 34)
			if T.hudWx then
				T.hudWx.AnchorPoint = Vector2.new(0, 0.5)
				T.hudWx.Position = UDim2.new(0, 44 + w + 6, 0.5, 0)
			end
			f:SetSize(Vector2.new(total, 34))
			local V = win:_viewport()
			if not state.hudShift then state.hudShift, state.hudCX = true, nil end
			local left = V.X * (state.hudCX or 0.5) - total * k / 2
			f:SetPos(math.clamp(left, 4, math.max(4, V.X - total * k - 4)), f.y)
		end
	end
	-- the capsule text follows RV's counters every frame
	do
		local hc = game:GetService("RunService").RenderStepped:Connect(function() pcall(T.hudMirror) end)
		win.Destroyed:Connect(function() pcall(function() hc:Disconnect() end) end)
	end
	T.chiaroHud = function()
		for _, o in ipairs({ T.hud, T.day }) do
			if o and o.Parent ~= sink then o.Parent = sink end
		end
		upgradeHud()
		T.hudMirror()
		syncMinis()
	end
	local chrome = { T.header, T.body, T.destroyBtn, T.bgImg, T.bgShine, T.shadow, T.openBtn }
	local lastOpen, lastAct, tick = nil, nil, 0
	task.spawn(function()
		while not win._dead do
			tick = tick + 1
			for _, o in ipairs(chrome) do
				pcall(function() if o.Visible then o.Visible = false end end)
			end
			pcall(function()
				T.panel.BackgroundTransparency = 1
				T.panelStroke.Enabled = false
				T.panelGrad.Enabled = false
				T.panel.ClipsDescendants = false
				for _, ch in ipairs(T.holder:GetChildren()) do
					if ch ~= T.panel and ch:IsA("GuiObject") and ch.Visible then ch.Visible = false end
				end
			end)
			local isOpen = win.state == "open"
			-- server info sits bottom-right inside the window
			pcall(function()
				local rb, root = T.regionBtn, win.bar.Parent
				if rb and root then
					if rb.Parent ~= root then
						rb.Parent, rb.AnchorPoint, rb.Position = root, Vector2.new(1, 1), UDim2.new(1, -34, 1, -6)
						rb.Size, rb.ZIndex, rb.Font, rb.TextSize = UDim2.fromOffset(320, 16), 50, Enum.Font.RobotoMono, 11
						rb.TextColor3 = C.theme.muted
					end
					rb.Visible = isOpen
				end
			end)
			pcall(T.chiaroHud)
			pcall(paintCreatorTab)
			pcall(pollDash)
			local pc = T.getCreator()
			if pc and T.crHost and pc.Parent ~= T.crHost then
				pc.Parent, pc.Position, pc.Size, pc.Visible = T.crHost, UDim2.fromOffset(0, 0), UDim2.fromScale(1, 1), true
				lastAct = nil
			end
			local act = win.activeTab
			if act ~= lastAct then
				lastAct = act
				-- the creator list is only filled when its tab is shown
				if T.crTab and act == T.crTab and pc then pcall(T.renderCreator) end
			end
			if selCatalog then pcall(selCatalog) end
			T.holder.Visible = isOpen
			if isOpen ~= lastOpen then
				lastOpen = isOpen
				pcall(U.cursorFree, "main", isOpen)
			end
			task.wait(0.15)
		end
	end)
	win:Minimize()
	local oldClean = U.cleanup
	U.cleanup = function(...)
		pcall(function() win:Destroy() end)
		if oldClean then return oldClean(...) end
	end
	T.vela = win
end
function __rvT1_1.ownTouch(gui, input)
	if input.UserInputType ~= Enum.UserInputType.Touch then return true end
	if input.UserInputState ~= Enum.UserInputState.Begin then return false end
	local ok, res = pcall(function()
		local p, sz, x, y = gui.AbsolutePosition, gui.AbsoluteSize, input.Position.X, input.Position.Y
		local ins = game:GetService("GuiService"):GetGuiInset()
		if x < p.X - 4 or x > p.X + sz.X + 4 then return false end
		return (y >= p.Y - 4 and y <= p.Y + sz.Y + 4) or (y + ins.Y >= p.Y - 4 and y + ins.Y <= p.Y + sz.Y + 4)
	end)
	if not ok then return true end
	return res
end
function __rvT1_1.usagePage(c)
	local mk, lab, corner, nextOrd = c.mk, c.lab, c.corner, c.nextOrd
	local all = c.all
	local function fmt(sec)
		if sec >= 3600 then return string.format("%dh %02dm", sec // 3600, sec % 3600 // 60) end
		if sec >= 60 then return string.format("%dm %02ds", sec // 60, sec % 60) end
		return sec .. "s"
	end
	local sw = mk("TextButton", { Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = c.SURF2, Text = all and "Showing: all users, all time  (tap for this device)" or "Showing: this device  (tap for all users)", Font = c.FONTK, TextSize = 11, TextColor3 = c.TXT, AutoButtonColor = false, LayoutOrder = nextOrd() }, c.list)
	corner(sw, 9)
	sw.MouseButton1Click:Connect(function() c.toggle() end)
	local function paint(sum)
		local rows, top, total = {}, 0, 0
		for name, sec in pairs(sum) do
			sec = math.floor(tonumber(sec) or 0)
			if sec > 0 then
				rows[#rows + 1] = { n = tostring(name), s = sec }
				top, total = math.max(top, sec), total + sec
			end
		end
		table.sort(rows, function(a, b) return a.s > b.s end)
		if #rows == 0 then lab(c.list, "No tab time recorded yet.", 12, c.FONT, c.DIM, nil, UDim2.new(1, 0, 0, 24)).LayoutOrder = nextOrd() return end
		for i, r in ipairs(rows) do
			local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = c.SURF, LayoutOrder = nextOrd() }, c.list)
			corner(f, 10)
			lab(f, i .. ".  " .. r.n, 12, c.FONTK, c.TXT, UDim2.fromOffset(12, 6), UDim2.new(0.6, 0, 0, 18))
			lab(f, fmt(r.s) .. "   " .. math.floor(r.s / total * 100 + 0.5) .. "%", 11, c.FONT, c.DIM, UDim2.new(0.45, 0, 0, 6), UDim2.new(0.55, -12, 0, 18), Enum.TextXAlignment.Right)
			local bar = mk("Frame", { Position = UDim2.fromOffset(12, 30), Size = UDim2.new(1, -24, 0, 5), BackgroundColor3 = c.SURF2, BorderSizePixel = 0 }, f)
			corner(bar, 3)
			local fill = mk("Frame", { Size = UDim2.fromScale(math.max(0.02, r.s / top), 1), BackgroundColor3 = i == 1 and Color3.fromRGB(255, 205, 60) or Color3.fromRGB(235, 236, 240), BorderSizePixel = 0 }, bar)
			corner(fill, 3)
		end
	end
	if not all then paint(c.mine) return end
	local ld = lab(c.list, "Loading...", 12, c.FONT, c.DIM, nil, UDim2.new(1, 0, 0, 24))
	ld.LayoutOrder = nextOrd()
	task.spawn(function()
		local d, ok = U.usageAll()
		if not c.live() or not ld.Parent then return end
		if not ok or type(d) ~= "table" then ld.Text = "Could not read the totals." return end
		ld:Destroy()
		local sum = {}
		local people = 0
		for _, tabs in pairs(d) do
			if type(tabs) == "table" then
				people += 1
				for name, sec in pairs(tabs) do sum[name] = (sum[name] or 0) + (tonumber(sec) or 0) end
			end
		end
		lab(c.list, "History of " .. people .. " users", 11, c.FONT, c.DIM, nil, UDim2.new(1, 0, 0, 18)).LayoutOrder = nextOrd()
		paint(sum)
	end)
end

function __rvT1_1.membersPage(c)
	local mk, lab, corner, nextOrd = c.mk, c.lab, c.corner, c.nextOrd
	local me = game:GetService("Players").LocalPlayer
	local function ago(ms)
		local s = math.max(0, math.floor(ms / 1000))
		if s < 3600 then return math.max(1, math.floor(s / 60)) .. " min ago" end
		if s < 86400 then return math.floor(s / 3600) .. " h ago" end
		return math.floor(s / 86400) .. " d ago"
	end
	local function paint(rows)
		local on = 0
		for _, r in ipairs(rows) do if r.online then on += 1 end end
		local head = lab(c.list, "PREMIUM MEMBERS: " .. #rows .. "   \u{2022}   " .. on .. " online", 12, c.FONTK, c.TXT, nil, UDim2.new(1, 0, 0, 22))
		head.LayoutOrder = nextOrd()
		for _, r in ipairs(rows) do
			local s = U.tierStyle[r.tier]
			local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 56), BackgroundColor3 = c.SURF, LayoutOrder = nextOrd() }, c.list)
			corner(f, 10)
			mk("UIStroke", { Color = s.edge, Transparency = r.tier == "Creator" and 0.35 or 0.6, Thickness = 1 }, f)
			local av = mk("ImageLabel", { Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(40, 40), BackgroundColor3 = c.SURF2, BorderSizePixel = 0, Image = "rbxthumb://type=AvatarHeadShot&id=" .. r.uid .. "&w=150&h=150" }, f)
			corner(av, 20)
			local dot = mk("Frame", { Position = UDim2.fromOffset(36, 36), Size = UDim2.fromOffset(12, 12), BackgroundColor3 = r.online and Color3.fromRGB(62, 224, 122) or Color3.fromRGB(110, 114, 124), BorderSizePixel = 0 }, f)
			corner(dot, 6)
			mk("UIStroke", { Color = c.SURF, Thickness = 2 }, dot)
			local nm = lab(f, "", 13, c.FONTK, c.TXT, UDim2.fromOffset(56, 8), UDim2.new(1, -150, 0, 20))
			nm.RichText, nm.Text, nm.TextTruncate = true, U.tierName(r.uid, r.display) .. (r.uid == me.UserId and "  (you)" or ""), Enum.TextTruncate.AtEnd
			lab(f, "@" .. r.name, 10, c.FONT, c.DIM, UDim2.fromOffset(56, 30), UDim2.new(0.4, 0, 0, 16)).TextTruncate = Enum.TextTruncate.AtEnd
			local chip = mk("TextLabel", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 8), Size = UDim2.fromOffset(72, 18), BackgroundColor3 = s.bg, Text = s.text, Font = c.FONTK, TextSize = 9, TextColor3 = s.ink, BorderSizePixel = 0 }, f)
			corner(chip, 7)
			mk("UIStroke", { Color = s.edge, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, chip)
			local st = lab(f, r.status, 10, c.FONT, r.online and Color3.fromRGB(62, 224, 122) or c.DIM, UDim2.new(0.45, 0, 0, 32), UDim2.new(0.55, -10, 0, 16), Enum.TextXAlignment.Right)
			st.TextTruncate = Enum.TextTruncate.AtEnd
		end
	end

	local function load()
		local access = U.accessList()
		if not access then return nil end
		local pres = {}
		for _, v in ipairs(U.presenceAll() or {}) do pres[tonumber(v.uid) or 0] = v end
		local now = U.serverNow()
		local rows, byId, ids = {}, {}, {}
		local function add(uid, name, tier)
			if uid and uid > 0 and not byId[uid] then
				byId[uid] = { uid = uid, name = name or "?", display = name or "?", tier = tier }
				rows[#rows + 1], ids[#ids + 1] = byId[uid], uid
			end
		end
		for uid in pairs(c.creators) do add(uid, nil, "Creator") end
		for _, a in ipairs(access) do
			if type(a.exp) ~= "number" or a.exp > now then add(tonumber(a.uid), a.n, "Premium") end
		end
		local ok, infos = pcall(function() return game:GetService("UserService"):GetUserInfosByUserIdsAsync(ids) end)
		if ok and type(infos) == "table" then
			for _, i in ipairs(infos) do
				local r = byId[i.Id]
				if r then r.name, r.display = i.Username, i.DisplayName end
			end
		end
		for _, r in ipairs(rows) do
			local v = pres[r.uid]
			if v then
				if r.name == "?" then r.name, r.display = v.n or "?", v.d or v.n or "?" end
				if now - v.t < 30000 then
					r.online = true
					if v.j == game.JobId then r.status = "Online in your server"
					elseif c.showGame then r.status = "Online - " .. tostring(U.placeLabel and U.placeLabel(v.g, v.p) or v.g or "?")
					else r.status = "Online" end
				else
					r.status = "Offline, seen " .. ago(now - v.t)
				end
			else
				r.status = "Offline"
			end
			if r.uid == me.UserId then r.online, r.status = true, "Online in your server" end
		end
		table.sort(rows, function(a, b)
			if (a.tier == "Creator") ~= (b.tier == "Creator") then return a.tier == "Creator" end
			if (a.online == true) ~= (b.online == true) then return a.online == true end
			local x, y = a.display:lower(), b.display:lower()
			if x ~= y then return x < y end
			return a.uid < b.uid
		end)
		return rows
	end

	local function sig(rows)
		local t = {}
		for _, r in ipairs(rows) do t[#t + 1] = r.uid .. tostring(r.online) .. r.tier .. r.display end
		return table.concat(t, "|")
	end
	U.memRefresh = function()
		if U.memBusy or not c.live() then return end
		U.memBusy = true
		task.spawn(function()
			local ok, rows = pcall(load)
			U.memBusy = false
			if ok and rows and c.live() and (not U.memRows or sig(rows) ~= sig(U.memRows)) then
				U.memRows = rows
				local cp = c.list.CanvasPosition
				c.redraw()
				task.defer(function() pcall(function() c.list.CanvasPosition = cp end) end)
			end
		end)
	end
	local loading
	if U.memRows then paint(U.memRows) else
		loading = lab(c.list, "Loading premium list...", 12, c.FONT, c.DIM, nil, UDim2.new(1, 0, 0, 24))
		loading.LayoutOrder = nextOrd()
	end
	if U.memBusy then return end
	U.memBusy = true
	task.spawn(function()
		local ok, rows = pcall(load)
		U.memBusy = false
		if not c.live() then return end
		if not ok or not rows then
			if loading and loading.Parent then loading.Text = "Could not read the list. Check the connection and press Refresh." end
			return
		end
		local changed = not U.memRows or sig(rows) ~= sig(U.memRows)
		U.memRows = rows
		if changed or loading then c.redraw() end
	end)
end

function __rvT1_1.buildUI()
	local __rvT7_3={} local __rvT6_3={} local __rvT5_3={} local __rvT4_3={} local __rvT3_3={} local __rvT2_3={} local __rvT1_3={} local GuiService = game:GetService("GuiService")
	local isOwner = CONFIG.CREATORS[Players.LocalPlayer.UserId] == true
	local isCreator = isOwner
	local isGuest, guestPerm = false, {}
	U.privileged = function() return (isCreator and not isGuest) or isGuest or (U.paidMap ~= nil and U.paidMap[tostring(player.UserId)] == true) end
	U.myTag = function() if isCreator and not isGuest then return "Creator" elseif isGuest or (U.paidMap and U.paidMap[tostring(player.UserId)]) then return "Exclusive" end return "Free" end
	if not isCreator and CONFIG.PRESENCE_URL then
		pcall(function()
			local req = httpReq()
			if not req then return end
			local r = req({ Url = U.fbSign(CONFIG.PRESENCE_URL .. "/access/" .. Players.LocalPlayer.UserId .. ".json"), Method = "GET" })
			if type(r) == "table" and type(r.Body) == "string" and r.Body ~= "null" then
				local d = HttpService:JSONDecode(r.Body)
				if type(d) == "table" and d.n and (type(d.exp) ~= "number" or d.exp > os.time() * 1000) then
					isCreator, isGuest = true, true
					guestPerm = type(d.perm) == "table" and d.perm or { online = true, find = true }
				end
			end
		end)
	end
	local BLACK = Color3.new(0, 0, 0)
	local FONT, FONTB, FONTK = Enum.Font.GothamMedium, Enum.Font.GothamBold, Enum.Font.GothamBlack
	local LEFT, RIGHT = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
	local THEMES = {
		{ name = "Midnight", BG = C3(10, 12, 20), SURF = C3(22, 26, 40), SURF2 = C3(36, 42, 64), TXT = C3(255, 255, 255), DIM = C3(255, 255, 255), INK = C3(8, 10, 16), g1 = C3(18, 22, 38), g2 = C3(8, 10, 18), corner = 16 },
		{ name = "Aurora", BG = C3(8, 18, 28), SURF = C3(18, 36, 48), SURF2 = C3(32, 58, 72), TXT = C3(255, 255, 255), DIM = C3(255, 255, 255), INK = C3(4, 14, 20), g1 = C3(14, 40, 52), g2 = C3(6, 14, 24), corner = 18 },
		{ name = "Rose", BG = C3(22, 12, 18), SURF = C3(40, 22, 32), SURF2 = C3(64, 36, 50), TXT = C3(255, 255, 255), DIM = C3(255, 255, 255), INK = C3(20, 8, 14), g1 = C3(36, 18, 28), g2 = C3(16, 8, 14), corner = 16 },
		{ name = "Ember", BG = C3(22, 14, 10), SURF = C3(40, 26, 19), SURF2 = C3(66, 43, 30), TXT = C3(255, 255, 255), DIM = C3(255, 255, 255), INK = C3(26, 12, 6), g1 = C3(34, 21, 15), g2 = C3(14, 8, 6), corner = 14 },
		{ name = "Jade", BG = C3(8, 20, 16), SURF = C3(16, 38, 31), SURF2 = C3(27, 63, 51), TXT = C3(255, 255, 255), DIM = C3(255, 255, 255), INK = C3(5, 20, 13), g1 = C3(13, 33, 27), g2 = C3(6, 14, 11), corner = 16 },
		{ name = "Cyber", BG = C3(5, 6, 12), SURF = C3(14, 16, 28), SURF2 = C3(28, 32, 52), TXT = C3(255, 255, 255), DIM = C3(255, 255, 255), INK = C3(2, 6, 10), g1 = C3(12, 16, 28), g2 = C3(4, 5, 12), corner = 10 },
		{ name = "Ivory", BG = C3(236, 232, 226), SURF = C3(250, 248, 244), SURF2 = C3(220, 214, 204), TXT = C3(32, 30, 36), DIM = C3(110, 104, 98), INK = C3(16, 14, 16), g1 = C3(244, 240, 234), g2 = C3(226, 220, 210), corner = 16 },
		{ name = "RenVersal", BG = C3(14, 9, 11), SURF = C3(30, 20, 23), SURF2 = C3(58, 30, 36), TXT = C3(255, 255, 255), DIM = C3(255, 255, 255), INK = C3(20, 6, 9), g1 = C3(62, 14, 22), g2 = C3(11, 8, 10), corner = 16 },
		{ name = "Mono", mono = true, BG = C3(8, 8, 9), SURF = C3(22, 22, 25), SURF2 = C3(40, 40, 45), TXT = C3(245, 245, 247), DIM = C3(168, 168, 176), INK = C3(10, 10, 11), g1 = C3(24, 24, 27), g2 = C3(8, 8, 9), corner = 14 },
	}
	if not byName[state.selected] then state.selected = "Nuke" end
	-- new default: red-white. Theme choices already picked by the user (themeSet / not theme 1) are unchanged.
	if not state.themeSet and (state.theme or 1) == 1 then state.theme = #THEMES end
	if not state.monoDone then state.monoDone = true state.theme = #THEMES end
	__rvT1_3.ecol = function(e) if (THEMES[state.theme] or {}).mono then return C3(226, 226, 230) end return e.color end
	function U.accCol()
		if (THEMES[state.theme] or {}).mono and not state.accFollow then return C3(232, 232, 236) end
		if state.accFollow then return byName[state.selected].color end
		return C3(229, 57, 53)
	end
	local th0 = THEMES[state.theme] or THEMES[1]
	local BG, SURF, SURF2, TXT, DIM, INK = th0.BG, th0.SURF, th0.SURF2, th0.TXT, th0.DIM, th0.INK
	local themed, accents, restyle, switches, syncs = {}, {}, {}, {}, {}
	__rvT1_3.closePicker = function() end

	function __rvT1_3.roleOf(v)
		if v == BG then return "BG" end
		if v == SURF then return "SURF" end
		if v == SURF2 then return "SURF2" end
		if v == TXT then return "TXT" end
		if v == DIM then return "DIM" end
		if v == INK then return "INK" end
		return nil
	end
	-- LANGUAGE: all TextLabel/TextButton from mk() go through here -> new text automatically follows the user's language (see NOTE at the top of the file)
	function __rvT1_3.bindText(o)
		local busy = false
		local function conv()
			if busy then return end
			local cur = o.Text
			local row = DICT[cur]
			local v
			if row then
				v = row[curLang]
				if type(v) ~= "string" or v == "" then
					local en = row[1] or cur
					if curLang ~= 1 and state.autoTr ~= false then
						TR.K[en] = true
						v = TR.get(en, o) or en
					else
						v = en
					end
				end
			elseif TR.K[cur] then
				v = cur:find("%d") and TR.loc(cur) or TR.get(cur, o)
			elseif curLang ~= 1 and state.autoTr ~= false and looksEN(cur) then
				TR.K[cur] = true -- new Indonesian-language text: auto-translate to the user's language
				v = cur:find("%d") and TR.loc(cur) or TR.get(cur, o)
			end
			if v then
				o:SetAttribute("k", cur)
				o:SetAttribute("tv", v)
				if v ~= cur then
					busy = true
					o.Text = v
					busy = false
				end
			elseif TR.K[cur] and not row then
				o:SetAttribute("k", cur)
				o:SetAttribute("tv", cur)
			elseif cur ~= o:GetAttribute("tv") then
				o:SetAttribute("k", nil)
			end
			if U.icoRender then pcall(U.icoRender, o, function(t) busy = true o.Text = t busy = false end) end
		end
		o:GetPropertyChangedSignal("Text"):Connect(conv)
		conv()
	end
	local function mk(class, props, parent)
		local o = Instance.new(class)
		for k, v in pairs(props) do o[k] = v end
		o.Parent = parent
		if class == "ScrollingFrame" and props.ScrollingDirection == Enum.ScrollingDirection.X then
			-- sideways bars: always show a thin scrollbar, mouse wheel scrolls them sideways while the pointer is over the bar
			o.ScrollBarThickness = math.max(props.ScrollBarThickness or 0, 3)
			o.ScrollBarImageTransparency = 0.45
			o.ScrollingEnabled = true
			o.InputChanged:Connect(function(i)
				if i.UserInputType == Enum.UserInputType.MouseWheel then
					o.CanvasPosition = Vector2.new(math.clamp(o.CanvasPosition.X - i.Position.Z * 60, 0, math.max(0, o.AbsoluteCanvasSize.X - o.AbsoluteWindowSize.X)), 0)
				end
			end)
		end
		do
			local im = props.Image
			if type(im) == "string" and im:sub(1, 11) == "rbxthumb://" and U.thumbQueue and (o:IsA("ImageLabel") or o:IsA("ImageButton")) then
				o.Image = ""
				U.thumbQueue(o, { im, (im:gsub("w=%d+&h=%d+", "w=420&h=420")) })
			end
		end
		if o:IsA("TextLabel") or o:IsA("TextButton") then
			__rvT1_3.bindText(o)
		elseif o:IsA("TextBox") and (DICT[o.PlaceholderText] or (curLang ~= 1 and looksEN(o.PlaceholderText))) then
			if not DICT[o.PlaceholderText] then TR.K[o.PlaceholderText] = true end
			o:SetAttribute("pk", o.PlaceholderText)
			o.PlaceholderText = T(o.PlaceholderText)
		end
		if o:IsA("GuiObject") then
			for _, k in ipairs({ "BackgroundColor3", "TextColor3" }) do
				local v = props[k]
				if v ~= nil then
					local r = __rvT1_3.roleOf(v)
					if r then themed[#themed + 1] = { o = o, k = k, role = r } end
				end
			end
		end
		-- no hover effect: Roblox's default hover tint is turned off; effects only appear on click / tap (see fxBtn in UI MICRO-INTERACTIONS)
		if (o:IsA("TextButton") or o:IsA("ImageButton")) and props.AutoButtonColor == nil then o.AutoButtonColor = false end
		return o
	end
	local function corner(o, r) return mk("UICorner", { CornerRadius = UDim.new(0, r) }, o) end
	local function acc(o, k)
		k = k or "BackgroundColor3"
		accents[#accents + 1] = { o = o, k = k }
		o[k] = U.accCol()
		return o
	end
	local function lab(parent, text, size, font, color, pos, sz, align)
		local l = mk("TextLabel", { BackgroundTransparency = 1, Text = text, TextSize = size, Font = font, TextColor3 = color, Position = pos or UDim2.new(), Size = sz or UDim2.fromScale(1, 1), TextXAlignment = align or LEFT }, parent)
		-- v4.27: a wrapped note / status line in a page list takes the height of its text (fixed heights left big empty gaps)
		if sz and sz.X.Scale == 1 and sz.Y.Scale == 0 and sz.Y.Offset >= 20 and parent and parent:IsA("ScrollingFrame") then
			task.defer(function()
				if l.Parent == parent and l.TextWrapped then
					l.AutomaticSize = Enum.AutomaticSize.Y
					l.Size = UDim2.new(1, 0, 0, 0)
				end
			end)
		end
		return l
	end
	function __rvT1_3.hexOf(c) return string.format("%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5)) end
	local function fromHex(h)
		if type(h) ~= "string" then return nil end
		if h == "RB" then return Color3.fromHSV((os.clock() * 0.25) % 1, 0.9, 1) end
		if h:sub(1, 2) == "G:" then
			local cols = {}
			for x in h:sub(3):gmatch("%x%x%x%x%x%x") do
				cols[#cols + 1] = C3(tonumber(x:sub(1, 2), 16), tonumber(x:sub(3, 4), 16), tonumber(x:sub(5, 6), 16))
			end
			if #cols == 0 then return nil end
			if #cols == 1 then return cols[1] end
			local t = ((os.clock() * 0.3) % 1) * #cols
			local i = math.floor(t)
			return cols[i % #cols + 1]:Lerp(cols[(i + 1) % #cols + 1], t - i)
		end
		local r, g, b = h:match("^(%x%x)(%x%x)(%x%x)$")
		if not r then return nil end
		return C3(tonumber(r, 16), tonumber(g, 16), tonumber(b, 16))
	end
	U.colorAt = fromHex
	U.isDynColor = function(h) return h == "RB" or (type(h) == "string" and h:sub(1, 2) == "G:") end
	local function pct(v) return math.floor(v * 100 + 0.5) .. "%" end
	function __rvT1_3.applyLang()
		if not gui then return end
		__rvT3_1.setLang()
		-- queue translations for all DICT keys that have no text in this language yet
		if curLang ~= 1 and state.autoTr ~= false then
			for key, row in pairs(DICT) do
				if type(row) == "table" and (type(row[curLang]) ~= "string" or row[curLang] == "") then
					local en = row[1] or key
					TR.K[en] = true
					TR.get(en)
				end
			end
		end
		local function paintAll()
			if not gui or not gui.Parent then return end
			for _, d in ipairs(gui:GetDescendants()) do
				if d:IsA("TextLabel") or d:IsA("TextButton") then
					local k = d:GetAttribute("k")
					if k then
						local v = T(k)
						if type(v) == "string" and v ~= "" then
							d:SetAttribute("tv", v)
							d.Text = v
						end
					end
				elseif d:IsA("TextBox") then
					local pk = d:GetAttribute("pk")
					if pk then d.PlaceholderText = T(pk) end
				end
			end
		end
		paintAll()
		refresh()
		-- refresh again after TR finishes filling the cache
		task.delay(1.2, paintAll)
		task.delay(3.5, paintAll)
		task.delay(8, paintAll)
	end
		TR.repaint = function()
			if not gui or not gui.Parent then return end
			for _, d in ipairs(gui:GetDescendants()) do
				if d:IsA("TextLabel") or d:IsA("TextButton") then
					local k = d:GetAttribute("k")
					if k then
						local v = T(k)
						if type(v) == "string" and v ~= "" and d.Text ~= v then d:SetAttribute("tv", v) d.Text = v end
					end
				elseif d:IsA("TextBox") then
					local pk = d:GetAttribute("pk")
					if pk then d.PlaceholderText = T(pk) end
				end
			end
		end
	local function scroller(parent, pos, size)
		local s = mk("ScrollingFrame", { Position = pos, Size = size, BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, parent)
		mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, s)
		mk("UIPadding", { PaddingRight = UDim.new(0, 6) }, s)
		return s
	end
	local function copyText(t)
		return pcall(function()
			if setclipboard then setclipboard(t) elseif toclipboard then toclipboard(t) else error("no clipboard") end
		end)
	end
	function __rvT1_3.resolveImage(id)
		local ok, m = pcall(function() return game:GetService("InsertService"):LoadAsset(id) end)
		if ok and m then
			local d = m:FindFirstChildWhichIsA("Decal", true) or m:FindFirstChildWhichIsA("Texture", true)
			local tex = d and d.Texture
			m:Destroy()
			if tex and tex ~= "" then return tex end
		end
		return "rbxassetid://" .. id
	end
	function __rvT1_3.shownOnScreen(o)
		local cur = o
		while cur and cur ~= gui do
			if cur:IsA("GuiObject") and not cur.Visible then return false end
			cur = cur.Parent
		end
		return cur == gui
	end
	local function imgOver(parent, id, onOk, alt, radius)
		local img = mk("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Image = "rbxassetid://" .. id, ZIndex = 2, ScaleType = Enum.ScaleType.Fit }, parent)
		if radius then
			corner(img, radius)
			img.ScaleType = Enum.ScaleType.Crop
		end
		task.spawn(function() pcall(function() __rvT7_1.ContentProvider:PreloadAsync({ img }) end) end)
		task.spawn(function()
			-- primary: Image ID. Backup: thumbnail from the decal ID. Never left on the decal ID (that's what makes it blank).
			local urls = { "rbxassetid://" .. id }
			if alt then urls[#urls + 1] = "rbxthumb://type=Asset&id=" .. alt .. "&w=150&h=150" end
			local tI, seen = 1, 0
			while img.Parent do
				if img.IsLoaded then
					if onOk then onOk() end
					return
				end
				task.wait(0.5)
				if __rvT1_3.shownOnScreen(img) then seen += 0.5 end
				if seen >= 5 then
					if tI >= #urls then return end
					tI += 1
					img.Image = urls[tI]
					seen = 0
				end
			end
		end)
		return img
	end
	local function getGuiParent()
		local ok, ui = pcall(function() return gethui() end)
		if ok and typeof(ui) == "Instance" then return ui end
		return player:WaitForChild("PlayerGui")
	end

	gui = mk("ScreenGui", { Name = "UIcb20ce", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 2147483000 }, getGuiParent())
	gui:SetAttribute("_cb20ce54", true)

	-- ===== cinematic bars =====
	__rvT1_3.barTop = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), BackgroundColor3 = BLACK, BorderSizePixel = 0, ZIndex = 1 }, gui)
	__rvT1_3.barBot = mk("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 0), BackgroundColor3 = BLACK, BorderSizePixel = 0, ZIndex = 1 }, gui)
	__rvT1_3.barToken = 0
	function cinema(dur)
		if not state.cinema then return end
		__rvT1_3.barToken += 1
		local my = __rvT1_3.barToken
		tween(__rvT1_3.barTop, 0.25, { Size = UDim2.new(1, 0, 0.085, 0) })
		tween(__rvT1_3.barBot, 0.25, { Size = UDim2.new(1, 0, 0.085, 0) })
		task.delay(dur, function()
			if my == __rvT1_3.barToken then
				tween(__rvT1_3.barTop, 0.45, { Size = UDim2.new(1, 0, 0, 0) })
				tween(__rvT1_3.barBot, 0.45, { Size = UDim2.new(1, 0, 0, 0) })
			end
		end)
	end

	-- ===== vignette =====
	__rvT1_3.vigFrames = {}
	function __rvT1_3.vigEdge(anchor, pos, size, rot)
		local f = mk("Frame", { AnchorPoint = anchor, Position = pos, Size = size, BackgroundColor3 = WHITE, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 1 }, gui)
		mk("UIGradient", { Rotation = rot, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) }) }, f)
		__rvT1_3.vigFrames[#__rvT1_3.vigFrames + 1] = f
	end
	__rvT1_3.vigEdge(Vector2.new(0, 0), UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.24), 90)
	__rvT1_3.vigEdge(Vector2.new(0, 1), UDim2.fromScale(0, 1), UDim2.fromScale(1, 0.24), 270)
	__rvT1_3.vigEdge(Vector2.new(0, 0), UDim2.fromScale(0, 0), UDim2.fromScale(0.16, 1), 0)
	__rvT1_3.vigEdge(Vector2.new(1, 0), UDim2.fromScale(1, 0), UDim2.fromScale(0.16, 1), 180)
	function vignette(color)
		for _, f in ipairs(__rvT1_3.vigFrames) do
			f.BackgroundColor3 = color
			f.BackgroundTransparency = 0.1
			tween(f, 0.9, { BackgroundTransparency = 1 })
		end
	end

	-- ===== banner =====
	__rvT1_3.bannerHolder = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.13), Size = UDim2.fromOffset(500, 80), BackgroundTransparency = 1, ZIndex = 3 }, gui)
	__rvT1_3.bannerScale = mk("UIScale", { Scale = 1 }, __rvT1_3.bannerHolder)
	local banner = mk("TextLabel", { Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1, Text = "", Font = FONTK, TextSize = 42, TextColor3 = WHITE, TextTransparency = 1 }, __rvT1_3.bannerHolder)
	__rvT1_3.bannerStroke = mk("UIStroke", { Thickness = 3, Color = BLACK, Transparency = 1 }, banner)
	__rvT1_3.bannerGrad = mk("UIGradient", { Rotation = 90 }, banner)
	local bannerSub = mk("TextLabel", { Position = UDim2.fromOffset(0, 48), Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, Text = "", Font = FONTB, TextSize = 16, TextColor3 = WHITE, TextTransparency = 1 }, __rvT1_3.bannerHolder)
	__rvT1_3.subStroke = mk("UIStroke", { Thickness = 2, Color = BLACK, Transparency = 1 }, bannerSub)
	__rvT1_3.annToken = 0
	function announce(text, sub, color)
		if not state.banner then return end
		__rvT1_3.annToken += 1
		local my = __rvT1_3.annToken
		banner.Text, bannerSub.Text = text, sub
		__rvT1_3.bannerGrad.Color = ColorSequence.new(WHITE, color)
		banner.TextTransparency, bannerSub.TextTransparency = 0, 0
		__rvT1_3.bannerStroke.Transparency, __rvT1_3.subStroke.Transparency = 0, 0
		bannerSub.TextColor3 = color
		__rvT1_3.bannerScale.Scale = 1.7
		tween(__rvT1_3.bannerScale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
		task.delay(1.6, function()
			if my ~= __rvT1_3.annToken then return end
			tween(banner, 0.6, { TextTransparency = 1 })
			tween(bannerSub, 0.6, { TextTransparency = 1 })
			tween(__rvT1_3.bannerStroke, 0.6, { Transparency = 1 })
			tween(__rvT1_3.subStroke, 0.6, { Transparency = 1 })
		end)
	end

	-- ===== kill feed =====
	local feed = mk("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 64), Size = UDim2.fromOffset(230, 200), BackgroundTransparency = 1, ZIndex = 2 }, gui)
	mk("UIListLayout", { Padding = UDim.new(0, 4), HorizontalAlignment = Enum.HorizontalAlignment.Right, SortOrder = Enum.SortOrder.LayoutOrder }, feed)
	local feedRows, feedOrder = {}, 0
	function addFeed(who, e)
		if not state.feedOn then return end
		feedOrder += 1
		local f = mk("Frame", { Size = UDim2.fromOffset(230, 26), BackgroundColor3 = BG, BackgroundTransparency = 0.12, LayoutOrder = feedOrder }, feed)
		corner(f, 8)
		mk("UIStroke", { Color = e.color, Thickness = 1.5 }, f)
		lab(f, e.icon .. "  " .. who, 12, FONTB, TXT, UDim2.fromOffset(8, 0), UDim2.new(0.6, 0, 1, 0)).TextTruncate = Enum.TextTruncate.AtEnd
		lab(f, string.upper(e.name), 10, FONTK, e.color, UDim2.new(0.6, 0, 0, 0), UDim2.new(0.4, -8, 1, 0), RIGHT)
		feedRows[#feedRows + 1] = f
		if #feedRows > 5 then table.remove(feedRows, 1):Destroy() end
		Debris:AddItem(f, 4.5)
	end

	-- ===== FPS & PING HUD (top center, always shown without opening the menu) =====
	__rvT1_1.rvSink = mk("Frame", { Visible = false, Size = UDim2.new(), BackgroundTransparency = 1 }, gui)
	local hud = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, state.hudX, 0, 6 + state.hudY + (state.daytime and 28 or 0)), Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = BG:Lerp(Color3.new(1, 1, 1), 0.16), BackgroundTransparency = 0.18, Visible = state.hud, ZIndex = 4 }, gui)
	hud.Parent = __rvT1_1.rvSink
	corner(hud, 13)
	mk("UIStroke", { Color = WHITE, Transparency = 0.85, Thickness = 1 }, hud)
	mk("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, hud)
	mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 12), VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, hud)
	function __rvT1_3.hudLbl(o) return mk("TextLabel", { Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Text = "", RichText = true, Font = FONTB, TextSize = 12, TextColor3 = TXT, LayoutOrder = o }, hud) end
	local hudFps, hudPing = __rvT1_3.hudLbl(1), __rvT1_3.hudLbl(2)
	do
		local hDrag, hStart, hBX, hBY, hMoved, hLast, hInp = false, nil, 0, 0, false, 0, nil
		hud.InputBegan:Connect(function(input)
			if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and __rvT1_1.ownTouch(hud, input) then
				hDrag, hMoved, hInp = true, false, input
				hStart, hBX, hBY = Vector2.new(input.Position.X, input.Position.Y), state.hudX, state.hudY
			end
		end)
		bind(UserInputService.InputChanged, function(input)
			if not hDrag then return end
			if hInp and hInp.UserInputType == Enum.UserInputType.Touch and hInp.UserInputState == Enum.UserInputState.End then hDrag = false return end
			if not (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then return end
			if hInp and hInp.UserInputType == Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.Touch then return end
			if input.UserInputType == Enum.UserInputType.Touch and input ~= hInp then return end
			local d = Vector2.new(input.Position.X, input.Position.Y) - hStart
			if d.Magnitude > 4 then hMoved = true end
			if not hMoved then return end
			local c = cam()
			local vp = c and c.ViewportSize or Vector2.new(1280, 720)
			state.hudX = math.clamp(hBX + d.X, -vp.X / 2 + 70, vp.X / 2 - 70)
			state.hudY = math.clamp(hBY + d.Y, -6, vp.Y - 40)
			U.placeHud()
		end)
		bind(UserInputService.InputEnded, function(input)
			if hDrag and (input.UserInputType == Enum.UserInputType.MouseButton1 or (input.UserInputType == Enum.UserInputType.Touch and input == hInp)) then
				hDrag = false
				if hMoved then
					saveSoon()
				else
					-- ketuk dua kali = kembali ke tengah atas
					if os.clock() - hLast < 0.4 then
						state.hudX, state.hudY = 0, 0
						U.placeHud()
						saveSoon()
					end
					hLast = os.clock()
				end
			end
		end)
	end
	do
		local fpsV, tick = 60, 0
		local StatsSvc = game:GetService("Stats")
		bind(RunService.RenderStepped, function(dt)
			if dt > 0 then fpsV = fpsV + (1 / dt - fpsV) * 0.3 end
			tick += dt
			if not hud.Visible then return end
			local pingDue = tick >= 0.05
			if pingDue then tick = 0 end
			local f = math.floor(fpsV + 0.5)
			local fc = (f >= 50) and "#5BE08A" or ((f >= 30) and "#FFC857" or "#FF6B63")
			local ft = 'FPS <font color="' .. fc .. '">' .. f .. "</font>"
			if hudFps.Text ~= ft then hudFps.Text = ft end
			if not pingDue then return end
			local pv
			pcall(function() pv = math.floor(StatsSvc.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5) end)
			if pv then
				local pc = (pv <= 90) and "#5BE08A" or ((pv <= 180) and "#FFC857" or "#FF6B63")
				local rv
				pcall(function() rv = math.floor(StatsSvc.PerformanceStats.Ping:GetValue() + 0.5) end)
				local pt = 'PING <font color="' .. pc .. '">' .. pv .. 'ms</font>  <font color="#8A94A6">RAW ' .. ((rv and rv > 0) and (rv .. "ms") or "-") .. "</font>"
				if hudPing.Text ~= pt then hudPing.Text = pt end
			else
				hudPing.Text = "PING -"
			end
		end)
	end

	-- ===== BATTERY in the HUD capsule (Lucide icon + percent, color & icon follow level) + WindUI-style notification at <= 30% =====
	-- Roblox has no official API for device battery. The data source is looked up via executor functions (getbattery etc.) if available;
	-- if not available, the capsule shows "--". Can be supplied manually: U.setBattery(percent, isCharging).
	do
		local okB, errB = pcall(function()
			local GREEN, AMBER, REDB, GREY = Color3.fromRGB(91, 224, 138), Color3.fromRGB(255, 200, 87), Color3.fromRGB(255, 107, 99), Color3.fromRGB(138, 148, 166)
			local LOW, REARM = 30, 36

			-- ---------- WindUI-style notification (rounded card, icon tile, title + body, close button, timeline at the bottom) ----------
			local wnGui = tagged("ScreenGui")
			wnGui.Name = "wncb20ce"
			wnGui.ResetOnSpawn = false
			wnGui.DisplayOrder = 2147482100
			wnGui.Parent = getGuiParent()
			local wnHolder = mk("Frame", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -16), Size = UDim2.fromOffset(312, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, wnGui)
			mk("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Bottom, HorizontalAlignment = Enum.HorizontalAlignment.Right }, wnHolder)
			local wnN = 0
			function U.winNote(title, content, iconName, color, dur)
				if not alive() then return end
				if __rvT1_1.noted then __rvT1_1.noted(title) end
				if __rvT1_1.muted and __rvT1_1.muted("muteNotif", title) then return end
				dur = dur or 8
				color = color or GREEN
				wnN = wnN + 1
				local wrap = mk("Frame", { Size = UDim2.fromOffset(312, 80), BackgroundTransparency = 1, ClipsDescendants = true, LayoutOrder = wnN }, wnHolder)
				local card = mk("Frame", { Position = UDim2.new(1, 330, 0, 0), Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = BG, BackgroundTransparency = 0.04, BorderSizePixel = 0 }, wrap)
				corner(card, 16)
				mk("UIStroke", { Color = WHITE, Transparency = 0.85, Thickness = 1 }, card)
				local tile = mk("Frame", { Position = UDim2.fromOffset(12, 14), Size = UDim2.fromOffset(44, 44), BackgroundColor3 = color, BackgroundTransparency = 0.82, BorderSizePixel = 0 }, card)
				corner(tile, 12)
				local ico = U.icoImage and U.icoImage(iconName or "bell-ring", tile, 24, color)
				if ico then ico.AnchorPoint = Vector2.new(0.5, 0.5) ico.Position = UDim2.fromScale(0.5, 0.5) end
				local tt = lab(card, title, 13, FONTB, TXT, UDim2.fromOffset(68, 12), UDim2.new(1, -108, 0, 18), LEFT)
				tt.TextTruncate = Enum.TextTruncate.AtEnd
				local cc = lab(card, content, 11, FONT, DIM, UDim2.fromOffset(68, 32), UDim2.new(1, -80, 0, 32), LEFT)
				cc.TextWrapped = true
				cc.TextYAlignment = Enum.TextYAlignment.Top
				local x = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 8), Size = UDim2.fromOffset(22, 22), BackgroundTransparency = 1, Text = "{i:x}", Font = FONTB, TextSize = 12, TextColor3 = DIM, AutoButtonColor = false }, card)
				local barBg = mk("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, -6), Size = UDim2.new(1, -28, 0, 3), BackgroundColor3 = WHITE, BackgroundTransparency = 0.9, BorderSizePixel = 0 }, card)
				corner(barBg, 2)
				local bar = mk("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = color, BorderSizePixel = 0 }, barBg)
				corner(bar, 2)
				local gone = false
				local function close()
					if gone then return end
					gone = true
					tween(card, 0.25, { Position = UDim2.new(1, 330, 0, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
					task.delay(0.28, function() pcall(function() wrap:Destroy() end) end)
				end
				x.MouseButton1Click:Connect(close)
				tween(card, 0.35, { Position = UDim2.new(0, 0, 0, 0) }, Enum.EasingStyle.Back)
				tween(bar, dur, { Size = UDim2.new(0, 0, 1, 0) }, Enum.EasingStyle.Linear)
				task.delay(dur, close)
			end

			-- ---------- chip baterai di kapsul HUD ----------
			local batBox = mk("Frame", { Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, LayoutOrder = 3 }, hud)
			mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, batBox)
			local batIcon = U.icoImage("battery", batBox, 18, GREY)
			batIcon.LayoutOrder = 1
			local batTxt = mk("TextLabel", { Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Text = "--", Font = FONTB, TextSize = 12, TextColor3 = GREY, LayoutOrder = 2 }, batBox)

			local shownName
			local function paint(pct, chg)
				local name, col
				if pct == nil then name, col = "battery", GREY
				elseif chg then name, col = "battery-charging", GREEN
				else
					name = (pct >= 75 and "battery-full") or (pct >= 40 and "battery-medium") or (pct > 15 and "battery-low") or "battery-warning"
					col = (pct >= 60 and GREEN) or (pct >= 30 and AMBER) or REDB -- >=60 hijau, 30-59 kuning, <30 merah
				end
				if name ~= shownName then
					local e = U.ICONS[name]
					if e then
						batIcon.Image = "rbxassetid://" .. e[1]
						batIcon.ImageRectOffset = Vector2.new(e[2], e[3])
					end
					shownName = name
				end
				batIcon.ImageColor3 = col
				batTxt.TextColor3 = col
				batTxt.Text = pct and (pct .. "%") or "--"
			end

			-- ---------- sumber data ----------
			-- random per-install key (auto-generated, saved); the web page uses this key, so no need to type the UserId
			if type(state.batKey) ~= "string" or #state.batKey < 10 then
				local rnd, chars, out = Random.new(), "abcdefghijklmnopqrstuvwxyz0123456789", {}
				for i = 1, 14 do local k = rnd:NextInteger(1, #chars) out[i] = chars:sub(k, k) end
				state.batKey = table.concat(out)
				saveSoon()
			end
			function U.batteryLink()
				local page = tostring(CONFIG.BATTERY_PAGE or "")
				local q = "db=" .. HttpService:UrlEncode(tostring(U.fbUrl or "")) .. "&k=" .. state.batKey
				local link = (page ~= "" and (page .. "?") or "") .. q
				local okc = pcall(function() if setclipboard then setclipboard(link) elseif toclipboard then toclipboard(link) else error("x") end end)
				if page == "" then
					U.winNote("Battery link is incomplete", "CONFIG.BATTERY_PAGE is still empty (host battery-bridge.html, then fill in its address). Only the parameters were copied: " .. q:sub(1, 60), "battery-warning", AMBER, 10)
				elseif okc then
					U.winNote("Battery link copied", "Paste it in Chrome on the same phone, then leave the page open.", "battery-charging", GREEN, 7)
				else
					U.winNote("Failed to copy", "Executor has no setclipboard.", "triangle-alert", REDB, 7)
				end
			end
			local manual
			function U.setBattery(pct, chg) manual = { tonumber(pct), chg == true } end
			local NAMES = { "getbattery", "get_battery", "getbatterylevel", "GetBatteryLevel", "getbatterypercent", "getbatterypercentage" }
			local function parse(a, b)
				local pct, chg
				if type(a) == "table" then
					pct = a.Level or a.level or a.Percent or a.percent or a.Percentage or a.percentage or a.Battery or a.battery
					chg = a.Charging or a.charging or a.IsCharging or a.isCharging
				else pct, chg = a, b end
				if type(chg) == "string" then local l = chg:lower() chg = l:find("charg", 1, true) ~= nil and not l:find("discharg", 1, true) end
				pct = tonumber(pct)
				if not pct or pct ~= pct then return nil end
				if pct >= 0 and pct <= 1 and pct ~= math.floor(pct) then pct = pct * 100 end
				return math.clamp(math.floor(pct + 0.5), 0, 100), chg == true
			end
			local function read()
				if manual and manual[1] then return parse(manual[1], manual[2]) end
				local env
				pcall(function() env = (getgenv and getgenv()) or _G end)
				if type(env) ~= "table" then return nil end
				for _, n in ipairs(NAMES) do
					local f
					pcall(function() f = env[n] end)
					if type(f) == "function" then
						local ok, a, b = pcall(f)
						if ok then
							local pct, chg = parse(a, b)
							if pct then return pct, chg end
						end
					end
				end
				-- web bridge: the battery-bridge.html page (opened on the same phone) writes to Firebase battery/<UserId>; read back here
				if U.fb then
					local ok, d = pcall(U.fb, "GET", "battery/" .. state.batKey)
					if ok and type(d) == "table" and tonumber(d.pct) then
						local age = math.abs(os.time() * 1000 - (tonumber(d.t) or 0))
						if age <= 180000 then return parse(d.pct, d.chg) end
					end
				end
			end

			-- ---------- notification logic: once when dropping to <= 30%, once more at <= 15%; active again after rising / charging ----------
			local armedLow, armedCrit = true, true
			local function check(pct, chg)
				if pct == nil then return end
				if chg or pct >= REARM then armedLow, armedCrit = true, true return end
				if pct <= 15 and armedCrit then
					armedCrit, armedLow = false, false
					U.winNote("Baterai kritis", "Baterai tinggal " .. pct .. "%. Charge now so the device doesn't shut down.", "battery-warning", REDB, 10)
					U.notifSound(1, "battery") task.delay(0.35, function() U.notifSound(1, "battery") end)
				elseif pct <= LOW and armedLow then
					armedLow = false
					U.winNote("Low battery", "Baterai tinggal " .. pct .. "%. Remember to charge your device.", "battery-low", AMBER, 8)
					U.notifSound(1, "battery")
				end
			end
			function U.batteryTest(pct) paint(pct or 30, false) armedLow = true check(pct or 30, false) end

			paint(nil)
			task.spawn(function()
				while alive() do
					local pct, chg = read()
					paint(pct, chg)
					check(pct, chg)
					task.wait(5)
				end
			end)
		end)
		if not okB then warn("[RV] Failed to create Battery HUD: " .. tostring(errB)) end
	end

	-- ===== DAYTIME: accurate clock above the HUD (tap = date) =====
	local day = mk("TextButton", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, state.hudX, 0, 6 + state.hudY), Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = BG:Lerp(Color3.new(1, 1, 1), 0.16), BackgroundTransparency = 0.18, Text = "", AutoButtonColor = false, Visible = state.daytime }, gui)
	day.Parent = __rvT1_1.rvSink
	corner(day, 13)
	mk("UIStroke", { Color = WHITE, Transparency = 0.85, Thickness = 1 }, day)
	mk("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }, day)
	local dayL = mk("TextLabel", { Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Text = "", RichText = true, Font = FONTK, TextSize = 13, TextColor3 = TXT }, day)
	-- ===== time icon (morning/noon/afternoon/night) + real-time weather (Open-Meteo, no key), drawn from Frames =====
	;(function()
		local C3n = Color3.fromRGB
		local lay = mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center }, day)
		dayL.LayoutOrder = 2
		local function box()
			local b = mk("Frame", { Size = UDim2.fromOffset(22, 22), BackgroundTransparency = 1, ClipsDescendants = false }, day)
			return b
		end
		local tBox = box() tBox.LayoutOrder = 1
		-- time icon = image (morning/noon/afternoon/night), slow transition following the location's real-time clock
		local TIMG = { "113769842565485", "83846441826636", "73896526977458", "123800068111584" }
		local tImgBox = box() tImgBox.LayoutOrder = 1
		local timgs = {}
		for i, id in ipairs(TIMG) do
			local im = mk("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ImageTransparency = 1, ScaleType = Enum.ScaleType.Fit, ZIndex = 2 }, tImgBox)
			timgs[i] = im
			task.spawn(function()
				if U.thumbLoad then U.thumbLoad(im, { "rbxassetid://" .. id, "rbxthumb://type=Asset&id=" .. id .. "&w=150&h=150", "rbxthumb://type=Asset&id=" .. id .. "&w=420&h=420" }) end
			end)
		end
		local useImg = false
		task.spawn(function()
			local t0 = os.clock()
			while alive() and os.clock() - t0 < 20 and not useImg do
				for _, im in ipairs(timgs) do if im.IsLoaded then useImg = true end end
				task.wait(0.5)
			end
			tImgBox.Visible = useImg
			tBox.Visible = not useImg
			if useImg and U.wxRefresh then U.wxRefresh(false) end
		end)
		local wBox = box() wBox.LayoutOrder = 3 wBox.Visible = false U.wxBox = wBox
		local wLbl = mk("TextLabel", { Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Text = "", Font = FONTK, TextSize = 12, TextColor3 = TXT, LayoutOrder = 4, Visible = false }, day)
		local function circ(parent, x, y, d, col, z)
			local f = mk("Frame", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(d, d), BackgroundColor3 = col, BorderSizePixel = 0, ZIndex = z or 1 }, parent)
			corner(f, d / 2)
			return f
		end
		local function bar(parent, x, y, w, h, col, rot, z)
			local f = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = col, BorderSizePixel = 0, Rotation = rot or 0, ZIndex = z or 1 }, parent)
			corner(f, math.min(w, h) / 2)
			return f
		end
		local function clear(b) for _, c in ipairs(b:GetChildren()) do c:Destroy() end end
		local function sun(b, cx, cy, d, col, rays)
			if rays then
				for k = 0, 7 do
					local a = math.rad(k * 45)
					bar(b, cx + math.sin(a) * (d / 2 + 3.2), cy - math.cos(a) * (d / 2 + 3.2), 2, 4, col, k * 45)
				end
			end
			local c = circ(b, cx - d / 2, cy - d / 2, d, col)
			mk("UIGradient", { Color = ColorSequence.new(C3n(255, 244, 170), col), Rotation = 90 }, c)
		end
		local function cloud(b, ox, oy, col)
			col = col or C3n(226, 233, 246)
			circ(b, ox + 2, oy + 4, 8, col) circ(b, ox + 6, oy, 10, col) circ(b, ox + 11, oy + 3, 8, col)
			local base = mk("Frame", { Position = UDim2.fromOffset(ox + 3, oy + 6), Size = UDim2.fromOffset(14, 6), BackgroundColor3 = col, BorderSizePixel = 0 }, b)
			corner(base, 3)
		end
		local function moon(b)
			circ(b, 4, 4, 14, C3n(236, 240, 255))
			circ(b, 9, 1, 13, C3n(16, 20, 30), 2)
			for _, st in ipairs({ { 15, 15 }, { 18, 7 }, { 12, 18 } }) do circ(b, st[1], st[2], 2, WHITE, 3) end
		end
		local function drawTime(b, h)
			clear(b)
			if h >= 20 or h < 5 then moon(b)
			elseif h < 10 then -- pagi: matahari terbit di garis cakrawala
				local cl = mk("Frame", { Size = UDim2.fromOffset(22, 17), BackgroundTransparency = 1, ClipsDescendants = true }, b)
				sun(cl, 11, 16, 12, C3n(255, 196, 70), true)
				bar(b, 11, 18, 20, 2, C3n(150, 165, 190), 0)
			elseif h < 15 then sun(b, 11, 11, 10, C3n(255, 214, 60), true) -- siang
			elseif h < 18 then sun(b, 11, 11, 10, C3n(255, 150, 50), true) -- sore
			else -- senja: matahari merah di cakrawala
				local cl = mk("Frame", { Size = UDim2.fromOffset(22, 17), BackgroundTransparency = 1, ClipsDescendants = true }, b)
				sun(cl, 11, 17, 13, C3n(255, 96, 70), false)
				bar(b, 11, 18, 20, 2, C3n(190, 120, 140), 0)
			end
		end
		local function drawWx(b, code, isDay)
			clear(b)
			if code == 0 or code == nil then
				if isDay == 0 then moon(b) else sun(b, 11, 11, 10, C3n(255, 214, 60), true) end
			elseif code == 1 or code == 2 then
				if isDay == 0 then circ(b, 2, 1, 10, C3n(236, 240, 255)) else sun(b, 7, 7, 8, C3n(255, 214, 60), false) end
				cloud(b, 3, 8)
			elseif code == 3 then cloud(b, 2, 4, C3n(190, 200, 218))
			elseif code == 45 or code == 48 then
				for i = 0, 2 do bar(b, 11, 6 + i * 5, 18 - i * 3, 2, C3n(175, 185, 200), 0) end
			elseif (code >= 51 and code <= 67) or (code >= 80 and code <= 82) then
				cloud(b, 2, 1, C3n(190, 200, 218))
				for i = 0, 2 do bar(b, 6 + i * 5, 17, 1.6, 5, C3n(90, 170, 255), 18) end
			elseif (code >= 71 and code <= 77) or code == 85 or code == 86 then
				cloud(b, 2, 1, C3n(205, 214, 228))
				for i = 0, 2 do circ(b, 4 + i * 5, 15 + (i % 2) * 2, 3, WHITE) end
			elseif code >= 95 then
				cloud(b, 2, 0, C3n(140, 150, 175))
				bar(b, 10, 15, 2.4, 6, C3n(255, 220, 60), 25) bar(b, 12, 19, 2.4, 5, C3n(255, 220, 60), 25)
			else cloud(b, 2, 4) end
		end
		local lastH = -1
		local WX = { ok = false }
		U.wx = WX
		U.drawWx = drawWx
		-- effective hour: use the location's sunrise/sunset (if available) so morning/noon/afternoon/dusk/night are accurate
		function U.effHour()
			local h = tonumber(os.date("%H")) or 12
			local m = tonumber(os.date("%M")) or 0
			local hn = h + m / 60
			if WX.sr and WX.ss then
				if hn < WX.sr - 0.5 or hn >= WX.ss + 0.75 then return 22 end
				if hn < WX.sr + 3.5 then return 7 end
				if hn < WX.ss - 3 then return 12 end
				if hn < WX.ss - 0.75 then return 16 end
				return 19
			end
			return h
		end
		-- weight of each image: 1 full period, or a mix of 2 periods around the time boundary (+-30 minutes)
		function U.timeWeights()
			local hn = (tonumber(os.date("%H")) or 12) + (tonumber(os.date("%M")) or 0) / 60
			local sr, ss = WX.sr or 6, WX.ss or 18
			local B = { sr - 0.5, sr + 3.5, ss - 3, ss + 0.75 }
			local prev = { 4, 1, 2, 3 }
			local W = 0.5
			local w = { 0, 0, 0, 0 }
			for i = 1, 4 do
				if math.abs(hn - B[i]) < W then
					local t = (hn - (B[i] - W)) / (2 * W)
					w[prev[i]], w[i] = 1 - t, t
					return w
				end
			end
			local p
			if hn < B[1] or hn >= B[4] then p = 4 elseif hn < B[2] then p = 1 elseif hn < B[3] then p = 2 else p = 3 end
			w[p] = 1
			return w
		end
		local function paintAll()
			local h = U.effHour()
			if h ~= lastH then lastH = h drawTime(tBox, h) end
			if useImg then
				local w = U.timeWeights()
				for i, im in ipairs(timgs) do
					local target = 1 - w[i]
