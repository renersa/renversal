		task.wait(0.1)
	end
	task.wait(0.12)

	flash(white, 0.35, 0.6)
	punch(18, 0.45)
	shake(3, 0.5)
	ring(gp, red, 40, 0.6)
	ring(gp, deep, 26, 0.5)
	light(pos, red, 9, 60, 1.6)
	__rvT1_1.slotSfx("shatter", SFX.lego, 2.6, 1)
	sfx(SND_BOOM, 0.4, 1.4)

	-- shatters into lego
	local palette = { C3(196, 40, 28), C3(13, 105, 172), C3(245, 205, 48), C3(75, 151, 75), C3(250, 250, 250), C3(218, 133, 65) }
	local SZ = { V3(1, 1.2, 1), V3(1, 1.2, 1), V3(1, 1.2, 2), V3(2, 1.2, 1), V3(2, 1.2, 2) }
	local bricks = {}
	for _, bp in ipairs(bodyParts(char)) do
		if bp.Transparency < 1 then
			local vol = bp.Size.X * bp.Size.Y * bp.Size.Z
			local n = math.clamp(math.floor(vol * 0.9 * state.intensity + 0.5), 2, 6)
			for _ = 1, n do
				local sz = SZ[R(1, #SZ)]
				local at = bp.CFrame:PointToWorldSpace(V3((R() - 0.5) * bp.Size.X, (R() - 0.5) * bp.Size.Y, (R() - 0.5) * bp.Size.Z))
				local b = fxPart(Enum.PartType.Block, sz, (R() < 0.55) and bp.Color or palette[R(1, #palette)], CFrame.new(at) * ANG(R() * 6, R() * 6, R() * 6), 0, Enum.Material.Plastic, 12)
				b.TopSurface = Enum.SurfaceType.Studs
				b.BottomSurface = Enum.SurfaceType.Inlet
				local away = V3(at.X - pos.X, 0, at.Z - pos.Z)
				if away.Magnitude < 0.1 then away = V3(R() - 0.5, 0, R() - 0.5) end
				away = away.Unit * (3 + R() * 7) + V3(R() - 0.5, 0, R() - 0.5) * 3
				bricks[#bricks + 1] = {
					p = b, v = V3(away.X, 14 + R() * 12, away.Z),
					spin = V3((R() - 0.5) * 14, (R() - 0.5) * 14, (R() - 0.5) * 14),
					hh = sz.Y / 2, bounces = 0, done = false, yaw = R() * 6.28,
				}
			end
		end
	end
	hide(char)
	burst(pos, { Color = ColorSequence.new(white, red), Speed = NumberRange.new(40, 90) }, 60)

	local G = -90
	local t0, last = os.clock(), os.clock()
	while os.clock() - t0 < 0.85 do
		local now = os.clock()
		local dt = math.min(now - last, 0.05)
		last = now
		for _, b in ipairs(bricks) do
			if not b.done then
				local p = b.p
				b.v = b.v + V3(0, G * dt, 0)
				local np = p.Position + b.v * dt
				local floor = gp.Y + b.hh
				if np.Y <= floor then
					np = V3(np.X, floor, np.Z)
					if b.bounces < 2 and math.abs(b.v.Y) > 6 then
						b.v = V3(b.v.X * 0.5, -b.v.Y * 0.3, b.v.Z * 0.5)
						b.bounces += 1
						if R() < 0.3 then
							burst(np, { Color = ColorSequence.new(red, deep), Speed = NumberRange.new(4, 10), Lifetime = NumberRange.new(0.3, 0.6) }, 2)
						end
					else
						b.done = true
					end
				end
				if b.done or b.bounces > 0 then
					p.CFrame = CFrame.new(np) * ANG(0, b.yaw, 0)
				else
					local e = now - t0
					p.CFrame = CFrame.new(np) * ANG(b.spin.X * e, b.spin.Y * e, b.spin.Z * e)
				end
			end
		end
		RunService.Heartbeat:Wait()
	end
	task.wait(0.1)

	-- lego turns into red dust
	sfx(SND_BASS, 0.8, 0.5)
	local wind = V3(10, 4, (R() - 0.5) * 6)
	local mist = fxPart(Enum.PartType.Ball, ONE * 0.5, red, CFrame.new(V3(pos.X, gp.Y + 1, pos.Z)), 1, nil, 6)
	local em = stream(mist, { Color = ColorSequence.new(red, deep), Texture = TEX_SMOKE, LightEmission = 0.6, Size = NS(3, 9), Lifetime = NumberRange.new(1.2, 2.2), Speed = NumberRange.new(4, 14), Acceleration = wind * 0.4 + V3(0, 3, 0), Rate = 70 })
	embers(V3(pos.X, gp.Y, pos.Z), red, 30, 9, 14)
	for _, b in ipairs(bricks) do
		local p = b.p
		task.delay(R() * 0.4, function()
			p.Material = Enum.Material.Neon
			tween(p, 0.15, { Color = red })
			task.wait(0.08)
			tween(p, 0.6 + R() * 0.5, {
				Position = p.Position + wind * (0.5 + R()) + V3(0, 1 + R() * 5, (R() - 0.5) * 6),
				Size = ONE * 0.08, Transparency = 1, Color = deep,
				Orientation = V3(R(0, 360), R(0, 360), R(0, 360)),
			}, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
			if R() < 0.4 then
				burst(p.Position, { Color = ColorSequence.new(red, deep), Texture = TEX_SMOKE, LightEmission = 0.3, Speed = NumberRange.new(1, 6), Lifetime = NumberRange.new(0.9, 1.5), Acceleration = wind * 0.4, Size = NS(1.2, 3) }, 1)
			end
		end)
	end
	task.wait(1.3)
	em.Enabled = false
end)

-- 12. ASCEND (malaikat bersayap 3 lapis bulu, halo, naik ke cahaya) ----
add("Ascend", "{i:feather}", C3(255, 224, 130), function(char, pos, gp)
	local gold, white, pearl = C3(255, 214, 110), C3(255, 252, 240), C3(255, 236, 196)
	freezeParts(char)
	sfx(SND_PING, 1, 1.7)
	defSfx("boom", SFX.golden, 1.2, 1.2)
	sfx(SND_PING, 0.8, 2.4)
	dim(0.12, 3.6)
	flash(C3(255, 245, 210), 0.7, 0.3)
	shake(0.8, 1.5)
	light(pos, gold, 9, 70, 3.2)
	rays(gp + UP * 4, { gold, white }, 30, 52, 1.2)
	pillar(gp, gold, 110, 10, 2.8, 0.6)
	pillar(gp, white, 110, 4.5, 2.6, 0.2)
	ring(gp, gold, 40, 1)
	task.delay(0.25, function() ring(gp, white, 26, 0.9) end)
	local hrp = char:FindFirstChild("HumanoidRootPart")
	local rcf = hrp and hrp.CFrame or CFrame.new(pos)
	local _, yaw = rcf:ToEulerAnglesYXZ()
	local origin = rcf.Position
	local function base(side, rise)
		return CFrame.new(origin + UP * rise) * ANG(0, yaw, 0) * CFrame.new(side * 0.55, 1.6, 0.75) * ANG(0, side * rad(-18), 0)
	end
	-- tiga lapis bulu: primer (panjang), sekunder, penutup
	local ROWS = {
		{ n = 11, L0 = 4.4, L1 = 11.5, w = 0.58, z = 0.00, col = white, mat = Enum.Material.Neon, a0 = -30, a1 = 84, tip = true },
		{ n = 10, L0 = 3.2, L1 = 7.6, w = 0.74, z = -0.07, col = pearl, mat = Enum.Material.Neon, a0 = -12, a1 = 78 },
		{ n = 9, L0 = 2.2, L1 = 4.6, w = 0.86, z = -0.14, col = white, mat = Enum.Material.SmoothPlastic, a0 = 4, a1 = 72 },
	}
	local feathers = {}
	for side = -1, 1, 2 do
		for _, row in ipairs(ROWS) do
			for k = 1, row.n do
				local u = (k - 1) / (row.n - 1)
				local L = row.L0 + (row.L1 - row.L0) * math.sin(u * PI * 0.85 + 0.12)
				local f = {
					side = side, theta = rad(row.a0 + (row.a1 - row.a0) * u), L = L, z = row.z, u = u,
					p = fxPart(Enum.PartType.Block, V3(L, 0.07, row.w * (0.9 + 0.25 * u)), row.col:Lerp(gold, u * 0.35), CFrame.new(origin), 1, row.mat, 9),
				}
				if row.tip then
					f.tip = fxPart(Enum.PartType.Block, V3(1.1, 0.09, row.w * 0.8), gold, CFrame.new(origin), 1, Enum.Material.Neon, 9)
				end
				feathers[#feathers + 1] = f
			end
		end
	end
	local function place(f, e, flap, rise, alpha)
		local th = rad(98) + (f.theta - rad(98)) * e + flap * (0.4 + f.u * 0.6)
		local cf = base(f.side, rise) * ANG(0, 0, f.side * th)
		f.p.CFrame = cf * CFrame.new(f.side * f.L / 2, 0, f.z)
		f.p.Transparency = alpha
		if f.tip then
			f.tip.CFrame = cf * CFrame.new(f.side * (f.L - 0.5), 0, f.z)
			f.tip.Transparency = alpha
		end
	end
	local parts, orig = bodyParts(char), {}
	for i, p in ipairs(parts) do
		orig[i] = p.CFrame
		tween(p, 0.7, { Color = white })
	end
	local halo = fxPart(Enum.PartType.Cylinder, V3(0.16, 3.4, 3.4), gold, CFrame.new(origin + UP * 3.7) * ANG(0, 0, PI / 2), 1, Enum.Material.Neon, 9)
	local halo2 = fxPart(Enum.PartType.Cylinder, V3(0.1, 4.4, 4.4), white, CFrame.new(origin + UP * 3.7) * ANG(0, 0, PI / 2), 1, Enum.Material.Neon, 9)
	local core = fxPart(Enum.PartType.Ball, ONE, white, CFrame.new(origin + UP * 1.5), 1, nil, 9)
	local sparks = stream(core, { Color = ColorSequence.new(white, gold), Size = NS(0.9, 0), Lifetime = NumberRange.new(0.8, 1.6), Speed = NumberRange.new(2, 8), Rate = 70, Acceleration = V3(0, -2, 0) })
	local T, t0, nextShed = 3.6, os.clock(), 0
	while true do
		local t = os.clock() - t0
		if t >= T then break end
		local ue = math.clamp(t / 0.8, 0, 1)
		local e = 1 + 2.2 * (ue - 1) ^ 3 + 1.2 * (ue - 1) ^ 2
		e = math.clamp(e, 0, 1.12)
		local flap = (t > 0.8 and t < 2.9) and math.sin((t - 0.8) * 5.4) * rad(17) or 0
		local rise = (t > 0.9) and (28 * ((t - 0.9) / 2.7) ^ 2) or 0
		local fade = math.clamp((t - 2.8) / 0.8, 0, 1)
		local appear = 1 - math.clamp(t / 0.3, 0, 1) * 0.97
		local alpha = math.max(appear, fade)
		for _, f in ipairs(feathers) do place(f, e, flap, rise, alpha) end
		for i, p in ipairs(parts) do
			p.CFrame = orig[i] + UP * rise
			p.Transparency = fade
		end
		local pulse = 1 + math.sin(t * 6) * 0.06
		halo.Size = V3(0.16, 3.4 * pulse, 3.4 * pulse)
		halo2.Size = V3(0.1, 4.4 * pulse, 4.4 * pulse)
		halo.CFrame = CFrame.new(origin + UP * (3.7 + rise + math.sin(t * 3) * 0.12)) * ANG(0, 0, PI / 2)
		halo2.CFrame = halo.CFrame
		halo.Transparency = math.max(1 - math.clamp(t / 0.5, 0, 1), fade)
		halo2.Transparency = math.max(0.5 - math.clamp(t / 0.5, 0, 0.5), fade)
		core.Position = origin + UP * (1.5 + rise)
		if t > 0.8 and t < 2.9 and t > nextShed then
			nextShed = t + 0.1
			local src = feathers[R(1, #feathers)]
			local fp = src.p.Position
			local fl = fxPart(Enum.PartType.Block, V3(0.5 + R() * 0.7, 0.04, 0.16), (R() < 0.4) and gold or white, CFrame.new(fp) * ANG(R() * 6, R() * 6, R() * 6), 0.05, Enum.Material.Neon, 3)
			tween(fl, 2, { Position = fp - UP * (10 + R() * 6) + V3((R() - 0.5) * 8, 0, (R() - 0.5) * 8), Orientation = V3(R(0, 360), R(0, 360), R(0, 360)), Transparency = 1 }, Enum.EasingStyle.Sine)
		end
		RunService.Heartbeat:Wait()
	end
	sparks.Enabled = false
	for _, f in ipairs(feathers) do
		f.p:Destroy()
		if f.tip then f.tip:Destroy() end
	end
	halo:Destroy()
	halo2:Destroy()
	hide(char)
	local top = origin + UP * 28
	burst(top, { Color = ColorSequence.new(white, gold), Speed = NumberRange.new(10, 36), Lifetime = NumberRange.new(1.2, 2.2), Size = NS(1.4, 0), Acceleration = V3(0, 6, 0) }, 70)
	sphere(top, white, 26, 0.5, 0.3)
	ring(top, gold, 50, 0.8)
	light(top, gold, 10, 80, 1)
	sfx(SND_PING, 0.9, 2.1)
	popup(top, "ASCENDED", gold, 34)
end)

-- 13. SAKURA (new) ---------------------------------------------------
add("Sakura", "{i:flower-2}", C3(255, 170, 195), function(char, pos, gp)
	local cols = { C3(255, 183, 197), C3(255, 232, 238), C3(255, 150, 180), C3(190, 235, 170) }
	freezeParts(char)
	sfx(SND_PING, 0.8, 1.3)
	loopSfx(SFX.wind, 0.5, 2.6, 1.3)
	local petals = {}
	for i = 1, I(70) do
		petals[i] = {
			p = fxPart(Enum.PartType.Block, V3(0.6, 0.04, 0.42), cols[R(1, #cols)], CFrame.new(pos), 0.05),
			a = R() * 6.28, r = 1 + R() * 7, y = (R() - 0.5) * 4, s = 1 + R() * 2.5,
			rot = V3(R() * 6, R() * 6, R() * 6), h = 6 + R() * 16,
		}
	end
	for _, p in ipairs(bodyParts(char)) do
		tween(p, 1.6, { Transparency = 1, Size = p.Size * 0.3, Position = p.Position + UP * 2 }, Enum.EasingStyle.Sine)
	end
	burst(pos, { Color = ColorSequence.new(WHITE, cols[1]), Speed = NumberRange.new(4, 14), Lifetime = NumberRange.new(1.2, 2.2), Acceleration = V3(0, 3, 0) }, 50)
	ring(gp, cols[1], 28, 0.8)
	light(pos, cols[1], 4, 30, 1.8)
	flash(C3(255, 220, 232), 0.5, 0.15)
	local T, t0 = 2.6, os.clock()
	while true do
		local a = (os.clock() - t0) / T
		if a >= 1 then break end
		for _, o in ipairs(petals) do
			local ang = o.a + a * o.s * 5
			local rr = o.r * (0.4 + a * 1.1)
			o.p.CFrame = CFrame.new(pos + V3(math.cos(ang) * rr, o.y + a * o.h, math.sin(ang) * rr)) * ANG(o.rot.X + a * 6, o.rot.Y + a * 8, o.rot.Z)
			if a > 0.7 then o.p.Transparency = 0.05 + (a - 0.7) / 0.3 * 0.95 end
		end
		RunService.Heartbeat:Wait()
	end
	for _, o in ipairs(petals) do o.p:Destroy() end
	hide(char)
	burst(pos + UP * 10, { Color = ColorSequence.new(WHITE, cols[3]), Speed = NumberRange.new(10, 30) }, 40)
end)

-- 14. TOXIC (new) ----------------------------------------------------
add("Toxic", "{i:bomb}", C3(150, 255, 60), function(char, pos, gp)
	local lime, dark = C3(160, 255, 60), C3(50, 120, 25)
	freezeParts(char)
	sfx(SND_BASS, 1, 0.7)
	dim(0.12, 2.6)
	for _, p in ipairs(bodyParts(char)) do
		p.Material = Enum.Material.Neon
		tween(p, 0.5, { Color = lime })
	end
	light(pos, lime, 5, 32, 2.4)
	local function bubble(at, big)
		local b = fxPart(Enum.PartType.Ball, ONE * (0.3 + R() * (big and 1.6 or 0.8)), lime, CFrame.new(at), 0.35, Enum.Material.Glass)
		tween(b, 0.8 + R() * 0.9, { Position = at + V3((R() - 0.5) * 3, 3 + R() * 5, (R() - 0.5) * 3) })
		task.delay(0.6 + R() * 0.6, function() tween(b, 0.2, { Size = b.Size * 1.6, Transparency = 1 }) end)
	end
	for i = 1, I(18) do
		task.delay(i * 0.03, function() bubble(pos + V3((R() - 0.5) * 3, (R() - 0.5) * 4, (R() - 0.5) * 2)) end)
	end
	task.wait(0.6)
	sfx(SND_SNAP, 1, 0.5)
	defSfx("boom", SFX.acid, 2, 1)
	local puddle = fxPart(Enum.PartType.Cylinder, V3(0.2, 1, 1), lime, CFrame.new(gp) * ANG(0, 0, PI / 2), 0.25)
	tween(puddle, 1.4, { Size = V3(0.2, 18, 18) })
	for _, p in ipairs(bodyParts(char)) do
		tween(p, 1.2, { Size = V3(p.Size.X * 1.9, 0.15, p.Size.Z * 1.9), Position = V3(p.Position.X, gp.Y + 0.15, p.Position.Z), Color = dark }, Enum.EasingStyle.Bounce)
	end
	burst(gp, { Color = ColorSequence.new(lime, dark), Texture = TEX_SMOKE, LightEmission = 0.6, Speed = NumberRange.new(4, 14), Lifetime = NumberRange.new(1.2, 2), Acceleration = V3(0, 6, 0), Size = NS(2, 6) }, 20)
	for _ = 1, I(22) do
		task.delay(R() * 1.2, function() bubble(V3(pos.X + (R() - 0.5) * 12, gp.Y, pos.Z + (R() - 0.5) * 12), true) end)
	end
	task.wait(1.3)
	hide(char)
	boom(0.8, 1.5)
	defSfx("boom", SFX.acid, 1.4, 0.8)
	ring(gp, lime, 30, 0.6)
	shards(gp + UP, lime, 20, Enum.Material.Glass, 16, 0.5)
	flash(C3(190, 255, 130), 0.4, 0.3)
	shake(1.5, 0.3)
	tween(puddle, 1, { Transparency = 1 })
end)

-- 15. METEOR (hujan meteor, bom dampak, jamur asap, kawah lava) ------
function __rvT1_1.meteorNew(char, pos, gp)
	local orange, yellow, rock, ash = C3(255, 115, 30), C3(255, 225, 130), C3(46, 36, 32), C3(86, 80, 78)
	local ctr = V3(pos.X, gp.Y, pos.Z)
	freezeParts(char)
	dim(0.24, 3.6)
	riser(SND_BASS, 1.0, 0.4, 1.4, 1)
	sfx(SFX.wind, 0.9, 1.9)
	sfx(SND_BASS, 1, 0.45)
	-- tanda bahaya di tanah
	local mark = fxPart(Enum.PartType.Cylinder, V3(0.06, 30, 30), C3(255, 55, 40), CFrame.new(ctr + V3(0, 0.07, 0)) * ANG(0, 0, PI / 2), 0.5, Enum.Material.Neon, 4)
	tween(mark, 1, { Size = V3(0.06, 13, 13), Transparency = 0.1 }, Enum.EasingStyle.Sine)
	task.delay(1.1, function() tween(mark, 0.3, { Transparency = 1 }) end)
	-- meteor kecil pengawal
	for i = 1, 3 do
		task.delay(0.25 + i * 0.18, function()
			local a = R() * 6.28
			local land = ctr + V3(math.cos(a) * (9 + R() * 8), 0, math.sin(a) * (9 + R() * 8))
			local from = land + V3((R() - 0.5) * 40, 110, (R() - 0.5) * 40)
			local m = fxPart(Enum.PartType.Ball, ONE * 3.2, rock, CFrame.new(from), 0, Enum.Material.Slate, 3)
			local g = fxPart(Enum.PartType.Ball, ONE * 4.4, orange, CFrame.new(from), 0.5, nil, 3)
			stream(m, { Color = ColorSequence.new(yellow, orange), Texture = TEX_FIRE, Size = NS(4, 0), Lifetime = NumberRange.new(0.4, 0.7), Speed = NumberRange.new(0, 3), Rate = 120 })
			tween(m, 0.55, { Position = land }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			tween(g, 0.55, { Position = land }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			task.wait(0.55)
			m:Destroy()
			g:Destroy()
			sfx(SND_BOOM, 0.8, 0.9)
			ring(land + V3(0, 0.2, 0), orange, 18, 0.5)
			burst(land, { Color = ColorSequence.new(yellow, orange), Texture = TEX_FIRE, Speed = NumberRange.new(14, 38), Size = NS(2.4, 0), Lifetime = NumberRange.new(0.5, 1) }, 20)
			shards(land, rock, 8, Enum.Material.Slate, 18, 0.6)
			light(land, orange, 8, 36, 0.5)
			shake(1.6, 0.35)
		end)
	end
	-- meteor utama: inti batu, serpihan mengorbit, lidah api panjang
	local a = R() * PI * 2
	local from = ctr + V3(math.cos(a) * 80, 175, math.sin(a) * 80)
	local m = fxPart(Enum.PartType.Ball, ONE * 10, rock, CFrame.new(from), 0, Enum.Material.Slate, 5)
	local glow = fxPart(Enum.PartType.Ball, ONE * 13, orange, CFrame.new(from), 0.5, nil, 5)
	local tail = fxPart(Enum.PartType.Block, V3(8, 8, 60), orange, CFrame.new(from), 0.55, Enum.Material.Neon, 5)
	local tail2 = fxPart(Enum.PartType.Block, V3(4, 4, 80), yellow, CFrame.new(from), 0.35, Enum.Material.Neon, 5)
	local chunks = {}
	for i = 1, 6 do
		chunks[i] = { p = fxPart(Enum.PartType.Ball, ONE * (2 + R() * 2.2), (i % 2 == 0) and rock or C3(80, 40, 28), CFrame.new(from), 0, Enum.Material.Slate, 5), a = R() * 6.28, r = 7 + R() * 3, s = 2 + R() * 3, y = (R() - 0.5) * 6 }
	end
	stream(m, { Color = ColorSequence.new(yellow, orange), Texture = TEX_FIRE, Size = NS(10, 0), Lifetime = NumberRange.new(0.5, 0.9), Speed = NumberRange.new(0, 4), Rate = 200 })
	stream(m, { Color = ColorSequence.new(ash), Texture = TEX_SMOKE, LightEmission = 0, Size = NS(6, 15), Lifetime = NumberRange.new(1, 1.7), Speed = NumberRange.new(0, 3), Rate = 70 })
	local pl = Instance.new("PointLight")
	pl.Color, pl.Brightness, pl.Range = orange, 10, 80
	pl.Parent = m
	local T, t0 = 1.0, os.clock()
	while true do
		local t = (os.clock() - t0) / T
		if t >= 1 then break end
		local P = from:Lerp(pos, t * t)
		m.CFrame = CFrame.new(P) * ANG(t * 6, t * 4, 0)
		glow.Position = P
		local back = CFrame.lookAt(P, from)
		tail.CFrame = back * CFrame.new(0, 0, -30)
		tail2.CFrame = back * CFrame.new(0, 0, -40)
		for _, c in ipairs(chunks) do
			local ang = c.a + t * c.s * 6
			c.p.Position = P + V3(math.cos(ang) * c.r, c.y + math.sin(ang * 1.3) * 2, math.sin(ang) * c.r)
		end
		RunService.Heartbeat:Wait()
	end
	m:Destroy()
	glow:Destroy()
	tail:Destroy()
	tail2:Destroy()
	for _, c in ipairs(chunks) do c.p:Destroy() end
	-- dampak
	boom(2.4, 0.75)
	defSfx("boom", SFX.bhimpact, 1.7, 0.9)
	rays(pos, { orange, yellow, WHITE }, 50, 52, 0.9)
	flash(C3(255, 225, 180), 0.9, 0.9)
	punch(32, 0.8)
	shake(8, 1.5)
	light(pos, orange, 16, 110, 1.6)
	sphere(pos, WHITE, 24, 0.3, 0)
	sphere(pos, yellow, 40, 0.5, 0.1)
	sphere(pos, orange, 74, 0.8, 0.5, Enum.Material.ForceField)
	for i = 1, 4 do
		task.delay((i - 1) * 0.1, function() ring(ctr + V3(0, 0.2, 0), (i % 2 == 0) and orange or yellow, 34 + i * 20, 0.7) end)
	end
	local rim = fxPart(Enum.PartType.Cylinder, V3(0.18, 16, 16), orange, CFrame.new(ctr + V3(0, 0.04, 0)) * ANG(0, 0, PI / 2), 0.1, Enum.Material.Neon, 7)
	local crater = fxPart(Enum.PartType.Cylinder, V3(0.2, 12, 12), C3(22, 18, 16), CFrame.new(ctr + V3(0, 0.06, 0)) * ANG(0, 0, PI / 2), 0.03, Enum.Material.Slate, 7)
	tween(rim, 0.2, { Size = V3(0.18, 32, 32) })
	tween(crater, 0.2, { Size = V3(0.2, 25, 25) })
	task.delay(3.4, function()
		tween(rim, 1.6, { Transparency = 1 })
		tween(crater, 1.6, { Transparency = 1 })
	end)
	cracks(ctr, orange)
	-- jamur asap bertingkat
	for i = 1, 9 do
		task.delay(i * 0.06, function()
			local h = 3 + i * 4.6
			local sz = (i == 9) and 22 or (6 + i * 0.9)
			local s = fxPart(Enum.PartType.Ball, ONE * 3, (i > 6) and ash or C3(120, 70, 50), CFrame.new(ctr + V3((R() - 0.5) * 2, 0.5, (R() - 0.5) * 2)), 0.25, Enum.Material.SmoothPlastic, 5)
			tween(s, 1.4, { Position = ctr + V3(0, h, 0), Size = ONE * sz, Transparency = 1 }, Enum.EasingStyle.Quad)
		end)
	end
	-- serpihan panas melengkung lalu mendarat
	for _ = 1, I(16) do
		local dir = V3(R() - 0.5, 0, R() - 0.5).Unit
		local d = 14 + R() * 26
		local peak = ctr + dir * d * 0.5 + V3(0, 9 + R() * 12, 0)
		local land = ctr + dir * d + V3(0, 0.6, 0)
		local c = fxPart(Enum.PartType.Block, ONE * (0.8 + R() * 1.6), orange, CFrame.new(pos) * ANG(R() * 6, R() * 6, R() * 6), 0, Enum.Material.Neon, 5)
		tween(c, 0.5, { Position = peak, Orientation = V3(R(0, 360), R(0, 360), R(0, 360)) }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		task.delay(0.5, function()
			tween(c, 0.5, { Position = land }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			task.delay(0.5, function()
				tween(c, 1.4, { Color = rock, Transparency = 1 })
				burst(land, { Color = ColorSequence.new(yellow, orange), Speed = NumberRange.new(4, 14), Size = NS(1, 0), Lifetime = NumberRange.new(0.4, 0.8) }, 6)
			end)
		end)
	end
	shards(pos, rock, 26, Enum.Material.Slate, 44, 0.9)
	shards(pos, orange, 22, Enum.Material.Neon, 34, 0.5)
	burst(pos, { Color = ColorSequence.new(yellow, orange), Texture = TEX_FIRE, Speed = NumberRange.new(30, 76), Size = NS(4.5, 0), Lifetime = NumberRange.new(0.8, 1.6), Acceleration = V3(0, 12, 0) }, 50)
	burst(pos, { Color = ColorSequence.new(ash), Texture = TEX_SMOKE, LightEmission = 0, Speed = NumberRange.new(10, 30), Size = NS(5, 12), Lifetime = NumberRange.new(1.5, 2.6), Acceleration = V3(0, 10, 0) }, 30)
	embers(ctr + V3(0, 1, 0), yellow, 40, 24, 22)
	-- api kecil di sekitar kawah
	for i = 1, 6 do
		local a2 = i / 6 * 6.283
		local fp = fxPart(Enum.PartType.Ball, ONE, orange, CFrame.new(ctr + V3(math.cos(a2) * 12, 0.8, math.sin(a2) * 12)), 1, nil, 4)
		local em = stream(fp, { Color = ColorSequence.new(yellow, orange), Texture = TEX_FIRE, Size = NS(3, 0), Lifetime = NumberRange.new(0.5, 0.9), Speed = NumberRange.new(3, 8), Rate = 26, Spread = Vector2.new(20, 20), Acceleration = V3(0, 8, 0) })
		task.delay(2.6, function() em.Enabled = false end)
	end
	launchParts(char, pos, 58, 1.2, 14)
	popup(pos + V3(0, 6, 0), "IMPACT", orange, 36)
end
add("Meteor", "{i:sparkles}", C3(255, 120, 40), function(char, pos, gp)
	task.spawn(__rvT1_1.meteorRef, char, pos, gp)
	__rvT1_1.meteorNew(char, pos, gp)
end)

-- 16. CYCLONE (new) --------------------------------------------------
add("Cyclone", "{i:tornado}", C3(120, 225, 220), function(char, pos, gp)
	local teal, white = C3(120, 225, 220), C3(235, 255, 252)
	freezeParts(char)
	sfx(SND_BASS, 1, 0.8)
	dim(0.14, 2.4)
	riser(SND_BASS, 2, 0.5, 1.3, 0.8)
	loopSfx(SFX.wind, 1.3, 2.4, 1)
	flash(C3(200, 255, 250), 0.5, 0.15)
	shake(1.5, 2)
	light(pos, teal, 4, 40, 2.2)
	ring(gp, teal, 30, 0.7)
	local parts, pd = bodyParts(char), {}
	for i, p in ipairs(parts) do pd[i] = { a = R() * 6.28, r = 0.5 + R() * 1.5, t = p.Transparency } end
	local streaks = {}
	for i = 1, I(28) do
		streaks[i] = {
			p = fxPart(Enum.PartType.Block, V3(0.12, 0.12, 3 + R() * 4), white, CFrame.new(gp), 0.35),
			a = R() * 6.28, h = R(), sp = 4 + R() * 3, rad = 2 + R() * 3,
		}
	end
	local T, t0 = 2, os.clock()
	while true do
		local t = (os.clock() - t0) / T
		if t >= 1 then break end
		for i, p in ipairs(parts) do
			local d = pd[i]
			local ang, rr = d.a + t * 14, d.r + t * 5
			p.CFrame = CFrame.new(pos + V3(math.cos(ang) * rr, t * 26, math.sin(ang) * rr)) * ANG(t * 12, t * 9, 0)
			p.Transparency = math.max(d.t, math.clamp((t - 0.55) / 0.45, 0, 1))
		end
		for _, s in ipairs(streaks) do
			local hh = (s.h + t * 1.4) % 1
			local ang = s.a + t * s.sp * 3
			local rr = 1.5 + hh * s.rad * 2.5 * (0.4 + t)
			local at = V3(pos.X + math.cos(ang) * rr, gp.Y + hh * 30, pos.Z + math.sin(ang) * rr)
			s.p.CFrame = CFrame.lookAt(at, at + V3(-math.sin(ang), 0.15, math.cos(ang)))
			s.p.Transparency = 0.35 + ((t > 0.7) and (t - 0.7) / 0.3 * 0.65 or 0)
		end
		RunService.Heartbeat:Wait()
	end
	for _, s in ipairs(streaks) do s.p:Destroy() end
	hide(char)
	burst(pos + UP * 20, { Color = ColorSequence.new(white, teal), Speed = NumberRange.new(20, 60) }, 60)
	ring(gp, white, 34, 0.6)
	flash(C3(210, 255, 250), 0.4, 0.3)
	punch(10, 0.4)
end)

-- 17. MATRIX (new) ---------------------------------------------------
add("Matrix", "{i:laptop}", C3(50, 255, 110), function(char, pos, gp)
	local g = C3(50, 255, 110)
	local glyphs = { "0", "1", "{", "}", "#", "$", "%", "<", ">", "/", "=", "+" }
	freezeParts(char)
	sfx(SND_PING, 1, 0.4)
	defSfx("boom", SFX.laser, 0.9, 1.7)
	dim(0.16, 1.6)
	light(pos, g, 4, 30, 1.6)
	flash(C3(150, 255, 180), 0.4, 0.15)
	for _, p in ipairs(bodyParts(char)) do
		p.Material = Enum.Material.Neon
		p.Color = g
	end
	local plate = fxPart(Enum.PartType.Block, V3(9, 0.12, 9), g, CFrame.new(pos + UP * 4), 0.3)
	local function digit(at)
		local a = fxPart(Enum.PartType.Ball, ONE * 0.2, g, CFrame.new(at), 1, nil, 3)
		local bb = Instance.new("BillboardGui")
		bb.Size, bb.Adornee, bb.AlwaysOnTop = UDim2.fromOffset(28, 28), a, true
		bb.Parent = a
		local l = Instance.new("TextLabel")
		l.Size, l.BackgroundTransparency = UDim2.fromScale(1, 1), 1
		l.Text, l.Font, l.TextSize = glyphs[R(1, #glyphs)], Enum.Font.Code, 22
		l.TextColor3 = (R() < 0.2) and WHITE or g
		l.Parent = bb
		tween(a, 0.9 + R() * 0.9, { Position = at - V3(0, 6 + R() * 8, 0) }, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
		task.delay(0.4 + R() * 0.6, function() tween(l, 0.5, { TextTransparency = 1 }) end)
	end
	local function convert(p)
		local n = math.clamp(math.floor(p.Size.X * p.Size.Y * p.Size.Z * 0.6), 2, 8)
		for _ = 1, I(n) do
			digit(p.CFrame:PointToWorldSpace(V3((R() - 0.5) * p.Size.X, (R() - 0.5) * p.Size.Y, (R() - 0.5) * p.Size.Z)))
		end
		p.Transparency = 1
	end
	local list, done = bodyParts(char), {}
	local T, t0 = 0.9, os.clock()
	while true do
		local t = (os.clock() - t0) / T
		if t >= 1 then break end
		local y = pos.Y + 4 - t * 8
		plate.Position = V3(pos.X, y, pos.Z)
		for _, p in ipairs(list) do
			if not done[p] and p.Transparency < 1 and p.Position.Y > y then
				done[p] = true
				convert(p)
			end
		end
		RunService.Heartbeat:Wait()
	end
	for _, p in ipairs(list) do
		if not done[p] and p.Transparency < 1 then convert(p) end
	end
	tween(plate, 0.3, { Transparency = 1 })
	ring(gp, g, 26, 0.6)
	burst(pos, { Color = ColorSequence.new(g, WHITE), Speed = NumberRange.new(10, 30) }, 40)
	flash(C3(150, 255, 180), 0.3, 0.2)
end)

-- ====================== NEW EFFECTS ======================

-- 18. ORBITAL (laser from the sky)
add("Orbital", "{i:satellite}", C3(255, 226, 90), function(char, pos, gp)
	local yel, white, red = C3(255, 226, 90), C3(255, 252, 235), C3(255, 70, 50)
	freezeParts(char)
	dim(0.2, 2.8)
	local ret1 = fxPart(Enum.PartType.Cylinder, V3(0.2, 36, 36), red, CFrame.new(gp) * ANG(0, 0, PI / 2), 0.3)
	local ret2 = fxPart(Enum.PartType.Cylinder, V3(0.2, 22, 22), yel, CFrame.new(gp + V3(0, 0.03, 0)) * ANG(0, 0, PI / 2), 0.5)
	tween(ret1, 0.9, { Size = V3(0.2, 9, 9) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	tween(ret2, 0.9, { Size = V3(0.2, 5, 5) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	for k = 0, 3 do
		local d = V3(math.cos(k * PI / 2), 0, math.sin(k * PI / 2))
		local bar = fxPart(Enum.PartType.Block, V3(0.25, 0.1, 10), red, CFrame.lookAt(gp + d * 16, gp), 0.2)
		tween(bar, 0.9, { Position = gp + d * 5 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	end
	for k = 1, 7 do
		task.delay(k * 0.12, function() sfx(SND_PING, 0.7, 0.8 + k * 0.25) end)
	end
	task.wait(0.95)
	boom(2.3, 0.75)
	sfx(SND_PING, 1.2, 0.4)
	defSfx("boom", SFX.laser, 2.6, 1)
	flash(white, 0.9, 0.95)
	punch(24, 0.7)
	shake(5, 1.4)
	local H = 280
	local mid = gp + UP * (H / 2)
	local b1 = fxPart(Enum.PartType.Block, V3(10, H, 10), yel, CFrame.new(mid), 0.25)
	local b2 = fxPart(Enum.PartType.Block, V3(4.5, H, 4.5), white, CFrame.new(mid), 0)
	local b3 = fxPart(Enum.PartType.Block, V3(17, H, 17), red, CFrame.new(mid), 0.78)
	task.delay(0.35, function()
		tween(b1, 0.7, { Size = V3(0.3, H, 0.3), Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		tween(b2, 0.6, { Size = V3(0.2, H, 0.2), Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		tween(b3, 0.5, { Size = V3(1, H, 1), Transparency = 1 })
	end)
	for _, p in ipairs(bodyParts(char)) do
		p.Material = Enum.Material.Neon
		p.Color = white
		tween(p, 0.9, { Position = p.Position + V3((R() - 0.5) * 4, 14 + R() * 10, (R() - 0.5) * 4), Size = p.Size * 0.15, Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	end
	light(pos, yel, 14, 90, 1.2)
	ring(gp, yel, 50, 0.8)
	ring(gp, white, 30, 0.6)
	ring(gp, red, 70, 1.1)
	burst(gp, { Color = ColorSequence.new(white, yel), Speed = NumberRange.new(30, 90), Acceleration = V3(0, 20, 0), Lifetime = NumberRange.new(0.8, 1.6) }, 90)
	burst(gp, { Color = ColorSequence.new(C3(210, 210, 210)), Texture = TEX_SMOKE, LightEmission = 0.2, Speed = NumberRange.new(6, 22), Lifetime = NumberRange.new(1.4, 2.4), Acceleration = V3(0, 14, 0), Size = NS(4, 11) }, 24)
	rays(gp + UP * 3, { yel, white }, 30, 40, 0.6)
	embers(gp, yel, 40, 40, 16)
	local pool = fxPart(Enum.PartType.Cylinder, V3(0.2, 14, 14), C3(255, 120, 40), CFrame.new(gp + V3(0, 0.05, 0)) * ANG(0, 0, PI / 2), 0.15)
	tween(pool, 2, { Size = V3(0.2, 22, 22), Transparency = 1, Color = C3(60, 20, 10) })
end)

-- 19. GRAVITY (lempeng raksasa menghancurkan)
add("Gravity", "{i:pin}", C3(70, 215, 190), function(char, pos, gp)
	local teal, slate, white = C3(70, 215, 190), C3(40, 50, 58), C3(220, 255, 248)
	freezeParts(char)
	dim(0.18, 2.6)
	sfx(SND_BASS, 1.2, 0.35)
	riser(SND_BASS, 0.9, 0.3, 0.9, 1)
	ring(gp, teal, 30, 0.9, 0.3)
	local top = V3(pos.X, pos.Y + 55, pos.Z)
	local plate = fxPart(Enum.PartType.Cylinder, V3(2, 17, 17), slate, CFrame.new(top) * ANG(0, 0, PI / 2), 0, Enum.Material.Metal)
	local rim = fxPart(Enum.PartType.Cylinder, V3(2.4, 18, 18), teal, CFrame.new(top) * ANG(0, 0, PI / 2), 0.25)
	local hitAt = V3(pos.X, pos.Y + 2.4, pos.Z)
	tween(plate, 0.9, { Position = hitAt }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	tween(rim, 0.9, { Position = hitAt }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	task.wait(0.9)
	boom(2.2, 0.6)
	defSfx("boom", SFX.bhimpact, 1.5, 0.7)
	sfx(SND_SNAP, 1.4, 0.5)
	flash(teal, 0.6, 0.6)
	punch(16, 0.5)
	shake(5, 1)
	for _, p in ipairs(bodyParts(char)) do
		tween(p, 0.12, { Size = V3(p.Size.X * 1.9, 0.15, p.Size.Z * 1.9), Position = V3(p.Position.X, gp.Y + 0.15, p.Position.Z) })
	end
	cracks(gp, teal)
	ring(gp, teal, 64, 0.8)
	ring(gp, white, 38, 0.6)
	shards(gp + UP, C3(95, 105, 105), 26, Enum.Material.Slate, 28, 0.8)
	burst(gp, { Color = ColorSequence.new(C3(150, 160, 160)), Texture = TEX_SMOKE, LightEmission = 0, Speed = NumberRange.new(10, 34), Lifetime = NumberRange.new(1, 1.8), Size = NS(4, 10) }, 26)
	burst(gp, { Color = ColorSequence.new(white, teal), Speed = NumberRange.new(20, 60) }, 50)
	light(hitAt, teal, 8, 50, 1.2)
	task.wait(0.55)
	local away = V3(hitAt.X, hitAt.Y + 60, hitAt.Z)
	tween(plate, 0.7, { Position = away, Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	tween(rim, 0.7, { Position = away, Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	for _, p in ipairs(bodyParts(char)) do
		tween(p, 0.9, { Transparency = 1, Color = teal })
	end
	embers(gp, teal, 24, 10, 16)
end)

-- 20. CHRONO (time stops)
add("Chrono", "..", C3(120, 255, 190), function(char, pos, gp)
	local mint, gold, white = C3(120, 255, 190), C3(255, 214, 120), C3(235, 255, 245)
	freezeParts(char)
	dim(0.3, 3.4)
	sfx(SND_PING, 1, 0.4)
	sfx(SND_BASS, 1, 0.5)
	flash(mint, 0.4, 0.15)
	local face = CFrame.new(pos) * ANG(0, R() * 6.28, 0)
	local rimP = fxPart(Enum.PartType.Cylinder, V3(0.25, 1, 1), mint, face, 0.1)
	local disc = fxPart(Enum.PartType.Cylinder, V3(0.32, 1, 1), C3(20, 34, 32), face, 0.35)
	tween(rimP, 0.5, { Size = V3(0.25, 15, 15) }, Enum.EasingStyle.Back)
	tween(disc, 0.5, { Size = V3(0.32, 13.6, 13.6) }, Enum.EasingStyle.Back)
	local pieces = {}
	for h = 0, 11 do
		local th = h / 12 * PI * 2
		local big = (h % 3 == 0)
		local tk = fxPart(Enum.PartType.Block, V3(0.4, big and 1.3 or 0.7, 0.4), big and gold or white,
			face * CFrame.new(0.3, math.cos(th) * 6.1, math.sin(th) * 6.1) * ANG(th, 0, 0), 1)
		task.delay(0.2 + h * 0.03, function() tween(tk, 0.2, { Transparency = 0 }) end)
		pieces[#pieces + 1] = tk
	end
	local minute = fxPart(Enum.PartType.Block, V3(0.35, 5.4, 0.35), gold, face, 1)
	local hour = fxPart(Enum.PartType.Block, V3(0.45, 3.4, 0.45), white, face, 1)
	task.delay(0.4, function()
		tween(minute, 0.2, { Transparency = 0 })
		tween(hour, 0.2, { Transparency = 0 })
	end)
	pieces[#pieces + 1] = minute
	pieces[#pieces + 1] = hour
	local cubes = {}
	for i = 1, I(36) do
		local dir = V3(R() - 0.5, R() - 0.5, R() - 0.5).Unit
		local c = fxPart(Enum.PartType.Block, ONE * (0.3 + R() * 0.5), (R() < 0.5) and gold or mint,
			CFrame.new(pos + dir * (2 + R() * 6)) * ANG(R() * 6, R() * 6, R() * 6), 1, Enum.Material.Glass)
		cubes[i] = { p = c, dir = dir }
		tween(c, 0.5, { Transparency = 0.15 })
	end
	local parts, pd = bodyParts(char), {}
	for i, p in ipairs(parts) do
		pd[i] = { pos = p.Position, v = V3((R() - 0.5) * 3, (R() - 0.3) * 3, (R() - 0.5) * 3) }
	end
	local t0, lastTick = os.clock(), 0
	local T = 1.6
	while true do
		local now = os.clock()
		local t = (now - t0) / T
		if t >= 1 then break end
		minute.CFrame = face * CFrame.new(0.45, 0, 0) * ANG(-(t * t) * PI * 16, 0, 0) * CFrame.new(0, 2.7, 0)
		hour.CFrame = face * CFrame.new(0.5, 0, 0) * ANG(-(t * t) * PI * 2.4, 0, 0) * CFrame.new(0, 1.7, 0)
		for i, p in ipairs(parts) do p.Position = pd[i].pos + pd[i].v * (t * 0.6) end
		if now - lastTick > 0.18 then
			lastTick = now
			sfx(SND_SNAP, 0.5, 1.5 + t * 1.5)
		end
		RunService.Heartbeat:Wait()
	end
	boom(1.6, 1)
	defSfx("boom", SFX.golden, 1.1, 1.2)
	flash(white, 0.5, 0.7)
	punch(16, 0.5)
	shake(3, 0.6)
	hide(char)
	tween(rimP, 0.6, { Transparency = 1 })
	tween(disc, 0.6, { Transparency = 1 })
	for _, o in ipairs(pieces) do
		local away = o.Position - pos
		if away.Magnitude > 0.1 then
			tween(o, 0.6, { Position = o.Position + away.Unit * 14, Transparency = 1 })
		else
			tween(o, 0.6, { Transparency = 1 })
		end
	end
	for _, c in ipairs(cubes) do
		tween(c.p, 0.8, { Position = c.p.Position + c.dir * (20 + R() * 20), Transparency = 1, Orientation = V3(R(0, 360), R(0, 360), R(0, 360)) })
	end
	launchParts(char, pos, 26, 0.9, 10)
	ring(gp, mint, 44, 0.7)
	ring(gp, gold, 30, 0.5)
	rays(pos, { mint, gold, white }, 30, 36, 0.6)
	burst(pos, { Color = ColorSequence.new(gold, mint), Speed = NumberRange.new(20, 60) }, 60)
end)

-- 21. SHADOW (ditarik bayangan)
add("Shadow", "{i:moon}", C3(150, 105, 235), function(char, pos, gp)
	local vio, ink = C3(150, 105, 235), C3(10, 8, 16)
	freezeParts(char)
	dim(0.3, 3.2)
	sfx(SND_BASS, 1.2, 0.3)
	sfx(SND_PING, 0.6, 0.3)
	flash(C3(120, 80, 200), 0.4, 0.12)
	local ctr = V3(pos.X, gp.Y + 0.06, pos.Z)
	local pit = fxPart(Enum.PartType.Cylinder, V3(0.15, 1, 1), ink, CFrame.new(ctr) * ANG(0, 0, PI / 2), 0, Enum.Material.SmoothPlastic)
	local rimP = fxPart(Enum.PartType.Cylinder, V3(0.12, 1, 1), vio, CFrame.new(ctr - V3(0, 0.02, 0)) * ANG(0, 0, PI / 2), 0.2)
	tween(rimP, 0.6, { Size = V3(0.12, 17, 17) })
	tween(pit, 0.6, { Size = V3(0.15, 14.5, 14.5) })
	local parts, pd = bodyParts(char), {}
	for i, p in ipairs(parts) do
		p.Material = Enum.Material.SmoothPlastic
		tween(p, 0.4, { Color = ink })
		pd[i] = { cf = p.CFrame, size = p.Size, tr = p.Transparency }
	end
	local nT = I(10)
	local tends = {}
	for i = 1, nT do
		local segs = {}
		for s = 1, 9 do
			local glow = (s % 2 == 0)
			segs[s] = fxPart(Enum.PartType.Ball, ONE * (1.1 - s * 0.09), glow and vio or ink, CFrame.new(ctr), 0, glow and Enum.Material.Neon or Enum.Material.SmoothPlastic)
		end
		tends[i] = { segs = segs, a = i / nT * 6.28 + R() * 0.3, r = 6 + R() * 3, ph = R() * 6 }
	end
	local eyeL = fxPart(Enum.PartType.Block, V3(0.5, 0.18, 0.12), WHITE, CFrame.new(pos + V3(-0.45, 1.6, 0)), 1)
	local eyeR = fxPart(Enum.PartType.Block, V3(0.5, 0.18, 0.12), WHITE, CFrame.new(pos + V3(0.45, 1.6, 0)), 1)
	local T, t0 = 1.7, os.clock()
	while true do
		local t = (os.clock() - t0) / T
		if t >= 1 then break end
		local grow = math.clamp(t * 2.5, 0, 1)
		for _, td in ipairs(tends) do
			for s, seg in ipairs(td.segs) do
				local rad = td.r * (1 - 0.75 * t) - s * 0.3
				local a = td.a + math.sin(t * 9 + s * 0.6 + td.ph) * 0.06 * s
				seg.Position = V3(pos.X + math.cos(a) * rad, gp.Y + 0.4 + s * 1.3 * grow, pos.Z + math.sin(a) * rad)
			end
		end
		local sink = t * t
		for i, p in ipairs(parts) do
			local d = pd[i]
			p.CFrame = d.cf + V3(0, -sink * 6, 0)
			p.Size = d.size * (1 - 0.7 * sink)
		end
		local on = (t > 0.3 and t < 0.8 and (math.floor(t * 14) % 3 ~= 0))
		eyeL.Transparency = on and 0 or 1
		eyeR.Transparency = on and 0 or 1
		RunService.Heartbeat:Wait()
	end
	for _, td in ipairs(tends) do
		for _, seg in ipairs(td.segs) do seg:Destroy() end
	end
	eyeL:Destroy()
	eyeR:Destroy()
	hide(char)
	boom(1.6, 0.6)
	flash(C3(120, 80, 200), 0.4, 0.3)
	shake(2.5, 0.6)
	ring(gp, vio, 36, 0.7)
	burst(ctr, { Color = ColorSequence.new(C3(22, 16, 34)), Texture = TEX_SMOKE, LightEmission = 0, Speed = NumberRange.new(10, 34), Lifetime = NumberRange.new(1.2, 2.2), Acceleration = V3(0, 8, 0), Size = NS(4, 12) }, 34)
	burst(ctr, { Color = ColorSequence.new(WHITE, vio), Speed = NumberRange.new(20, 60), Acceleration = V3(0, 25, 0) }, 60)
	rays(ctr + UP * 2, { vio, WHITE }, 24, 30, 0.6)
	tween(pit, 0.5, { Size = V3(0.15, 0.5, 0.5), Transparency = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
	tween(rimP, 0.5, { Size = V3(0.12, 0.5, 0.5), Transparency = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
end)

-- 22. DRAGON (v7: naga timur - kepala, tanduk, taring, sisik, kaki, cakar) ---
add("Dragon", "{i:flame}", C3(60, 230, 150), function(char, pos, gp)
	local jade, deep, pale, gold, white = C3(34, 176, 112), C3(12, 70, 56), C3(170, 255, 214), C3(255, 214, 120), C3(242, 255, 248)
	local belly = C3(236, 226, 168)
	freezeParts(char)
	dim(0.16, 3.6)
	sfx(SND_BASS, 1.3, 0.4)
	riser(SND_BASS, 2.2, 0.5, 1.3, 1)
	loopSfx(SFX.wind, 0.9, 2.8, 1.1)
	local a0 = R() * 6.28
	local function path(s)
		if s < 0.6 then
			local k = s / 0.6
			local r = 45 - 40 * k ^ 1.3
			local ang = a0 + k * PI * 4
			return V3(pos.X + math.cos(ang) * r, gp.Y + 25 - 24 * k, pos.Z + math.sin(ang) * r)
		else
			local k = (s - 0.6) / 0.4
			local r = 5 - 4 * k
			local ang = a0 + PI * 4 + k * PI * 3
			return V3(pos.X + math.cos(ang) * r, gp.Y + 1 + 46 * k ^ 1.4, pos.Z + math.sin(ang) * r)
		end
	end
	local function frame(s)
		local p = path(s)
		local d = path(math.min(s + 0.004, 1)) - path(math.max(s - 0.004, 0))
		local t = (d.Magnitude < 0.001) and V3(0, 1, 0) or d.Unit
		local upv = (math.abs(t.Y) > 0.95) and V3(1, 0, 0) or UP
		return CFrame.lookAt(p, p + t, upv)
	end

	local trOf = {}
	local function mk(shape, size, color, mat, tr)
		local p = fxPart(shape, size, color, CFrame.new(path(0)), 1, mat or Enum.Material.Metal, 12)
		trOf[p] = tr or 0
		return p
	end
	local function reveal(list)
		for _, p in ipairs(list) do p.Transparency = trOf[p] end
	end
	local B, CYL = Enum.PartType.Block, Enum.PartType.Cylinder
	local METAL, NEON, PLASTIC = Enum.Material.Metal, Enum.Material.Neon, Enum.Material.SmoothPlastic

	-- badan: silinder bersisik + perut krem + duri punggung + kaki bercakar
	local N = I(40)
	local GAP = 0.0085
	local SEGLEN = 4.9
	local segs = {}
	local legAt = { [math.max(3, math.floor(N * 0.2))] = true, [math.max(5, math.floor(N * 0.55))] = true }
	for i = 1, N do
		local u = i / N
		local d = (u < 0.2) and (2.2 + 1.2 * (u / 0.2)) or (3.4 * (1 - (u - 0.2) / 0.8 * 0.85))
		local col = jade:Lerp(deep, u * 0.8)
		local sg = { d = d, sh = d * 0.6 }
		sg.body = mk(CYL, V3(SEGLEN, d, d), col, METAL, 0)
		sg.body.Reflectance = 0.12
		sg.belly = mk(CYL, V3(SEGLEN * 0.9, d * 0.62, d * 0.62), belly, PLASTIC, 0)
		sg.spike = mk(B, V3(0.16, sg.sh, 0.9), (i % 2 == 0) and gold or pale, NEON, 0.05)
		sg.parts = { sg.body, sg.belly, sg.spike }
		if legAt[i] then
			sg.legs = {}
			for _, side in ipairs({ -1, 1 }) do
				local leg = { side = side, upper = mk(B, V3(0.45, 2.2, 0.45), col, METAL, 0), claws = {} }
				sg.parts[#sg.parts + 1] = leg.upper
				for k = 1, 3 do
					local c = mk(B, V3(0.16, 0.16, 1.0), white, METAL, 0)
					leg.claws[k] = c
					sg.parts[#sg.parts + 1] = c
				end
				sg.legs[#sg.legs + 1] = leg
			end
		end
		if i % 8 == 0 then
			stream(sg.body, { Color = ColorSequence.new(white, jade), Size = NS(1.2, 0), Lifetime = NumberRange.new(0.6, 1), Speed = NumberRange.new(1, 3), Rate = 10 })
		end
		segs[i] = sg
	end
	local fin = mk(B, V3(0.12, 3.2, 5), pale, NEON, 0.35)

	-- kepala
	local headParts, rigid, jawParts, whiskers = {}, {}, {}, {}
	local function hrig(size, color, mat, off, tr)
		local p = mk(B, size, color, mat, tr)
		headParts[#headParts + 1] = p
		rigid[#rigid + 1] = { p = p, off = off }
		return p
	end
	local function hjaw(size, color, mat, off)
		local p = mk(B, size, color, mat, 0)
		headParts[#headParts + 1] = p
		jawParts[#jawParts + 1] = { p = p, off = off }
	end
	local skull = hrig(V3(2.6, 2.0, 3.4), jade, METAL, CFrame.new(0, 0, 0))
	skull.Reflectance = 0.12
	hrig(V3(2.0, 1.2, 2.8), jade, METAL, CFrame.new(0, -0.35, -3.0))
	hrig(V3(2.2, 0.55, 0.8), deep, METAL, CFrame.new(0, 0.1, -4.45))
	hrig(V3(2.9, 0.35, 1.2), deep, METAL, CFrame.new(0, 1.05, -0.9) * ANG(-0.15, 0, 0))
	for _, sd in ipairs({ -1, 1 }) do
		hrig(V3(0.55, 0.4, 0.55), gold, NEON, CFrame.new(sd * 1.2, 0.5, -0.9), 0)
		hrig(V3(0.3, 0.25, 0.3), C3(8, 30, 24), PLASTIC, CFrame.new(sd * 0.55, 0.4, -4.7))
		hrig(V3(0.24, 0.85, 0.24), white, METAL, CFrame.new(sd * 0.8, -1.05, -4.3))
		hrig(V3(0.16, 0.5, 0.16), white, METAL, CFrame.new(sd * 0.45, -0.95, -4.55))
		local cur = CFrame.new(sd * 0.95, 1.0, 0.8) * ANG(0.9, sd * 0.25, 0)
		local lens, ths = { 1.6, 1.3, 1.0 }, { 0.5, 0.4, 0.3 }
		for k = 1, 3 do
			hrig(V3(ths[k], ths[k], lens[k]), pale, METAL, cur * CFrame.new(0, 0, lens[k] / 2))
			cur = cur * CFrame.new(0, 0, lens[k]) * ANG(0.3, sd * 0.1, 0)
		end
		for j = 1, 2 do
			local w = mk(B, V3(0.08, 0.08, 6.5), gold, NEON, 0.1)
			headParts[#headParts + 1] = w
			whiskers[#whiskers + 1] = { p = w, side = sd, j = j }
		end
	end
	for k = 1, 5 do
		hrig(V3(0.2, 1.2, 0.9), (k % 2 == 0) and gold or pale, NEON, CFrame.new(0, 1.1 + 0.05 * k, 1.4 + 0.95 * k) * ANG(0.6, 0, 0), 0.05)
	end
	hjaw(V3(1.8, 0.5, 3.3), C3(70, 200, 140), METAL, CFrame.new(0, -0.15, -1.7))
	for _, sd in ipairs({ -1, 1 }) do
		hjaw(V3(0.16, 0.45, 0.16), white, METAL, CFrame.new(sd * 0.55, 0.35, -2.8))
		hjaw(V3(0.16, 0.35, 0.16), white, METAL, CFrame.new(sd * 0.3, 0.3, -3.1))
	end
	local mouth = mk(Enum.PartType.Ball, ONE * 0.5, WHITE, NEON, 1)
	local pl = Instance.new("PointLight")
	pl.Color, pl.Brightness, pl.Range = pale, 6, 40
	pl.Parent = skull
	stream(skull, { Color = ColorSequence.new(white, jade), Size = NS(1.6, 0), Lifetime = NumberRange.new(0.4, 0.9), Speed = NumberRange.new(2, 8), Rate = 60 })
	local br = stream(mouth, { Color = ColorSequence.new(white, pale), Texture = TEX_FIRE, Size = NS(2.6, 0), Lifetime = NumberRange.new(0.4, 0.8), Speed = NumberRange.new(20, 45), Spread = Vector2.new(12, 12), Rate = 0 })
	br.EmissionDirection = Enum.NormalId.Front

	local function placeHead(hcf, open, tt)
		for _, r in ipairs(rigid) do r.p.CFrame = hcf * r.off end
		local jb = hcf * CFrame.new(0, -0.85, -0.9) * ANG(-open, 0, 0)
		for _, r in ipairs(jawParts) do r.p.CFrame = jb * r.off end
		for j, w in ipairs(whiskers) do
			w.p.CFrame = hcf * CFrame.new(w.side * 0.9, -0.3 - 0.25 * w.j, -3.8)
				* ANG(0.1 * math.sin(tt * 6 + j), w.side * (-0.35 + 0.25 * math.sin(tt * 7 + j)), 0) * CFrame.new(0, 0, 3.3)
		end
		mouth.CFrame = hcf * CFrame.new(0, -0.8, -5)
	end
	local function placeSeg(sg, cf)
		local d = sg.d
		sg.body.CFrame = cf * ANG(0, PI / 2, 0)
		sg.belly.CFrame = cf * CFrame.new(0, -d * 0.3, 0) * ANG(0, PI / 2, 0)
		sg.spike.CFrame = cf * CFrame.new(0, d * 0.5 + sg.sh * 0.4, 0.15) * ANG(0.45, 0, 0)
		if sg.legs then
			for _, leg in ipairs(sg.legs) do
				local base = cf * CFrame.new(leg.side * d * 0.5, -d * 0.35, 0) * ANG(0, 0, leg.side * 0.8)
				leg.upper.CFrame = base * CFrame.new(0, -1.1, 0)
				local foot = base * CFrame.new(0, -2.2, 0)
				for k, c in ipairs(leg.claws) do
					c.CFrame = foot * ANG(0.9, (k - 2) * 0.45, 0) * CFrame.new(0, 0, -0.5)
				end
			end
		end
	end

	reveal(headParts)
	local total = 1 + (N + 2) * GAP
	local T, t0, hit = 2.7, os.clock(), false
	local shown = {}
	while true do
		local now = os.clock()
		local t = (now - t0) / T
		if t >= 1 then break end
		local sh = t * total
		local open = math.clamp(1 - math.abs(sh - 0.6) / 0.07, 0, 1) * 0.75
		placeHead(frame(math.min(sh, 1)), open, now - t0)
		br.Rate = ((sh > 0.58 and sh < 0.68) and 320 or 0) * state.intensity
		for i = 1, N do
			local s = sh - i * GAP
			if s >= 0 then
				local sg = segs[i]
				if not shown[i] then
					shown[i] = true
					reveal(sg.parts)
				end
				placeSeg(sg, frame(math.min(s, 1)))
			end
		end
		local sf = sh - (N + 1) * GAP
		if sf >= 0 then
			if not shown.fin then
				shown.fin = true
				fin.Transparency = trOf[fin]
			end
			fin.CFrame = frame(math.min(sf, 1)) * CFrame.new(0, 0, 1.8)
		end
		if sh >= 0.62 and not hit then
			hit = true
			boom(1.7, 0.9)
			sfx(SND_PING, 1, 1.5)
			flash(pale, 0.6, 0.7)
			punch(22, 0.5)
			shake(4, 0.8)
			burst(pos, { Color = ColorSequence.new(white, jade), Speed = NumberRange.new(30, 80) }, 80)
			launchParts(char, pos, 30, 0.9, 10)
			ring(gp, jade, 44, 0.7)
			ring(gp, pale, 28, 0.5)
			rays(pos, { jade, pale, white }, 30, 40, 0.7)
		end
		RunService.Heartbeat:Wait()
	end
	br.Enabled = false
	for p in pairs(trOf) do tween(p, 0.4, { Transparency = 1 }) end
	burst(path(1), { Color = ColorSequence.new(white, jade), Speed = NumberRange.new(20, 60) }, 60)
end)

-- 23. SOLAR (becomes a sun then explodes)
add("Solar", "{i:sun}", C3(255, 196, 60), function(char, pos, gp)
	local core, yel, orange = C3(255, 250, 225), C3(255, 204, 70), C3(255, 110, 30)
	freezeParts(char)
	dim(0.22, 3)
	sfx(SND_BASS, 1.2, 0.6)
	riser(SND_PING, 1.3, 0.4, 1.5, 0.6)
	for _, p in ipairs(bodyParts(char)) do
		p.Material = Enum.Material.Neon
		tween(p, 0.6, { Color = yel })
		tween(p, 1.3, { Size = p.Size * 0.2, Position = pos }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	end
	local sun = fxPart(Enum.PartType.Ball, ONE * 2, core, CFrame.new(pos), 0)
	local corona = fxPart(Enum.PartType.Ball, ONE * 3, orange, CFrame.new(pos), 0.6)
	tween(sun, 1.3, { Size = ONE * 12 })
	tween(corona, 1.3, { Size = ONE * 18 })
	light(pos, yel, 12, 80, 2.4)
	local em = stream(sun, { Color = ColorSequence.new(core, orange), Texture = TEX_FIRE, Size = NS(3, 0), Lifetime = NumberRange.new(0.5, 1), Speed = NumberRange.new(4, 12), Rate = 80 })
	local spikes = {}
	for i = 1, I(16) do
		local dir = V3(R() - 0.5, R() - 0.5, R() - 0.5).Unit
		spikes[i] = {
			p = fxPart(Enum.PartType.Block, V3(0.3, 0.3, 1), (R() < 0.5) and yel or orange, CFrame.lookAt(pos, pos + dir), 0.1),
			dir = dir, len = 8 + R() * 12, ph = R() * 6,
		}
	end
	local T, t0 = 1.4, os.clock()
	while true do
		local t = (os.clock() - t0) / T
		if t >= 1 then break end
		local sr = 1 + 5 * math.min(t * 1.3, 1)
		for _, s in ipairs(spikes) do
			local l = s.len * math.clamp(t * 1.6, 0, 1) * (0.85 + 0.15 * math.sin(t * 20 + s.ph)) + 0.5
			local w = 0.3 + t * 0.4
			local c = pos + s.dir * (sr * 0.6 + l / 2)
			s.p.Size = V3(w, w, l)
			s.p.CFrame = CFrame.lookAt(c, c + s.dir)
		end
		shake(1.2 + t * 2, 0.1)
		RunService.Heartbeat:Wait()
	end
	em.Enabled = false
	hide(char)
	boom(2.2, 0.85)
	defSfx("boom", SFX.bhimpact, 1.4, 1.1)
	flash(core, 0.9, 1)
	punch(28, 0.7)
	shake(5, 1.2)
	sphere(pos, WHITE, 34, 0.4, 0)
	sphere(pos, yel, 60, 0.8, 0.2)
	tween(sun, 0.6, { Size = ONE * 34, Transparency = 1 })
	tween(corona, 0.8, { Size = ONE * 50, Transparency = 1 })
	for _, s in ipairs(spikes) do tween(s.p, 0.5, { Size = V3(0.05, 0.05, 60), Transparency = 1 }) end
	for i = 1, 3 do
		task.delay((i - 1) * 0.1, function() ring(gp, (i == 2) and orange or yel, 40 + i * 20, 0.8) end)
	end
	local vr = fxPart(Enum.PartType.Cylinder, V3(0.4, 2, 2), core, CFrame.new(pos) * ANG(0, R() * 6.28, 0), 0.1)
	tween(vr, 0.9, { Size = V3(0.3, 70, 70), Transparency = 1 })
	rays(pos, { core, yel, orange }, 60, 55, 0.9)
	burst(pos, { Color = ColorSequence.new(core, yel), Texture = TEX_FIRE, Speed = NumberRange.new(40, 100), Size = NS(5, 0), Lifetime = NumberRange.new(0.8, 1.6), Acceleration = V3(0, -30, 0) }, 90)
	embers(gp, yel, 50, 40, 36)
end)

-- 24. PORTAL (ditelan portal)
add("Portal", "{i:sparkles}", C3(255, 150, 45), function(char, pos, gp)
	local orange, blue, void = C3(255, 150, 45), C3(70, 185, 255), Color3.new(0, 0, 0)
	freezeParts(char)
	dim(0.2, 2.8)
	sfx(SND_BASS, 1, 0.4)
	riser(SND_PING, 1, 0.4, 1.4, 0.7)
	local ctr = V3(pos.X, gp.Y + 0.08, pos.Z)
	local roll = ANG(0, 0, PI / 2)
	local orng = fxPart(Enum.PartType.Cylinder, V3(0.15, 1, 1), orange, CFrame.new(ctr) * roll, 0.1)
	local blu = fxPart(Enum.PartType.Cylinder, V3(0.15, 1, 1), blue, CFrame.new(ctr + V3(0, 0.02, 0)) * roll, 0.15)
	local inner = fxPart(Enum.PartType.Cylinder, V3(0.2, 1, 1), void, CFrame.new(ctr + V3(0, 0.04, 0)) * roll, 0, Enum.Material.SmoothPlastic)
	tween(orng, 0.5, { Size = V3(0.15, 18, 18) }, Enum.EasingStyle.Back)
	tween(blu, 0.5, { Size = V3(0.15, 14.5, 14.5) }, Enum.EasingStyle.Back)
	tween(inner, 0.5, { Size = V3(0.2, 12, 12) }, Enum.EasingStyle.Back)
	light(ctr + UP * 2, orange, 6, 40, 2)
	local orb = {}
	for i = 1, I(26) do
		local col = (i % 2 == 0) and orange or blue
		local p = fxPart(Enum.PartType.Ball, ONE * 0.5, col, CFrame.new(ctr), 0)
		local a0 = Instance.new("Attachment")
		a0.Position = V3(0, 0.4, 0)
		a0.Parent = p
		local a1 = Instance.new("Attachment")
		a1.Position = V3(0, -0.4, 0)
		a1.Parent = p
		local tr = Instance.new("Trail")
		tr.Attachment0, tr.Attachment1 = a0, a1
		tr.Lifetime, tr.LightEmission, tr.FaceCamera = 0.5, 1, true
		tr.Color = ColorSequence.new(col, WHITE)
		tr.Transparency = NumberSequence.new(0.1, 1)
		tr.WidthScale = NumberSequence.new(1, 0)
		tr.Parent = p
		orb[i] = { p = p, a = R() * 6.28, r = 3 + R() * 6, s = 7 + R() * 5, y = R() * 1.2 }
	end
	local vparts = {}
	for i, p in ipairs(bodyParts(char)) do
		local rel = p.Position - ctr
		vparts[i] = { p = p, size = p.Size, col = p.Color, tr = p.Transparency, dist = V3(rel.X, 0, rel.Z).Magnitude, y = rel.Y, a = math.atan2(rel.Z, rel.X) }
	end
	local T, t0, last = 1.5, os.clock(), os.clock()
	while true do
		local now = os.clock()
		local t = (now - t0) / T
		if t >= 1 then break end
		local dt = math.min(now - last, 0.05)
		last = now
		for _, o in ipairs(orb) do
			o.a += o.s * dt * (1 + t)
			local rr = o.r * (1 - 0.3 * t)
			o.p.Position = ctr + V3(math.cos(o.a) * rr, 0.3 + o.y * (1 - t), math.sin(o.a) * rr)
		end
		local vu = math.clamp((t - 0.15) / 0.85, 0, 1) ^ 1.4
		if vu > 0 then
			for i, v in ipairs(vparts) do
				local rr = v.dist * (1 - 0.8 * vu)
				local ang = v.a + vu * 9
				local y = v.y * (1 - vu) - 3 * vu
				v.p.CFrame = CFrame.new(ctr + V3(math.cos(ang) * rr, y, math.sin(ang) * rr)) * ANG(vu * 4, vu * 6, 0)
				v.p.Size = v.size * (1 - 0.75 * vu)
				v.p.Color = v.col:Lerp((i % 2 == 0) and orange or blue, vu)
			end
		end
		RunService.Heartbeat:Wait()
	end
	for _, o in ipairs(orb) do o.p:Destroy() end
	hide(char)
	boom(1.8, 0.8)
	flash(C3(255, 220, 170), 0.6, 0.6)
	punch(18, 0.5)
	shake(3.5, 0.7)
	tween(orng, 0.3, { Size = V3(0.15, 1, 1), Transparency = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
	tween(blu, 0.3, { Size = V3(0.15, 1, 1), Transparency = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
	tween(inner, 0.3, { Size = V3(0.2, 1, 1), Transparency = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
	ring(ctr, orange, 40, 0.7)
	ring(ctr, blue, 28, 0.55)
	pillar(ctr, orange, 40, 4, 0.8, 0.3)
	burst(ctr, { Color = ColorSequence.new(orange, blue), Speed = NumberRange.new(20, 60), Acceleration = V3(0, 30, 0), Lifetime = NumberRange.new(0.9, 1.6) }, 90)
	rays(ctr + UP * 2, { orange, blue, WHITE }, 30, 34, 0.6)
end)

-- 25. PRISM (kristal pelangi)
add("Prism", "{i:gem}", C3(90, 240, 215), function(char, pos, gp)
	local rainbow = {
		C3(255, 90, 90), C3(255, 170, 60), C3(255, 235, 80),
		C3(90, 235, 120), C3(80, 200, 255), C3(120, 120, 255),
	}
	freezeParts(char)
	dim(0.12, 2.2)
	sfx(SND_PING, 1, 1.8)
	sfx(SND_SNAP, 1, 0.6)
	local crys = {}
	local nC = I(14)
	for i = 1, nC do
		local a, r, h = i / nC * 6.28 + R() * 0.3, 2 + R() * 3, 6 + R() * 9
		local base = V3(pos.X + math.cos(a) * r, gp.Y, pos.Z + math.sin(a) * r)
		local cf = CFrame.new(base) * ANG(0, -a, 0) * ANG(0, 0, -0.3)
		local c = fxPart(Enum.PartType.Block, V3(0.8, 0.2, 0.8), rainbow[R(1, #rainbow)], cf, 0.15, Enum.Material.Glass)
		tween(c, 0.3 + R() * 0.25, { Size = V3(0.8 + R() * 0.7, h, 0.8 + R() * 0.7), CFrame = cf * CFrame.new(0, h / 2, 0) })
		crys[#crys + 1] = c
	end
	ring(gp, rainbow[5], 26, 0.6)
	for _, p in ipairs(bodyParts(char)) do
		p.Material = Enum.Material.Glass
		tween(p, 0.6, { Color = rainbow[R(1, #rainbow)] })
	end
	light(pos, C3(200, 255, 245), 6, 40, 1.3)
	task.wait(1)
	boom(1.6, 1.3)
	defSfx("boom", SFX.golden, 1.3, 1.5)
	sfx(SND_PING, 1.2, 2.2)
	hide(char)
	for _, c in ipairs(crys) do tween(c, 0.5, { Transparency = 1 }) end
	for i, col in ipairs(rainbow) do
		shards(pos, col, 8, Enum.Material.Glass, 30, 0.5)
		burst(pos, { Color = ColorSequence.new(col, WHITE), Speed = NumberRange.new(20, 60) }, 16)
		task.delay(i * 0.06, function() ring(gp, col, 30 + i * 8, 0.7) end)
	end
	rays(pos, rainbow, 60, 50, 0.8)
	flash(WHITE, 0.5, 0.6)
	punch(16, 0.5)
	shake(2.5, 0.5)
end)

for _, n in ipairs({ "Orbital", "Gravity", "Chrono", "Shadow", "Dragon", "Solar", "Portal", "Prism" }) do
	byName[n].tag = nil
end
byName["Black Hole"].tag = "HOT"
byName["Slash"].tag = "HOT"

-- ====================== NEW EFFECTS v6 ======================

-- 26. ECLIPSE (bulan hitam menyedot)
add("Eclipse", "{i:moon}", C3(255, 105, 70), function(char, pos, gp)
	local ember, white, void = C3(255, 105, 70), C3(255, 238, 220), Color3.new(0, 0, 0)
	freezeParts(char)
	dim(0.38, 3.8)
	sfx(SND_BASS, 1.3, 0.28)
	riser(SND_BASS, 1.6, 0.25, 0.9, 1.2)
	loopSfx(SFX.wind, 0.6, 2.4, 0.6)
	local sky = pos + V3(0, 70, 0)
	local moon = fxPart(Enum.PartType.Ball, ONE * 2, void, CFrame.new(sky), 0, Enum.Material.SmoothPlastic)
	local halo = fxPart(Enum.PartType.Ball, ONE * 3, ember, CFrame.new(sky), 0.6)
	local disc = fxPart(Enum.PartType.Cylinder, V3(0.5, 3, 3), white, CFrame.new(sky) * ANG(0, 0, PI / 2), 0.35)
	tween(moon, 1.3, { Size = ONE * 30 })
	tween(halo, 1.3, { Size = ONE * 42 })
	tween(disc, 1.3, { Size = V3(0.5, 64, 64) })
	light(sky, ember, 10, 140, 3)
	local mark = fxPart(Enum.PartType.Cylinder, V3(0.2, 30, 30), ember, CFrame.new(gp) * ANG(0, 0, PI / 2), 0.4)
	tween(mark, 1.3, { Size = V3(0.2, 8, 8), Transparency = 0.1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	for _, p in ipairs(bodyParts(char)) do
		tween(p, 1.3, { Position = p.Position + V3(0, 2.5, 0) }, Enum.EasingStyle.Sine)
	end
	task.wait(1.35)
	boom(2.2, 0.7)
	flash(white, 0.9, 0.9)
	punch(24, 0.7)
	shake(5, 1.6)
	local len = sky.Y - gp.Y
	local mid = gp + UP * (len / 2)
	local b1 = fxPart(Enum.PartType.Block, V3(9, len, 9), ember, CFrame.new(mid), 0.25)
	local b2 = fxPart(Enum.PartType.Block, V3(3.6, len, 3.6), white, CFrame.new(mid), 0)
	tween(b1, 1.3, { Size = V3(0.4, len, 0.4), Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	tween(b2, 1.1, { Size = V3(0.2, len, 0.2), Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	ring(gp, ember, 56, 0.9)
	ring(gp, white, 34, 0.6)
	for _, p in ipairs(bodyParts(char)) do
		p.Material = Enum.Material.Neon
		p.Color = ember
		tween(p, 1.1, { Position = sky + V3((R() - 0.5) * 4, 0, (R() - 0.5) * 4), Size = p.Size * 0.2, Transparency = 0.4 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	end
	burst(gp, { Color = ColorSequence.new(white, ember), Speed = NumberRange.new(30, 80), Acceleration = V3(0, 30, 0) }, 70)
	embers(gp, ember, 40, 50, 12)
	task.wait(1.1)
	hide(char)
	tween(moon, 0.35, { Size = ONE * 3 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
	tween(halo, 0.35, { Size = ONE * 5, Transparency = 1 })
	tween(disc, 0.35, { Size = V3(0.5, 6, 6), Transparency = 1 })
	task.wait(0.35)
	boom(1.8, 1)
	flash(ember, 0.6, 0.6)
	ring(sky, ember, 90, 1)
	ring(sky, white, 60, 0.8)
	burst(sky, { Color = ColorSequence.new(white, ember), Speed = NumberRange.new(40, 110) }, 100)
	rays(sky, { ember, white }, 50, 70, 1)
	tween(moon, 0.4, { Transparency = 1 })
end)

-- 27. BLADE STORM (pedang berputar menusuk)
add("Blade Storm", "{i:sword}", C3(205, 220, 240), function(char, pos, gp)
	local steel, edge, glow, brass = C3(185, 200, 220), C3(245, 250, 255), C3(120, 200, 255), C3(255, 215, 120)
	freezeParts(char)
	dim(0.18, 2.8)
	sfx(SND_SLASH, 1, 0.8)
	riser(SND_BASS, 1.6, 0.5, 1.2, 0.8)
	local nS = I(22)
	local swords = {}
	local function mk(size, color, mat)
		return fxPart(Enum.PartType.Block, size, color, CFrame.new(pos), 0, mat, 8)
	end
	for i = 1, nS do
		local blade = mk(V3(0.55, 0.12, 4.4), steel, Enum.Material.Metal)
		blade.Reflectance = 0.4
		local sharp = mk(V3(0.12, 0.14, 4.4), edge, Enum.Material.Neon)
		local guard = mk(V3(1.5, 0.22, 0.3), brass, Enum.Material.Metal)
		local grip = mk(V3(0.22, 0.22, 1.1), C3(60, 45, 40), Enum.Material.SmoothPlastic)
		local a0 = Instance.new("Attachment")
		a0.Position = V3(0, 0.3, -2.2)
		a0.Parent = blade
		local a1 = Instance.new("Attachment")
		a1.Position = V3(0, -0.3, -2.2)
		a1.Parent = blade
		local tr = Instance.new("Trail")
		tr.Attachment0, tr.Attachment1 = a0, a1
		tr.Lifetime, tr.LightEmission, tr.FaceCamera = 0.4, 1, true
		tr.Color = ColorSequence.new(WHITE, glow)
		tr.Transparency = NumberSequence.new(0.1, 1)
		tr.Parent = blade
		swords[i] = { b = blade, s = sharp, g = guard, r = grip, a = i / nS * PI * 2 + R() * 0.3, h = (R() - 0.5) * 8, ph = R() * 6 }
	end
	local function place(s, cf)
		local bcf = cf * CFrame.new(0, 0, -2.4)
		s.b.CFrame = bcf
		s.s.CFrame = bcf
		s.g.CFrame = cf * CFrame.new(0, 0, -0.1)
		s.r.CFrame = cf * CFrame.new(0, 0, 0.6)
	end
	local parts, pd = bodyParts(char), {}
	for i, p in ipairs(parts) do pd[i] = { cf = p.CFrame, col = p.Color } end
	ring(gp, glow, 30, 0.8)
	local T, t0, flashed = 1.9, os.clock(), false
	while true do
		local t = (os.clock() - t0) / T
		if t >= 1 then break end
		local ease = math.clamp((t - 0.35) / 0.5, 0, 1) ^ 1.6
		local rad = 8 - 6.4 * ease
		for _, s in ipairs(swords) do
			local ang = s.a + t * 6 + t * t * 14
			local y = s.h * (1 - ease) + math.sin(t * 10 + s.ph) * 0.5
			place(s, CFrame.lookAt(pos + V3(math.cos(ang) * rad, y, math.sin(ang) * rad), pos + V3(0, y * 0.2, 0)))
		end
		if t > 0.7 then
			if not flashed then
				flashed = true
				sfx(SND_SNAP, 1.2, 1.4)
				flash(glow, 0.4, 0.3)
			end
			for i, p in ipairs(parts) do
				p.CFrame = pd[i].cf + V3((R() - 0.5) * 0.5, (R() - 0.5) * 0.5, (R() - 0.5) * 0.5)
				p.Color = (R() < 0.4) and WHITE or pd[i].col
			end
		end
		RunService.Heartbeat:Wait()
	end
	boom(2, 0.9)
	sfx(SND_SLASH, 1.2, 1.2)
	flash(WHITE, 0.6, 0.8)
	punch(18, 0.5)
	shake(4, 0.8)
	launchParts(char, pos, 24, 0.9, 10)
	for _, s in ipairs(swords) do
		for _, o in ipairs({ s.b, s.s, s.g, s.r }) do
			local away = o.Position - pos
			if away.Magnitude < 0.1 then away = V3(0, 1, 0) end
			tween(o, 0.8, { Position = o.Position + away.Unit * (14 + R() * 12), Transparency = 1 })
		end
	end
	ring(gp, edge, 44, 0.7)
	ring(pos, glow, 30, 0.6)
	rays(pos, { edge, glow, WHITE }, 50, 46, 0.8)
	burst(pos, { Color = ColorSequence.new(WHITE, glow), Speed = NumberRange.new(30, 90) }, 80)
end)

-- 28. VOLCANO (gunung api meletus)
add("Volcano", "{i:mountain}", C3(255, 85, 30), function(char, pos, gp)
	local lava, yel, rock = C3(255, 85, 30), C3(255, 205, 80), C3(40, 30, 28)
	freezeParts(char)
	dim(0.2, 3.4)
	sfx(SND_BASS, 1.3, 0.3)
	shake(2.5, 1.2)
	local disc = fxPart(Enum.PartType.Cylinder, V3(0.2, 1, 1), lava, CFrame.new(gp + V3(0, 0.05, 0)) * ANG(0, 0, PI / 2), 0.2)
	tween(disc, 1, { Size = V3(0.2, 16, 16) })
	cracks(gp, lava)
	task.delay(0.4, function() cracks(gp, yel) end)
	for k = 1, 5 do
		task.delay(k * 0.18, function()
			sfx(SND_BOOM, 0.5, 0.4 + k * 0.05)
			burst(gp, { Color = ColorSequence.new(yel, lava), Texture = TEX_FIRE, Speed = NumberRange.new(8, 22), Size = NS(2, 0), Acceleration = V3(0, 20, 0) }, 8)
		end)
	end
	task.wait(1)
	local layers = { 15, 12, 9, 6, 3.5 }
	local cone = {}
	for i, d in ipairs(layers) do
		local c = fxPart(Enum.PartType.Cylinder, V3(2, d, d), rock, CFrame.new(V3(pos.X, gp.Y - 3, pos.Z)) * ANG(0, 0, PI / 2), 0, Enum.Material.Slate, 8)
		tween(c, 0.35, { Position = V3(pos.X, gp.Y + i * 1.8 - 0.8, pos.Z) })
		cone[i] = c
	end
	local top = V3(pos.X, gp.Y + 9.4, pos.Z)
	local lavaTop = fxPart(Enum.PartType.Cylinder, V3(0.4, 2.8, 2.8), lava, CFrame.new(top) * ANG(0, 0, PI / 2), 0.05)
	boom(2, 0.7)
	defSfx("boom", SFX.bhimpact, 1.2, 0.8)
	flash(lava, 0.8, 0.8)
	punch(20, 0.6)
	shake(5, 1.4)
	pillar(top, lava, 70, 5, 1.1, 0.25)
	pillar(top, yel, 70, 2, 0.9, 0)
	ring(gp, lava, 50, 0.8)
	ring(gp, yel, 30, 0.6)
	light(pos, lava, 12, 90, 1.5)
	local blobs = {}
	for i = 1, I(48) do
		local big = (i % 4 == 0)
		local b = fxPart(Enum.PartType.Ball, ONE * (0.6 + R() * (big and 2 or 1)), (R() < 0.5) and lava or yel, CFrame.new(top), 0, Enum.Material.Neon, 6)
		if big then
			stream(b, { Color = ColorSequence.new(yel, lava), Texture = TEX_FIRE, Size = NS(1.4, 0), Lifetime = NumberRange.new(0.3, 0.7), Speed = NumberRange.new(0, 3), Rate = 40 })
		end
		local a, sp = R() * 6.28, 6 + R() * 14
		blobs[#blobs + 1] = { p = b, v = V3(math.cos(a) * sp, 30 + R() * 30, math.sin(a) * sp), r = b.Size.X / 2, lava = true, sp = R() * 8 }
	end
	for _, p in ipairs(bodyParts(char)) do
		local a, sp = R() * 6.28, 4 + R() * 10
		blobs[#blobs + 1] = { p = p, v = V3(math.cos(a) * sp, 26 + R() * 24, math.sin(a) * sp), r = math.max(p.Size.X, p.Size.Y) / 2, lava = false, sp = R() * 8 }
	end
	local G, t0, last = -80, os.clock(), os.clock()
	while os.clock() - t0 < 1.6 do
		local now = os.clock()
		local dt = math.min(now - last, 0.05)
		last = now
		local e = now - t0
		for _, b in ipairs(blobs) do
			if not b.done then
				b.v = b.v + V3(0, G * dt, 0)
				local np = b.p.Position + b.v * dt
				local floor = gp.Y + b.r
				if np.Y <= floor then
					b.done = true
					np = V3(np.X, floor, np.Z)
					if b.lava then
						if R() < 0.6 then
							local sz = 2 + R() * 3
							local d = fxPart(Enum.PartType.Cylinder, V3(0.1, 1, 1), lava, CFrame.new(V3(np.X, gp.Y + 0.05, np.Z)) * ANG(0, 0, PI / 2), 0.1, nil, 4)
							tween(d, 0.15, { Size = V3(0.1, sz, sz) })
							task.delay(1.2, function() tween(d, 1, { Transparency = 1 }) end)
						end
						b.p:Destroy()
					else
						b.p.CFrame = CFrame.new(np)
						tween(b.p, 0.6, { Transparency = 1 })
					end
				else
					b.p.CFrame = CFrame.new(np) * ANG(e * b.sp, e * b.sp * 0.7, 0)
				end
			end
		end
		RunService.Heartbeat:Wait()
	end
	for _, c in ipairs(cone) do
		tween(c, 0.8, { Position = c.Position - V3(0, 6, 0), Transparency = 1 })
	end
	tween(lavaTop, 0.8, { Transparency = 1 })
	embers(gp, yel, 40, 20, 18)
end)

-- 29. DISCO (lantai disko)
add("Disco", "{i:music}", C3(255, 60, 160), function(char, pos, gp)
	local cols = {
		C3(255, 60, 90), C3(255, 160, 40), C3(255, 235, 60), C3(90, 235, 110),
		C3(60, 220, 255), C3(80, 110, 255), C3(255, 70, 200),
	}
	freezeParts(char)
	dim(0.3, 3.4)
	for k = 1, 8 do
		task.delay(k * 0.12, function() sfx(SND_PING, 0.8, 0.6 + k * 0.18) end)
	end
	local tiles = {}
	local N = 7
	for ix = 1, N do
		for iz = 1, N do
			local off = V3((ix - (N + 1) / 2) * 3.2, 0.06, (iz - (N + 1) / 2) * 3.2)
			local t = fxPart(Enum.PartType.Block, V3(3, 0.12, 3), cols[R(1, #cols)], CFrame.new(gp + off), 1, Enum.Material.Neon, 6)
			tween(t, 0.4, { Transparency = 0.1 })
			tiles[#tiles + 1] = t
		end
	end
	local ballPos = pos + V3(0, 16, 0)
	local ball = fxPart(Enum.PartType.Ball, ONE * 5, WHITE, CFrame.new(ballPos), 0, Enum.Material.Metal, 6)
	ball.Reflectance = 0.8
	local glint = stream(ball, { Color = ColorSequence.new(WHITE, cols[5]), Size = NS(1, 0), Lifetime = NumberRange.new(0.3, 0.7), Speed = NumberRange.new(0, 2), Rate = 90 })
	glint.Shape = Enum.ParticleEmitterShape.Sphere
	glint.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
	light(ballPos, WHITE, 6, 60, 2.4)
	local beams = {}
	for i = 1, 6 do
		beams[i] = fxPart(Enum.PartType.Block, V3(0.5, 0.5, 1), cols[i], CFrame.new(ballPos), 0.35, Enum.Material.Neon, 6)
	end
	local parts, rels = bodyParts(char), {}
	for i, p in ipairs(parts) do rels[i] = CFrame.new(-pos) * p.CFrame end
	local T, t0, lastCol = 2.2, os.clock(), 0
	while true do
		local now = os.clock()
		local t = (now - t0) / T
		if t >= 1 then break end
		if now - lastCol > 0.14 then
			lastCol = now
			for _, tl in ipairs(tiles) do
				tl.Color = cols[R(1, #cols)]
				tl.Transparency = (R() < 0.2) and 0.7 or 0.1
			end
		end
		for i, bm in ipairs(beams) do
			local a = t * 6 + i * PI / 3
			local target = gp + V3(math.cos(a), 0, math.sin(a)) * (9 * (0.6 + 0.4 * math.sin(t * 5 + i)))
			local len = (ballPos - target).Magnitude
			bm.Size = V3(0.5, 0.5, len)
			bm.CFrame = CFrame.lookAt((ballPos + target) / 2, target)
		end
		local ang = t * t * 30 + t * 6
		local jump = math.abs(math.sin(t * 14)) * 2.5
		for i, p in ipairs(parts) do
			p.CFrame = CFrame.new(pos + V3(0, jump, 0)) * ANG(0, ang, 0) * rels[i]
		end
		RunService.Heartbeat:Wait()
	end
	boom(1.6, 1.2)
	sfx(SND_SNAP, 1.2, 1.4)
	flash(WHITE, 0.5, 0.6)
	punch(16, 0.5)
	shake(3, 0.6)
	launchParts(char, pos, 22, 0.9, 10)
	for i, c in ipairs(cols) do
		burst(pos, { Color = ColorSequence.new(c), Speed = NumberRange.new(30, 65), Lifetime = NumberRange.new(1.3, 2.2), Acceleration = V3(0, -40, 0), Drag = 1.5 }, 22)
		task.delay(i * 0.06, function() ring(gp, c, 26 + i * 6, 0.7) end)
	end
	for _, bm in ipairs(beams) do tween(bm, 0.4, { Transparency = 1 }) end
	for _, tl in ipairs(tiles) do tween(tl, 0.6, { Transparency = 1 }) end
	tween(ball, 0.4, { Size = ONE * 9, Transparency = 1 })
	rays(ballPos, cols, 40, 40, 0.8)
end)

-- 30. CONSTELLATION (becomes a star constellation)
add("Constellation", "{i:sparkles}", C3(150, 175, 255), function(char, pos, gp)
	local blue, gold = C3(150, 175, 255), C3(255, 225, 150)
	freezeParts(char)
	dim(0.34, 3.8)
	sfx(SND_PING, 1, 0.5)
	sfx(SND_BASS, 1, 0.4)
	local cap = I(26)
	local pts = {}
	for _, p in ipairs(bodyParts(char)) do
		if p.Transparency < 1 then
			for _ = 1, 2 do
				if #pts < cap then
					local at = p.CFrame:PointToWorldSpace(V3((R() - 0.5) * p.Size.X, (R() - 0.5) * p.Size.Y, (R() - 0.5) * p.Size.Z))
					pts[#pts + 1] = { rel = at - pos, ph = R() * 6, star = fxPart(Enum.PartType.Ball, ONE * (0.5 + R() * 0.5), (R() < 0.3) and gold or WHITE, CFrame.new(at), 1, nil, 8) }
				end
			end
		end
	end
	for _, s in ipairs(pts) do
		task.delay(R() * 0.6, function() tween(s.star, 0.3, { Transparency = 0 }) end)
	end
	local lines, seen = {}, {}
	for i, a in ipairs(pts) do
		local best = {}
		for j, b in ipairs(pts) do
			if j ~= i then best[#best + 1] = { j = j, d = (a.rel - b.rel).Magnitude } end
		end
		table.sort(best, function(x, y) return x.d < y.d end)
		for k = 1, math.min(2, #best) do
			local j = best[k].j
			local key = (i < j) and (i .. "-" .. j) or (j .. "-" .. i)
			if not seen[key] then
				seen[key] = true
				lines[#lines + 1] = { a = i, b = j, p = fxPart(Enum.PartType.Block, V3(0.1, 0.1, 1), blue, CFrame.new(pos), 1, nil, 8) }
			end
		end
	end
	for _, l in ipairs(lines) do
		task.delay(0.3 + R() * 0.6, function() tween(l.p, 0.3, { Transparency = 0.25 }) end)
	end
	local bg = {}
	for i = 1, I(40) do
		local dir = V3(R() - 0.5, R() - 0.5, R() - 0.5).Unit
		local s = fxPart(Enum.PartType.Ball, ONE * (0.2 + R() * 0.4), (R() < 0.3) and gold or WHITE, CFrame.new(pos + dir * (14 + R() * 18)), 1, nil, 8)
		bg[i] = { p = s, ph = R() * 6 }
		task.delay(R() * 0.9, function() tween(s, 0.4, { Transparency = 0.1 }) end)
	end
	for _, p in ipairs(bodyParts(char)) do tween(p, 0.9, { Transparency = 1 }) end
	light(pos, blue, 5, 50, 2)
	local T, t0 = 2, os.clock()
	local P = {}
	while true do
		local t = (os.clock() - t0) / T
		if t >= 1 then break end
		local ang, sc = t * 1.4, 1 + 0.5 * t
		local c, sn = math.cos(ang), math.sin(ang)
		for i, s in ipairs(pts) do
			local r = s.rel
			P[i] = pos + V3(r.X * c - r.Z * sn, r.Y, r.X * sn + r.Z * c) * sc + V3(0, math.sin(t * 3 + s.ph) * 0.3, 0)
			s.star.Position = P[i]
		end
		for _, l in ipairs(lines) do
			local a, b = P[l.a], P[l.b]
			local len = (a - b).Magnitude
			if len > 0.05 then
				l.p.Size = V3(0.1, 0.1, len)
				l.p.CFrame = CFrame.lookAt((a + b) / 2, b)
			end
		end
		if t > 0.65 then
			for _, s in ipairs(bg) do s.p.Transparency = 0.1 + 0.5 * (0.5 + 0.5 * math.sin(t * 8 + s.ph)) end
		end
		RunService.Heartbeat:Wait()
	end
	boom(1.6, 1.2)
	sfx(SND_PING, 1.2, 2)
	flash(blue, 0.6, 0.6)
	punch(14, 0.5)
	for i, s in ipairs(pts) do
		local dir = (P[i] or pos) - pos
		if dir.Magnitude < 0.1 then dir = V3(0, 1, 0) end
		tween(s.star, 0.7, { Position = s.star.Position + dir.Unit * 60, Size = ONE * 0.2, Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	end
	for _, l in ipairs(lines) do tween(l.p, 0.4, { Transparency = 1 }) end
	for _, s in ipairs(bg) do tween(s.p, 0.5, { Transparency = 1 }) end
	ring(gp, blue, 40, 0.7)
	rays(pos, { blue, gold, WHITE }, 40, 50, 0.9)
	burst(pos, { Color = ColorSequence.new(WHITE, blue), Speed = NumberRange.new(30, 80) }, 70)
end)

-- 31. PAINT (explodes into paint)
add("Paint", "{i:palette}", C3(255, 140, 90), function(char, pos, gp)
	local pal = {
		C3(255, 70, 70), C3(255, 160, 40), C3(255, 225, 60), C3(80, 220, 110),
		C3(60, 200, 255), C3(90, 120, 255), C3(255, 90, 190),
	}
	freezeParts(char)
	sfx(SND_SNAP, 1, 0.5)
	local parts = bodyParts(char)
	for _, p in ipairs(parts) do
		p.Material = Enum.Material.SmoothPlastic
		tween(p, 0.35, { Color = pal[R(1, #pal)], Size = p.Size * 1.25 }, Enum.EasingStyle.Back)
	end
	flash(pal[R(1, #pal)], 0.3, 0.2)
	task.wait(0.4)
	sfx(SND_BOOM, 1, 1.6)
	sfx(SND_SNAP, 1.3, 0.9)
	sfx(SND_PING, 0.6, 1.8)
	local function splat(at, size, col)
		local d = fxPart(Enum.PartType.Cylinder, V3(0.08, 1, 1), col, CFrame.new(V3(at.X, gp.Y + 0.04 + R() * 0.03, at.Z)) * ANG(0, 0, PI / 2), 0.05, Enum.Material.SmoothPlastic, 7)
		tween(d, 0.18, { Size = V3(0.08, size, size) })
		task.delay(3.2, function() tween(d, 1.4, { Transparency = 1 }) end)
	end
	splat(pos, 16, pal[R(1, #pal)])
	for _ = 1, I(16) do
		local a, r = R() * 6.28, 3 + R() * 9
		splat(V3(pos.X + math.cos(a) * r, 0, pos.Z + math.sin(a) * r), 2 + R() * 5, pal[R(1, #pal)])
	end
	local cap = I(40)
	local drops = {}
	for _, p in ipairs(parts) do
		for _ = 1, 2 do
			if #drops < cap then
				local col = pal[R(1, #pal)]
				local b = fxPart(Enum.PartType.Ball, ONE * (0.4 + R() * 0.7), col, p.CFrame, 0, Enum.Material.SmoothPlastic, 6)
				local a = R() * 6.28
				drops[#drops + 1] = { p = b, v = V3(math.cos(a) * (4 + R() * 12), 14 + R() * 20, math.sin(a) * (4 + R() * 12)), col = col, r = b.Size.X / 2 }
			end
		end
	end
	hide(char)
	for i = 1, 4 do
		burst(pos, { Color = ColorSequence.new(pal[R(1, #pal)], pal[R(1, #pal)]), Speed = NumberRange.new(20, 55), Lifetime = NumberRange.new(0.8, 1.5), Acceleration = V3(0, -30, 0) }, 24)
	end
	shake(2, 0.4)
	punch(10, 0.4)
	ring(gp, pal[R(1, #pal)], 34, 0.6)
	local G, t0, last = -80, os.clock(), os.clock()
	while os.clock() - t0 < 1.2 do
		local now = os.clock()
		local dt = math.min(now - last, 0.05)
		last = now
		for _, d in ipairs(drops) do
			if not d.done then
				d.v = d.v + V3(0, G * dt, 0)
				local np = d.p.Position + d.v * dt
				if np.Y <= gp.Y + d.r then
					d.done = true
					splat(V3(np.X, 0, np.Z), 1.5 + R() * 2.5, d.col)
					d.p:Destroy()
				else
					d.p.Position = np
				end
			end
		end
		RunService.Heartbeat:Wait()
	end
	for _, d in ipairs(drops) do
		if not d.done then d.p:Destroy() end
	end
end)

-- 32. JUDGEMENT (holy sword falls)
add("Judgement", "{i:wand-sparkles}", C3(190, 220, 255), function(char, pos, gp)
	local holy, gold, white = C3(190, 220, 255), C3(255, 218, 130), C3(255, 252, 245)
	freezeParts(char)
	dim(0.24, 3.4)
	sfx(SND_PING, 1, 0.6)
	sfx(SND_BASS, 1, 0.45)
	riser(SND_BASS, 1.4, 0.4, 1.1, 1)
	local ctr = V3(pos.X, gp.Y + 0.06, pos.Z)
	local roll = ANG(0, 0, PI / 2)
	local r1 = fxPart(Enum.PartType.Cylinder, V3(0.12, 1, 1), gold, CFrame.new(ctr) * roll, 0.2)
	local r2 = fxPart(Enum.PartType.Cylinder, V3(0.1, 1, 1), holy, CFrame.new(ctr + V3(0, 0.02, 0)) * roll, 0.35)
	tween(r1, 0.6, { Size = V3(0.12, 22, 22) }, Enum.EasingStyle.Back)
	tween(r2, 0.6, { Size = V3(0.1, 17, 17) }, Enum.EasingStyle.Back)
	local ticks = {}
	for i = 1, 16 do
		ticks[i] = fxPart(Enum.PartType.Block, V3(0.5, 0.12, 1.4), (i % 2 == 0) and gold or white, CFrame.new(ctr), 0.1)
	end
	local drop = 110
	local tipY = pos.Y - 1.5
	local function piece(size, color, yoff, mat, shape)
		return fxPart(shape or Enum.PartType.Block, size, color, CFrame.new(V3(pos.X, tipY + yoff + drop, pos.Z)), 0, mat, 8)
	end
	local blade = piece(V3(3, 36, 0.8), holy, 18, Enum.Material.Neon)
	local edgeP = piece(V3(0.5, 36, 1.0), white, 18, Enum.Material.Neon)
	local guard = piece(V3(11, 1.4, 2), gold, 36.7, Enum.Material.Metal)
	local grip = piece(V3(1, 7, 1), C3(120, 90, 50), 41.4, Enum.Material.Metal)
	local pommel = piece(ONE * 2.2, gold, 45.4, Enum.Material.Metal, Enum.PartType.Ball)
	local sword = { blade, edgeP, guard, grip, pommel }
	local glow = stream(blade, { Color = ColorSequence.new(white, holy), Size = NS(1.5, 0), Lifetime = NumberRange.new(0.4, 0.8), Speed = NumberRange.new(2, 8), Rate = 120 })
	for _, o in ipairs(sword) do
		tween(o, 0.9, { Position = o.Position - UP * drop }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	end
	for _, p in ipairs(bodyParts(char)) do
		tween(p, 0.9, { Position = p.Position + V3(0, 3, 0) }, Enum.EasingStyle.Sine)
	end
	local t0 = os.clock()
	while os.clock() - t0 < 0.9 do
		local e = os.clock() - t0
		for i, tk in ipairs(ticks) do
			local ang = i / 16 * PI * 2 + e * 3
			tk.CFrame = CFrame.lookAt(ctr + V3(math.cos(ang) * 9.5, 0.1, math.sin(ang) * 9.5), ctr)
		end
		RunService.Heartbeat:Wait()
	end
	glow.Enabled = false
	boom(2.4, 0.7)
	defSfx("boom", SFX.golden, 1.8, 0.9)
	flash(white, 0.9, 0.9)
	punch(26, 0.7)
	shake(5, 1.4)
	cracks(gp, gold)
	ring(gp, gold, 70, 0.9)
	ring(gp, white, 44, 0.6)
	ring(gp, holy, 100, 1.1)
	pillar(gp, white, 120, 8, 1.2, 0.2)
	pillar(gp, holy, 120, 14, 1.4, 0.5)
	rays(gp + UP * 4, { gold, white, holy }, 50, 56, 0.9)
	light(pos, white, 14, 90, 1.5)
	for _, p in ipairs(bodyParts(char)) do
		p.Material = Enum.Material.Neon
		tween(p, 0.8, { Position = p.Position + V3((R() - 0.5) * 3, 10 + R() * 8, (R() - 0.5) * 3), Color = white, Transparency = 1, Size = p.Size * 0.3 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	end
	burst(gp, { Color = ColorSequence.new(white, gold), Speed = NumberRange.new(30, 90), Acceleration = V3(0, 25, 0) }, 90)
	task.wait(0.7)
	for _, o in ipairs(sword) do
		tween(o, 0.6, { Position = o.Position + UP * 20, Transparency = 1 })
	end
	for _, tk in ipairs(ticks) do tween(tk, 0.5, { Transparency = 1 }) end
	tween(r1, 0.6, { Transparency = 1 })
	tween(r2, 0.6, { Transparency = 1 })
	embers(gp, gold, 40, 40, 16)
end)

-- 33. TSUNAMI (ombak raksasa)
add("Tsunami", "{i:waves}", C3(60, 170, 255), function(char, pos, gp)
	local water, foam, deep = C3(40, 150, 235), C3(240, 250, 255), C3(12, 60, 120)
	freezeParts(char)
	dim(0.15, 3)
	sfx(SND_BASS, 1.2, 0.4)
	riser(SND_BASS, 1.2, 0.3, 1, 1)
	loopSfx(SFX.wind, 1, 2.6, 0.7)
	local ya = R() * 6.28
	local dir = V3(math.cos(ya), 0, math.sin(ya))
	local H = 18
	local function mkp(size, color, tr, mat)
		return fxPart(Enum.PartType.Block, size, color, CFrame.new(gp), tr, mat, 8)
	end
	local body = mkp(V3(44, H, 5), water, 0.3, Enum.Material.Glass)
	local under = mkp(V3(44, H * 0.7, 3), deep, 0.35, Enum.Material.Glass)
	local crest = mkp(V3(44, 1.6, 7), foam, 0.15, Enum.Material.Neon)
	stream(crest, { Color = ColorSequence.new(foam, water), Texture = TEX_SMOKE, LightEmission = 0.4, Size = NS(3, 7), Lifetime = NumberRange.new(0.7, 1.4), Speed = NumberRange.new(6, 18), Spread = Vector2.new(60, 60), Acceleration = V3(0, -10, 0), Rate = 120 })
	local parts, pd = bodyParts(char), {}
	for i, p in ipairs(parts) do pd[i] = { cf = p.CFrame, tr = p.Transparency } end
	local T, t0, splashed = 2.2, os.clock(), false
	while true do
		local t = (os.clock() - t0) / T
		if t >= 1 then break end
		local dist = -60 + 115 * (t ^ 1.2)
		local c = V3(pos.X, gp.Y + H / 2 - 1, pos.Z) + dir * dist
		local cf = CFrame.lookAt(c, c + dir)
		body.CFrame = cf
		under.CFrame = cf * CFrame.new(0, -H * 0.15, 1.2)
		crest.CFrame = cf * CFrame.new(0, H / 2 + 0.4, -0.8)
		local carry = math.max(0, dist + 3)
		if carry > 0 then
			if not splashed then
				splashed = true
				boom(2, 0.7)
				flash(foam, 0.5, 0.5)
				punch(18, 0.5)
				shake(5, 1.4)
				ring(gp, water, 50, 0.8)
				burst(pos, { Color = ColorSequence.new(foam, water), Speed = NumberRange.new(30, 80), Acceleration = V3(0, -40, 0) }, 90)
			end
			for i, p in ipairs(parts) do
				local d = pd[i]
				p.CFrame = (d.cf + dir * carry + V3(0, math.sin(carry * 0.25) * 3, 0)) * ANG(carry * 0.12, carry * 0.09, 0)
				p.Transparency = math.max(d.tr, math.clamp((carry - 25) / 25, 0, 1))
			end
		end
		RunService.Heartbeat:Wait()
	end
	for _, o in ipairs({ body, under, crest }) do tween(o, 0.4, { Transparency = 1 }) end
	hide(char)
	local puddle = fxPart(Enum.PartType.Cylinder, V3(0.1, 4, 4), water, CFrame.new(gp + V3(0, 0.05, 0)) * ANG(0, 0, PI / 2), 0.3, nil, 5)
	tween(puddle, 0.5, { Size = V3(0.1, 24, 24) })
	task.delay(1.4, function() tween(puddle, 1.2, { Transparency = 1 }) end)
end)

-- ====================== NEW EFFECTS v11 ======================

-- 34. PHOENIX (burung api bangkit)
add("Phoenix", "{i:bird}", C3(255, 122, 40), function(char, pos, gp)
	local fire, gold, hot = C3(255, 96, 30), C3(255, 192, 64), C3(255, 246, 214)
	local B, CYL = Enum.PartType.Block, Enum.PartType.Cylinder
	freezeParts(char)
	dim(0.18, 3.6)
	sfx(SND_BASS, 1.2, 0.5)
	riser(SND_BASS, 1.6, 0.4, 1.2, 0.9)
	flash(fire, 0.5, 0.3)
	ring(gp, fire, 36, 0.8)
	ring(gp, gold, 22, 0.6)
	cracks(gp, fire)
	light(pos, fire, 10, 70, 3)
	local pad = fxPart(CYL, V3(0.15, 1, 1), fire, CFrame.new(gp + V3(0, 0.05, 0)) * ANG(0, 0, PI / 2), 0.2, nil, 6)
	tween(pad, 0.6, { Size = V3(0.15, 16, 16) })
	task.delay(2.2, function() tween(pad, 1, { Transparency = 1 }) end)
	for _, p in ipairs(bodyParts(char)) do
		p.Material = Enum.Material.Neon
		tween(p, 0.9, { Color = fire, Transparency = 1, Position = p.Position + V3(0, 3, 0), Size = p.Size * 0.3 }, Enum.EasingStyle.Sine)
	end
	-- burung
	local bird = {}
	local function mkp(shape, size, color, mat)
		local p = fxPart(shape, size, color, CFrame.new(pos), 1, mat or Enum.Material.Neon, 10)
		bird[#bird + 1] = p
		return p
	end
	local body = mkp(CYL, V3(5, 2.2, 2.2), fire)
	local belly = mkp(CYL, V3(4.4, 1.5, 1.5), gold)
	local head = mkp(Enum.PartType.Ball, ONE * 1.7, gold)
	local beak = mkp(B, V3(0.45, 0.35, 1.3), hot)
	local eyes = { mkp(Enum.PartType.Ball, ONE * 0.35, WHITE), mkp(Enum.PartType.Ball, ONE * 0.35, WHITE) }
	local crest = {}
	for k = 1, 3 do crest[k] = mkp(B, V3(0.18, 0.18, 1.6 - k * 0.2), hot) end
	local wings = { [-1] = {}, [1] = {} }
	for _, side in ipairs({ -1, 1 }) do
		for i = 1, 4 do
			local len = 3.4 - i * 0.35
			wings[side][i] = { p = mkp(B, V3(len, 0.14, 3.6 - i * 0.55), (i % 2 == 0) and gold or fire), len = len }
		end
	end
	local tails = {}
	for k = -2, 2 do tails[#tails + 1] = { p = mkp(B, V3(0.35, 0.1, 5.5 - math.abs(k) * 0.7), (k % 2 == 0) and fire or gold), k = k } end
	local pl = Instance.new("PointLight")
	pl.Color, pl.Brightness, pl.Range = fire, 8, 50
	pl.Parent = body
	local em = stream(body, { Color = ColorSequence.new(hot, fire), Texture = TEX_FIRE, Size = NS(2.4, 0), Lifetime = NumberRange.new(0.4, 0.9), Speed = NumberRange.new(2, 8), Rate = 90 })
	local function place(bcf, flap)
		body.CFrame = bcf * ANG(0, PI / 2, 0)
		belly.CFrame = bcf * CFrame.new(0, -0.3, 0) * ANG(0, PI / 2, 0)
		head.CFrame = bcf * CFrame.new(0, 0.5, -3.1)
		beak.CFrame = bcf * CFrame.new(0, 0.35, -4.1) * ANG(0.15, 0, 0)
		eyes[1].CFrame = bcf * CFrame.new(-0.55, 0.85, -3.5)
		eyes[2].CFrame = bcf * CFrame.new(0.55, 0.85, -3.5)
		for k, c in ipairs(crest) do c.CFrame = bcf * CFrame.new(0, 1.55 + k * 0.1, -2.7 + k * 0.5) * ANG(-0.7 + k * 0.1, 0, 0) end
		for _, side in ipairs({ -1, 1 }) do
			local cf = bcf * CFrame.new(side * 1.0, 0.5, -0.4) * ANG(0, 0, side * flap)
			for i, seg in ipairs(wings[side]) do
				cf = cf * CFrame.new(side * seg.len / 2, 0, 0)
				seg.p.CFrame = cf * ANG(0, side * -0.12 * i, 0)
				cf = cf * CFrame.new(side * seg.len / 2, 0, 0) * ANG(0, 0, side * flap * 0.35)
			end
		end
		for _, tl in ipairs(tails) do
			tl.p.CFrame = bcf * CFrame.new(tl.k * 0.6, -0.2 - math.abs(tl.k) * 0.12, 4.2) * ANG(0.18, tl.k * 0.16, 0)
		end
	end
	local function pathAt(t)
		local ang = t * PI * 3.4
		local r = 2.5 + 11 * t
		return V3(pos.X + math.cos(ang) * r, gp.Y + 2 + 42 * t ^ 1.25, pos.Z + math.sin(ang) * r)
	end
	task.wait(0.6)
	sfx(SND_PING, 1, 1.5)
	local shown, lastTrail = false, 0
	local T, t0 = 2.7, os.clock()
	while true do
		local now = os.clock()
		local t = (now - t0) / T
		if t >= 1 then break end
		local p = pathAt(t)
		local d = pathAt(math.min(t + 0.01, 1)) - p
		local bcf = CFrame.lookAt(p, p + (d.Magnitude < 0.01 and V3(0, 1, 0) or d.Unit), UP)
		place(bcf, math.sin((now - t0) * 15) * 0.65 + 0.15)
		if not shown and t > 0.05 then
			shown = true
			for _, bp in ipairs(bird) do tween(bp, 0.3, { Transparency = (bp == belly) and 0.15 or 0 }) end
		end
		if now - lastTrail > 0.08 then
			lastTrail = now
			burst(p, { Color = ColorSequence.new(hot, fire), Texture = TEX_FIRE, Speed = NumberRange.new(2, 8), Size = NS(2.5, 0), Lifetime = NumberRange.new(0.5, 1.1), Acceleration = V3(0, 6, 0) }, 3)
		end
		RunService.Heartbeat:Wait()
	end
	local top = pathAt(1)
	em.Enabled = false
	boom(1.7, 0.9)
	flash(hot, 0.7, 0.8)
	punch(22, 0.6)
	shake(3.5, 0.9)
	light(top, hot, 14, 90, 1.2)
	sphere(top, WHITE, 24, 0.35, 0)
	sphere(top, gold, 42, 0.7, 0.3)
	ring(top, fire, 60, 0.9)
	ring(top, gold, 38, 0.7)
	rays(top, { hot, gold, fire }, 50, 52, 0.9)
	burst(top, { Color = ColorSequence.new(hot, fire), Texture = TEX_FIRE, Speed = NumberRange.new(30, 80), Size = NS(4, 0), Lifetime = NumberRange.new(0.8, 1.6) }, 70)
	for _, bp in ipairs(bird) do
		local away = bp.Position - top
		if away.Magnitude < 0.1 then away = V3(0, 1, 0) end
		tween(bp, 0.9, { Position = bp.Position + away.Unit * (10 + R() * 14), Transparency = 1, Orientation = V3(R(0, 360), R(0, 360), R(0, 360)) })
	end
	for i = 1, I(50) do
		task.delay(R() * 0.4, function()
			local f = fxPart(B, V3(0.25, 0.05, 0.9), (R() < 0.5) and fire or gold, CFrame.new(top + V3((R() - 0.5) * 10, (R() - 0.5) * 6, (R() - 0.5) * 10)) * ANG(R() * 6, R() * 6, R() * 6), 0, nil, 4)
			tween(f, 1.8 + R(), { Position = V3(f.Position.X + (R() - 0.5) * 14, gp.Y + 0.3, f.Position.Z + (R() - 0.5) * 14), Orientation = V3(R(0, 360), R(0, 360), R(0, 360)) }, Enum.EasingStyle.Sine)
			task.delay(1.3 + R(), function() tween(f, 0.5, { Transparency = 1 }) end)
		end)
	end
	embers(gp, gold, 40, 30, 14)
end)

-- 35. HOLOGRAM (scan then becomes voxels)
add("Hologram", "{i:wand-sparkles}", C3(70, 230, 255), function(char, pos, gp)
	local cy, bl, wh = C3(70, 230, 255), C3(60, 130, 255), C3(220, 252, 255)
	freezeParts(char)
	dim(0.26, 3.4)
	sfx(SND_PING, 1, 0.6)
	flash(cy, 0.4, 0.15)
	light(pos, cy, 6, 40, 2.6)
	ring(gp, cy, 18, 0.7)
	local parts = bodyParts(char)
	local orig = {}
	for _, p in ipairs(parts) do
		p.Material = Enum.Material.Neon
		orig[p] = { cf = p.CFrame, size = p.Size }
		tween(p, 0.4, { Color = cy, Transparency = 0.5 })
	end
	local plate = fxPart(Enum.PartType.Block, V3(9, 0.14, 9), wh, CFrame.new(pos - V3(0, 3.5, 0)), 0.1, nil, 6)
	local edge = fxPart(Enum.PartType.Block, V3(9.4, 0.05, 9.4), cy, plate.CFrame, 0.4, nil, 6)
	local base = fxPart(Enum.PartType.Cylinder, V3(0.12, 11, 11), cy, CFrame.new(V3(pos.X, gp.Y + 0.06, pos.Z)) * ANG(0, 0, PI / 2), 0.3, nil, 6)
	local base2 = fxPart(Enum.PartType.Cylinder, V3(0.1, 7, 7), bl, CFrame.new(V3(pos.X, gp.Y + 0.08, pos.Z)) * ANG(0, 0, PI / 2), 0.4, nil, 6)
	local lines = {}
	for i = 1, 4 do
		lines[i] = fxPart(Enum.PartType.Block, V3(0.08, 7.5, 0.08), cy, CFrame.new(pos), 0.5, nil, 6)
	end
	local T, t0 = 1.5, os.clock()
	local sweeps = 0
	while true do
		local t = (os.clock() - t0) / T
		if t >= 1 then break end
		local y = pos.Y - 3.5 + 7.2 * (0.5 - 0.5 * math.cos(t * PI * 3))
		plate.Position = V3(pos.X, y, pos.Z)
		edge.Position = plate.Position
		for i, l in ipairs(lines) do
			local a = i / 4 * PI * 2 + t * 2
			l.Position = V3(pos.X + math.cos(a) * 4.2, pos.Y + 0.2, pos.Z + math.sin(a) * 4.2)
		end
		for _, p in ipairs(parts) do
			local o = orig[p]
			p.CFrame = o.cf + V3((R() - 0.5) * 0.15, 0, (R() - 0.5) * 0.15)
			p.Transparency = (p.Position.Y < y) and 0.3 or 0.65
			if R() < 0.05 then p.Transparency = 0.9 end
		end
		local sw = math.floor(t * 3)
		if sw ~= sweeps then
			sweeps = sw
			sfx(SND_PING, 0.7, 1 + sw * 0.4)
		end
		RunService.Heartbeat:Wait()
	end
	-- voxel
	boom(1.4, 1.3)
	flash(wh, 0.5, 0.6)
	punch(14, 0.4)
	shake(2.4, 0.5)
	local vox = {}
	local cap = I(150)
	for _, p in ipairs(parts) do
		local s = p.Size
		local nx, ny, nz = math.clamp(math.ceil(s.X / 0.7), 1, 4), math.clamp(math.ceil(s.Y / 0.7), 1, 5), math.clamp(math.ceil(s.Z / 0.7), 1, 4)
		for ix = 1, nx do
			for iy = 1, ny do
				for iz = 1, nz do
					if #vox < cap then
						local off = V3(((ix - 0.5) / nx - 0.5) * s.X, ((iy - 0.5) / ny - 0.5) * s.Y, ((iz - 0.5) / nz - 0.5) * s.Z)
						local at = p.CFrame:PointToWorldSpace(off)
						local c = fxPart(Enum.PartType.Block, V3(s.X / nx, s.Y / ny, s.Z / nz) * 0.85, (R() < 0.25) and wh or ((R() < 0.5) and cy or bl), CFrame.new(at), 0.15, nil, 5)
						local dir = (at - pos)
						dir = (dir.Magnitude < 0.1) and V3(R() - 0.5, 0.5, R() - 0.5) or dir
						vox[#vox + 1] = { p = c, v = dir.Unit * (4 + R() * 9) + V3(0, 6 + R() * 8, 0), life = 0.9 + R() * 0.8, ph = R() * 6 }
					end
				end
			end
		end
	end
	hide(char)
	for _, o in ipairs({ plate, edge }) do tween(o, 0.4, { Transparency = 1 }) end
	for _, l in ipairs(lines) do tween(l, 0.3, { Transparency = 1 }) end
	tween(base, 1.2, { Size = V3(0.12, 34, 34), Transparency = 1 })
	tween(base2, 1, { Size = V3(0.1, 24, 24), Transparency = 1 })
	ring(gp, cy, 40, 0.7)
	rays(pos, { cy, bl, wh }, 36, 40, 0.7)
	burst(pos, { Color = ColorSequence.new(wh, cy), Speed = NumberRange.new(20, 60) }, 50)
	popup(pos + V3(0, 3, 0), "// ERASED", cy, 22)
	local last = os.clock()
	local v0 = os.clock()
	while os.clock() - v0 < 1.8 do
		local now = os.clock()
		local dt = math.min(now - last, 0.05)
		last = now
		local e = now - v0
		for _, v in ipairs(vox) do
			if v.p.Parent then
				local k = math.clamp(e / v.life, 0, 1)
				v.v = v.v * (1 - 2.2 * dt)
				v.p.Position = v.p.Position + v.v * dt + V3(math.sin(e * 6 + v.ph) * 0.05, 0.05, 0)
				v.p.Transparency = 0.15 + 0.85 * k ^ 2 + ((R() < 0.04) and 0.5 or 0)
				if k >= 1 then v.p:Destroy() end
			end
		end
		RunService.Heartbeat:Wait()
	end
end)

-- 36. KRAKEN (tentakel menyeret ke bawah)
add("Kraken", "{i:anchor}", C3(60, 190, 190), function(char, pos, gp)
	local teal, deep, purple, foam = C3(50, 190, 185), C3(14, 70, 84), C3(110, 70, 160), C3(220, 255, 250)
	freezeParts(char)
	dim(0.22, 3.6)
	sfx(SND_BASS, 1.3, 0.35)
	riser(SND_BASS, 1.4, 0.3, 1, 1)
	loopSfx(SFX.wind, 0.6, 2.6, 0.6)
	shake(2, 2.4)
	local ctr = V3(pos.X, gp.Y, pos.Z)
	local pit = fxPart(Enum.PartType.Cylinder, V3(0.1, 1, 1), C3(5, 18, 28), CFrame.new(ctr + V3(0, 0.05, 0)) * ANG(0, 0, PI / 2), 0, Enum.Material.SmoothPlastic, 8)
	local wat = fxPart(Enum.PartType.Cylinder, V3(0.08, 1, 1), teal, CFrame.new(ctr + V3(0, 0.07, 0)) * ANG(0, 0, PI / 2), 0.4, Enum.Material.Glass, 8)
	tween(pit, 0.7, { Size = V3(0.1, 13, 13) })
	tween(wat, 0.8, { Size = V3(0.08, 19, 19) })
	for k = 1, 4 do task.delay(k * 0.25, function() ring(ctr + V3(0, 0.1, 0), foam, 26 + k * 4, 0.8, 0.4) end) end
	local N = 14
	local tents = {}
	local nT = I(6)
	for i = 1, nT do
		local segs = {}
		for s = 1, N do
			local sz = 2.7 * (1 - (s - 1) / N * 0.82)
			local p = fxPart(Enum.PartType.Ball, ONE * sz, (s % 3 == 0) and purple or deep, CFrame.new(ctr - V3(0, 5, 0)), 0, Enum.Material.SmoothPlastic, 8)
			local cup = (s % 2 == 0 and s > 2) and fxPart(Enum.PartType.Ball, ONE * sz * 0.35, foam, CFrame.new(ctr - V3(0, 5, 0)), 0, Enum.Material.Neon, 8) or nil
			segs[s] = { p = p, cup = cup, sz = sz }
		end
		tents[i] = { segs = segs, a = i / nT * PI * 2 + R() * 0.3, r0 = 7.5 + R() * 2, h = 12 + R() * 6, ph = R() * 6 }
	end
	local parts, pd = bodyParts(char), {}
	for i, p in ipairs(parts) do pd[i] = { cf = p.CFrame, size = p.Size } end
	local T, t0, slammed = 2.5, os.clock(), false
	while true do
		local t = (os.clock() - t0) / T
		if t >= 1 then break end
		local grow = math.clamp(t * 2.4, 0, 1)
		local pull = math.clamp((t - 0.5) / 0.4, 0, 1) ^ 1.4
		for _, td in ipairs(tents) do
			for s, sg in ipairs(td.segs) do
				local u = s / N
				local rad = td.r0 * (1 - 0.88 * u ^ 1.1) * (1 - 0.8 * pull) + 0.6
				local ang = td.a + u * 1.3 + math.sin(t * 5 + u * 6 + td.ph) * 0.18 + pull * 2.2
				local y = gp.Y - 3 + (td.h * math.sin(u * PI * 0.8) * (1 - 0.9 * pull) + 1) * grow + (1 - grow) * -2
				local at = V3(ctr.X + math.cos(ang) * rad, y, ctr.Z + math.sin(ang) * rad)
				sg.p.Position = at
				if sg.cup then sg.cup.Position = at + V3(0, sg.sz * 0.45, 0) end
			end
		end
		for i, p in ipairs(parts) do
			local d = pd[i]
			local sink = pull ^ 1.5
			p.CFrame = CFrame.new(0, -sink * 8, 0) * d.cf * ANG(sink * 3, sink * 4, 0)
			p.Size = d.size * (1 - 0.75 * sink)
		end
		if t > 0.62 and not slammed then
			slammed = true
			boom(1.5, 0.7)
			punch(14, 0.5)
			shake(4, 0.7)
			burst(ctr + V3(0, 2, 0), { Color = ColorSequence.new(foam, teal), Speed = NumberRange.new(20, 50), Acceleration = V3(0, -30, 0), Lifetime = NumberRange.new(0.8, 1.4) }, 60)
			ring(ctr + V3(0, 0.1, 0), teal, 44, 0.7)
		end
		RunService.Heartbeat:Wait()
	end
	hide(char)
	flash(foam, 0.4, 0.4)
	for _, td in ipairs(tents) do
		for _, sg in ipairs(td.segs) do
			tween(sg.p, 0.5, { Position = sg.p.Position - V3(0, 7, 0), Transparency = 1 })
			if sg.cup then tween(sg.cup, 0.5, { Position = sg.cup.Position - V3(0, 7, 0), Transparency = 1 }) end
		end
	end
	for k = 1, 3 do task.delay(k * 0.12, function() ring(ctr + V3(0, 0.1, 0), (k == 2) and purple or foam, 30 + k * 12, 0.8, 0.3) end) end
	burst(ctr + V3(0, 1, 0), { Color = ColorSequence.new(foam, teal), Speed = NumberRange.new(20, 60), Acceleration = V3(0, -35, 0), Lifetime = NumberRange.new(1, 1.8) }, 90)
	shards(ctr + V3(0, 2, 0), teal, 24, Enum.Material.Glass, 24, 0.5)
	tween(pit, 0.8, { Transparency = 1 })
	tween(wat, 0.8, { Transparency = 1 })
end)

-- 37. BUBBLE (terperangkap gelembung)
add("Bubble", "{i:droplet}", C3(120, 220, 255), function(char, pos, gp)
	local cols = { C3(255, 130, 190), C3(255, 220, 120), C3(130, 255, 200), C3(120, 200, 255), C3(190, 150, 255) }
	freezeParts(char)
	sfx(SND_PING, 0.9, 1.8)
	sfx(SND_SNAP, 0.6, 1.5)
	flash(C3(200, 240, 255), 0.4, 0.15)
	ring(gp, C3(160, 230, 255), 22, 0.6)
	local shell = fxPart(Enum.PartType.Ball, ONE, C3(170, 230, 255), CFrame.new(pos), 0.7, Enum.Material.Glass, 8)
	local film = fxPart(Enum.PartType.Ball, ONE, C3(255, 200, 240), CFrame.new(pos), 0.82, Enum.Material.ForceField, 8)
	local glint = fxPart(Enum.PartType.Ball, ONE * 0.9, WHITE, CFrame.new(pos), 0.15, nil, 8)
	tween(shell, 0.4, { Size = ONE * 9 }, Enum.EasingStyle.Back)
	tween(film, 0.4, { Size = ONE * 9.3 }, Enum.EasingStyle.Back)
	light(pos, C3(170, 230, 255), 5, 40, 2.6)
	local minis = {}
	for i = 1, I(18) do
		local p = fxPart(Enum.PartType.Ball, ONE * (0.3 + R() * 0.7), cols[R(1, #cols)], CFrame.new(pos), 0.55, Enum.Material.Glass, 8)
		minis[i] = { p = p, a = R() * 6.28, r = 5 + R() * 6, s = 1 + R() * 2, y = (R() - 0.5) * 6 }
	end
	local parts, rels = bodyParts(char), {}
	for i, p in ipairs(parts) do rels[i] = CFrame.new(-pos) * p.CFrame end
	task.wait(0.35)
	local T, t0 = 2.3, os.clock()
	local pops = 0
	while true do
		local now = os.clock()
		local t = (now - t0) / T
		if t >= 1 then break end
		local c = pos + V3(math.sin(t * 5) * 1.1, 14 * t ^ 1.1, math.cos(t * 4) * 1.1)
		local wob = 9 + math.sin(t * 16) * 0.55
		shell.Size, shell.Position = ONE * wob, c
		film.Size, film.Position = ONE * (wob + 0.35), c
		film.Color = Color3.fromHSV((t * 1.4) % 1, 0.45, 1)
		glint.Position = c + V3(-1.8, 2.4, 1.6)
		for i, p in ipairs(parts) do
			p.CFrame = CFrame.new(c) * ANG(0, t * 2.4, math.sin(t * 5) * 0.2) * rels[i]
		end
		for _, m in ipairs(minis) do
			local ang = m.a + t * m.s * 2
			m.p.Position = c + V3(math.cos(ang) * m.r * (0.6 + t * 0.6), m.y + math.sin(t * 6 + m.a) * 1.2, math.sin(ang) * m.r * (0.6 + t * 0.6))
		end
		local want = math.floor(t * 6)
		if want > pops then
			pops = want
			sfx(SND_PING, 0.3, 1.8 + R() * 0.8)
		end
		RunService.Heartbeat:Wait()
	end
	local c = pos + V3(math.sin(5) * 1.1, 14, math.cos(4) * 1.1)
	boom(0.9, 1.9)
	sfx(SND_SNAP, 1.2, 1.6)
	flash(WHITE, 0.4, 0.5)
	punch(12, 0.4)
	hide(char)
	tween(shell, 0.12, { Size = ONE * 15, Transparency = 1 })
	tween(film, 0.12, { Size = ONE * 15.5, Transparency = 1 })
	tween(glint, 0.1, { Transparency = 1 })
	ring(c, C3(170, 230, 255), 36, 0.6)
	for i, col in ipairs(cols) do
		burst(c, { Color = ColorSequence.new(col, WHITE), Speed = NumberRange.new(14, 40), Acceleration = V3(0, -18, 0), Lifetime = NumberRange.new(1, 1.8) }, 22)
	end
	rays(c, cols, 30, 30, 0.6)
	for _, m in ipairs(minis) do
		local away = m.p.Position - c
		if away.Magnitude < 0.1 then away = V3(0, 1, 0) end
		tween(m.p, 0.5, { Position = m.p.Position + away.Unit * (6 + R() * 8), Size = ONE * 0.1, Transparency = 1 })
	end
	for _ = 1, I(16) do
		local d = fxPart(Enum.PartType.Ball, ONE * (0.3 + R() * 0.5), cols[R(1, #cols)], CFrame.new(c), 0.3, Enum.Material.Glass, 5)
		local dir = V3(R() - 0.5, R() - 0.2, R() - 0.5).Unit
		tween(d, 1.2 + R() * 0.6, { Position = c + dir * (6 + R() * 10) - V3(0, 8 + R() * 6, 0), Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	end
end)

-- 38. TESLA (tiga kumparan menyetrum)
add("Tesla", "{i:plug-zap}", C3(110, 215, 255), function(char, pos, gp)
	local blue, white, core, gold = C3(95, 190, 255), C3(235, 250, 255), C3(40, 80, 140), C3(255, 215, 120)
	freezeParts(char)
	dim(0.22, 3.4)
	sfx(SND_PING, 1, 0.5)
	riser(SND_BASS, 1.8, 0.4, 1.2, 0.9)
	flash(blue, 0.4, 0.15)
	local coils = {}
	for k = 0, 2 do
		local a = k / 3 * PI * 2 + R() * 0.3
		local base = V3(pos.X + math.cos(a) * 8, gp.Y, pos.Z + math.sin(a) * 8)
		local h = 10
		local tower = fxPart(Enum.PartType.Cylinder, V3(0.2, 1.4, 1.4), core, CFrame.new(base + V3(0, 0.1, 0)) * ANG(0, 0, PI / 2), 0, Enum.Material.Metal, 8)
		tower.Orientation = V3(0, 0, 90)
		tween(tower, 0.5, { Size = V3(h, 1.4, 1.4), CFrame = CFrame.new(base + V3(0, h / 2, 0)) * ANG(0, 0, PI / 2) }, Enum.EasingStyle.Back)
		local top = fxPart(Enum.PartType.Ball, ONE * 0.2, blue, CFrame.new(base + V3(0, h * 0.3, 0)), 0, nil, 8)
		tween(top, 0.5, { Size = ONE * 2.6, Position = base + V3(0, h + 0.8, 0) }, Enum.EasingStyle.Back)
		for j = 1, 3 do
			local rg = fxPart(Enum.PartType.Cylinder, V3(0.25, 2.4, 2.4), gold, CFrame.new(base + V3(0, 2 + j * 2.3, 0)) * ANG(0, 0, PI / 2), 0.2, Enum.Material.Neon, 8)
			rg.Transparency = 1
			task.delay(0.35 + j * 0.08, function() tween(rg, 0.2, { Transparency = 0.2 }) end)
		end
		stream(top, { Color = ColorSequence.new(white, blue), Size = NS(0.8, 0), Lifetime = NumberRange.new(0.3, 0.6), Speed = NumberRange.new(2, 6), Rate = 70 })
		light(base + V3(0, h, 0), blue, 4, 30, 2.4)
		coils[#coils + 1] = { top = base + V3(0, h + 0.8, 0), tower = tower, ball = top }
	end
	for _, p in ipairs(bodyParts(char)) do p.Material = Enum.Material.Neon end
	task.wait(0.6)
	local T, t0, nextArc = 2, os.clock(), 0
	while true do
		local now = os.clock()
		local t = (now - t0) / T
		if t >= 1 then break end
		if now >= nextArc then
			nextArc = now + 0.09 + R() * 0.06
			local cl = coils[R(1, #coils)]
			local tgt = pos + V3((R() - 0.5) * 1.6, (R() - 0.5) * 3, (R() - 0.5) * 1.6)
			bolt(cl.top, tgt, 1.1, blue, 0.5, 1)
			bolt(cl.top, tgt, 0.4, white, 0, 1)
			sfx(SND_PING, 0.35, 0.5 + R() * 1.4)
			burst(tgt, { Color = ColorSequence.new(white, blue), Speed = NumberRange.new(10, 30), Lifetime = NumberRange.new(0.2, 0.5) }, 8)
			if R() < 0.3 then flash(blue, 0.12, 0.1) end
			shake(0.9 + t * 1.4, 0.12)
			for _, p in ipairs(bodyParts(char)) do
				p.Color = (R() < 0.5) and white or blue
			end
		end
		RunService.Heartbeat:Wait()
	end
	boom(2, 0.9)
	flash(white, 0.7, 0.9)
	punch(22, 0.6)
	shake(5, 1)
	light(pos, white, 14, 80, 1)
	sphere(pos, WHITE, 24, 0.35, 0)
	sphere(pos, blue, 46, 0.8, 0.4, Enum.Material.ForceField)
	ring(gp, blue, 60, 0.8)
	ring(gp, white, 38, 0.6)
	for _ = 1, 8 do
		local dir = V3(R() - 0.5, (R() - 0.3) * 0.8, R() - 0.5).Unit
		bolt(pos, pos + dir * (18 + R() * 12), 1.6, blue, 0.4, 1)
	end
	rays(pos, { blue, white, gold }, 50, 46, 0.8)
	burst(pos, { Color = ColorSequence.new(white, blue), Speed = NumberRange.new(40, 100) }, 90)
	launchParts(char, pos, 28, 1, 10)
	for _, cl in ipairs(coils) do
		tween(cl.tower, 0.6, { Transparency = 1 })
		tween(cl.ball, 0.6, { Size = ONE * 6, Transparency = 1 })
	end
end)

-- kategori + tag
-- ====================== NEW EFFECTS v13 ======================

-- 39. SUPERNOVA (becomes a star then explodes)
add("Supernova", "{i:sparkle}", C3(255, 226, 150), function(char, pos, gp)
	local gold, blue, white = C3(255, 205, 100), C3(110, 160, 255), C3(255, 250, 238)
	freezeParts(char)
	dim(0.3, 3.6)
	sfx(SND_BASS, 1.1, 0.4)
	riser(SND_BASS, 1.9, 0.35, 1.4, 1)
	flash(blue, 0.5, 0.18)
	light(pos, gold, 10, 80, 2.4)
	local core = fxPart(Enum.PartType.Ball, ONE * 0.5, white, CFrame.new(pos), 0, Enum.Material.Neon, 6)
	local halo = fxPart(Enum.PartType.Ball, ONE * 0.8, gold, CFrame.new(pos), 0.55, Enum.Material.Neon, 6)
	local parts, orig = bodyParts(char), {}
	for i, p in ipairs(parts) do
		orig[i] = { cf = p.CFrame, size = p.Size }
		p.Material = Enum.Material.Neon
		tween(p, 1.4, { Color = white })
	end
	local dur, t0, lastS = 1.9, os.clock(), 0
	while true do
		local now = os.clock()
		local t = (now - t0) / dur
		if t >= 1 then break end
		local k = t ^ 1.7
		local s = 0.5 + t * t * 9
		core.Size = ONE * s
		halo.Size = ONE * (s * 1.7 + math.sin(now * 28) * 0.5)
		for i, p in ipairs(parts) do
			local o = orig[i]
			p.CFrame = CFrame.new(o.cf.Position:Lerp(pos, k)) * o.cf.Rotation
			p.Size = o.size * (1 - 0.85 * k)
		end
		if now - lastS > 0.05 then
			lastS = now
			for _ = 1, 2 do
				local a, r = R() * 6.283, 14 + R() * 12
				local from = pos + V3(math.cos(a) * r, (R() - 0.5) * r * 0.8, math.sin(a) * r)
				local e = fxPart(Enum.PartType.Ball, ONE * (0.25 + R() * 0.4), (R() < 0.5) and gold or blue, CFrame.new(from), 0, nil, 1.5)
				tween(e, 0.5, { Position = pos, Size = ONE * 0.05, Transparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
			end
		end
		RunService.Heartbeat:Wait()
	end
	hide(char)
	tween(core, 0.12, { Size = ONE * 0.3 })
	task.wait(0.12)
	boom(2.2, 0.55)
	flash(white, 0.9, 1)
	punch(28, 0.8)
	shake(6, 1.3)
	sphere(pos, white, 70, 0.7, 0)
	sphere(pos, gold, 120, 1.1, 0.35)
	sphere(pos, blue, 170, 1.6, 0.7, Enum.Material.ForceField)
	ring(gp, white, 130, 0.9)
	ring(gp, gold, 90, 0.7)
	ring(gp, blue, 190, 1.3)
	rays(pos, { white, gold, blue }, 80, 90, 1.1)
	burst(pos, { Color = ColorSequence.new(white, gold), Speed = NumberRange.new(60, 150), Size = NS(5, 0), Lifetime = NumberRange.new(1, 2.2) }, 140)
	shards(pos, gold, 44, Enum.Material.Neon, 80, 0.6)
	pillar(gp, white, 140, 7, 1.3)
	pillar(pos, blue, 100, 3, 1.1)
	embers(gp, gold, 70, 50, 50)
	light(pos, white, 16, 140, 1.6)
	core:Destroy()
	halo:Destroy()
end)

-- 40. FIREWORKS (becomes fireworks)
add("Fireworks", "{i:sparkles}", C3(255, 95, 160), function(char, pos, gp)
	local pal = { C3(255, 90, 150), C3(255, 210, 80), C3(90, 220, 255), C3(160, 255, 120), C3(190, 130, 255) }
	freezeParts(char)
	dim(0.2, 3.8)
	sfx(SND_PING, 1, 0.9)
	flash(pal[2], 0.4, 0.2)
	ring(gp, pal[1], 22, 0.6)
	local parts, orig = bodyParts(char), {}
	for i, p in ipairs(parts) do
		orig[i] = { cf = p.CFrame, size = p.Size }
		p.Material = Enum.Material.Neon
		tween(p, 0.5, { Color = pal[1] })
	end
	local trailP = fxPart(Enum.PartType.Ball, ONE * 0.6, pal[2], CFrame.new(pos), 1, nil, 4)
	local em = stream(trailP, { Color = ColorSequence.new(WHITE, pal[2]), Texture = TEX_SPARK, Size = NS(1.4, 0), Lifetime = NumberRange.new(0.4, 0.9), Speed = NumberRange.new(2, 8), Rate = 160, Acceleration = V3(0, -10, 0) })
	local H = 52
	local dur, t0 = 1.0, os.clock()
	while true do
		local t = (os.clock() - t0) / dur
		if t >= 1 then break end
		local c = pos + V3(math.sin(t * 22) * 0.8, H * t * t, math.cos(t * 19) * 0.8)
		trailP.Position = c
		for i, p in ipairs(parts) do
			local o = orig[i]
			p.CFrame = CFrame.new(c + (o.cf.Position - pos) * 0.3) * o.cf.Rotation
			p.Size = o.size * 0.55
		end
		RunService.Heartbeat:Wait()
	end
	em.Enabled = false
	hide(char)
	local top = pos + V3(0, H, 0)
	local function shell(center, c1, c2, radius, n, flat)
		sfx(SND_SNAP, 0.9, 0.8 + R() * 0.8)
		light(center, c1, 8, 70, 1.2)
		for i = 0, n - 1 do
			local dir
			if flat then
				local a = i / n * 6.283
				dir = V3(math.cos(a), 0.15 * math.sin(a * 3), math.sin(a))
			else
				local y = 1 - (i / math.max(n - 1, 1)) * 2
				local r = math.sqrt(math.max(0, 1 - y * y))
				local th = i * 2.399963
				dir = V3(math.cos(th) * r, y, math.sin(th) * r)
			end
			local col = (i % 2 == 0) and c1 or c2
			local s = fxPart(Enum.PartType.Block, V3(0.28, 0.28, 2.6), col, CFrame.lookAt(center + dir * 2, center + dir * 5), 0, nil, 3)
			tween(s, 1.4, { Position = center + dir * radius, Size = V3(0.06, 0.06, 0.7) }, Enum.EasingStyle.Quart)
			task.delay(1.0, function() tween(s, 0.4, { Transparency = 1 }) end)
			task.delay(0.9, function()
				local d = fxPart(Enum.PartType.Ball, ONE * 0.45, col, CFrame.new(center + dir * radius), 0, nil, 2)
				tween(d, 1.3, { Position = d.Position - V3(0, 14 + R() * 6, 0), Size = ONE * 0.05, Transparency = 1 }, Enum.EasingStyle.Sine)
			end)
		end
		burst(center, { Color = ColorSequence.new(c1, c2), Speed = NumberRange.new(20, 50), Size = NS(2.4, 0), Lifetime = NumberRange.new(0.7, 1.4) }, 30)
	end
	boom(1.6, 0.9)
	flash(pal[1], 0.5, 0.5)
	punch(14, 0.5)
	shake(3, 0.8)
	shell(top, pal[1], pal[2], 34, I(80))
	ring(top, WHITE, 40, 0.7)
	task.delay(0.35, function()
		shell(top + V3(-16, -5, 8), pal[3], pal[4], 22, I(50))
		shell(top + V3(17, -7, -9), pal[5], pal[2], 22, I(50))
	end)
	task.delay(0.8, function() shell(top, pal[3], pal[1], 40, I(36), true) end)
	task.delay(1.0, function() embers(top, pal[2], 40, -20, 36) end)
	task.wait(1.8)
end)

-- 41. ANVIL (digencet landasan)
add("Anvil", "{i:hammer}", C3(150, 162, 180), function(char, pos, gp)
	local steel, dark, gold = C3(120, 130, 146), C3(54, 58, 68), C3(255, 215, 90)
	freezeParts(char)
	local ctr = V3(pos.X, gp.Y, pos.Z)
	local shadow = fxPart(Enum.PartType.Cylinder, V3(0.1, 1, 1), Color3.new(0, 0, 0), CFrame.new(ctr + V3(0, 0.06, 0)) * ANG(0, 0, PI / 2), 0.7, Enum.Material.SmoothPlastic, 4)
	local parts = {}
	local function ap(size, rel, color)
		local p = fxPart(Enum.PartType.Block, size, color, CFrame.new(ctr + V3(0, 62, 0)) * rel, 0, Enum.Material.Metal, 6)
		parts[#parts + 1] = { p = p, rel = rel }
	end
	ap(V3(7, 1.4, 5), CFrame.new(0, 0.7, 0), dark)
	ap(V3(4, 2.6, 3.4), CFrame.new(0, 2.7, 0), steel)
	ap(V3(9, 2, 5), CFrame.new(0, 4.9, 0), steel)
	ap(V3(4.2, 1.6, 3), CFrame.new(6.2, 4.7, 0), steel)
	ap(V3(2.2, 1.0, 2), CFrame.new(8.6, 4.5, 0), dark)
	ap(V3(8.6, 0.25, 4.6), CFrame.new(0, 6.0, 0), C3(176, 186, 202))
	local function put(y)
		for _, d in ipairs(parts) do d.p.CFrame = CFrame.new(ctr + V3(0, y, 0)) * ANG(0, 0.5, 0) * d.rel end
	end
	put(62)
	dim(0.16, 3.2)
	sfx(SND_BASS, 0.7, 1.4)
	tween(shadow, 0.6, { Size = V3(0.1, 16, 16), Transparency = 0.35 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	local t0 = os.clock()
	while true do
		local t = (os.clock() - t0) / 0.6
		if t >= 1 then break end
		put(62 - 62 * t * t)
		RunService.Heartbeat:Wait()
	end
	put(0)
	boom(1.8, 0.8)
	punch(18, 0.5)
	shake(5, 0.8)
	flash(WHITE, 0.25, 0.4)
	ring(ctr + V3(0, 0.2, 0), WHITE, 40, 0.5)
	ring(ctr + V3(0, 0.2, 0), steel, 26, 0.4)
	burst(ctr + V3(0, 1, 0), { Color = ColorSequence.new(C3(210, 205, 195), C3(120, 118, 112)), Texture = TEX_SMOKE, Speed = NumberRange.new(12, 34), Size = NS(6, 12), Lifetime = NumberRange.new(0.8, 1.6), LightEmission = 0 }, 40)
	burst(ctr + V3(0, 3, 0), { Color = ColorSequence.new(gold, WHITE), Speed = NumberRange.new(20, 60), Size = NS(1.6, 0), Lifetime = NumberRange.new(0.4, 0.9) }, 40)
	for _, p in ipairs(bodyParts(char)) do
		p.Material = Enum.Material.SmoothPlastic
		tween(p, 0.1, { Size = V3(p.Size.X * 1.9, 0.18, p.Size.Z * 1.9), Position = V3(p.Position.X, ctr.Y + 0.1, p.Position.Z) })
	end
	popup(pos + V3(0, 6, 0), "BONK!", gold, 34)
	task.wait(0.45)
	local t1 = os.clock()
	while true do
		local u = (os.clock() - t1) / 0.5
		if u >= 1 then break end
		put(28 * u * u)
		for _, d in ipairs(parts) do d.p.Transparency = u end
		RunService.Heartbeat:Wait()
	end
	for _, d in ipairs(parts) do d.p:Destroy() end
	local stars = {}
	for i = 1, 5 do stars[i] = fxPart(Enum.PartType.Ball, ONE * 0.7, gold, CFrame.new(pos), 0, nil, 3) end
	local t2 = os.clock()
	while os.clock() - t2 < 1.2 do
		local tt = os.clock() - t2
		for i, s in ipairs(stars) do
			local a = tt * 6 + i * 1.2566
			s.Position = ctr + V3(math.cos(a) * 2.4, 3.2 + math.sin(tt * 8 + i) * 0.25, math.sin(a) * 2.4)
		end
		RunService.Heartbeat:Wait()
	end
	for _, s in ipairs(stars) do tween(s, 0.3, { Size = ONE * 0.05, Transparency = 1 }) end
	for _, p in ipairs(bodyParts(char)) do tween(p, 0.5, { Transparency = 1 }) end
	burst(ctr + V3(0, 1, 0), { Color = ColorSequence.new(WHITE, gold), Speed = NumberRange.new(8, 24), Size = NS(1.4, 0), Lifetime = NumberRange.new(0.5, 1) }, 30)
	tween(shadow, 0.4, { Transparency = 1 })
end)

-- 42. SANDSTORM (becomes sand then blown away by a storm)
add("Sandstorm", "{i:wind}", C3(232, 190, 110), function(char, pos, gp)
	local sandA, sandB, dune = C3(238, 200, 128), C3(196, 150, 84), C3(255, 232, 170)
	freezeParts(char)
	dim(0.16, 3.4)
	loopSfx(SFX.wind, 0.8, 3, 0.85)
	riser(SND_BASS, 1.4, 0.4, 0.9, 0.6)
	flash(sandA, 0.4, 0.15)
	local ctr = V3(pos.X, gp.Y, pos.Z)
	local base = fxPart(Enum.PartType.Ball, ONE, sandA, CFrame.new(ctr + V3(0, 1, 0)), 1, nil, 5)
	local em = stream(base, { Color = ColorSequence.new(dune, sandB), Texture = TEX_SMOKE, Size = NS(6, 14), Lifetime = NumberRange.new(1, 2), Speed = NumberRange.new(8, 22), Rate = 70, LightEmission = 0 })
	ring(ctr + V3(0, 0.1, 0), dune, 36, 0.8)
	cracks(ctr, sandB)
	local parts = bodyParts(char)
	for _, p in ipairs(parts) do
		p.Material = Enum.Material.Sand
		tween(p, 0.5, { Color = sandB })
	end
	local grains = {}
	for i = 1, I(150) do
		local off = V3((R() - 0.5) * 3, (R() - 0.5) * 6, (R() - 0.5) * 2)
		local g = fxPart(Enum.PartType.Block, ONE * (0.18 + R() * 0.3), (R() < 0.5) and sandA or sandB, CFrame.new(pos + off), 0, Enum.Material.Sand, 5)
		grains[i] = { p = g, a = R() * 6.283, r = 0.8 + R() * 2.5, h = (pos.Y - ctr.Y) + off.Y, w = 3 + R() * 5, k = 0.5 + R() * 1.5, rx = R() * 6, ry = R() * 6, rz = R() * 6 }
	end
	local wind = V3(R() - 0.5, 0, R() - 0.5)
	wind = ((wind.Magnitude > 0.1) and wind.Unit or V3(1, 0, 0)) * 60
	local dur, t0 = 2.6, os.clock()
	while true do
		local t = (os.clock() - t0) / dur
		if t >= 1 then break end
		local erode = math.clamp((t - 0.15) / 0.5, 0, 1)
		local blow = math.clamp((t - 0.55) / 0.45, 0, 1) ^ 1.6
		for _, g in ipairs(grains) do
			local a = g.a + g.w * t * (1 + t)
			local r = g.r * (1 + t * 4)
			g.p.CFrame = CFrame.new(ctr.X + math.cos(a) * r + wind.X * blow * blow * g.k, ctr.Y + g.h + t * 9 * g.k, ctr.Z + math.sin(a) * r + wind.Z * blow * blow * g.k) * ANG(g.rx * t, g.ry * t, g.rz * t)
			g.p.Transparency = blow
		end
		for _, p in ipairs(parts) do p.Transparency = erode end
		RunService.Heartbeat:Wait()
	end
	hide(char)
	em.Enabled = false
	punch(8, 0.4)
	burst(ctr + V3(0, 4, 0), { Color = ColorSequence.new(dune, sandB), Texture = TEX_SMOKE, Speed = NumberRange.new(10, 30), Size = NS(5, 12), Lifetime = NumberRange.new(0.8, 1.6), LightEmission = 0 }, 30)
end)

-- 43. TITAN FIST (giant fist from the sky)
add("Titan Fist", "{i:hand}", C3(255, 120, 66), function(char, pos, gp)
	local rock, rock2, lava = C3(88, 72, 70), C3(62, 52, 52), C3(255, 120, 50)
	freezeParts(char)
	dim(0.26, 3.4)
	local ctr = V3(pos.X, gp.Y, pos.Z)
	sfx(SND_BASS, 1.1, 0.35)
	riser(SND_BASS, 1.2, 0.3, 1.1, 0.9)
	local shadow = fxPart(Enum.PartType.Cylinder, V3(0.1, 1, 1), Color3.new(0, 0, 0), CFrame.new(ctr + V3(0, 0.06, 0)) * ANG(0, 0, PI / 2), 0.6, Enum.Material.SmoothPlastic, 5)
	tween(shadow, 0.9, { Size = V3(0.1, 26, 26), Transparency = 0.3 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	local parts = {}
	local function fp(size, rel, color, mat)
		local p = fxPart(Enum.PartType.Block, size, color, CFrame.new(ctr + V3(0, 90, 0)) * rel, 0, mat or Enum.Material.Slate, 6)
		parts[#parts + 1] = { p = p, rel = rel }
	end
	fp(V3(13, 6, 13), CFrame.new(0, 11, 0), rock)
	for _, i in ipairs({ -1.5, -0.5, 0.5, 1.5 }) do
		fp(V3(3, 7.2, 3.6), CFrame.new(i * 3.2, 6, 4.6), rock2)
		fp(V3(3.1, 2.2, 3.7), CFrame.new(i * 3.2, 2.7, 5.2), rock)
		fp(V3(2.4, 0.5, 2.4), CFrame.new(i * 3.2, 7, 6.6), lava, Enum.Material.Neon)
	end
	fp(V3(3.2, 3.2, 8), CFrame.new(-7.3, 8.5, 1), rock)
	local function put(y)
		for _, d in ipairs(parts) do d.p.CFrame = CFrame.new(ctr + V3(0, y, 0)) * ANG(0, 0.3, 0) * d.rel end
	end
	put(90)
	local t0 = os.clock()
	while true do
		local t = (os.clock() - t0) / 0.8
		if t >= 1 then break end
		put(90 - 90 * t * t * t)
		RunService.Heartbeat:Wait()
	end
	put(0)
	boom(2, 0.7)
	punch(22, 0.6)
	shake(6, 1)
	flash(lava, 0.5, 0.5)
	light(ctr + V3(0, 3, 0), lava, 10, 70, 1.4)
	ring(ctr + V3(0, 0.2, 0), WHITE, 70, 0.6)
	ring(ctr + V3(0, 0.2, 0), lava, 90, 0.9)
	ring(ctr + V3(0, 0.2, 0), rock, 55, 0.7)
	sphere(ctr + V3(0, 2, 0), lava, 26, 0.5, 0.2)
	cracks(ctr, lava)
	task.delay(0.1, function() cracks(ctr, lava) end)
	shards(ctr + V3(0, 2, 0), rock, 36, Enum.Material.Slate, 45, 1.3)
	burst(ctr + V3(0, 1, 0), { Color = ColorSequence.new(C3(190, 170, 150), C3(90, 80, 74)), Texture = TEX_SMOKE, Speed = NumberRange.new(14, 40), Size = NS(7, 14), Lifetime = NumberRange.new(0.9, 1.8), LightEmission = 0 }, 44)
	embers(ctr, lava, 40, 24, 24)
	for _, p in ipairs(bodyParts(char)) do
		tween(p, 0.1, { Size = V3(p.Size.X * 1.9, 0.18, p.Size.Z * 1.9), Position = V3(p.Position.X, ctr.Y + 0.1, p.Position.Z) })
	end
	task.wait(0.7)
	local t1 = os.clock()
	while true do
		local u = (os.clock() - t1) / 0.6
		if u >= 1 then break end
		put(40 * u * u)
		for _, d in ipairs(parts) do d.p.Transparency = u end
		RunService.Heartbeat:Wait()
	end
	for _, d in ipairs(parts) do d.p:Destroy() end
	for _, p in ipairs(bodyParts(char)) do tween(p, 0.4, { Transparency = 1 }) end
	tween(shadow, 0.4, { Transparency = 1 })
end)

-- 44. FROSTBITE (freezes into an ice statue then shatters)
add("Frostbite", "{i:cloud-snow}", C3(150, 225, 255), function(char, pos, gp)
	local ice, deep, white = C3(160, 226, 255), C3(70, 150, 230), C3(240, 252, 255)
	local ctr = V3(pos.X, gp.Y, pos.Z)
	freezeParts(char)
	dim(0.14, 3)
	flash(ice, 0.5, 0.2)
	sfx(SND_PING, 0.8, 0.5)
	ring(ctr + V3(0, 0.1, 0), ice, 34, 0.7)
	local frost = fxPart(Enum.PartType.Cylinder, V3(0.06, 1, 1), white, CFrame.new(ctr + V3(0, 0.05, 0)) * ANG(0, 0, PI / 2), 0.35, Enum.Material.Ice, 6)
	tween(frost, 0.6, { Size = V3(0.06, 22, 22) })
	task.delay(2.4, function() tween(frost, 1.2, { Transparency = 1 }) end)
	for _, p in ipairs(bodyParts(char)) do
		p.Material = Enum.Material.Ice
		tween(p, 0.5, { Color = ice, Transparency = 0.2 })
	end
	for i = 1, I(10) do
		local a, d, h = (i / 10) * 6.283 + R() * 0.4, 3 + R() * 2.6, 4 + R() * 6
		local base = ctr + V3(math.cos(a) * d, 0, math.sin(a) * d)
		local sp = fxPart(Enum.PartType.Block, V3(1.1, 0.1, 1.1), (R() < 0.5) and ice or white, CFrame.new(base) * ANG((R() - 0.5) * 0.5, R() * 6, (R() - 0.5) * 0.5), 0.12, Enum.Material.Ice, 6)
		tween(sp, 0.35 + R() * 0.3, { Size = V3(1.1, h, 1.1), Position = base + V3(0, h / 2, 0) }, Enum.EasingStyle.Back)
		task.delay(2.2, function() tween(sp, 0.4, { Transparency = 1 }) end)
	end
	local mist = fxPart(Enum.PartType.Ball, ONE, white, CFrame.new(ctr + V3(0, 1, 0)), 1, nil, 4)
	local em = stream(mist, { Color = ColorSequence.new(white, deep), Texture = TEX_SMOKE, Size = NS(5, 10), Lifetime = NumberRange.new(1, 1.8), Speed = NumberRange.new(2, 8), Rate = 40, LightEmission = 0.4 })
	task.wait(1.2)
	em.Enabled = false
	shards(pos, ice, 46, Enum.Material.Ice, 34, 0.8)
	shards(pos, white, 26, Enum.Material.Glass, 24, 0.5)
	boom(1.3, 1.3)
	shake(4.5, 0.7)
	punch(14, 0.4)
	flash(white, 0.4, 0.35)
	rays(pos, { ice, white, deep }, 28, 30, 0.6)
	ring(ctr + V3(0, 0.2, 0), white, 44, 0.5)
	burst(pos, { Color = ColorSequence.new(white, ice), Speed = NumberRange.new(14, 44), Size = NS(1.3, 0), Lifetime = NumberRange.new(0.6, 1.3) }, 50)
	hide(char)
	popup(pos + V3(0, 5, 0), "FROZEN", ice, 32)
	for _ = 1, I(40) do
		local f = fxPart(Enum.PartType.Ball, ONE * (0.14 + R() * 0.2), white, CFrame.new(ctr + V3((R() - 0.5) * 16, 12 + R() * 6, (R() - 0.5) * 16)), 0.1, nil, 4)
		tween(f, 1.6 + R() * 1.2, { Position = f.Position - V3((R() - 0.5) * 4, 15, (R() - 0.5) * 4), Transparency = 1 }, Enum.EasingStyle.Sine)
	end
end)

-- 45. CRYSTALLIZE (becomes a purple crystal then explodes)
add("Crystallize", "{i:gem}", C3(190, 120, 255), function(char, pos, gp)
	local amethyst, cyan, white = C3(176, 96, 255), C3(110, 230, 255), C3(250, 240, 255)
	local ctr = V3(pos.X, gp.Y, pos.Z)
	freezeParts(char)
	dim(0.14, 2.6)
	sfx(SND_PING, 0.9, 0.8)
	riser(SND_BASS, 1.2, 0.5, 1.2, 0.5)
	flash(amethyst, 0.4, 0.2)
	for _, p in ipairs(bodyParts(char)) do
		p.Material = Enum.Material.Glass
		tween(p, 0.6, { Color = amethyst, Transparency = 0.15 })
	end
	local spikes = {}
	for i = 1, I(18) do
		local dir = V3(R() - 0.5, R() * 0.9 - 0.15, R() - 0.5).Unit
		local len = 3.5 + R() * 6
		local sp = fxPart(Enum.PartType.Block, V3(0.5 + R() * 0.5, 0.5 + R() * 0.5, 0.1), (R() < 0.4) and cyan or amethyst, CFrame.lookAt(pos, pos + dir), 0.05, Enum.Material.Neon, 6)
		spikes[i] = { p = sp, dir = dir, len = len, w = sp.Size.X, h = sp.Size.Y }
	end
	local t0 = os.clock()
	while true do
		local t = (os.clock() - t0) / 0.9
		if t >= 1 then break end
		local e = 1 - (1 - t) ^ 3
		for _, s in ipairs(spikes) do
			local l = s.len * e
			s.p.Size = V3(s.w, s.h, math.max(l, 0.1))
			s.p.CFrame = CFrame.lookAt(pos + s.dir * (l / 2), pos + s.dir * l)
		end
		RunService.Heartbeat:Wait()
	end
	light(pos, amethyst, 10, 40, 0.9)
	ring(ctr + V3(0, 0.2, 0), amethyst, 30, 0.5)
	task.wait(0.35)
	boom(1.2, 1.1)
	shards(pos, amethyst, 50, Enum.Material.Glass, 36, 0.8)
	shards(pos, cyan, 24, Enum.Material.Neon, 28, 0.5)
	shake(4, 0.7)
	punch(14, 0.4)
	flash(white, 0.4, 0.35)
	rays(pos, { amethyst, cyan, white }, 32, 36, 0.6)
	burst(pos, { Color = ColorSequence.new(white, amethyst), Speed = NumberRange.new(16, 50), Size = NS(1.5, 0) }, 50)
	sphere(pos, white, 18, 0.35, 0.4, Enum.Material.ForceField)
	for _, s in ipairs(spikes) do
		tween(s.p, 0.35, { Transparency = 1, Position = s.p.Position + s.dir * 8 })
	end
	hide(char)
	popup(pos + V3(0, 5, 0), "CRYSTAL", amethyst, 30)
end)

-- 46. HELLGATE (gerbang neraka menarik korban ke bawah)
add("Hellgate", "{i:flame}", C3(255, 50, 40), function(char, pos, gp)
	local red, orange, black = C3(255, 48, 36), C3(255, 150, 40), C3(20, 8, 8)
	local ctr = V3(pos.X, gp.Y, pos.Z)
	freezeParts(char)
	dim(0.3, 3.4)
	sfx(SND_BASS, 1.2, 0.3)
	riser(SND_BASS, 1.0, 0.3, 0.9, 0.8)
	shake(2.5, 1.4)
	local gate = fxPart(Enum.PartType.Cylinder, V3(0.06, 1, 1), black, CFrame.new(ctr + V3(0, 0.05, 0)) * ANG(0, 0, PI / 2), 0, Enum.Material.SmoothPlastic, 6)
	local rune = fxPart(Enum.PartType.Cylinder, V3(0.08, 1, 1), red, CFrame.new(ctr + V3(0, 0.08, 0)) * ANG(0, 0, PI / 2), 0.1, Enum.Material.Neon, 6)
	local inner = fxPart(Enum.PartType.Cylinder, V3(0.09, 1, 1), orange, CFrame.new(ctr + V3(0, 0.1, 0)) * ANG(0, 0, PI / 2), 0.25, Enum.Material.Neon, 6)
	tween(gate, 0.5, { Size = V3(0.06, 17, 17) })
	tween(rune, 0.55, { Size = V3(0.08, 19, 19) })
	tween(inner, 0.6, { Size = V3(0.09, 11, 11) })
	cracks(ctr, red)
	for i = 1, 8 do
		local a = i / 8 * 6.283
		local b = ctr + V3(math.cos(a) * 9, 0, math.sin(a) * 9)
		task.delay(0.2 + i * 0.06, function() pillar(b, (i % 2 == 0) and red or orange, 26, 2.2, 1.4) end)
	end
	local fire = fxPart(Enum.PartType.Ball, ONE, red, CFrame.new(ctr + V3(0, 1, 0)), 1, nil, 5)
	local em = stream(fire, { Color = ColorSequence.new(orange, red), Texture = TEX_FIRE, Size = NS(5, 1), Lifetime = NumberRange.new(0.8, 1.4), Speed = NumberRange.new(10, 26), Rate = 90, Spread = Vector2.new(25, 25), Acceleration = V3(0, 14, 0) })
	light(ctr + V3(0, 3, 0), red, 12, 55, 2.2)
	task.wait(0.5)
	local parts = bodyParts(char)
	for _, p in ipairs(parts) do
		p.Material = Enum.Material.Basalt
		tween(p, 0.4, { Color = black })
	end
	local t0 = os.clock()
	local orig = {}
	for i, p in ipairs(parts) do orig[i] = p.CFrame end
	while true do
		local t = (os.clock() - t0) / 1.1
		if t >= 1 then break end
		local e = t * t
		for i, p in ipairs(parts) do
			p.CFrame = orig[i] * ANG(0, e * 4, 0) - V3(0, e * 12, 0)
			p.Transparency = math.clamp((t - 0.55) / 0.45, 0, 1)
		end
		RunService.Heartbeat:Wait()
	end
	hide(char)
	boom(1.4, 0.9)
	punch(16, 0.45)
	shake(6, 0.9)
	flash(red, 0.5, 0.4)
	ring(ctr + V3(0, 0.2, 0), red, 50, 0.6)
	burst(ctr + V3(0, 1, 0), { Color = ColorSequence.new(orange, red), Texture = TEX_FIRE, Speed = NumberRange.new(14, 46), Size = NS(3, 0), Lifetime = NumberRange.new(0.6, 1.4) }, 50)
	embers(ctr + V3(0, 1, 0), orange, 40, 22, 16)
	popup(pos + V3(0, 5, 0), "DAMNED", red, 32)
	em.Enabled = false
	task.wait(0.9)
	tween(gate, 0.8, { Size = V3(0.06, 1, 1), Transparency = 1 })
	tween(rune, 0.8, { Size = V3(0.08, 1, 1), Transparency = 1 })
	tween(inner, 0.8, { Size = V3(0.09, 1, 1), Transparency = 1 })
end)

-- 47. PIXELATE (breaks apart into floating pixel cubes)
add("Pixelate", "{i:laptop}", C3(60, 255, 190), function(char, pos, gp)
	local cols = { C3(60, 255, 190), C3(70, 170, 255), C3(255, 70, 200), WHITE }
	local ctr = V3(pos.X, gp.Y, pos.Z)
	freezeParts(char)
	dim(0.12, 2.6)
	sfx(SND_PING, 0.8, 1.6)
	flash(cols[1], 0.3, 0.2)
	local scan = fxPart(Enum.PartType.Cylinder, V3(0.2, 7, 7), cols[1], CFrame.new(ctr + V3(0, 0.2, 0)) * ANG(0, 0, PI / 2), 0.25, Enum.Material.Neon, 3)
	tween(scan, 0.7, { Position = ctr + V3(0, 8, 0) }, Enum.EasingStyle.Linear)
	tween(scan, 0.2, { Transparency = 1 }).Completed:Connect(function() end)
	local cubes, cap = {}, I(130)
	for _, p in ipairs(bodyParts(char)) do
		if #cubes >= cap then break end
		local s = p.Size
		local nx, ny, nz = math.max(1, math.floor(s.X / 0.9)), math.max(1, math.floor(s.Y / 0.9)), math.max(1, math.floor(s.Z / 0.9))
		for ix = 1, nx do
			for iy = 1, ny do
				for iz = 1, nz do
					if #cubes < cap then
						local off = V3((ix - 0.5) / nx - 0.5, (iy - 0.5) / ny - 0.5, (iz - 0.5) / nz - 0.5) * s
						local c = fxPart(Enum.PartType.Block, ONE * 0.62, cols[R(1, #cols)], p.CFrame * CFrame.new(off), 0, Enum.Material.Neon, 5)
						cubes[#cubes + 1] = c
					end
				end
			end
		end
	end
	hide(char)
	task.wait(0.15)
	for _, c in ipairs(cubes) do
		local d = R() * 0.7
		task.delay(d, function()
			if not c.Parent then return end
			c.Color = cols[R(1, #cols)]
			tween(c, 1.1 + R() * 0.9, {
				Position = c.Position + V3((R() - 0.5) * 10, 6 + R() * 14, (R() - 0.5) * 10),
				Size = ONE * 0.05,
				Transparency = 1,
				Orientation = V3(R(0, 360), R(0, 360), R(0, 360)),
			}, Enum.EasingStyle.Sine)
		end)
	end
	for i = 1, 3 do
		task.delay(i * 0.18, function()
			flash(cols[i], 0.15, 0.12)
			burst(pos, { Color = ColorSequence.new(cols[i], WHITE), Speed = NumberRange.new(10, 34), Size = NS(0.9, 0), Lifetime = NumberRange.new(0.4, 0.9) }, 24)
		end)
	end
	boom(0.9, 1.4)
	punch(10, 0.35)
	shake(2.5, 0.5)
	ring(ctr + V3(0, 0.2, 0), cols[2], 30, 0.5)
	popup(pos + V3(0, 5, 0), "DELETED", cols[1], 30)
end)

-- 48. ORIGAMI (becomes folded paper then flies away spinning)
add("Origami", "{i:flower-2}", C3(255, 120, 150), function(char, pos, gp)
	local paper = { C3(250, 246, 238), C3(255, 120, 140), C3(255, 205, 100), C3(120, 190, 255) }
	local ctr = V3(pos.X, gp.Y, pos.Z)
	freezeParts(char)
	dim(0.1, 3)
	sfx(SND_SNAP, 0.9, 1.4)
	sfx(SFX.wind, 0.5, 1.4)
	flash(paper[1], 0.3, 0.15)
	local parts = bodyParts(char)
	for i, p in ipairs(parts) do
		p.Material = Enum.Material.SmoothPlastic
		tween(p, 0.35, { Color = paper[(i % #paper) + 1], Size = V3(p.Size.X * 1.5, 0.07, p.Size.Z * 1.5) })
	end
	local sheets = {}
	for i = 1, I(46) do
		local c = fxPart(Enum.PartType.Block, V3(0.9 + R() * 0.8, 0.04, 0.9 + R() * 0.8), paper[R(1, #paper)], CFrame.new(pos + V3((R() - 0.5) * 3, (R() - 0.5) * 5, (R() - 0.5) * 3)), 0, Enum.Material.SmoothPlastic, 5)
		sheets[i] = { p = c, a = R() * 6.283, r = 1 + R() * 2.5, w = 3 + R() * 4, k = 0.6 + R() * 1.2, rx = R() * 7, rz = R() * 7 }
	end
	task.wait(0.35)
	boom(0.8, 1.5)
	punch(8, 0.3)
	local orig = {}
	for i, p in ipairs(parts) do orig[i] = p.CFrame end
	local t0 = os.clock()
	while true do
		local t = (os.clock() - t0) / 2.2
		if t >= 1 then break end
		local fade = math.clamp((t - 0.6) / 0.4, 0, 1)
		for _, s in ipairs(sheets) do
			local a = s.a + s.w * t * (1 + t)
			local r = s.r * (1 + t * 3.5)
			s.p.CFrame = CFrame.new(ctr.X + math.cos(a) * r, pos.Y + t * 16 * s.k, ctr.Z + math.sin(a) * r) * ANG(s.rx * t, a, s.rz * t)
			s.p.Transparency = fade
		end
		for i, p in ipairs(parts) do
			local a = t * 7 + i
			p.CFrame = orig[i] * ANG(t * 9, t * 6, 0) + V3(math.cos(a) * t * 8, t * 14, math.sin(a) * t * 8)
			p.Transparency = fade
		end
		RunService.Heartbeat:Wait()
	end
	hide(char)
	burst(pos + V3(0, 6, 0), { Color = ColorSequence.new(paper[2], paper[1]), Speed = NumberRange.new(6, 20), Size = NS(1.2, 0), Lifetime = NumberRange.new(0.8, 1.6), Acceleration = V3(0, -6, 0) }, 40)
	popup(pos + V3(0, 5, 0), "FOLDED", paper[2], 30)
end)

-- 49. BLAST OFF (terlempar ke langit, berkilau di ujung)
add("Blast Off", "{i:rocket}", C3(255, 214, 90), function(char, pos, gp)
	local gold, orange, white = C3(255, 214, 90), C3(255, 140, 50), C3(255, 250, 230)
	local ctr = V3(pos.X, gp.Y, pos.Z)
	freezeParts(char)
	dim(0.1, 2.4)
	sfx(SND_BASS, 1, 0.5)
	boom(1.2, 1.2)
	punch(18, 0.4)
	shake(5, 0.8)
	flash(white, 0.3, 0.3)
	ring(ctr + V3(0, 0.2, 0), white, 44, 0.5)
	ring(ctr + V3(0, 0.2, 0), orange, 28, 0.4)
	cracks(ctr, orange)
	burst(ctr + V3(0, 1, 0), { Color = ColorSequence.new(C3(210, 200, 185), C3(120, 116, 110)), Texture = TEX_SMOKE, Speed = NumberRange.new(14, 36), Size = NS(6, 12), Lifetime = NumberRange.new(0.8, 1.6), LightEmission = 0 }, 36)
	local parts, orig = bodyParts(char), {}
	for i, p in ipairs(parts) do orig[i] = p.CFrame end
	local trail = fxPart(Enum.PartType.Ball, ONE, orange, CFrame.new(pos), 1, nil, 4)
	local em = stream(trail, { Color = ColorSequence.new(white, orange), Texture = TEX_FIRE, Size = NS(4, 0), Lifetime = NumberRange.new(0.5, 0.9), Speed = NumberRange.new(2, 8), Rate = 120, Spread = Vector2.new(30, 30), Acceleration = V3(0, -10, 0) })
	local sparks = stream(trail, { Color = ColorSequence.new(gold, white), Size = NS(1.1, 0), Lifetime = NumberRange.new(0.4, 0.8), Speed = NumberRange.new(6, 18), Rate = 80 })
	local t0, H = os.clock(), 260
	while true do
		local t = (os.clock() - t0) / 1.2
		if t >= 1 then break end
		local h = H * t * t
		for i, p in ipairs(parts) do
			p.CFrame = orig[i] * ANG(t * 18, t * 12, 0) + V3(0, h, 0)
		end
		trail.Position = pos + V3(0, h, 0)
		RunService.Heartbeat:Wait()
	end
	em.Enabled, sparks.Enabled = false, false
	hide(char)
	local top = pos + V3(0, H, 0)
	burst(top, { Color = ColorSequence.new(white, gold), Speed = NumberRange.new(30, 90), Size = NS(6, 0), Lifetime = NumberRange.new(0.6, 1.4) }, 60)
	sphere(top, white, 70, 0.5, 0.2)
	ring(top, gold, 110, 0.7)
	light(top, gold, 14, 120, 0.8)
	sfx(SND_PING, 1.1, 1.2)
	sfx(SND_PING, 0.8, 1.8)
	popup(top, "BLAST OFF!", gold, 40)
end)

-- 50. RAILGUN (sinar rel menembus korban)
add("Railgun", "{i:crosshair}", C3(90, 200, 255), function(char, pos, gp)
	local cyan, blue, white = C3(90, 210, 255), C3(40, 110, 255), C3(240, 252, 255)
	local ctr = V3(pos.X, gp.Y, pos.Z)
	local c = cam()
	local dir = c and V3(c.CFrame.RightVector.X, 0, c.CFrame.RightVector.Z) or V3(1, 0, 0)
	dir = (dir.Magnitude > 0.1) and dir.Unit or V3(1, 0, 0)
	if R() < 0.5 then dir = -dir end
	local from, to = pos - dir * 70, pos + dir * 70
	freezeParts(char)
	dim(0.2, 2.8)
	riser(SND_BASS, 0.9, 0.4, 1.4, 0.8)
	local orb = fxPart(Enum.PartType.Ball, ONE * 0.5, white, CFrame.new(from), 0, Enum.Material.Neon, 3)
	tween(orb, 0.9, { Size = ONE * 6 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	light(from, cyan, 10, 60, 1.2)
	for i = 1, 5 do
		task.delay(i * 0.12, function()
			local r = fxPart(Enum.PartType.Cylinder, V3(0.3, 16, 16), (i % 2 == 0) and cyan or blue, CFrame.lookAt(from, from + dir) * ANG(0, PI / 2, 0), 0.2, Enum.Material.Neon, 2)
			tween(r, 0.45, { Size = V3(0.3, 1.5, 1.5), Transparency = 0.8 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		end)
	end
	task.wait(0.95)
	boom(1.5, 1.1)
	sfx(SFX.laser, 1.2, 1.2)
	shake(7, 0.9)
	punch(20, 0.5)
	flash(white, 0.45, 0.5)
	local mid = (from + to) / 2
	local outer = fxPart(Enum.PartType.Block, V3(4.4, 4.4, 140), cyan, CFrame.lookAt(mid, mid + dir), 0.35, Enum.Material.Neon, 3)
	local core = fxPart(Enum.PartType.Block, V3(1.8, 1.8, 140), white, CFrame.lookAt(mid, mid + dir), 0, Enum.Material.Neon, 3)
	tween(outer, 0.6, { Size = V3(0.1, 0.1, 140), Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	tween(core, 0.45, { Size = V3(0.05, 0.05, 140), Transparency = 1 })
	sphere(pos, white, 22, 0.35, 0.2)
	local sw = fxPart(Enum.PartType.Cylinder, V3(0.4, 4, 4), cyan, CFrame.lookAt(pos, pos + dir) * ANG(0, PI / 2, 0), 0.2, Enum.Material.Neon, 3)
	tween(sw, 0.5, { Size = V3(0.3, 40, 40), Transparency = 1 })
	for _, p in ipairs(bodyParts(char)) do
		p.Anchored, p.CanCollide = true, false
		tween(p, 0.8, { CFrame = p.CFrame * ANG(R() * 4, R() * 4, R() * 4) + dir * (30 + R() * 40) + V3((R() - 0.5) * 10, 4 + R() * 8, (R() - 0.5) * 10), Transparency = 1 })
	end
	rays(pos, { cyan, white, blue }, 30, 34, 0.5)
	burst(pos, { Color = ColorSequence.new(white, cyan), Speed = NumberRange.new(20, 70), Size = NS(1.6, 0) }, 60)
	light(pos, cyan, 14, 70, 0.8)
	popup(pos + V3(0, 5, 0), "RAILGUN", cyan, 32)
end)

-- ===== NEW EFFECTS v26 =====
add("Aurora Veil", "{i:sparkles}", C3(90, 255, 200), function(char, pos, gp)
	local cols = { C3(70, 255, 190), C3(90, 160, 255), C3(190, 90, 255), C3(255, 120, 220) }
	freezeParts(char)
	dim(0.3, 3.4)
	riser(SND_PING, 1.4, 0.5, 1.6, 0.8)
	sfx(SND_BASS, 1, 0.55)
	flash(cols[1], 0.5, 0.25)
	ring(gp, cols[1], 30, 0.9)
	ring(gp, cols[3], 20, 0.7)
	for _, p in ipairs(bodyParts(char)) do
		p.Material = Enum.Material.Neon
		tween(p, 1.4, { Color = cols[1], Transparency = 1, Position = p.Position + V3(0, 6, 0) }, Enum.EasingStyle.Sine)
	end
	-- aurora curtain: wavy neon ribbons rising into the sky
	local ribbons = {}
	for i = 1, 9 do
		local a = i / 9 * PI * 2
		local segs = {}
		for k = 1, 14 do
			segs[k] = fxPart(Enum.PartType.Block, V3(0.6, 2.4, 0.18), cols[(i + k) % #cols + 1], CFrame.new(pos), 0.2, Enum.Material.Neon, 6)
		end
		ribbons[i] = { a = a, segs = segs }
	end
	local T, t0 = 3, os.clock()
	while os.clock() - t0 < T do
		local t = os.clock() - t0
		local k = t / T
		for _, rb in ipairs(ribbons) do
			for s, part in ipairs(rb.segs) do
				local h = s * 2.1 * math.min(1, t / 0.9)
				local rad = 3 + math.sin(t * 2 + s * 0.5 + rb.a * 3) * 1.6 + h * 0.18
				local ang = rb.a + t * 0.6 + s * 0.05
				local p3 = gp + V3(math.cos(ang) * rad, h, math.sin(ang) * rad)
				part.CFrame = CFrame.lookAt(p3, p3 + V3(-math.sin(ang), 0, math.cos(ang)))
				part.Transparency = math.clamp(0.2 + k * 0.8 + (s / 14) * 0.2, 0, 1)
			end
		end
		RunService.Heartbeat:Wait()
	end
	for _, rb in ipairs(ribbons) do for _, s in ipairs(rb.segs) do s:Destroy() end end
	burst(pos + UP * 8, { Color = ColorSequence.new(cols[1], cols[3]), Speed = NumberRange.new(10, 40), Size = NS(1.6, 0), Lifetime = NumberRange.new(1.4, 2.4), Acceleration = V3(0, 6, 0) }, 90)
	ring(pos + UP * 8, cols[2], 40, 0.8)
	light(pos + UP * 8, cols[1], 10, 80, 1)
	popup(pos + V3(0, 6, 0), "AURORA", cols[1], 32)
end)

add("Starfall", "{i:sparkles}", C3(255, 235, 150), function(char, pos, gp)
	local gold, white, blue = C3(255, 226, 120), C3(255, 255, 255), C3(150, 190, 255)
	freezeParts(char)
	dim(0.35, 3)
	riser(SND_PING, 1.2, 0.6, 1.8, 0.8)
	for _, p in ipairs(bodyParts(char)) do
		p.Material = Enum.Material.Neon
		tween(p, 0.8, { Color = gold }, Enum.EasingStyle.Sine)
	end
	for i = 1, I(16) do
		task.delay(i * 0.07, function()
			local off = V3((R() - 0.5) * 36, 0, (R() - 0.5) * 36)
			local land = gp + off
			local start = land + V3(R() * 40 - 20, 90, R() * 40 - 20)
			local star = fxPart(Enum.PartType.Ball, ONE * (1 + R()), i % 2 == 0 and white or gold, CFrame.new(start), 0)
			local tr = Instance.new("Trail")
			local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
			a0.Position, a1.Position = V3(0, 0.6, 0), V3(0, -0.6, 0)
			a0.Parent, a1.Parent = star, star
			tr.Attachment0, tr.Attachment1 = a0, a1
			tr.Color = ColorSequence.new(gold, blue)
			tr.Transparency = NS(0, 1)
			tr.Lifetime, tr.LightEmission, tr.FaceCamera = 0.6, 1, true
			tr.Parent = star
			tween(star, 0.55, { Position = land + UP * 0.6 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			task.delay(0.55, function()
				star:Destroy()
				ring(land + UP * 0.1, gold, 12, 0.5)
				burst(land + UP, { Color = ColorSequence.new(white, gold), Speed = NumberRange.new(10, 30), Size = NS(1, 0), Acceleration = V3(0, -20, 0) }, 14)
				light(land + UP * 2, gold, 5, 24, 0.4)
				if i % 3 == 0 then sfx(SND_PING, 0.5, 2 + R()) end
				if i % 4 == 0 then shake(0.6, 0.15) end
			end)
		end)
	end
	task.wait(1.4)
	hide(char)
	boom(0.8)
	flash(gold, 0.6, 0.5)
	sphere(pos, white, 26, 0.5, 0.1)
	ring(gp, gold, 44, 0.8)
	pillar(gp, white, 80, 6, 1)
	rays(pos, { gold, white, blue }, 30, 34, 0.6)
	burst(pos, { Color = ColorSequence.new(white, gold), Speed = NumberRange.new(20, 70), Size = NS(1.6, 0) }, 90)
	punch(14, 0.5)
	shake(2, 0.5)
	popup(pos + V3(0, 5, 0), "STARFALL", gold, 32)
end)

add("Mirror Break", "{i:diamond}", C3(190, 235, 255), function(char, pos, gp)
	local ice, white, cy = C3(200, 235, 255), C3(255, 255, 255), C3(110, 210, 255)
	freezeParts(char)
	sfx(SND_PING, 1, 1.4)
	flash(white, 0.3, 0.25)
	-- cermin raksasa berdiri di belakang korban
	local cam0 = cam()
	local face = cam0 and (cam0.CFrame.Position - pos) or V3(0, 0, 1)
	face = V3(face.X, 0, face.Z)
	if face.Magnitude < 0.1 then face = V3(0, 0, 1) end
	local fcf = CFrame.lookAt(pos, pos + face.Unit)
	local mirror = fxPart(Enum.PartType.Block, V3(0.3, 0.2, 0.2), cy, fcf * CFrame.new(0, 0, 0.6), 0.45, Enum.Material.Glass, 6)
	tween(mirror, 0.45, { Size = V3(9, 12, 0.3) }, Enum.EasingStyle.Back)
	local frame = fxPart(Enum.PartType.Block, V3(9.6, 12.6, 0.2), white, fcf * CFrame.new(0, 0, 0.75), 0.6, Enum.Material.Neon, 6)
	tween(frame, 0.45, { Transparency = 0.3 })
	task.wait(0.9)
	-- retak
	for i = 1, 10 do
		local ang = R() * 6.28
		local l = 3 + R() * 5
		local crack = fxPart(Enum.PartType.Block, V3(0.1, l, 0.1), white, fcf * CFrame.new(0, 0, 0.4) * ANG(0, 0, ang), 0.1, Enum.Material.Neon, 2)
		tween(crack, 0.6, { Transparency = 1 })
	end
	sfx(SND_SNAP, 1.2, 1.5)
	task.wait(0.35)
	-- pecah: pecahan kaca menghambur
	hide(char)
	tween(mirror, 0.2, { Transparency = 1 })
	tween(frame, 0.2, { Transparency = 1 })
	boom(0.9)
	sfx(SND_PING, 1.2, 2.2)
	for i = 1, I(48) do
		local sh = fxPart(Enum.PartType.Block, V3(0.3 + R() * 1.2, 0.3 + R() * 1.4, 0.08), i % 3 == 0 and white or ice, fcf * CFrame.new((R() - 0.5) * 8, (R() - 0.5) * 11, 0.3) * ANG(R() * 6, R() * 6, R() * 6), 0.15, Enum.Material.Glass, 3)
		local dir = fcf.LookVector * (6 + R() * 20) + V3((R() - 0.5) * 18, R() * 10, (R() - 0.5) * 18)
		tween(sh, 1.1 + R() * 0.5, { Position = sh.Position + dir - V3(0, 6, 0), Orientation = V3(R(0, 720), R(0, 720), R(0, 720)), Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	end
	flash(white, 0.5, 0.5)
	ring(gp, cy, 36, 0.7)
	burst(pos, { Color = ColorSequence.new(white, cy), Speed = NumberRange.new(20, 60), Size = NS(1.2, 0) }, 80)
	light(pos, cy, 9, 60, 0.8)
	punch(12, 0.4)
	shake(1.8, 0.4)
	popup(pos + V3(0, 5, 0), "SHATTERED", ice, 30)
end)

add("Lotus Bloom", "{i:flower}", C3(255, 130, 190), function(char, pos, gp)
	local pink, white, gold = C3(255, 120, 190), C3(255, 235, 245), C3(255, 215, 110)
	freezeParts(char)
	dim(0.2, 3.4)
	sfx(SND_PING, 0.9, 1.1)
	riser(SND_BASS, 1.2, 0.5, 1.1, 0.7)
	for _, p in ipairs(bodyParts(char)) do
		p.Material = Enum.Material.Neon
		tween(p, 1, { Color = pink, Transparency = 1, Position = p.Position + V3(0, 2, 0) }, Enum.EasingStyle.Sine)
	end
	-- neon lotus flower: 3 layers of opening petals
	local petals = {}
	for layer = 1, 3 do
		local n = 6 + layer * 2
		for i = 1, n do
			local pt = fxPart(Enum.PartType.Block, V3(1.6 - layer * 0.2, 0.15, 6 + layer * 1.6), layer == 2 and white or pink, CFrame.new(gp), 0.15, Enum.Material.Neon, 6)
			petals[#petals + 1] = { p = pt, a = i / n * PI * 2 + layer * 0.3, layer = layer, len = 6 + layer * 1.6 }
		end
	end
	local T, t0 = 3.2, os.clock()
	while os.clock() - t0 < T do
		local t = os.clock() - t0
		local open = math.clamp(t / 1.4, 0, 1)
		open = 1 - (1 - open) ^ 3
		local fade = math.clamp((t - 2.4) / 0.8, 0, 1)
		for _, e in ipairs(petals) do
			local tilt = math.rad(82 - open * (30 + e.layer * 16)) + math.sin(t * 2 + e.a) * 0.03
			local base = gp + V3(0, 0.3 + e.layer * 0.35, 0)
			local cf = CFrame.new(base) * ANG(0, e.a, 0) * CFrame.new(0, 0, -0.8) * ANG(tilt, 0, 0) * CFrame.new(0, 0, -e.len / 2)
			e.p.CFrame = cf
			e.p.Transparency = 0.15 + fade * 0.85
		end
		if t > 1.2 and R() < 0.5 then
			local a = R() * 6.28
			local fl = fxPart(Enum.PartType.Ball, ONE * 0.4, gold, CFrame.new(gp + V3(math.cos(a) * 1.5, 1.5, math.sin(a) * 1.5)), 0.1, nil, 3)
			tween(fl, 1.6, { Position = fl.Position + V3((R() - 0.5) * 8, 8 + R() * 8, (R() - 0.5) * 8), Transparency = 1 })
		end
		RunService.Heartbeat:Wait()
	end
	for _, e in ipairs(petals) do e.p:Destroy() end
	__rvT1_1.shineO(1)
	burst(gp + UP * 3, { Color = ColorSequence.new(white, pink), Speed = NumberRange.new(10, 35), Size = NS(1.4, 0), Acceleration = V3(0, 5, 0), Lifetime = NumberRange.new(1.4, 2.4) }, 80)
	ring(gp, pink, 40, 0.8)
	light(pos, pink, 8, 60, 1)
	popup(pos + V3(0, 5, 0), "BLOOM", pink, 30)
end)

add("Zodiac Seal", "{i:wand-sparkles}", C3(170, 90, 255), function(char, pos, gp)
	local vio, cy, white = C3(170, 90, 255), C3(90, 230, 255), C3(255, 255, 255)
	freezeParts(char)
	dim(0.35, 3.6)
	sfx(SND_BASS, 1.2, 0.5)
	riser(SND_PING, 1.8, 0.4, 1.6, 0.8)
	flash(vio, 0.4, 0.25)
	-- lingkaran sihir: 3 cincin berputar berlawanan + 12 rune
	local rings, runes = {}, {}
	for i = 1, 3 do
		local r = fxPart(Enum.PartType.Cylinder, V3(0.06, 6 + i * 4, 6 + i * 4), i == 2 and cy or vio, CFrame.new(gp + UP * 0.1 * i) * ANG(0, 0, PI / 2), 0.2, Enum.Material.Neon, 6)
		rings[i] = r
	end
	for i = 1, 12 do
		runes[i] = fxPart(Enum.PartType.Block, V3(0.5, 0.08, 1.4 + (i % 3) * 0.5), i % 2 == 0 and white or cy, CFrame.new(gp), 0.1, Enum.Material.Neon, 6)
	end
	for _, p in ipairs(bodyParts(char)) do
		p.Material = Enum.Material.Neon
		tween(p, 1.6, { Color = vio, Position = p.Position + V3(0, 3, 0) }, Enum.EasingStyle.Sine)
	end
	local beams = {}
	local T, t0 = 2.6, os.clock()
	while os.clock() - t0 < T do
		local t = os.clock() - t0
		local k = t / T
		for i, r in ipairs(rings) do
			r.CFrame = CFrame.new(gp + UP * 0.1 * i) * ANG(0, t * (i % 2 == 0 and -2 or 1.4), PI / 2)
		end
		for i, rn in ipairs(runes) do
			local a = i / 12 * PI * 2 + t * 0.9
			local rad = 11 + math.sin(t * 3 + i) * 0.4
			rn.CFrame = CFrame.lookAt(gp + V3(math.cos(a) * rad, 0.2 + math.sin(t * 4 + i) * 0.25, math.sin(a) * rad), gp + UP * 0.2)
		end
		if k > 0.45 and #beams < 12 and R() < 0.35 then
			local a = R() * 6.28
			local bpos = gp + V3(math.cos(a), 0, math.sin(a)) * (4 + R() * 7)
			local b = fxPart(Enum.PartType.Block, V3(0.5, 60, 0.5), white, CFrame.new(bpos + UP * 30), 0.2, Enum.Material.Neon, 2)
			tween(b, 0.7, { Size = V3(0.05, 60, 0.05), Transparency = 1 })
			beams[#beams + 1] = b
			sfx(SND_PING, 0.4, 1.4 + R())
		end
		RunService.Heartbeat:Wait()
	end
	for _, r in ipairs(rings) do tween(r, 0.4, { Transparency = 1 }) end
	for _, rn in ipairs(runes) do tween(rn, 0.4, { Transparency = 1 }) end
	hide(char)
	boom(1.4)
	flash(white, 0.7, 0.7)
	sphere(pos, vio, 50, 0.6, 0.2, Enum.Material.ForceField)
	pillar(gp, white, 120, 8, 1.2)
	ring(gp, cy, 60, 0.9)
	ring(gp, vio, 44, 0.7)
	rays(pos, { vio, cy, white }, 36, 40, 0.7)
	cracks(gp, vio)
	burst(pos, { Color = ColorSequence.new(white, vio), Speed = NumberRange.new(25, 80), Size = NS(1.8, 0) }, 100)
	light(pos, vio, 12, 90, 1.2)
	punch(18, 0.6)
	shake(3, 0.7)
	popup(pos + V3(0, 6, 0), "SEALED", vio, 34)
end)

add("Neon Downpour", "{i:building-2}", C3(255, 60, 200), function(char, pos, gp)
	local cols = { C3(255, 60, 200), C3(60, 240, 255), C3(255, 230, 70), C3(140, 90, 255) }
	freezeParts(char)
	dim(0.3, 3)
	sfx(SND_BASS, 1.1, 0.6)
	riser(SND_PING, 1.2, 0.7, 1.8, 0.8)
	flash(cols[1], 0.4, 0.25)
	for _, p in ipairs(bodyParts(char)) do
		p.Material = Enum.Material.Neon
		task.spawn(function()
			for i = 1, 8 do
				p.Color = cols[R(1, #cols)]
				task.wait(0.09)
			end
		end)
	end
	for i = 1, I(70) do
		task.delay(i * 0.018, function()
			local c = cols[R(1, #cols)]
			local off = V3((R() - 0.5) * 22, 0, (R() - 0.5) * 22)
			local bar = fxPart(Enum.PartType.Block, V3(0.28, 6 + R() * 8, 0.28), c, CFrame.new(gp + off + UP * 80), 0.05, Enum.Material.Neon, 3)
			tween(bar, 0.38, { Position = gp + off + UP * 3 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			task.delay(0.38, function()
				tween(bar, 0.3, { Transparency = 1, Size = V3(0.05, 1, 0.05) })
				ring(gp + off + UP * 0.1, c, 9, 0.4)
				if i % 5 == 0 then
					burst(gp + off + UP, { Color = ColorSequence.new(c), Speed = NumberRange.new(8, 22), Size = NS(0.9, 0), Acceleration = V3(0, -24, 0) }, 8)
					sfx(SND_SNAP, 0.3, 1.2 + R())
				end
			end)
		end)
	end
	task.wait(1.5)
	hide(char)
	boom(1)
	flash(cols[2], 0.5, 0.5)
	for i, c in ipairs(cols) do
		task.delay(i * 0.06, function() ring(gp, c, 24 + i * 12, 0.7) end)
	end
	pillar(gp, cols[1], 90, 5, 0.9)
	burst(pos, { Color = ColorSequence.new(cols[1], cols[2]), Speed = NumberRange.new(25, 75), Size = NS(1.6, 0) }, 90)
	shards(pos, cols[3], 30, Enum.Material.Neon, 30, 0.5)
	light(pos, cols[1], 10, 70, 1)
	punch(14, 0.5)
	shake(2, 0.5)
	popup(pos + V3(0, 5, 0), "OVERLOAD", cols[2], 32)
end)

local CATS = {
	FIRE = { "Nuke", "Inferno", "Meteor", "Solar", "Volcano", "Phoenix", "Supernova", "Titan Fist" },
	NATURE = { "Lotus Bloom", "Thunder God", "Shatter", "Cyclone", "Sakura", "Tsunami", "Toxic", "Dust", "Dragon", "Kraken", "Sandstorm", "Frostbite" },
	DARK = { "Zodiac Seal", "Black Hole", "Shadow", "Soul Reaper", "Eclipse", "Slash", "Blade Storm", "Hellgate" },
	LIGHT = { "Aurora Veil", "Starfall", "Golden", "Ascend", "Orbital", "Prism", "Judgement", "Constellation", "Crystallize" },
	TECH = { "Mirror Break", "Neon Downpour", "Glitch", "Matrix", "Chrono", "Gravity", "Portal", "Hologram", "Tesla", "Pixelate", "Railgun" },
	FUN = { "Party", "Disco", "Paint", "Bubble", "Fireworks", "Anvil", "Origami", "Blast Off" },
}
for cat, names in pairs(CATS) do
	for _, n in ipairs(names) do
		if byName[n] then byName[n].cat = cat end
	end
end
for _, n in ipairs({ "Frostbite", "Crystallize", "Hellgate", "Pixelate", "Origami", "Blast Off", "Railgun", "Aurora Veil", "Starfall", "Mirror Break", "Lotus Bloom", "Zodiac Seal", "Neon Downpour" }) do
	byName[n].tag = "NEW"
end

function __rvT1_1.quick(char, pos, gp)
	launchParts(char, pos, 20, 0.8, 8)
	burst(pos, { Speed = NumberRange.new(15, 35) }, 20)
	ring(gp, WHITE, 18, 0.4)
end

------------------------------------------------------------------
-- UI
------------------------------------------------------------------
local cinema, vignette, announce, addFeed, refresh, overUI
-- ===== UTILITAS: FPS boost, anti AFK, server hop, waypoint, fullbright, no fog, click TP, shaders =====
U.boot = function()
	local __rvT7_2={} local __rvT6_2={} local __rvT5_2={} local __rvT4_2={} local __rvT3_2={} local __rvT2_2={} local __rvT1_2={} __rvT1_2.TeleportService = game:GetService("TeleportService")
	local UIS = game:GetService("UserInputService")
	local VirtualUser
	pcall(function() VirtualUser = game:GetService("VirtualUser") end)
	local PLACE = game.PlaceId
	local killed = false
	local hopBusy = false
	local function L(id, en)
		if DICT[id] then return T(id) end
		if curLang == 2 then return id end
		if curLang ~= 1 then TR.K[en] = true end
		return en
	end
	local function say(key, txt) if U.say then U.say(key, txt) end end
	local function lset(p, v) pcall(function() Lighting[p] = v end) end

	-- ---------- cuaca (hujan / badai / salju) ----------
	local drops, wCfg, wConn, wGen, wParts, wCfs = {}, nil, nil, 0, {}, {}
	local rayP = RaycastParams.new()
	rayP.FilterType = Enum.RaycastFilterType.Exclude
	function __rvT1_2.clearWeather()
		wGen = wGen + 1
		if wConn then wConn:Disconnect() wConn = nil end
		for _, d in ipairs(drops) do pcall(function() d.p:Destroy() end) end
		table.clear(drops)
		table.clear(wParts)
		table.clear(wCfs)
		wCfg = nil
	end
	local function placeDrop(d, c, fresh)
		local a = R() * PI * 2
		local r = math.sqrt(R()) * 58
		local x, z = c.X + math.cos(a) * r, c.Z + math.sin(a) * r
		local top = c.Y + 48
		rayP.FilterDescendantsInstances = { player.Character, fxFolder }
		local hit = workspace:Raycast(V3(x, top + 40, z), V3(0, -260, 0), rayP)
		d.floor = hit and hit.Position.Y or (c.Y - 40)
		d.x, d.z = x, z
		if d.floor >= top - 2 then
			d.idle = os.clock() + 0.6
			d.y = -1e4
			return
		end
		d.y = fresh and (d.floor + R() * (top - d.floor)) or top
	end
	function __rvT1_2.wStep(dt)
		local c = cam()
		if not c or not wCfg then return end
		local cp = c.CFrame.Position
		local cfg = wCfg
		local now = os.clock()
		for i, d in ipairs(drops) do
			if d.idle then
				if now >= d.idle then d.idle = nil placeDrop(d, cp, false) end
			else
				d.y = d.y - d.vy * dt
				if cfg.snow then
					d.x = d.x + (math.sin(now * d.sw + d.ph) * (cfg.glow and 2.2 or 0.9) + cfg.wind * 8) * dt
				else
					d.x = d.x + cfg.wind * d.vy * dt
				end
				local dx, dz = d.x - cp.X, d.z - cp.Z
				if d.y <= d.floor then
					if not cfg.snow and dx * dx + dz * dz < 784 and R() < 0.1 then
						local rp = fxPart(Enum.PartType.Cylinder, V3(0.05, 0.3, 0.3), C3(210, 225, 245), CFrame.new(d.x, d.floor + 0.08, d.z) * ANG(0, 0, PI / 2), 0.4, Enum.Material.Neon, 1)
						tween(rp, 0.28, { Size = V3(0.05, 1.8, 1.8), Transparency = 1 })
					end
					placeDrop(d, cp, false)
				elseif dx * dx + dz * dz > 4900 then
					placeDrop(d, cp, true)
				end
			end
			if cfg.snow then
				wCfs[i] = CFrame.new(d.x, d.y, d.z)
			else
				wCfs[i] = CFrame.new(d.x, d.y, d.z) * cfg.rot
			end
		end
		pcall(function() workspace:BulkMoveTo(wParts, wCfs, Enum.BulkMoveMode.FireCFrameChanged) end)
	end
	function __rvT1_2.startWeather(w)
		__rvT1_2.clearWeather()
		wCfg = w
		w.rot = CFrame.lookAt(ZERO, V3(w.wind or 0, -1, 0).Unit)
		local c = cam()
		local cp = c and c.CFrame.Position or ZERO
		for i = 1, w.n do
			local p = Instance.new("Part")
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
			p.Material = Enum.Material.Neon
			if w.snow then
				p.Shape = Enum.PartType.Ball
				p.Size = ONE * ((w.size or 0.2) + R() * 0.2)
				p.Color = w.col or WHITE
				p.Transparency = w.glow and 0.05 or 0.1
			else
				p.Size = V3(0.05, 0.05, 2.2 + R() * 0.8)
				p.Color = w.col or C3(190, 210, 238)
				p.Transparency = 0.5
			end
			p.CFrame = CFrame.new(0, -1e4, 0)
			p.Parent = fxFolder
			local d = { p = p, vy = w.vy[1] + R() * (w.vy[2] - w.vy[1]), sw = 0.6 + R() * 1.4, ph = R() * 6.28 }
			drops[i] = d
			wParts[i] = p
			wCfs[i] = p.CFrame
			placeDrop(d, cp, true)
		end
		wConn = RunService.Heartbeat:Connect(__rvT1_2.wStep)
		if w.storm then
			local gen = wGen
			task.spawn(function()
				while alive() and not killed and wGen == gen do
					task.wait(R(6, 14) + R())
					if wGen ~= gen or killed then break end
					local cc = cam()
					if cc then
						local ang = R() * PI * 2
						local dist = R(90, 220)
						local base = cc.CFrame.Position + V3(math.cos(ang), 0, math.sin(ang)) * dist
						pcall(function() bolt(base + V3(0, 260, 0), base - V3(0, 6, 0), 3, C3(210, 225, 255), 0.3, 0) end)
						flash(C3(215, 228, 255), 0.5, 0.5)
						task.delay(0.12, function() flash(C3(235, 242, 255), 0.35, 0.35) end)
						task.delay(0.5 + dist / 340, function() if not killed then sfx(SND_BOOM, 1.3, 0.45) sfx(SND_BASS, 1, 0.5) end end)
					end
				end
			end)
		end
	end

	-- ---------- preset shader ----------
	__rvT1_2.SHN = { "Realistic", "Rain", "Storm", "Snow", "Sunset", "Neon Night", "Foggy Morning", "Cinematic", "Neon Rain", "Night Forest", "RTX Ultra", "Sparkling", "Golden Hour", "Film", "Crystal Clear", "Starry Night", "Cyber City", "Aurora", "Noir", "Vaporwave", "Dreamy", "Gurun Panas", "Laut Dalam", "Inferno", "Sakura", "HDR Vivid" }
	local SH = {
		{ -- Realistis
			l = { Brightness = 2.6, ExposureCompensation = 0.15, EnvironmentDiffuseScale = 0.7, EnvironmentSpecularScale = 1, ShadowSoftness = 0.15, GlobalShadows = true, ColorShift_Top = C3(255, 244, 224), Ambient = C3(70, 76, 90), OutdoorAmbient = C3(120, 126, 140) },
			fx = {
				{ "BloomEffect", { Intensity = 0.45, Size = 28, Threshold = 0.85 } },
				{ "SunRaysEffect", { Intensity = 0.1, Spread = 0.35 } },
				{ "ColorCorrectionEffect", { Contrast = 0.12, Saturation = 0.12, TintColor = C3(255, 247, 238) } },
				{ "DepthOfFieldEffect", { FarIntensity = 0.18, FocusDistance = 90, InFocusRadius = 55, NearIntensity = 0 } },
				{ "Atmosphere", { Density = 0.28, Offset = 0.22, Color = C3(199, 210, 225), Decay = C3(120, 135, 160), Glare = 0.25, Haze = 1.1 } },
			},
		},
		{ -- Hujan
			l = { Brightness = 1.2, ClockTime = 16, ExposureCompensation = -0.1, EnvironmentDiffuseScale = 0.5, Ambient = C3(40, 48, 60), OutdoorAmbient = C3(70, 80, 95), ColorShift_Top = C3(120, 135, 155), FogColor = C3(110, 122, 138), FogStart = 10, FogEnd = 900 },
			fx = {
				{ "BloomEffect", { Intensity = 0.3, Size = 24, Threshold = 0.9 } },
				{ "ColorCorrectionEffect", { Contrast = 0.15, Saturation = -0.18, TintColor = C3(205, 220, 240), Brightness = -0.04 } },
				{ "DepthOfFieldEffect", { FarIntensity = 0.12, FocusDistance = 70, InFocusRadius = 45, NearIntensity = 0 } },
				{ "Atmosphere", { Density = 0.55, Offset = 0.1, Color = C3(150, 160, 172), Decay = C3(90, 100, 115), Glare = 0, Haze = 2.4 } },
			},
			w = { n = 130, wind = 0.06, vy = { 85, 120 } },
		},
		{ -- Badai
			l = { Brightness = 0.8, ClockTime = 18, ExposureCompensation = -0.2, EnvironmentDiffuseScale = 0.4, Ambient = C3(28, 34, 46), OutdoorAmbient = C3(48, 56, 72), ColorShift_Top = C3(90, 105, 130), FogColor = C3(70, 80, 95), FogStart = 5, FogEnd = 600 },
			fx = {
				{ "BloomEffect", { Intensity = 0.35, Size = 24, Threshold = 0.9 } },
				{ "ColorCorrectionEffect", { Contrast = 0.2, Saturation = -0.25, TintColor = C3(180, 200, 230), Brightness = -0.08 } },
				{ "Atmosphere", { Density = 0.65, Offset = 0.05, Color = C3(110, 120, 135), Decay = C3(60, 70, 85), Glare = 0, Haze = 3 } },
			},
			w = { n = 190, wind = 0.22, vy = { 100, 140 }, storm = true },
		},
		{ -- Salju
			l = { Brightness = 2, ClockTime = 13, ExposureCompensation = 0.1, Ambient = C3(110, 118, 135), OutdoorAmbient = C3(150, 160, 180), ColorShift_Top = C3(220, 235, 255), FogColor = C3(215, 225, 240), FogStart = 20, FogEnd = 700 },
			fx = {
				{ "BloomEffect", { Intensity = 0.5, Size = 30, Threshold = 0.8 } },
				{ "ColorCorrectionEffect", { Contrast = 0.05, Saturation = -0.1, TintColor = C3(225, 238, 255), Brightness = 0.03 } },
				{ "Atmosphere", { Density = 0.45, Offset = 0.2, Color = C3(225, 235, 248), Decay = C3(170, 190, 215), Glare = 0.1, Haze = 2 } },
			},
			w = { n = 170, wind = 0.02, vy = { 6, 11 }, snow = true },
		},
		{ -- Sunset
			l = { Brightness = 2.2, ClockTime = 17.9, ExposureCompensation = 0.1, ColorShift_Top = C3(255, 150, 70), Ambient = C3(95, 70, 80), OutdoorAmbient = C3(150, 100, 100), EnvironmentDiffuseScale = 0.7 },
			fx = {
				{ "BloomEffect", { Intensity = 0.7, Size = 34, Threshold = 0.8 } },
				{ "SunRaysEffect", { Intensity = 0.3, Spread = 0.6 } },
				{ "ColorCorrectionEffect", { Contrast = 0.15, Saturation = 0.25, TintColor = C3(255, 208, 170) } },
				{ "DepthOfFieldEffect", { FarIntensity = 0.2, FocusDistance = 80, InFocusRadius = 50, NearIntensity = 0 } },
				{ "Atmosphere", { Density = 0.35, Offset = 0.3, Color = C3(255, 190, 150), Decay = C3(255, 120, 80), Glare = 1, Haze = 1.5 } },
			},
		},
		{ -- Neon Malam
			l = { Brightness = 0.6, ClockTime = 0, ExposureCompensation = 0, ColorShift_Top = C3(120, 60, 255), Ambient = C3(40, 20, 80), OutdoorAmbient = C3(30, 30, 90), EnvironmentDiffuseScale = 0.5 },
			fx = {
				{ "BloomEffect", { Intensity = 1.1, Size = 40, Threshold = 0.6 } },
				{ "ColorCorrectionEffect", { Contrast = 0.2, Saturation = 0.3, TintColor = C3(220, 200, 255) } },
				{ "Atmosphere", { Density = 0.4, Offset = 0, Color = C3(80, 40, 160), Decay = C3(40, 20, 100), Glare = 0.5, Haze = 2 } },
			},
		},
		{ -- Pagi Kabut
			l = { Brightness = 2, ClockTime = 6.6, ColorShift_Top = C3(255, 225, 190), Ambient = C3(90, 95, 105), OutdoorAmbient = C3(140, 145, 155), FogColor = C3(220, 225, 235), FogStart = 10, FogEnd = 500 },
			fx = {
				{ "BloomEffect", { Intensity = 0.5, Size = 30, Threshold = 0.85 } },
				{ "SunRaysEffect", { Intensity = 0.2, Spread = 0.5 } },
				{ "ColorCorrectionEffect", { Contrast = 0.06, Saturation = 0.05, TintColor = C3(255, 245, 232) } },
				{ "Atmosphere", { Density = 0.6, Offset = 0.15, Color = C3(220, 225, 235), Decay = C3(190, 195, 210), Glare = 0.3, Haze = 3 } },
			},
		},
		{ -- Sinematik
			l = { Brightness = 2.2, ExposureCompensation = 0.05, EnvironmentDiffuseScale = 0.6, ShadowSoftness = 0.1, ColorShift_Top = C3(255, 232, 205), GlobalShadows = true },
			fx = {
				{ "BloomEffect", { Intensity = 0.55, Size = 26, Threshold = 0.85 } },
				{ "SunRaysEffect", { Intensity = 0.12, Spread = 0.4 } },
				{ "ColorCorrectionEffect", { Contrast = 0.25, Saturation = -0.05, TintColor = C3(255, 240, 225), Brightness = -0.02 } },
				{ "DepthOfFieldEffect", { FarIntensity = 0.3, FocusDistance = 40, InFocusRadius = 25, NearIntensity = 0.1 } },
				{ "Atmosphere", { Density = 0.25, Offset = 0.2, Color = C3(200, 205, 215), Decay = C3(110, 120, 140), Glare = 0.2, Haze = 1 } },
			},
		},
		{ -- Hujan Neon
			l = { Brightness = 0.7, ClockTime = 22, ExposureCompensation = 0, ColorShift_Top = C3(255, 60, 200), Ambient = C3(50, 20, 70), OutdoorAmbient = C3(40, 40, 100), EnvironmentDiffuseScale = 0.5, FogColor = C3(60, 30, 100), FogStart = 10, FogEnd = 800 },
			fx = {
				{ "BloomEffect", { Intensity = 1.2, Size = 42, Threshold = 0.55 } },
				{ "ColorCorrectionEffect", { Contrast = 0.22, Saturation = 0.35, TintColor = C3(235, 205, 255) } },
				{ "DepthOfFieldEffect", { FarIntensity = 0.2, FocusDistance = 60, InFocusRadius = 40, NearIntensity = 0 } },
				{ "Atmosphere", { Density = 0.5, Offset = 0, Color = C3(120, 60, 190), Decay = C3(60, 30, 120), Glare = 0.6, Haze = 2.2 } },
			},
			w = { n = 150, wind = 0.08, vy = { 90, 125 }, col = C3(255, 120, 230) },
		},
		{ -- Hutan Malam (kunang-kunang)
			l = { Brightness = 0.5, ClockTime = 23.5, ExposureCompensation = 0.1, ColorShift_Top = C3(90, 140, 255), Ambient = C3(30, 45, 70), OutdoorAmbient = C3(35, 55, 90), EnvironmentDiffuseScale = 0.6, FogColor = C3(20, 40, 60), FogStart = 20, FogEnd = 600 },
			fx = {
				{ "BloomEffect", { Intensity = 0.9, Size = 36, Threshold = 0.6 } },
				{ "ColorCorrectionEffect", { Contrast = 0.15, Saturation = 0.15, TintColor = C3(200, 225, 255) } },
				{ "Atmosphere", { Density = 0.45, Offset = 0, Color = C3(40, 70, 110), Decay = C3(20, 40, 70), Glare = 0, Haze = 2.5 } },
			},
			w = { n = 90, wind = 0.01, vy = { 0.4, 1.4 }, snow = true, col = C3(190, 255, 110), size = 0.45, glow = true },
		},
		{ -- RTX Ultra
			l = { Brightness = 3, ExposureCompensation = 0.35, EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 1, ShadowSoftness = 0.08, GlobalShadows = true, ColorShift_Top = C3(255, 240, 215), Ambient = C3(60, 66, 80), OutdoorAmbient = C3(110, 120, 140) },
			fx = {
				{ "BloomEffect", { Intensity = 0.6, Size = 32, Threshold = 0.8 } },
				{ "SunRaysEffect", { Intensity = 0.2, Spread = 0.45 } },
				{ "ColorCorrectionEffect", { Contrast = 0.18, Saturation = 0.22, TintColor = C3(255, 248, 238) } },
				{ "DepthOfFieldEffect", { FarIntensity = 0.22, FocusDistance = 110, InFocusRadius = 70, NearIntensity = 0 } },
				{ "Atmosphere", { Density = 0.22, Offset = 0.3, Color = C3(190, 210, 240), Decay = C3(100, 120, 160), Glare = 0.6, Haze = 0.9 } },
			},
			t = { WaterReflectance = 1, WaterTransparency = 0.92, WaterWaveSize = 0.15 },
		},
		{ -- Berkilau (glitter)
			l = { Brightness = 2.8, ExposureCompensation = 0.25, ColorShift_Top = C3(255, 225, 170), Ambient = C3(90, 80, 90), OutdoorAmbient = C3(140, 130, 140), EnvironmentSpecularScale = 1 },
			fx = {
				{ "BloomEffect", { Intensity = 1, Size = 40, Threshold = 0.65 } },
				{ "SunRaysEffect", { Intensity = 0.3, Spread = 0.7 } },
				{ "ColorCorrectionEffect", { Contrast = 0.16, Saturation = 0.3, TintColor = C3(255, 238, 215) } },
				{ "DepthOfFieldEffect", { FarIntensity = 0.2, FocusDistance = 90, InFocusRadius = 55, NearIntensity = 0 } },
				{ "Atmosphere", { Density = 0.25, Offset = 0.25, Color = C3(255, 225, 190), Decay = C3(230, 170, 120), Glare = 1.5, Haze = 1 } },
			},
			w = { n = 150, wind = 0.02, vy = { 1.5, 3.5 }, snow = true, glow = true, col = C3(255, 235, 160), size = 0.28 },
			t = { WaterReflectance = 1, WaterTransparency = 0.9 },
		},
		{ -- Golden Hour
			l = { Brightness = 3, ClockTime = 17.2, ExposureCompensation = 0.2, ColorShift_Top = C3(255, 170, 90), Ambient = C3(110, 80, 70), OutdoorAmbient = C3(170, 120, 100), EnvironmentDiffuseScale = 0.8 },
			fx = {
				{ "BloomEffect", { Intensity = 0.8, Size = 36, Threshold = 0.75 } },
				{ "SunRaysEffect", { Intensity = 0.4, Spread = 0.8 } },
				{ "ColorCorrectionEffect", { Contrast = 0.18, Saturation = 0.3, TintColor = C3(255, 214, 170) } },
				{ "DepthOfFieldEffect", { FarIntensity = 0.22, FocusDistance = 90, InFocusRadius = 55, NearIntensity = 0 } },
				{ "Atmosphere", { Density = 0.3, Offset = 0.3, Color = C3(255, 200, 150), Decay = C3(255, 130, 70), Glare = 2, Haze = 1.8 } },
			},
			t = { WaterReflectance = 1, WaterTransparency = 0.9 },
		},
		{ -- Film (teal & orange)
			l = { Brightness = 2.4, ExposureCompensation = 0, ColorShift_Top = C3(255, 214, 170), Ambient = C3(60, 80, 95), OutdoorAmbient = C3(90, 115, 135), EnvironmentDiffuseScale = 0.6 },
			fx = {
				{ "BloomEffect", { Intensity = 0.5, Size = 28, Threshold = 0.85 } },
				{ "ColorCorrectionEffect", { Contrast = 0.3, Saturation = 0.1, TintColor = C3(235, 248, 255), Brightness = -0.02 } },
				{ "DepthOfFieldEffect", { FarIntensity = 0.35, FocusDistance = 45, InFocusRadius = 28, NearIntensity = 0.12 } },
				{ "Atmosphere", { Density = 0.3, Offset = 0.2, Color = C3(150, 190, 205), Decay = C3(255, 160, 100), Glare = 0.3, Haze = 1.2 } },
			},
		},
		{ -- Kristal Jernih
			l = { Brightness = 3.2, ClockTime = 12, ExposureCompensation = 0.2, ColorShift_Top = C3(240, 250, 255), Ambient = C3(90, 100, 120), OutdoorAmbient = C3(150, 165, 190), EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 1 },
			fx = {
				{ "BloomEffect", { Intensity = 0.4, Size = 30, Threshold = 0.9 } },
				{ "SunRaysEffect", { Intensity = 0.25, Spread = 0.5 } },
				{ "ColorCorrectionEffect", { Contrast = 0.1, Saturation = 0.35, TintColor = C3(240, 250, 255) } },
				{ "Atmosphere", { Density = 0.12, Offset = 0.15, Color = C3(170, 205, 255), Decay = C3(120, 160, 220), Glare = 0.4, Haze = 0.4 } },
			},
			t = { WaterReflectance = 1, WaterTransparency = 0.95 },
		},
		{ -- Malam Bintang
			l = { Brightness = 0.8, ClockTime = 1, ExposureCompensation = 0.1, ColorShift_Top = C3(150, 170, 255), Ambient = C3(40, 50, 90), OutdoorAmbient = C3(50, 70, 120), EnvironmentDiffuseScale = 0.6 },
			fx = {
				{ "BloomEffect", { Intensity = 0.9, Size = 36, Threshold = 0.6 } },
				{ "ColorCorrectionEffect", { Contrast = 0.15, Saturation = 0.2, TintColor = C3(210, 225, 255) } },
				{ "Atmosphere", { Density = 0.2, Offset = 0, Color = C3(60, 80, 140), Decay = C3(40, 55, 110), Glare = 0, Haze = 1 } },
			},
			w = { n = 110, wind = 0, vy = { 0.3, 0.8 }, snow = true, glow = true, col = C3(200, 220, 255), size = 0.25 },
		},
		{ -- Cyber City
			l = { Brightness = 0.8, ClockTime = 21, ExposureCompensation = 0.05, ColorShift_Top = C3(0, 220, 255), Ambient = C3(30, 20, 60), OutdoorAmbient = C3(40, 30, 90), EnvironmentDiffuseScale = 0.5, FogColor = C3(20, 10, 50), FogStart = 15, FogEnd = 700 },
			fx = {
				{ "BloomEffect", { Intensity = 1.3, Size = 44, Threshold = 0.55 } },
				{ "ColorCorrectionEffect", { Contrast = 0.28, Saturation = 0.45, TintColor = C3(210, 235, 255) } },
				{ "DepthOfFieldEffect", { FarIntensity = 0.18, FocusDistance = 70, InFocusRadius = 45, NearIntensity = 0 } },
				{ "Atmosphere", { Density = 0.45, Offset = 0, Color = C3(90, 40, 170), Decay = C3(20, 10, 60), Glare = 0.7, Haze = 2.4 } },
			},
			w = { n = 120, wind = 0.05, vy = { 90, 120 }, col = C3(80, 230, 255) },
		},
		{ -- Aurora
			l = { Brightness = 0.7, ClockTime = 0.5, ExposureCompensation = 0.1, ColorShift_Top = C3(80, 255, 180), Ambient = C3(25, 50, 70), OutdoorAmbient = C3(30, 70, 90), EnvironmentDiffuseScale = 0.6, FogColor = C3(15, 40, 55), FogStart = 20, FogEnd = 900 },
			fx = {
				{ "BloomEffect", { Intensity = 0.9, Size = 36, Threshold = 0.6 } },
				{ "ColorCorrectionEffect", { Contrast = 0.15, Saturation = 0.3, TintColor = C3(200, 255, 235) } },
				{ "Atmosphere", { Density = 0.35, Offset = 0, Color = C3(40, 120, 110), Decay = C3(15, 50, 70), Glare = 0, Haze = 1.8 } },
			},
			w = { n = 100, wind = 0.01, vy = { 0.4, 1.2 }, snow = true, glow = true, col = C3(120, 255, 200), size = 0.25 },
		},
		{ -- Noir
			l = { Brightness = 2, ExposureCompensation = 0.05, ColorShift_Top = C3(255, 255, 255), Ambient = C3(60, 60, 60), OutdoorAmbient = C3(100, 100, 100) },
			fx = {
				{ "BloomEffect", { Intensity = 0.3, Size = 24, Threshold = 0.9 } },
				{ "ColorCorrectionEffect", { Contrast = 0.45, Saturation = -1, TintColor = C3(255, 255, 255) } },
				{ "DepthOfFieldEffect", { FarIntensity = 0.25, FocusDistance = 50, InFocusRadius = 30, NearIntensity = 0 } },
				{ "Atmosphere", { Density = 0.3, Offset = 0.2, Color = C3(170, 170, 170), Decay = C3(90, 90, 90), Glare = 0, Haze = 1.5 } },
			},
		},
		{ -- Vaporwave
			l = { Brightness = 1.6, ClockTime = 18.2, ExposureCompensation = 0.1, ColorShift_Top = C3(255, 110, 200), Ambient = C3(90, 60, 120), OutdoorAmbient = C3(130, 90, 170), EnvironmentDiffuseScale = 0.6 },
			fx = {
				{ "BloomEffect", { Intensity = 1, Size = 40, Threshold = 0.65 } },
				{ "SunRaysEffect", { Intensity = 0.25, Spread = 0.6 } },
				{ "ColorCorrectionEffect", { Contrast = 0.18, Saturation = 0.45, TintColor = C3(255, 205, 240) } },
				{ "Atmosphere", { Density = 0.4, Offset = 0.2, Color = C3(255, 150, 220), Decay = C3(110, 200, 255), Glare = 1, Haze = 1.6 } },
			},
		},
		{ -- Dreamy
			l = { Brightness = 2.6, ExposureCompensation = 0.3, ColorShift_Top = C3(255, 235, 245), Ambient = C3(130, 115, 140), OutdoorAmbient = C3(180, 165, 190), EnvironmentDiffuseScale = 0.8 },
			fx = {
				{ "BloomEffect", { Intensity = 1.2, Size = 46, Threshold = 0.6 } },
				{ "ColorCorrectionEffect", { Contrast = -0.02, Saturation = 0.25, TintColor = C3(255, 236, 248), Brightness = 0.03 } },
				{ "DepthOfFieldEffect", { FarIntensity = 0.3, FocusDistance = 60, InFocusRadius = 30, NearIntensity = 0.05 } },
				{ "Atmosphere", { Density = 0.3, Offset = 0.2, Color = C3(255, 225, 240), Decay = C3(220, 190, 230), Glare = 0.5, Haze = 2.2 } },
			},
			w = { n = 80, wind = 0.02, vy = { 1, 2.2 }, snow = true, glow = true, col = C3(255, 200, 235), size = 0.3 },
		},
		{ -- Gurun Panas
			l = { Brightness = 3.2, ClockTime = 13.5, ExposureCompensation = 0.25, ColorShift_Top = C3(255, 200, 120), Ambient = C3(140, 100, 70), OutdoorAmbient = C3(200, 150, 100), EnvironmentDiffuseScale = 0.8 },
			fx = {
				{ "BloomEffect", { Intensity = 0.6, Size = 30, Threshold = 0.8 } },
				{ "SunRaysEffect", { Intensity = 0.35, Spread = 0.7 } },
				{ "ColorCorrectionEffect", { Contrast = 0.2, Saturation = 0.2, TintColor = C3(255, 225, 185) } },
				{ "Atmosphere", { Density = 0.32, Offset = 0.3, Color = C3(240, 200, 150), Decay = C3(220, 140, 80), Glare = 1.2, Haze = 2.2 } },
			},
		},
		{ -- Laut Dalam
			l = { Brightness = 1.2, ClockTime = 12, ColorShift_Top = C3(80, 200, 220), Ambient = C3(20, 70, 95), OutdoorAmbient = C3(30, 100, 130), FogColor = C3(10, 70, 100), FogStart = 5, FogEnd = 260 },
			fx = {
				{ "BloomEffect", { Intensity = 0.6, Size = 30, Threshold = 0.8 } },
				{ "ColorCorrectionEffect", { Contrast = 0.1, Saturation = 0.2, TintColor = C3(180, 235, 255) } },
				{ "Atmosphere", { Density = 0.6, Offset = 0, Color = C3(20, 100, 140), Decay = C3(10, 50, 90), Glare = 0, Haze = 3 } },
			},
			w = { n = 90, wind = 0.02, vy = { 0.3, 0.9 }, snow = true, glow = true, col = C3(150, 240, 255), size = 0.22 },
		},
		{ -- Inferno
			l = { Brightness = 1.1, ClockTime = 19, ColorShift_Top = C3(255, 90, 30), Ambient = C3(90, 30, 20), OutdoorAmbient = C3(130, 45, 30), FogColor = C3(70, 20, 10), FogStart = 10, FogEnd = 500 },
			fx = {
				{ "BloomEffect", { Intensity = 1, Size = 40, Threshold = 0.6 } },
				{ "ColorCorrectionEffect", { Contrast = 0.25, Saturation = 0.35, TintColor = C3(255, 190, 150) } },
				{ "Atmosphere", { Density = 0.5, Offset = 0, Color = C3(200, 70, 30), Decay = C3(120, 30, 10), Glare = 0.8, Haze = 3 } },
			},
			w = { n = 110, wind = 0.03, vy = { 1.5, 4 }, snow = true, glow = true, col = C3(255, 140, 50), size = 0.3 },
		},
		{ -- Sakura
			l = { Brightness = 2.4, ClockTime = 15.5, ColorShift_Top = C3(255, 220, 235), Ambient = C3(120, 100, 115), OutdoorAmbient = C3(170, 150, 165) },
			fx = {
				{ "BloomEffect", { Intensity = 0.7, Size = 32, Threshold = 0.8 } },
				{ "SunRaysEffect", { Intensity = 0.15, Spread = 0.5 } },
				{ "ColorCorrectionEffect", { Contrast = 0.1, Saturation = 0.3, TintColor = C3(255, 232, 240) } },
				{ "Atmosphere", { Density = 0.25, Offset = 0.2, Color = C3(255, 225, 235), Decay = C3(230, 170, 200), Glare = 0.4, Haze = 1.2 } },
			},
			w = { n = 120, wind = 0.08, vy = { 2, 4 }, snow = true, col = C3(255, 175, 205), size = 0.35 },
		},
		{ -- HDR Vivid
			l = { Brightness = 3, ExposureCompensation = 0.3, EnvironmentDiffuseScale = 1, EnvironmentSpecularScale = 1, ShadowSoftness = 0.1, GlobalShadows = true, ColorShift_Top = C3(255, 245, 225) },
			fx = {
				{ "BloomEffect", { Intensity = 0.7, Size = 32, Threshold = 0.8 } },
				{ "SunRaysEffect", { Intensity = 0.2, Spread = 0.5 } },
				{ "ColorCorrectionEffect", { Contrast = 0.3, Saturation = 0.5, TintColor = C3(255, 250, 245) } },
				{ "DepthOfFieldEffect", { FarIntensity = 0.2, FocusDistance = 100, InFocusRadius = 60, NearIntensity = 0 } },
				{ "Atmosphere", { Density = 0.2, Offset = 0.3, Color = C3(190, 215, 245), Decay = C3(110, 130, 170), Glare = 0.5, Haze = 0.8 } },
			},
			t = { WaterReflectance = 1, WaterTransparency = 0.92 },
		},
	}
	U.SHN = __rvT1_2.SHN
	U.SHC = { C3(255, 220, 170), C3(120, 150, 190), C3(80, 95, 130), C3(220, 235, 255), C3(255, 140, 80), C3(170, 80, 255), C3(220, 225, 235), C3(255, 200, 150), C3(255, 80, 210), C3(150, 230, 90), C3(110, 200, 255), C3(255, 220, 110), C3(255, 170, 70), C3(90, 180, 200), C3(150, 215, 255), C3(130, 150, 255), C3(0, 220, 255), C3(80, 255, 180), C3(150, 150, 150), C3(255, 110, 200), C3(255, 215, 235), C3(255, 190, 110), C3(40, 150, 190), C3(255, 90, 30), C3(255, 175, 205), C3(255, 160, 60) }
	local shFx = {}
	local terrOrig = {}
	function __rvT1_2.terrRestore()
		local t = workspace:FindFirstChildOfClass("Terrain")
		if t then
			for k, v in pairs(terrOrig) do pcall(function() t[k] = v end) end
		end
		table.clear(terrOrig)
	end
	local function clearShader()
		__rvT1_2.terrRestore()
		for _, e in ipairs(shFx) do pcall(function() e:Destroy() end) end
		table.clear(shFx)
		__rvT1_2.clearWeather()
	end
	local function buildShader()
		clearShader()
		local pr = SH[state.shMode] or SH[1]
		for _, f in ipairs(pr.fx) do
			local e = tagged(f[1])
			e.Name = ".scb20ce"
			for k, v in pairs(f[2]) do pcall(function() e[k] = v end) end
			e.Parent = Lighting
			shFx[#shFx + 1] = e
		end
		if pr.t then
			local t = workspace:FindFirstChildOfClass("Terrain")
			if t then
				for k, v in pairs(pr.t) do
					if terrOrig[k] == nil then pcall(function() terrOrig[k] = t[k] end) end
					pcall(function() t[k] = v end)
				end
			end
		end
		if pr.w then __rvT1_2.startWeather(pr.w) end
	end

	-- ---------- kontrol pencahayaan terpusat ----------
	__rvT1_2.LP = { "Brightness", "ClockTime", "Ambient", "OutdoorAmbient", "ColorShift_Top", "ColorShift_Bottom", "FogEnd", "FogStart", "FogColor", "GlobalShadows", "ExposureCompensation", "EnvironmentDiffuseScale", "EnvironmentSpecularScale", "ShadowSoftness" }
	local snap, qp, qa, loopOn = nil, {}, {}, false
	local function needLight() return not killed and (state.fullbright or state.nofog or state.shader or state.perf > 0) end
	function __rvT1_2.quietPost(on)
		if on then
			for _, e in ipairs(Lighting:GetChildren()) do
				if e:IsA("PostEffect") and not isMine(e) and e.Enabled and not qp[e] then
					qp[e] = true
					e.Enabled = false
				end
			end
		else
			for e in pairs(qp) do pcall(function() e.Enabled = true end) end
			table.clear(qp)
		end
	end
	local function quietAtmo(on)
		if on then
			for _, e in ipairs(Lighting:GetChildren()) do
				if e:IsA("Atmosphere") then
					if not isMine(e) and not qa[e] then qa[e] = { e.Density, e.Haze, e.Offset, e.Glare } end
					pcall(function() e.Density = 0 e.Haze = 0 e.Glare = 0 end)
				end
			end
		else
			for e, v in pairs(qa) do pcall(function() e.Density, e.Haze, e.Offset, e.Glare = v[1], v[2], v[3], v[4] end) end
			table.clear(qa)
		end
	end
	local function reapply()
		if not needLight() then
			if snap then
				for p, v in pairs(snap) do lset(p, v) end
				snap = nil
			end
			__rvT1_2.quietPost(false)
			quietAtmo(false)
			return
		end
		if not snap then
			snap = {}
			for _, p in ipairs(__rvT1_2.LP) do pcall(function() snap[p] = Lighting[p] end) end
		end
		__rvT1_2.quietPost(state.shader or state.perf > 0)
		if state.shader then
			for k, v in pairs((SH[state.shMode] or SH[1]).l) do lset(k, v) end
		end
		if state.perf > 0 then
			lset("GlobalShadows", false)
			if state.perf >= 2 then lset("ShadowSoftness", 0) lset("EnvironmentSpecularScale", 0) end
		end
		if state.fullbright then
			lset("Brightness", 2.2) lset("ClockTime", 14) lset("GlobalShadows", false)
			lset("Ambient", C3(178, 178, 178)) lset("OutdoorAmbient", C3(178, 178, 178)) lset("ExposureCompensation", 0.2)
			if not state.nofog then lset("FogEnd", 1e5) end
		end
		if state.nofog then
			lset("FogEnd", 9e8) lset("FogStart", 9e8)
			quietAtmo(true)
		elseif state.perf < 2 then
			quietAtmo(false)
		end
		if state.perf >= 2 and not state.nofog then quietAtmo(true) end
	end
	function __rvT1_2.lightLoop()
		if loopOn then return end
		loopOn = true
		task.spawn(function()
			while alive() and needLight() do
				reapply()
				task.wait(0.5)
			end
			reapply()
			loopOn = false
		end)
	end
	function U.light()
		reapply()
		if needLight() then __rvT1_2.lightLoop() end
	end
	function U.setNofog(on)
		state.nofog = on
		U.light()
		if not on and state.shader then buildShader() end
	end
	function U.setFullbright(on)
		state.fullbright = on
		U.light()
	end

	-- ---------- FPS boost ----------
	local perfOrig = setmetatable({}, { __mode = "k" })
	local perfGen, perfConn, perfQ = 0, nil, nil
	local function chg(inst, prop, val)
		local o = perfOrig[inst]
		if not o then o = {} perfOrig[inst] = o end
		if o[prop] == nil then
			local ok, cur = pcall(function() return inst[prop] end)
			if not ok then return end
			o[prop] = cur
		end
		pcall(function() inst[prop] = val end)
	end
	__rvT1_2.PARTICLE = { ParticleEmitter = true, Trail = true, Smoke = true, Fire = true, Sparkles = true, Beam = true }
	function __rvT1_2.perfInst(d, lv)
		if d:IsDescendantOf(fxFolder) then return end
		if d:IsA("BasePart") then
			chg(d, "CastShadow", false)
			if lv >= 2 and not d:IsA("Terrain") then
				chg(d, "Material", Enum.Material.SmoothPlastic)
				chg(d, "Reflectance", 0)
			end
			if lv >= 3 and d:IsA("MeshPart") then
				chg(d, "RenderFidelity", Enum.RenderFidelity.Performance)
				chg(d, "TextureID", "")
			end
		elseif __rvT1_2.PARTICLE[d.ClassName] then
			chg(d, "Enabled", false)
		elseif d:IsA("Explosion") then
			chg(d, "Visible", false)
		elseif lv >= 2 and (d:IsA("PointLight") or d:IsA("SpotLight") or d:IsA("SurfaceLight")) then
			chg(d, "Enabled", false)
		elseif lv >= 2 and (d:IsA("Decal") or d:IsA("Texture")) then
			chg(d, "Transparency", 1)
		elseif lv >= 3 and d:IsA("SurfaceAppearance") then
			chg(d, "ColorMap", "")
			chg(d, "NormalMap", "")
			chg(d, "MetalnessMap", "")
			chg(d, "RoughnessMap", "")
		end
	end
	local function perfRestore(fast)
		local list = {}
		for inst, props in pairs(perfOrig) do list[#list + 1] = { inst, props } end
		table.clear(perfOrig)
		for i, it in ipairs(list) do
			for p, v in pairs(it[2]) do pcall(function() it[1][p] = v end) end
			if not fast and i % 400 == 0 then task.wait() end
		end
		if perfQ then
			pcall(function() settings().Rendering.QualityLevel = perfQ end)
			perfQ = nil
		end
	end
	function __rvT1_2.perfApply(lv, gen)
		if lv >= 2 then
			pcall(function()
				if perfQ == nil then perfQ = settings().Rendering.QualityLevel end
				settings().Rendering.QualityLevel = Enum.QualityLevel["Level0" .. (lv == 2 and 3 or 1)]
			end)
			local t = workspace:FindFirstChildOfClass("Terrain")
			if t then
				chg(t, "WaterWaveSize", 0)
				chg(t, "WaterWaveSpeed", 0)
				chg(t, "WaterReflectance", 0)
				chg(t, "Decoration", false)
			end
		end
		local list = workspace:GetDescendants()
		for i, d in ipairs(list) do
			if gen ~= perfGen or killed or not alive() then return end
			__rvT1_2.perfInst(d, lv)
			if i % 500 == 0 then task.wait() end
		end
	end
	function U.setPerf(lv)
		state.perf = lv
		perfGen = perfGen + 1
		local gen = perfGen
		if lv > 0 and state.shader then
			state.shader = false
			clearShader()
		end
		if perfConn then perfConn:Disconnect() perfConn = nil end
		if lv > 0 then
			perfConn = workspace.DescendantAdded:Connect(function(d)
				if state.perf > 0 and not killed then task.defer(__rvT1_2.perfInst, d, state.perf) end
			end)
		end
		task.spawn(function()
			perfRestore(false)
			if lv > 0 and gen == perfGen then __rvT1_2.perfApply(lv, gen) end
		end)
		U.light()
		if U.sync then U.sync() end
	end
	-- 0 FPS watchdog: frames stop for N seconds -> kick + close
do
	local RS = game:GetService("RunService")
	local frames = 0
	RS.RenderStepped:Connect(function() frames = frames + 1 end)
	task.spawn(function()
		local zero, last = 0, os.clock()
		while true do
			frames = 0
			task.wait(1)
			local now = os.clock()
			local gap = now - last
			last = now
			if frames == 0 and gap < 3 then zero = zero + 1 else zero = 0 end
			if state.zeroClose and zero >= (tonumber(state.zeroSec) or 10) then
				pcall(function() game:GetService("Players").LocalPlayer:Kick("RenVersal: 0 FPS for " .. tostring(state.zeroSec or 10) .. " s, closed to avoid a freeze") end)
				task.delay(1.5, function() pcall(function() game:Shutdown() end) end)
				break
			end
		end
	end)
end
function U.setShader(on)
		state.shader = on
		if on then
			if state.perf > 0 then
				state.perf = 0
				perfGen = perfGen + 1
				if perfConn then perfConn:Disconnect() perfConn = nil end
				task.spawn(perfRestore, false)
			end
			buildShader()
		else
			clearShader()
		end
		U.light()
		if U.sync then U.sync() end
	end
	function U.setShaderMode()
		if state.shader then buildShader() U.light() end
	end

	-- ---------- anti AFK (layered: VirtualUser + VirtualInputManager + small jump; Idled 20 minutes = kick error 278) ----------
	local afkConn
	local VIMs
	pcall(function() VIMs = game:GetService("VirtualInputManager") end)
	local afkN, afkTick = 0, 0
	-- idle = no player input at all (keyboard / mouse / touch) AND the character is not moving. Random clicks only while idle.
	local lastInput, afkBusy = os.clock(), false
	local function seen(i)
		if afkBusy then return end
		local t = i.UserInputType
		if t == Enum.UserInputType.MouseMovement and i.Delta.Magnitude < 1 then return end
		lastInput = os.clock()
	end
	UIS.InputBegan:Connect(seen)
	UIS.InputChanged:Connect(seen)
	UIS.InputEnded:Connect(seen)
	local function isIdle()
		if os.clock() - lastInput < 30 then return false end
		local ch = player.Character
		local h = ch and ch:FindFirstChildOfClass("Humanoid")
		local r = ch and ch:FindFirstChild("HumanoidRootPart")
		if h and h.MoveDirection.Magnitude > 0.05 then return false end
		if r then
			local v = r.AssemblyLinearVelocity
			if Vector3.new(v.X, 0, v.Z).Magnitude > 2 then return false end
		end
		return true
	end
	function __rvT1_2.randomClick()
		if not VIMs or not isIdle() then return end
		afkBusy = true
		pcall(function()
			local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800, 600)
			local pg = player:FindFirstChild("PlayerGui")
			local x, y
			for _ = 1, 14 do -- find an empty spot so as not to press the game's UI buttons
				local cx, cy = math.random(80, math.max(81, vp.X - 80)), math.random(120, math.max(121, vp.Y - 120))
				local hit = pg and (#pg:GetGuiObjectsAtPosition(cx, cy) > 0 or #pg:GetGuiObjectsAtPosition(cx, cy - 36) > 0)
				if not hit then x, y = cx, cy break end
			end
			if not x then return end
			VIMs:SendMouseMoveEvent(x, y, game)
			task.wait(0.05)
			VIMs:SendMouseButtonEvent(x, y, 0, true, game, 0)
			task.wait(0.06)
			VIMs:SendMouseButtonEvent(x, y, 0, false, game, 0)
		end)
		task.wait(0.1)
		afkBusy = false
	end
	local function afkPoke(deep)
		afkN += 1
		-- 1) VirtualUser (cara klasik, mereset timer idle)
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera and workspace.CurrentCamera.CFrame or CFrame.new())
			task.wait(0.05)
			VirtualUser:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera and workspace.CurrentCamera.CFrame or CFrame.new())
			VirtualUser:ClickButton2(Vector2.new())
		end)
		-- 2) VirtualInputManager: mouse movement + neutral key press (counted as real input)
		if VIMs and isIdle() then
			pcall(function()
				local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800, 600)
				VIMs:SendMouseMoveEvent(vp.X / 2 + math.random(-6, 6), vp.Y / 2 + math.random(-6, 6), game)
				VIMs:SendKeyEvent(true, Enum.KeyCode.RightShift, false, game)
				task.wait(0.05)
				VIMs:SendKeyEvent(false, Enum.KeyCode.RightShift, false, game)
			end)
		end
		-- 3) small jump (only every few minutes & if standing) for games with their own AFK detection
		if deep and isIdle() then
			pcall(function()
				local ch = player.Character
				local h = ch and ch:FindFirstChildOfClass("Humanoid")
				if h and h.Health > 0 and not h.Sit and h.FloorMaterial ~= Enum.Material.Air then h.Jump = true end
			end)
		end
	end
	U.afkPoke = afkPoke
	function U.setAfk(on)
		state.afk = on
		if afkConn then afkConn:Disconnect() afkConn = nil end
		if on then afkConn = player.Idled:Connect(function() afkPoke(true) __rvT1_2.randomClick() end) end
	end
	task.spawn(function()
		while alive() and not killed do
			task.wait(45)
			if state.afk and not killed then
				afkTick += 1
				afkPoke(afkTick % 6 == 0) -- jump every ~4.5 minutes
				__rvT1_2.randomClick() -- random click, only if there is no input / movement at all
			end
		end
	 end)

	-- ---------- server hop (chosen using data + VERIFIED on arrival) ----------
	__rvT1_2.Stats = game:GetService("Stats")
	local httpErr = ""
	local function http(url)
		local function tryUrl(u)
			local ok, res = pcall(function() return __rvT1_1.get(u) end)
			if ok and type(res) == "string" and #res > 0 then return res end
			httpErr = ok and "empty" or tostring(res):sub(1, 60)
			local req = httpReq()
			if req then
				local ok2, r = pcall(req, { Url = u, Method = "GET", Headers = { ["User-Agent"] = "Mozilla/5.0", ["Accept"] = "application/json" } })
				if ok2 and type(r) == "table" then
					local code = tonumber(r.StatusCode or r.status_code)
					if type(r.Body) == "string" and #r.Body > 0 and (not code or code < 400) then return r.Body end
					httpErr = "HTTP " .. tostring(code)
				else
					httpErr = ok2 and "bad response" or tostring(r):sub(1, 60)
				end
			else
				httpErr = httpErr .. " | no request()"
			end
		end
		local b = tryUrl(url)
		if b then return b end
		-- mobile / network that blocks the roblox api: try through a public proxy
		if url:find("games.roblox.com", 1, true) then
			b = tryUrl((url:gsub("games%.roblox%.com", "games.roproxy.com")))
			if b then return b end
		end
	end
	local function jdecode(s)
		local ok, d = pcall(function() return HttpService:JSONDecode(s) end)
		if ok and type(d) == "table" then return d end
	end
	function __rvT1_2.myPing()
		local ok, v = pcall(function() return __rvT1_2.Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
		if ok and type(v) == "number" and v > 0 then return v end
	end
	-- pusat data center Roblox (perkiraan): { index region, lat, lon }
	__rvT1_2.CENTERS = {
		{ 2, 1.35, 103.8 }, { 2, 35.7, 139.7 }, { 2, 19.1, 72.9 },
		{ 3, 39.0, -77.5 }, { 3, 37.3, -121.9 }, { 3, 41.9, -87.6 },
		{ 4, 50.1, 8.7 }, { 4, 51.5, -0.1 },
		{ 5, -23.5, -46.6 },
		{ 6, -33.9, 151.2 },
		{ 7, -26.2, 28.0 },
	}
	local function distKm(a1, o1, a2, o2)
		local r = math.pi / 180
		local dla, dlo = (a2 - a1) * r, (o2 - o1) * r
		local h = math.sin(dla / 2) ^ 2 + math.cos(a1 * r) * math.cos(a2 * r) * math.sin(dlo / 2) ^ 2
		return 12742 * math.asin(math.min(1, math.sqrt(h)))
	end
	local me
	local function myGeo()
		if me then return me end
		local b = http("http://ip-api.com/json/?fields=status,lat,lon,countryCode")
		local d = b and jdecode(b)
		if d and d.status == "success" then me = d end
		return me
	end
	function __rvT1_2.rttFromKm(km) return 20 + 0.0155 * km end
	function __rvT2_2.expectedRtt(idx)
		local g = myGeo()
		if not g then return nil end
		local best
		for _, c in ipairs(__rvT1_2.CENTERS) do
			if idx == nil or c[1] == idx then
				local r = __rvT1_2.rttFromKm(distKm(g.lat, g.lon, c[2], c[3]))
				if not best or r < best then best = r end
			end
		end
		return best
	end
	function __rvT3_2.regionOf(lat, lon)
		local best, bi = 1e9, 2
		for _, c in ipairs(__rvT1_2.CENTERS) do
			local d = distKm(lat, lon, c[2], c[3])
			if d < best then best, bi = d, c[1] end
		end
		return bi
	end
	-- match the measured (real) ping against the destination
	function __rvT1_2.pingMatches(rtt, reg, low)
		if reg > 1 then
			local e = __rvT2_2.expectedRtt(reg)
			if not e then return true end
			return math.abs(rtt - e) <= math.max(45, e * 0.32), e
		elseif low then
			local e = __rvT2_2.expectedRtt(nil)
			if not e then return rtt <= 120 end
			return rtt <= math.max(70, e * 1.35 + 15), e
		end
		return true
	end
	function __rvT1_2.fetchServers(maxP, pages, ss)
		local good, fallback, ids = {}, {}, {}
		local cursor
		local now = os.time()
		local recent = (ss and type(ss.recent) == "table") and ss.recent or {}
		-- without a player limit: take the busiest server (Desc) = active & stable server; with a limit: the smallest server (Asc)
		local order = maxP and "Asc" or "Desc"
		for page = 1, pages do
			local url = "https://games.roblox.com/v1/games/" .. PLACE .. "/servers/Public?sortOrder=" .. order .. "&excludeFullGames=true&limit=100" .. (cursor and ("&cursor=" .. cursor) or "")
			local d, errMsg
			for try = 1, 4 do
				local body = http(url)
				d = body and jdecode(body)
				if d and type(d.data) == "table" then break end
				errMsg = d and d.errors and d.errors[1] and d.errors[1].message
				-- rate limit (429) / empty response: wait then try again
				if (not d) or (errMsg and tostring(errMsg):lower():find("too many")) then task.wait(1.5 * try) else break end
			end
			if not d or type(d.data) ~= "table" then
				if page == 1 then return nil, errMsg or "no response" end
				break
			end
			local stop = false
			for _, s in ipairs(d.data) do
				if type(s.id) == "string" and s.id ~= game.JobId and not ids[s.id] and type(s.playing) == "number" and type(s.maxPlayers) == "number" and s.playing < s.maxPlayers then
					if maxP and s.playing > maxP then stop = true break end
					ids[s.id] = true
					local free = s.maxPlayers - s.playing
					local fresh = not (recent[s.id] and now - recent[s.id] < 900)
					-- empty servers (almost dead) & servers with few slots left (about to be full) are skipped
					if s.playing >= 1 and free >= math.max(2, math.ceil(s.maxPlayers * 0.1)) and fresh then
						good[#good + 1] = s
					else
						fallback[#fallback + 1] = s
					end
				end
			end
			if stop or not d.nextPageCursor or #good >= 250 then break end
			cursor = d.nextPageCursor
			task.wait(0.35)
		end
		if #good > 0 then return good end
		return fallback
	end
	U.REG = { "Auto (best ping)", "Asia", "USA", "Europe", "South America", "Oceania", "Africa" }
	-- ===== Roblox data center table: /24 prefix or exact IP -> city (community list, more accurate than geo-IP) =====
	__rvT4_2.DC = {
		{ c = "Seattle", r = "Washington", la = 47.61, lo = -122.33, p = { "128.116.115" } },
		{ c = "Boardman", r = "Oregon", la = 45.84, lo = -119.7, e = { "44.234.152.188", "35.95.103.79" } },
		{ c = "Los Angeles", r = "California", la = 34.05, lo = -118.24, p = { "128.116.116", "128.116.1", "128.116.63" } },
		{ c = "San Jose", r = "California", la = 37.34, lo = -121.89, p = { "128.116.117", "128.116.67", "209.206.42", "209.206.43" } },
		{ c = "Dallas", r = "Texas", la = 32.78, lo = -96.8, p = { "128.116.14", "128.116.95" } },
		{ c = "Chicago", r = "Illinois", la = 41.88, lo = -87.63, p = { "128.116.48", "128.116.84", "128.116.101" } },
		{ c = "Columbus", r = "Ohio", la = 39.96, lo = -83.0, e = { "18.116.102.234", "3.15.190.178", "18.189.2.122" } },
		{ c = "Atlanta", r = "Georgia", la = 33.75, lo = -84.39, p = { "128.116.2", "128.116.22", "128.116.99" } },
		{ c = "Miami", r = "Florida", la = 25.76, lo = -80.19, p = { "128.116.45", "128.116.127" } },
		{ c = "Ashburn", r = "Virginia", la = 39.04, lo = -77.49, p = { "128.116.102", "128.116.53", "128.116.56", "107.180.197" }, e = { "44.197.17.243" } },
		{ c = "New York", r = "New York", la = 40.71, lo = -74.0, p = { "128.116.32" } },
		{ c = "London", n = "Britania Raya", cc = "GB", la = 51.51, lo = -0.13, p = { "128.116.31", "128.116.33", "128.116.119" } },
		{ c = "Amsterdam", n = "Belanda", cc = "NL", la = 52.37, lo = 4.9, p = { "128.116.21" } },
		{ c = "Paris", n = "Prancis", cc = "FR", la = 48.86, lo = 2.35, p = { "128.116.13", "128.116.4", "128.116.122" } },
		{ c = "Frankfurt", n = "Jerman", cc = "DE", la = 50.11, lo = 8.68, p = { "128.116.5", "128.116.44", "128.116.123" }, e = { "35.71.105.17" } },
		{ c = "Warsaw", n = "Polandia", cc = "PL", la = 52.23, lo = 21.01, p = { "128.116.124" } },
		{ c = "Dublin", n = "Irlandia", cc = "IE", la = 53.35, lo = -6.26, e = { "46.51.192.207" } },
		{ c = "Mumbai", n = "India", cc = "IN", la = 19.08, lo = 72.88, p = { "128.116.47", "128.116.104" }, e = { "3.7.80.5" } },
		{ c = "Tokyo", n = "Jepang", cc = "JP", la = 35.68, lo = 139.69, p = { "128.116.55", "128.116.120" }, e = { "54.95.107.5" } },
		{ c = "Osaka", n = "Jepang", cc = "JP", la = 34.69, lo = 135.5, e = { "13.248.8.50" } },
		{ c = "Singapore", n = "Singapura", cc = "SG", la = 1.35, lo = 103.82, p = { "128.116.46", "128.116.50", "128.116.54", "128.116.97" }, e = { "54.254.157.9" } },
		{ c = "Hong Kong", n = "Hong Kong", cc = "HK", la = 22.32, lo = 114.17, p = { "128.116.30", "128.116.118" } },
		{ c = "Sydney", r = "New South Wales", n = "Australia", cc = "AU", la = -33.87, lo = 151.21, p = { "128.116.51" } },
		{ c = "São Paulo", n = "Brasil", cc = "BR", la = -23.55, lo = -46.63, p = { "128.116.86" }, e = { "52.67.110.115" } },
	}
	local DCP, DCE = {}, {}
	for _, d in ipairs(__rvT4_2.DC) do
		d.n = d.n or "Amerika Serikat"
		d.cc = d.cc or "US"
		for _, x in ipairs(d.p or {}) do DCP[x] = d end
		for _, x in ipairs(d.e or {}) do DCE[x] = d end
	end
	function __rvT5_2.dcFromIp(ip)
		ip = tostring(ip or "")
		if DCE[ip] then return DCE[ip] end
		local pre = ip:match("^(%d+%.%d+%.%d+)%.%d+")
		return pre and DCP[pre] or nil
	end
	-- your location (for estimating from ping if the server IP cannot be read)
	__rvT1_2.UCC = {
		ID = { -6.2, 106.8 }, SG = { 1.35, 103.8 }, MY = { 3.14, 101.7 }, TH = { 13.75, 100.5 }, PH = { 14.6, 121 }, VN = { 21, 105.8 },
		JP = { 35.7, 139.7 }, KR = { 37.57, 127 }, IN = { 19.07, 72.9 }, AU = { -33.9, 151.2 }, NZ = { -36.8, 174.8 }, HK = { 22.3, 114.2 },
		TW = { 25.0, 121.5 }, CN = { 31.2, 121.5 }, US = { 39, -98 }, CA = { 45.4, -75.7 }, MX = { 19.4, -99.1 }, BR = { -23.5, -46.6 },
		AR = { -34.6, -58.4 }, CL = { -33.4, -70.6 }, GB = { 51.5, -0.12 }, DE = { 50.1, 8.7 }, FR = { 48.85, 2.35 }, NL = { 52.4, 4.9 },
		ES = { 40.4, -3.7 }, IT = { 41.9, 12.5 }, PL = { 52.2, 21 }, RU = { 55.75, 37.6 }, TR = { 41, 29 }, SA = { 24.7, 46.7 },
		AE = { 25.2, 55.3 }, ZA = { -26.2, 28 }, EG = { 30, 31.2 }, PK = { 24.9, 67 }, BD = { 23.8, 90.4 },
	}
	local USERLOC
	function __rvT1_2.userLoc()
		if USERLOC ~= nil then return USERLOC or nil end
		local body = http("http://ip-api.com/json/?fields=status,lat,lon,countryCode,city")
		local d = body and jdecode(body)
		if type(d) == "table" and d.status == "success" and tonumber(d.lat) and tonumber(d.lon) then
			USERLOC = { lat = d.lat, lon = d.lon, cc = d.countryCode, city = d.city }
			return USERLOC
		end
		local cc
		pcall(function() cc = game:GetService("LocalizationService"):GetCountryRegionForPlayerAsync(player) end)
		local u = cc and __rvT1_2.UCC[cc]
		if u then USERLOC = { lat = u[1], lon = u[2], cc = cc } return USERLOC end
		USERLOC = false
		return nil
	end
	function __rvT6_2.haversine(a1, o1, a2, o2)
		local r = math.rad
		local x = math.sin(r(a2 - a1) / 2) ^ 2 + math.cos(r(a1)) * math.cos(r(a2)) * math.sin(r(o2 - o1) / 2) ^ 2
		return 12742 * math.asin(math.min(1, math.sqrt(x)))
	end
	-- full IP->city table from RoRegion (cached to disk)
	local RMAP, RMAPTRIED
	function __rvT1_2.loadRMap()
		if RMAPTRIED then return RMAP end
		RMAPTRIED = true
		local name = "ukfx_regionlist.json"
		local d
		pcall(function()
			if isfile and isfile(name) then
				local b = readfile(name)
				local x = b and jdecode(b)
				if type(x) == "table" and x._c and x._ci then d = x end
			end
		end)
		if not d then
			local b = http("https://raw.githubusercontent.com/RoRegion/Storage/main/regionList.json")
			local x = b and jdecode(b)
			if type(x) == "table" and x._c and x._ci then
				d = x
				pcall(function() if writefile then writefile(name, b) end end)
			end
		end
		RMAP = d or false
		return RMAP
	end
	function __rvT7_2.rmapLookup(ip)
		local m = __rvT1_2.loadRMap()
		if not m then return nil end
		local pre = tostring(ip or ""):match("^(%d+%.%d+%.%d+)%.%d+")
		local e = pre and m[pre .. ".0"]
		if type(e) ~= "table" then return nil end
		local co = m._c[(e.co or 0) + 1] or { "?", "?" }
		local city = m._ci[(e.ci or 0) + 1] or "?"
		local rg = e.r and m._r and m._r[e.r + 1] or ""
		if not tonumber(e.la) then return nil end
		return { c = city, r = rg, n = co[1], cc = co[2], la = e.la, lo = e.lo }
	end
	-- your location (from SessionId join / geo-IP) + ping floor for physics validation
	U.myGeo = nil
	local function myLoc()
		if U.myGeo then return U.myGeo end
		return __rvT1_2.userLoc()
	end
	-- physical minimum RTT ~ distance/100 km per ms (light in fiber). Real ping cannot be lower than that.
	function __rvT1_2.pingFloor()
		local f
		pcall(function()
			if U.pingStat then
				local a, mn = U.pingStat()
				f = mn or a
			end
		end)
		if not f then
			pcall(function() f = game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() end)
		end
		return (type(f) == "number" and f > 0) and f or nil
	end
	function U.serverValidate(lat, lon)
		local u, f = myLoc(), __rvT1_2.pingFloor()
		if not u or not f or not lat or not lon then return true end
		return __rvT6_2.haversine(u.lat, u.lon, lat, lon) / 100 <= f + 6
	end
	-- estimate data center from ping: RTT ~ 15ms + distance/60 km per ms. Result: list of {dc, estimated ms} closest to the real ping
	function U.serverEstimate(pingMs)
		if type(pingMs) ~= "number" or pingMs <= 0 then return nil end
		local u = myLoc()
		if not u then return nil end
		local out = {}
		for _, d in ipairs(__rvT4_2.DC) do
			local dist = __rvT6_2.haversine(u.lat, u.lon, d.la, d.lo)
			if dist / 100 <= pingMs + 6 then
				local est = 15 + dist / 60
				out[#out + 1] = { dc = d, est = est, diff = math.abs(est - pingMs) }
			end
		end
		table.sort(out, function(a, b) return a.diff < b.diff end)
		local top = {}
		for i = 1, 3 do if out[i] then top[i] = out[i] end end
		return top
	end
	-- server location via its IP (needs an executor that can request to gamejoin.roblox.com)
	local GEOC = {} -- cache per IP address (many servers share a data center: saves requests & rate limit)
	local function serverGeo(serverId, placeId)
		placeId = placeId or PLACE
		local req = httpReq()
		if not req then return nil, "executor without request()" end
		local csrf, why, addr
		for attempt = 1, 4 do
			local hd = {
				["Content-Type"] = "application/json",
				["User-Agent"] = "Roblox/WinInet",
				["Referer"] = "https://www.roblox.com/games/" .. tostring(placeId),
				["Origin"] = "https://www.roblox.com",
			}
			local ckU = U.cookieCur and U.cookieCur() or U.cookie
			if ckU and ckU ~= "" then
				hd["Cookie"] = ".ROBLOSECURITY=" .. ckU
			end
			if csrf then hd["X-CSRF-TOKEN"] = csrf end
			local bodyT = {
				placeId = placeId,
				isTeleport = false,
				gameId = serverId,
				gameJoinAttemptId = HttpService:GenerateGUID(false),
			}
			local ok, r = pcall(req, {
				Url = "https://gamejoin.roblox.com/v1/join-game-instance",
				Method = "POST",
				Headers = hd,
				Body = HttpService:JSONEncode(bodyT),
				Cookies = (ckU and { [".ROBLOSECURITY"] = ckU }) or nil,
			})
			if not ok or type(r) ~= "table" then why = "request failed" task.wait(0.5)
			else
				local tk
				if type(r.Headers) == "table" then for k, v in pairs(r.Headers) do if tostring(k):lower() == "x-csrf-token" then tk = v end end end
				if r.StatusCode == 403 and tk and not csrf then csrf = tk
				else
					local d = type(r.Body) == "string" and jdecode(r.Body)
					local js = d and d.joinScript
					if type(js) == "string" then js = jdecode(js) end
					local cands = {}
					if type(js) == "table" then
						if type(js.UdmuxEndpoints) == "table" then
							for _, ep in ipairs(js.UdmuxEndpoints) do
								if type(ep) == "table" and ep.Address then cands[#cands + 1] = ep.Address end
							end
						end
						if js.MachineAddress then cands[#cands + 1] = js.MachineAddress end
						local sid = js.SessionId
						if type(sid) == "string" then sid = jdecode(sid) end
						if type(sid) == "table" and tonumber(sid.Latitude) and tonumber(sid.Longitude) then
							U.myGeo = { lat = tonumber(sid.Latitude), lon = tonumber(sid.Longitude), cc = sid.CountryCode, city = sid.City }
						end
					end
					addr = cands[1]
					for _, a in ipairs(cands) do
						if __rvT5_2.dcFromIp(a) or __rvT7_2.rmapLookup(a) then addr = a break end
					end
					if addr then break end
					why = (d and d.message and tostring(d.message)) or ("HTTP " .. tostring(r.StatusCode))
					if d and (d.status == 6 or d.status == 22) then why = "server full (Roblox does not provide the IP)" end
					task.wait(0.6)
				end
			end
		end
		if not addr then return nil, why or "server IP could not be read" end
		if GEOC[addr] then return GEOC[addr] end
		do
			local hit = __rvT5_2.dcFromIp(addr) or __rvT7_2.rmapLookup(addr)
			if hit then
				hit.n = hit.n or "Amerika Serikat"
				hit.cc = hit.cc or "US"
				local g0 = { country = hit.n, countryCode = hit.cc, city = hit.c, regionName = hit.r or "", lat = hit.la, lon = hit.lo, _ip = addr, _src = "dc" }
				GEOC[addr] = g0
				return g0
			end
		end
		local function geoFrom(url, parse)
			local body = http(url)
			if not body then
				local req2 = httpReq()
				if req2 then
					local ok, r = pcall(req2, { Url = url, Method = "GET" })
					if ok and type(r) == "table" and type(r.Body) == "string" then body = r.Body end
				end
			end
			if not body then return nil end
			local okd, d = pcall(function() return jdecode(body) end)
			if okd and type(d) == "table" then return parse(d) end
		end
		local g = geoFrom("http://ip-api.com/json/" .. addr .. "?fields=status,lat,lon,countryCode,city,regionName,country,query", function(d)
			if d.status == "success" then
				return { country = d.country, countryCode = d.countryCode, city = d.city or "", regionName = d.regionName or "", lat = d.lat, lon = d.lon, _ip = addr }
			end
		end)
		if g then g._src = "geoip" GEOC[addr] = g return g end
		g = geoFrom("https://ipwho.is/" .. addr, function(d)
			if d.success then
				return { country = d.country, countryCode = d.country_code, city = d.city or "", regionName = d.region or "", lat = d.latitude, lon = d.longitude, _ip = addr }
			end
		end)
		if g then g._src = "geoip" GEOC[addr] = g return g end
		g = geoFrom("https://ipapi.co/" .. addr .. "/json/", function(d)
			if d and not d.error then
				return { country = d.country_name, countryCode = d.country_code, city = d.city or "", regionName = d.region or "", lat = d.latitude, lon = d.longitude, _ip = addr }
			end
		end)
		if g then g._src = "geoip" GEOC[addr] = g return g end
		-- minimal: IP found but geo failed
		local minimal = { country = "?", countryCode = "?", city = "?", regionName = "IP " .. tostring(addr), lat = nil, lon = nil, _ip = addr }
		GEOC[addr] = minimal
		return minimal
	end
	U.serverGeoFn = serverGeo
	local function sess()
		if type(state.hopSess) ~= "table" then state.hopSess = {} end
		return state.hopSess
	end
	function __rvT1_2.chooseServer(list, ss)
		local seen = {}
		for _, id in ipairs(ss.seen or {}) do seen[id] = true end
		local pool = {}
		for _, s in ipairs(list) do
			if not seen[s.id] then pool[#pool + 1] = s end
		end
		if #pool == 0 then pool = list end
		local smart = (ss.low == true) or ((ss.reg or 1) > 1)
		if smart then
			table.sort(pool, function(a, b)
				local pa, pb = a.ping or 9999, b.ping or 9999
				if pa ~= pb then return pa < pb end
				return (a.fps or 0) > (b.fps or 0)
			end)
		else
			for i = #pool, 2, -1 do
				local j = R(1, i)
				pool[i], pool[j] = pool[j], pool[i]
			end
		end
		if not smart then return pool[1], "" end
		local g = myGeo()
		local best, bestScore, tested, failed = nil, nil, 0, 0
		if g then
			for i = 1, math.min(#pool, 12) do
				say("hop", L("Checking server location ", "Checking server location ") .. i .. "...")
				local sg = serverGeo(pool[i].id)
				if not sg then
					failed = failed + 1
					if failed >= 3 and tested == 0 then break end
				else
					tested = tested + 1
					local km = distKm(g.lat, g.lon, sg.lat, sg.lon)
					local ok = true
					if (ss.reg or 1) > 1 then ok = (__rvT3_2.regionOf(sg.lat, sg.lon) == ss.reg) end
					if ok and (not bestScore or km < bestScore) then best, bestScore = pool[i], km end
					if ok and (ss.reg or 1) > 1 then break end
					if ok and km < 800 then break end
				end
			end
		end
		if best then return best, "" end
		return pool[1], L(" (server location unreadable, will verify after joining)", " (server location unreadable, will verify after joining)")
	end
	-- ---------- SCAN SERVER: 5 server terbaik + kota/region (cara scan sama seperti Find Players) ----------
	U.hs = { running = false, cancel = false, status = "", list = {}, pool = nil, pi = 1, rest = {}, total = 0, sig = "" }
	local function hsStatus(t)
		U.hs.status = t
		say("hop", t)
	end
	-- fetch ALL servers: 2 parallel producers (Desc + Asc), gradual retry, dedupe (same as the Find Players scan)
	function __rvT1_2.hsCollect(S)
		local seen, all, producers = {}, {}, 2
		local function produce(order)
			local cursor
			for _ = 1, 200 do
				if S.cancel then break end
				local url = "https://games.roblox.com/v1/games/" .. PLACE .. "/servers/Public?sortOrder=" .. order .. "&limit=100" .. (cursor and ("&cursor=" .. cursor) or "")
				local d
				for try = 1, 6 do
					if S.cancel then break end
					d = jdecode(http(url) or "")
					if d and type(d.data) == "table" then break end
					d = nil
					task.wait(math.min(0.5 * try, 2.5))
				end
				if not d then break end
				for _, sv in ipairs(d.data) do
					if type(sv.id) == "string" and not seen[sv.id] then
						seen[sv.id] = true
						all[#all + 1] = sv
					end
				end
				hsStatus(L("Scan server: ", "Scanning servers: ") .. #all)
				cursor = d.nextPageCursor
				if not cursor then break end
				task.wait(0.03)
			end
			producers = producers - 1
		end
		task.spawn(produce, "Desc")
		task.spawn(produce, "Asc")
		while producers > 0 and not S.cancel do task.wait(0.1) end
		return all
	end
	function __rvT1_2.hsPool(all, maxP)
		local now, recent = os.time(), (type(state.hopSess) == "table" and type(state.hopSess.recent) == "table") and state.hopSess.recent or {}
		local good, fb = {}, {}
		for _, sv in ipairs(all) do
			if sv.id ~= game.JobId and type(sv.playing) == "number" and type(sv.maxPlayers) == "number" and sv.playing < sv.maxPlayers and ((not maxP) or sv.playing <= maxP) then
				local free = sv.maxPlayers - sv.playing
				local fresh = not (recent[sv.id] and now - recent[sv.id] < 900)
				if sv.playing >= 1 and free >= math.max(2, math.ceil(sv.maxPlayers * 0.1)) and fresh then good[#good + 1] = sv else fb[#fb + 1] = sv end
			end
		end
		local pool = #good > 0 and good or fb
		table.sort(pool, function(a, b)
			local pa, pb = a.ping or 9999, b.ping or 9999
			if pa ~= pb then return pa < pb end
			return (a.fps or 0) > (b.fps or 0)
		end)
		return pool
	end
	-- fetch the next 5 servers: check the location (city/region) of the top candidates, ordered from closest
	function __rvT1_2.hsBatch(S, reg, low)
		local want, batch = 5, {}
		while #S.rest > 0 and #batch < want do batch[#batch + 1] = table.remove(S.rest, 1) end
		if #batch < want then
			local g = myGeo()
			local tmp, attempts, failStreak, geoDead = {}, 0, 0, false
			local need = want - #batch
			while S.pi <= #S.pool and #tmp < need * 2 and attempts < 26 and not S.cancel do
				local sv = S.pool[S.pi]
				S.pi = S.pi + 1
				attempts = attempts + 1
				hsStatus(L("Checking server location ", "Checking server location ") .. attempts .. L(" (match: ", " (matched: ") .. #tmp .. ")")
				local sg = serverGeo(sv.id)
				if sg and sg.lat and sg.lon then
					failStreak = 0
					local km = g and distKm(g.lat, g.lon, sg.lat, sg.lon) or nil
					local ridx = __rvT3_2.regionOf(sg.lat, sg.lon)
					local okR = (reg or 1) <= 1 or ridx == reg
					local okL = not (low and km and km > 3000)
					if okR and okL then tmp[#tmp + 1] = { sv = sv, geo = sg, km = km, reg = ridx } end
				else
					failStreak = failStreak + 1
					if failStreak >= 5 and #tmp == 0 then geoDead = true break end
					task.wait(0.15)
				end
				task.wait(0.1)
			end
			table.sort(tmp, function(a, b)
				if a.km and b.km and a.km ~= b.km then return a.km < b.km end
				return (a.sv.ping or 9999) < (b.sv.ping or 9999)
			end)
			for _, e in ipairs(tmp) do
				if #batch < want then batch[#batch + 1] = e else S.rest[#S.rest + 1] = e end
			end
			-- server location cannot be read at all: show in order of Roblox data ping
			if geoDead and #batch == 0 then
				while #batch < want and S.pi <= #S.pool do
					batch[#batch + 1] = { sv = S.pool[S.pi] }
					S.pi = S.pi + 1
				end
			end
		end
		return batch
	end
	function U.hopScan(refresh)
		local S = U.hs
		if S.running then return end
		local maxP
		if state.hopMode == 2 then
			maxP = tonumber(state.hopMax)
			if not maxP or maxP < 1 then hsStatus(L("Type the player count first (number).", "Type the player count first (number).")) return end
		end
		local sig = tostring(state.hopRegion) .. "|" .. tostring(state.hopLow) .. "|" .. tostring(maxP)
		S.running, S.cancel = true, false
		task.spawn(function()
			local ok, err = pcall(function()
				local cont = refresh and S.pool and S.sig == sig and (#S.rest > 0 or S.pi <= #S.pool)
				if not cont then
					S.list, S.rest, S.pi, S.pool, S.sig = {}, {}, 1, nil, sig
					if U.hsUpd then pcall(U.hsUpd) end
					hsStatus(L("Scan server...", "Scanning servers..."))
					local all = __rvT1_2.hsCollect(S)
					if S.cancel then hsStatus(L("Scan stopped.", "Scan stopped.")) return end
					if #all == 0 then hsStatus(L("Failed to fetch the server list / no other servers.", "Could not get server list / no other server.") .. " [" .. tostring(httpErr) .. "]") return end
					S.total = #all
					S.pool = __rvT1_2.hsPool(all, maxP)
					if #S.pool == 0 then hsStatus(maxP and (L("No server with players <= ", "No server with players <= ") .. maxP) or L("No other server found.", "No other server found.")) return end
					-- show the top 5 servers right away (Roblox data) + JOIN button, location checked afterward
					local pre = {}
					for i = 1, math.min(5, #S.pool) do pre[i] = { sv = S.pool[i] } end
					S.list = pre
					if U.hsUpd then pcall(U.hsUpd) end
					hsStatus(L("Found ", "Found ") .. #all .. L(" servers. Checking location...", " servers. Checking locations..."))
				end
				local batch = __rvT1_2.hsBatch(S, state.hopRegion, state.hopLow)
				if S.cancel then hsStatus(L("Scan stopped.", "Scan stopped.")) return end
				S.list = batch
				if #batch == 0 then
					hsStatus(L("No matching server. Change Region / Low ping, then SCAN again.", "No matching server. Change Region / Low ping and scan again."))
				else
					hsStatus(L("From ", "From ") .. S.total .. L(" server: ", " servers: ") .. #batch .. L(" best. Press REFRESH for the next 5.", " best. Press REFRESH for the next 5."))
				end
			end)
			S.running = false
			if not ok then hsStatus("Error: " .. tostring(err)) end
			if U.hsUpd then pcall(U.hsUpd) end
		end)
	end
	function U.hopJoin(e)
		local now = os.time()
		local old = state.hopSess
		local recent = (type(old) == "table" and type(old.recent) == "table") and old.recent or {}
		recent[game.JobId] = now
		recent[e.sv.id] = now
		for id, t in pairs(recent) do if now - t > 900 then recent[id] = nil end end
		local ss = { on = true, manual = true, left = 0, seen = { game.JobId, e.sv.id }, recent = recent, reg = state.hopRegion, low = state.hopLow }
		state.hopSess = ss
		saveCfg()
		hsStatus(L("Join server ", "Joining server ") .. e.sv.playing .. "/" .. e.sv.maxPlayers .. "...")
		U.join(PLACE, e.sv.id, function(ok, err)
			if not ok then
				ss.on = false
				saveCfg()
				hsStatus(L("Failed to join: ", "Join failed: ") .. tostring(err) .. L(" (press REFRESH for other servers)", " (press REFRESH for another)"))
			end
		end)
	end
	function U.hop(auto)
		if hopBusy then return end
		hopBusy = true
		task.delay(60, function() hopBusy = false end)
		task.spawn(function()
			local function done(msg) say("hop", msg) hopBusy = false end
			local ss
			if auto then
				ss = sess()
			else
				local custom = state.hopMode == 2
				local maxP
				if custom then
					maxP = tonumber(state.hopMax)
					if not maxP or maxP < 1 then return done(L("Type the player count first (number).", "Type the player count first (number).")) end
				end
				local old = state.hopSess
				ss = { on = true, left = 6, retry = 0, seen = { game.JobId }, maxP = maxP, reg = state.hopRegion, low = state.hopLow, recent = (type(old) == "table" and type(old.recent) == "table") and old.recent or {} }
				state.hopSess = ss
			end
			ss.recent = type(ss.recent) == "table" and ss.recent or {}
			say("hop", L("Searching servers...", "Searching servers..."))
			local list, err = __rvT1_2.fetchServers(ss.maxP, ss.maxP and 6 or 3, ss)
			if not list then ss.on = false return done(L("Failed to get server list: ", "Failed to get server list: ") .. tostring(err)) end
			if #list == 0 then
				ss.on = false
				return done(ss.maxP and (L("No server with players <= ", "No server with players <= ") .. ss.maxP) or L("No other server found.", "No other server found."))
			end
			local pick, note = __rvT1_2.chooseServer(list, ss)
			ss.left = (ss.left or 1) - 1
			ss.seen = ss.seen or {}
			ss.seen[#ss.seen + 1] = pick.id
			-- history of recently visited servers (carried between hop sessions, expires after 15 minutes)
			local now = os.time()
			ss.recent[game.JobId] = now
			ss.recent[pick.id] = now
			for id, t in pairs(ss.recent) do if now - t > 900 then ss.recent[id] = nil end end
			saveCfg()
			local qld = U.selfLoader(game.PlaceId)
			if queue_on_teleport and qld then pcall(queue_on_teleport, qld) end
			say("hop", L("Joining: ", "Joining: ") .. pick.playing .. "/" .. pick.maxPlayers .. L(" players (server data)", " players (server data)") .. note)
			local ok, e = pcall(function() __rvT1_2.TeleportService:TeleportToPlaceInstance(PLACE, pick.id, player) end)
			if not ok then done(L("Teleport failed: ", "Teleport failed: ") .. tostring(e)) end
		end)
	end
	function U.hopStop()
		U.hs.cancel = true
		local ss = sess()
		ss.on = false
		saveCfg()
		say("hop", L("Auto hop stopped.", "Auto hop stopped."))
	end
	-- called when the script runs on the new server: measure REAL ping & player count, repeat if not yet matching
	function U.hopArrive()
		local ss = sess()
		if not ss.on or killed then return end
		ss.retry = 0
		task.spawn(function()
			task.wait(5) -- so the connection & player replication stabilize first
			local samples = {}
			for _ = 1, 12 do
				local p = __rvT1_2.myPing()
				if p and p > 1 then samples[#samples + 1] = p end
				task.wait(0.5)
			end
			-- median (resistant to momentary spikes), not average
			local rtt
			if #samples >= 3 then
				table.sort(samples)
				local m = #samples
				rtt = (m % 2 == 1) and samples[(m + 1) / 2] or (samples[m / 2] + samples[m / 2 + 1]) / 2
			end
			local cnt = #Players:GetPlayers()
			local okPlayers = (not ss.maxP) or cnt <= ss.maxP
			local okPing, e = true, nil
			if rtt then okPing, e = __rvT1_2.pingMatches(rtt, ss.reg or 1, ss.low) end
			local info = cnt .. L(" players, ping ", " players, ping ") .. (rtt and math.floor(rtt + 0.5) or "?") .. " ms"
			if ss.manual then
				ss.on = false
				saveCfg()
				say("hop", L("Arrived at your chosen server: ", "Arrived at your chosen server: ") .. info)
				U.toast("Server Hop", info)
				return
			end
			if okPlayers and okPing then
				ss.on = false
				saveCfg()
				say("hop", L("Matching server: ", "Matching server: ") .. info)
				U.toast("Server Hop", info)
			elseif (ss.left or 0) > 0 then
				say("hop", L("Not a match (", "Not a match (") .. info .. L("), searching again...", "), searching again..."))
				task.wait(2)
				U.hop(true)
			else
				ss.on = false
				saveCfg()
				say("hop", L("Attempts used up. Last: ", "Attempts used up. Last: ") .. info)
			end
		end)
	end
	bind(__rvT1_2.TeleportService.TeleportInitFailed, function(_, res, msg)
		hopBusy = false
		say("hop", L("Teleport failed: ", "Teleport failed: ") .. tostring(msg or res))
		-- server full / already closed: automatically pick another server (does not use up the attempt quota)
		local ss = sess()
		if ss.on and not ss.manual and not killed then
			ss.retry = (ss.retry or 0) + 1
			if ss.retry <= 4 then
				ss.left = (ss.left or 0) + 1
				task.delay(1.5, function() U.hop(true) end)
			else
				ss.on = false
				saveCfg()
			end
		end
	end)

	-- ---------- waypoint saver ----------
	local function wpData()
		if type(state.wp) ~= "table" then state.wp = {} end
		local k = tostring(PLACE)
		local t = state.wp[k]
		if type(t) ~= "table" then t = {} state.wp[k] = t end
		if type(t.pts) ~= "table" then t.pts = {} end
		if type(t.spawn) ~= "number" then t.spawn = 0 end
		return t
	end
	U.wp = wpData
	local function myRoot()
		local ch = player.Character
		return ch and ch:FindFirstChild("HumanoidRootPart"), ch
	end
	function U.wpSave()
		local root = myRoot()
		if not root then return end
		local t = wpData()
		local p = root.Position
		t.pts[#t.pts + 1] = { n = L("Point ", "Point ") .. (#t.pts + 1), x = p.X, y = p.Y, z = p.Z }
		saveSoon()
		if U.onWp then U.onWp() end
		say("wp", L("Location saved.", "Location saved."))
	end
	function U.wpGo(i)
		local t = wpData()
		local p = t.pts[i]
		local root, ch = myRoot()
		if p and root then ch:PivotTo(CFrame.new(p.x, p.y, p.z)) end
	end
	function U.wpDel(i)
		local t = wpData()
		table.remove(t.pts, i)
		if t.spawn == i then t.spawn = 0 elseif t.spawn > i then t.spawn = t.spawn - 1 end
		saveSoon()
		if U.onWp then U.onWp() end
	end
	function U.wpSetSpawn(i)
		wpData().spawn = i
		saveSoon()
		if U.sync then U.sync() end
		if U.onWp then U.onWp() end
	end
	function U.wpSpawnText()
		local t = wpData()
		if t.spawn == -1 then return L("Last location", "Last location") end
		if t.spawn > 0 and t.pts[t.spawn] then return t.pts[t.spawn].n end
		return L("Game default", "Game default")
	end
	function U.wpCycleSpawn()
		local t = wpData()
		local nx = t.spawn + 1
		if t.spawn == 0 then nx = -1 elseif t.spawn == -1 then nx = (#t.pts > 0) and 1 or 0 elseif nx > #t.pts then nx = 0 end
		U.wpSetSpawn(nx)
	end
	local holdUntil = 0
	local function applySpawn(char)
		local t = wpData()
		local pos
		if t.spawn > 0 and t.pts[t.spawn] then
			local p = t.pts[t.spawn]
			pos = V3(p.x, p.y, p.z)
		elseif t.spawn == -1 and type(t.last) == "table" then
			pos = V3(t.last.x, t.last.y, t.last.z)
		end
		if not pos then return end
		task.spawn(function()
			local root = char:WaitForChild("HumanoidRootPart", 8)
			if not root then return end
			for _ = 1, 4 do
				task.wait(0.25)
				if not alive() or killed or char ~= player.Character then return end
				char:PivotTo(CFrame.new(pos))
			end
		end)
	end
	task.spawn(function()
		local lastSaved
		while alive() and not killed do
			task.wait(2.5)
			if state.wpAuto and os.clock() > holdUntil then
				local root, ch = myRoot()
				local hum = ch and ch:FindFirstChildOfClass("Humanoid")
				if root and hum and hum.Health > 0 then
					local st = hum:GetState()
					local p = root.Position
					if st ~= Enum.HumanoidStateType.Freefall and st ~= Enum.HumanoidStateType.Dead and p.Y > -200 and (not lastSaved or (p - lastSaved).Magnitude > 4) then
						lastSaved = p
						wpData().last = { x = p.X, y = p.Y, z = p.Z }
						saveSoon()
					end
				end
			end
		end
	end)

	-- ---------- click teleport ----------
-- ===== EFEK TELEPORT (Click TP) - mandiri: Enderman / Minato / Ninja Smoke / Portal =====
do
local TS,Debris,SS,Lit=game:GetService("TweenService"),game:GetService("Debris"),game:GetService("SoundService"),game:GetService("Lighting")
local WH=Color3.new(1,1,1)
local TEX="rbxasset://textures/particles/sparkles_main.dds"
local TEXS="rbxasset://textures/particles/smoke_main.dds"
local SN={ping="rbxasset://sounds/electronicpingshort.wav",boom="rbxasset://sounds/impact_explosion_03.mp3",bass="rbxasset://sounds/bass.mp3",snap="rbxasset://sounds/snap.mp3",slash="rbxasset://sounds/swordslash.wav"}
if state.tpFx==nil then state.tpFx=true end
local STY={"Enderman","Minato","Ninja Smoke","Portal","Nova","Glitch","Phase"}
local okS=false
for _,n in ipairs(STY)do if n==state.tpStyle then okS=true end end
if not okS then state.tpStyle="Enderman" end
U.TP_STYLES=STY
local function host()
if fxFolder and fxFolder.Parent then return fxFolder end
return workspace
end
local function tw(o,t,pr,st,di)
local ok,x=pcall(function()
local q=TS:Create(o,TweenInfo.new(t,st or Enum.EasingStyle.Quad,di or Enum.EasingDirection.Out),pr)
q:Play()
return q
end)
return ok and x or nil
end
local function part(shape,size,col,cf,tr,life)
local p=Instance.new("Part")
p.Anchored=true
p.CanCollide=false
p.CanQuery=false
p.CanTouch=false
p.CastShadow=false
p.Massless=true
p.Shape=shape
p.Size=size
p.Color=col
p.Material=Enum.Material.Neon
p.Transparency=tr or 0
p.CFrame=cf
p.Parent=host()
Debris:AddItem(p,life or 3)
return p
end
local function snd(key,id,vol,pitch,sweep)
if state.sound==false then return end
local c=CONFIG and CONFIG.TP_SFX and CONFIG.TP_SFX[key]
if c then
id=tostring(c)
if id:match("^%d+$")then id="rbxassetid://"..id end
end
local s=Instance.new("Sound")
s.SoundId=id
s.Volume=math.clamp((vol or 1)*(state.volSfx or 1),0,10)
s.PlaybackSpeed=pitch or 1
s.Parent=SS
s:Play()
if sweep then tw(s,sweep[1],{PlaybackSpeed=sweep[2]})end
Debris:AddItem(s,6)
end
local DEFTR=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(0.7,0.35),NumberSequenceKeypoint.new(1,1)})
local function emit(pos,o,n)
local h=part(Enum.PartType.Ball,Vector3.new(0.2,0.2,0.2),WH,CFrame.new(pos),1,4)
local e=Instance.new("ParticleEmitter")
e.Rate=0
e.Texture=o.tex or TEX
e.Color=o.col
e.Size=o.size or NumberSequence.new(0.6,0)
e.Lifetime=o.lt or NumberRange.new(0.6,1.2)
e.Speed=o.sp or NumberRange.new(4,12)
e.SpreadAngle=o.spread or Vector2.new(180,180)
e.LightEmission=o.le or 1
e.Drag=o.drag or 2
e.Acceleration=o.acc or Vector3.zero
e.RotSpeed=NumberRange.new(-120,120)
e.Rotation=NumberRange.new(0,360)
e.Transparency=o.tr or DEFTR
e.Parent=h
e:Emit(n)
end
local function ring(pos,col,size,t,tr,dir)
local cf=CFrame.new(pos)*CFrame.Angles(0,0,math.pi/2)
if dir then cf=CFrame.lookAt(pos,pos+dir)*CFrame.Angles(0,math.pi/2,0)end
local r=part(Enum.PartType.Cylinder,Vector3.new(0.3,2,2),col,cf,tr or 0.1,t+1)
tw(r,t,{Size=Vector3.new(0.15,size,size),Transparency=1})
end
local function orb(pos,col,size,t,tr)
local s=part(Enum.PartType.Ball,Vector3.new(1,1,1),col,CFrame.new(pos),tr or 0.25,t+1)
tw(s,t,{Size=Vector3.new(size,size,size),Transparency=1})
end
local function glow(pos,col,br,rng,t)
local p=part(Enum.PartType.Ball,Vector3.new(0.5,0.5,0.5),col,CFrame.new(pos),1,t+1)
local l=Instance.new("PointLight")
l.Color,l.Brightness,l.Range=col,br,rng
l.Parent=p
tw(l,t,{Brightness=0,Range=0})
end
local function screen(col,t,str)
local cc=Instance.new("ColorCorrectionEffect")
cc.Brightness,cc.Contrast,cc.TintColor=str,str*0.5,col
cc.Parent=Lit
tw(cc,t,{Brightness=0,Contrast=0,TintColor=WH})
Debris:AddItem(cc,t+0.3)
end
local function beam(a,b,col,th,t)
local d=(b-a).Magnitude
if d<1 then return end
local p=part(Enum.PartType.Block,Vector3.new(th,th,d),col,CFrame.lookAt(a,b)*CFrame.new(0,0,-d/2),0,t+1)
tw(p,t,{Size=Vector3.new(th*0.1,th*0.1,d),Transparency=1})
end
local function zig(a,b,col,th,t)
local d=(b-a).Magnitude
if d<2 then return end
local n=math.clamp(math.floor(d/4),4,14)
local prev=a
for i=1,n do
local nxt=a:Lerp(b,i/n)
if i<n then nxt=nxt+Vector3.new(math.random()-0.5,math.random()-0.5,math.random()-0.5)*3 end
beam(prev,nxt,col,th,t)
prev=nxt
end
end
local function ender(pos,arrive)
local ft=pos-Vector3.new(0,3,0)
local pu,dk=Color3.fromRGB(190,70,255),Color3.fromRGB(40,0,80)
emit(pos,{col=ColorSequence.new(Color3.fromRGB(235,160,255),dk),sp=NumberRange.new(2,9),size=NumberSequence.new(0.5,0),lt=NumberRange.new(0.8,1.5),acc=Vector3.new(0,9,0),drag=1.5},arrive and 70 or 90)
emit(ft,{col=ColorSequence.new(pu,dk),sp=NumberRange.new(1,5),size=NumberSequence.new(0.9,0),lt=NumberRange.new(0.8,1.4),acc=Vector3.new(0,12,0)},40)
local pl=part(Enum.PartType.Block,Vector3.new(2.6,9,2.6),pu,CFrame.new(ft+Vector3.new(0,4.5,0)),0.35,2)
tw(pl,0.55,{Size=Vector3.new(0.1,9,0.1),Transparency=1},Enum.EasingStyle.Quad,Enum.EasingDirection.In)
ring(ft,pu,13,0.6)
ring(ft+Vector3.new(0,0.4,0),dk,8,0.45)
orb(pos,pu,7,0.5,0.4)
glow(pos,pu,5,26,0.6)
end
local function smoke(pos)
emit(pos,{tex=TEXS,col=ColorSequence.new(Color3.fromRGB(240,240,240),Color3.fromRGB(110,110,110)),sp=NumberRange.new(6,16),size=NumberSequence.new({NumberSequenceKeypoint.new(0,3),NumberSequenceKeypoint.new(1,9)}),lt=NumberRange.new(1,1.8),le=0,drag=3,acc=Vector3.new(0,2,0)},32)
emit(pos,{col=ColorSequence.new(WH),sp=NumberRange.new(10,24),size=NumberSequence.new(0.4,0),lt=NumberRange.new(0.3,0.6)},18)
ring(pos-Vector3.new(0,3,0),Color3.fromRGB(225,225,225),12,0.4,0.3)
end
local function portal(pos,dir)
local cy=Color3.fromRGB(80,200,255)
ring(pos,cy,15,0.65,0.1,dir)
ring(pos,WH,9,0.45,0.3,dir)
orb(pos,cy,6,0.4,0.4)
emit(pos,{col=ColorSequence.new(WH,cy),sp=NumberRange.new(10,26),size=NumberSequence.new(0.6,0),lt=NumberRange.new(0.5,0.9)},40)
glow(pos,cy,6,28,0.5)
end
local function minato(a,b)
local gold,white=Color3.fromRGB(255,222,60),Color3.fromRGB(255,250,215)
beam(a,b,gold,2.2,0.45)
beam(a,b,white,0.9,0.32)
zig(a,b,white,0.5,0.35)
for _,p in ipairs({a,b})do
emit(p,{col=ColorSequence.new(white,gold),sp=NumberRange.new(14,38),size=NumberSequence.new(0.7,0),lt=NumberRange.new(0.4,0.8)},40)
ring(p-Vector3.new(0,3,0),gold,15,0.45)
orb(p,gold,8,0.35,0.35)
glow(p,gold,9,34,0.45)
end
screen(Color3.fromRGB(255,238,150),0.3,0.4)
end
local function pillar(pos,col,h,w,t)
local p=part(Enum.PartType.Block,Vector3.new(w,h,w),col,CFrame.new(pos+Vector3.new(0,h/2-3,0)),0.25,t+1)
tw(p,t,{Size=Vector3.new(w*0.08,h*1.25,w*0.08),Transparency=1},Enum.EasingStyle.Quad,Enum.EasingDirection.In)
local c=part(Enum.PartType.Block,Vector3.new(w*0.4,h,w*0.4),WH,CFrame.new(pos+Vector3.new(0,h/2-3,0)),0.1,t+1)
tw(c,t*0.8,{Size=Vector3.new(0.05,h*1.3,0.05),Transparency=1},Enum.EasingStyle.Quad,Enum.EasingDirection.In)
end
local function shock(pos,col)
local fl=pos-Vector3.new(0,3,0)
ring(fl,col,24,0.7,0.15)
task.delay(0.08,function()ring(fl+Vector3.new(0,0.2,0),WH,15,0.5,0.25)end)
task.delay(0.16,function()ring(fl+Vector3.new(0,0.4,0),col,34,0.95,0.5)end)
end
local function ghosts(a,b,col,n)
local root,ch=myRoot()
if not root or not ch then return end
local rcf=root.CFrame
local rot=rcf-rcf.Position
local list={}
for _,d in ipairs(ch:GetDescendants())do
if d:IsA("BasePart") and d.Name~="HumanoidRootPart" and d.Transparency<0.9 then
list[#list+1]=d
if #list>=14 then break end
end
end
for i=0,n-2 do
local pos=a:Lerp(b,i/math.max(n-1,1))
for _,d in ipairs(list)do
local g=part(Enum.PartType.Block,d.Size,col,CFrame.new(pos)*rot*rcf:ToObjectSpace(d.CFrame),0.45,2)
tw(g,0.45+i*0.07,{Transparency=1,Size=d.Size*1.18})
end
end
end
local function fovKick(str)
if U._fovKick then return end
local c=cam()
if not c then return end
U._fovKick=true
local f0=c.FieldOfView
c.FieldOfView=f0+str
tw(c,0.5,{FieldOfView=f0})
task.delay(0.6,function()U._fovKick=nil end)
end
local STC={Enderman=Color3.fromRGB(190,70,255),Minato=Color3.fromRGB(255,222,60),["Ninja Smoke"]=Color3.fromRGB(225,225,230),Portal=Color3.fromRGB(80,200,255),Nova=Color3.fromRGB(255,226,150),Glitch=Color3.fromRGB(255,60,200),Phase=Color3.fromRGB(90,190,255)}
local function common(a,b,st)
local col=STC[st] or WH
pillar(b,col,26,2.4,0.6)
pillar(a,col,16,1.8,0.45)
shock(b,col)
shock(a,col)
emit(b-Vector3.new(0,3,0),{col=ColorSequence.new(WH,col),sp=NumberRange.new(3,9),size=NumberSequence.new(0.35,0),lt=NumberRange.new(0.9,1.7),acc=Vector3.new(0,24,0),spread=Vector2.new(35,35),drag=1},36)
fovKick(10)
end
local function nova(pos,k)
local gold,white=Color3.fromRGB(255,226,150),Color3.fromRGB(255,252,235)
orb(pos,white,10*k,0.45,0.2)
orb(pos,gold,16*k,0.6,0.55)
emit(pos,{col=ColorSequence.new(white,gold),sp=NumberRange.new(14,34),size=NumberSequence.new(0.7,0),lt=NumberRange.new(0.5,1)},60)
for i=1,8 do
local ang=i/8*math.pi*2
beam(pos,pos+Vector3.new(math.cos(ang)*9*k,(i%2==0) and 3 or -1,math.sin(ang)*9*k),white,0.35,0.4)
end
glow(pos,gold,10,38,0.6)
screen(Color3.fromRGB(255,240,200),0.35,0.35)
end
local function glitch(pos)
local c1,c2=Color3.fromRGB(255,60,200),Color3.fromRGB(60,240,255)
for i=1,18 do
local o=Vector3.new((math.random()-0.5)*6,(math.random()-0.5)*7,(math.random()-0.5)*6)
local sz=Vector3.new(math.random(2,8)/10,math.random(2,16)/10,math.random(2,8)/10)
local p=part(Enum.PartType.Block,sz,(i%2==0) and c1 or c2,CFrame.new(pos+o),0.05,1)
tw(p,0.25+math.random()*0.3,{Transparency=1,Position=pos+o+Vector3.new((math.random()-0.5)*5,math.random()*3,(math.random()-0.5)*5)},Enum.EasingStyle.Linear)
end
emit(pos,{col=ColorSequence.new(c1,c2),sp=NumberRange.new(8,22),size=NumberSequence.new(0.4,0),lt=NumberRange.new(0.25,0.5)},34)
screen(c1,0.25,0.25)
end
local function phase(a,b)
local c=Color3.fromRGB(90,190,255)
ghosts(a,b,c,7)
beam(a,b,c,0.8,0.4)
beam(a,b,WH,0.3,0.3)
emit(a,{col=ColorSequence.new(WH,c),sp=NumberRange.new(6,18),size=NumberSequence.new(0.5,0),lt=NumberRange.new(0.4,0.8)},30)
emit(b,{col=ColorSequence.new(WH,c),sp=NumberRange.new(6,18),size=NumberSequence.new(0.5,0),lt=NumberRange.new(0.4,0.8)},30)
glow(b,c,8,30,0.5)
end
function U.tpFx(a,b)
if state.tpFx==false then return end
local st=state.tpStyle
local dir=(b-a)
dir=dir.Magnitude>0.1 and dir.Unit or Vector3.new(0,0,-1)
if st=="Enderman" then
ender(a,false)
ender(b,true)
for i=1,10 do emit(a:Lerp(b,i/11),{col=ColorSequence.new(Color3.fromRGB(210,110,255),Color3.fromRGB(50,0,90)),sp=NumberRange.new(1,4),size=NumberSequence.new(0.5,0),lt=NumberRange.new(0.5,1)},6)end
snd("enderman",SN.ping,1.2,1.9,{0.35,0.6})
snd("enderman",SN.snap,1,0.55)
snd("enderman",SN.bass,0.6,1.4)
task.delay(0.12,function()snd("enderman",SN.ping,1.1,0.5,{0.4,1.7})end)
elseif st=="Minato" then
minato(a,b)
snd("minato",SN.snap,1,1.5)
snd("minato",SN.slash,1,1.6)
snd("minato",SN.boom,0.5,2)
task.delay(0.08,function()snd("minato",SN.ping,1,2,{0.3,0.8})end)
elseif st=="Ninja Smoke" then
smoke(a)
smoke(b)
snd("smoke",SN.boom,0.55,1.9)
snd("smoke",SN.snap,0.9,0.9)
elseif st=="Portal" then
portal(a,dir)
portal(b,dir)
snd("portal",SN.ping,1.1,1.2,{0.5,0.7})
snd("portal",SN.bass,0.6,1.3)
snd("portal",SN.snap,0.7,1.1)
elseif st=="Nova" then
nova(a,0.7)
nova(b,1)
snd("nova",SN.boom,0.6,1.5)
snd("nova",SN.ping,1.1,1.6,{0.5,0.8})
snd("nova",SN.bass,0.5,1.8)
elseif st=="Glitch" then
glitch(a)
glitch(b)
snd("glitch",SN.snap,1,2.2)
snd("glitch",SN.ping,0.9,2.4,{0.25,0.5})
task.delay(0.07,function()snd("glitch",SN.snap,0.8,3)end)
elseif st=="Phase" then
phase(a,b)
snd("phase",SN.ping,1,1.4,{0.6,2})
snd("phase",SN.slash,0.8,1.2)
end
pcall(common,a,b,st)
end
function U.tpFxPreview()
local char=player.Character
local root=char and char:FindFirstChild("HumanoidRootPart")
if not root then return end
local flat=Vector3.new(root.CFrame.LookVector.X,0,root.CFrame.LookVector.Z)
if flat.Magnitude<0.01 then flat=Vector3.new(0,0,-1)end
U.tpFx(root.Position,root.Position+flat.Unit*14)
end
end
	local ctpTool
	local ctpDead=false
	local tpLast=0
local function tpTo(p)
if ctpDead or not state.ctp then return end
if os.clock()-tpLast<0.45 then return end
local root,ch=myRoot()
if not root then return end
local from=root.Position
local to=p+V3(0,3.2,0)
if (to-from).Magnitude<2 then return end
tpLast=os.clock()
ch:PivotTo(CFrame.new(to)*(root.CFrame-root.CFrame.Position))
if U.tpFx then
local ok,e=pcall(U.tpFx,from,to)
if not ok and U.note then pcall(U.note,"Teleport effect error: "..tostring(e))end
end
end
local function rayAt(x,y,vp)
local c=cam()
if not c then return end
local r=vp and c:ViewportPointToRay(x,y)or c:ScreenPointToRay(x,y)
rayP.FilterDescendantsInstances={player.Character,fxFolder}
local h=workspace:Raycast(r.Origin,r.Direction*3000,rayP)
return h and h.Position
end
	local function dropTool()
		if ctpTool then pcall(function() ctpTool:Destroy() end) ctpTool = nil end
		for _, root in ipairs({ player:FindFirstChildOfClass("Backpack"), player.Character }) do
			if root then
				for _, t in ipairs(root:GetChildren()) do
					if t:IsA("Tool") and t:GetAttribute("ctpTool") then pcall(function() t:Destroy() end) end
				end
			end
		end
	end
	local function giveTool()
		dropTool()
		if ctpDead or not (state.ctp and state.ctpMode == 2) then return end
		local bp = player:FindFirstChildOfClass("Backpack") or player:WaitForChild("Backpack", 5)
		if not bp then return end
		local t = Instance.new("Tool")
		t.Name = "Click TP"
		t.RequiresHandle = false
		t.CanBeDropped = false
		t.ToolTip = "Click TP"
		t:SetAttribute("App", true)
		t:SetAttribute("ctpTool", true)
		t.Activated:Connect(function()
if ctpDead or not (state.ctp and state.ctpMode == 2) then dropTool() return end
local loc=UIS:GetMouseLocation()
local hit=rayAt(loc.X,loc.Y,true)
if hit then tpTo(hit)end
end)
		t.Parent = bp
		ctpTool = t
	end
	function U.ctpRefresh()
		if state.ctp and state.ctpMode == 2 and not ctpDead then giveTool() else dropTool() end
	end
	function U.ctpKill() ctpDead = true dropTool() end
	local downAt = {}
	bind(UIS.InputBegan, function(input, gp)
		if gp or not state.ctp or state.ctpMode ~= 1 then return end
		local ut = input.UserInputType
		if ut == Enum.UserInputType.MouseButton1 or ut == Enum.UserInputType.Touch then
			downAt[input] = { os.clock(), input.Position }
		end
	end)
	bind(UIS.InputEnded, function(input)
		local d = downAt[input]
		if not d then return end
		downAt[input] = nil
		if not state.ctp or state.ctpMode ~= 1 then return end
		if os.clock() - d[1] < 0.3 and (input.Position - d[2]).Magnitude < 12 then
			local hit = rayAt(input.Position.X, input.Position.Y)
			if hit then tpTo(hit) end
		end
	end)
	task.spawn(function()
		while alive() and not killed do
			task.wait(1)
			if not (state.ctp and state.ctpMode == 2) or ctpDead then
				if ctpTool then dropTool() end
			elseif true then
				local bp = player:FindFirstChildOfClass("Backpack")
				local ch = player.Character
				if not ctpTool or not ctpTool.Parent or (ctpTool.Parent ~= bp and ctpTool.Parent ~= ch) then giveTool() end
			end
		end
	end)

	bind(player.CharacterAdded, function(char)
		holdUntil = os.clock() + 3.5
		applySpawn(char)
		if state.ctp and state.ctpMode == 2 then task.delay(1, giveTool) end
		if state.fly then task.delay(1.2, function() U.setFly(true) end) end
	end)


	-- ---------- anti fall: no fall damage + rescue from the void ----------
	do
		local afSafe, afAt = nil, 0
		local g = (getgenv and getgenv()) or _G
		bind(RunService.Heartbeat, function()
			if not state.noFall or killed then return end
			local root, ch = myRoot()
			local hum = ch and ch:FindFirstChildOfClass("Humanoid")
			if not root or not hum or hum.Health <= 0 then return end
			local fh = workspace.FallenPartsDestroyHeight
			if fh < -1e6 then fh = -500 end
			local pos, now = root.Position, os.clock()
			if now - afAt > 0.4 and hum.FloorMaterial ~= Enum.Material.Air and pos.Y > fh + 120 then
				afAt = now
				afSafe = root.CFrame
			end
			if pos.Y < fh + 60 and afSafe then
				root.AssemblyLinearVelocity = Vector3.zero
				root.CFrame = afSafe + Vector3.new(0, 4, 0)
			elseif not g.__rvVelHide then
				-- speed is hidden for one frame only, so the fall itself is not slowed
				g.__rvVelHide = true
				local vel = root.AssemblyLinearVelocity
				root.AssemblyLinearVelocity = Vector3.zero
				RunService.RenderStepped:Wait()
				if root.Parent then root.AssemblyLinearVelocity = vel end
				g.__rvVelHide = false
			end
		end)
	end

	-- ---------- movement: fly, noclip, speed/jump, inf jump, ESP ----------
	local flyConn, flyBV, flyBG, ncConn, jumpConn
	local FLY_MODES = { "Classic", "Smooth", "CFrame", "Superman", "Hover", "Glide", "Rocket", "Ghost" }
	U.FLY_MODES = FLY_MODES
	local flyNc
	local function flyStop()
		if flyConn then flyConn:Disconnect() flyConn = nil end
		if flyNc then flyNc:Disconnect() flyNc = nil end
		if flyBV then flyBV:Destroy() flyBV = nil end
		if flyBG then flyBG:Destroy() flyBG = nil end
		local _, ch = myRoot()
		local h = ch and ch:FindFirstChildOfClass("Humanoid")
		if h then pcall(function() h.PlatformStand = false end) end
	end
	-- Classic: instant velocity. Smooth: eased. CFrame: moves the root directly (no body movers).
	-- Superman: lies flat along the path. Hover: yaw only, drifts. Glide: always moving, slow sink.
	-- Rocket: hover + Space/Jump = dash. Ghost: smooth + passes through walls.
	local FLY_K = { Smooth = 7, Superman = 6, Hover = 2.6, Glide = 1.6, Rocket = 3, Ghost = 8 }
	function U.setFly(on)
		state.fly = on
		flyStop()
		if not on or killed then return end
		local root, ch = myRoot()
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		if not root or not hum then return end
		local mode = FLY_MODES[state.flyMode or 1] or "Classic"
		local cfm = mode == "CFrame"
		local k = FLY_K[mode]
		if not cfm then
			flyBV = Instance.new("BodyVelocity")
			flyBV.MaxForce = V3(1e9, 1e9, 1e9)
			flyBV.Velocity = ZERO
			flyBV.Parent = root
			flyBG = Instance.new("BodyGyro")
			flyBG.MaxTorque = V3(1e9, 1e9, 1e9)
			flyBG.P = (mode == "Superman" or mode == "Glide") and 2e4 or 9e4
			flyBG.Parent = root
		end
		hum.PlatformStand = true
		if mode == "Ghost" then
			flyNc = RunService.Stepped:Connect(function()
				local c2 = player.Character
				if not c2 then return end
				for _, d in ipairs(c2:GetDescendants()) do
					if d:IsA("BasePart") and d.CanCollide then d.CanCollide = false end
				end
			end)
		end
		local cur, boost, lastUp = ZERO, 0, false
		flyConn = RunService.RenderStepped:Connect(function(dt)
			local c = cam()
			local r, ch2 = myRoot()
			local h = ch2 and ch2:FindFirstChildOfClass("Humanoid")
			if not c or not r or not h or (not cfm and not flyBV) then return end
			local lv, rv = c.CFrame.LookVector, c.CFrame.RightVector
			local fh, rh = V3(lv.X, 0, lv.Z), V3(rv.X, 0, rv.Z)
			fh = fh.Magnitude > 0.01 and fh.Unit or ZERO
			rh = rh.Magnitude > 0.01 and rh.Unit or ZERO
			local md = h.MoveDirection
			local f = md.Magnitude > 0.05 and md:Dot(fh) or 0
			local sd = md.Magnitude > 0.05 and md:Dot(rh) or 0
			local upK = UIS:IsKeyDown(Enum.KeyCode.Space) or h.Jump
			local dnK = UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.Q)
			local vert = (upK and 1 or 0) - (dnK and 1 or 0)
			local want
			if mode == "Hover" then
				want = fh * f + rh * sd + UP * vert
			elseif mode == "Rocket" then
				if upK and not lastUp then boost = 3.2 end
				lastUp = upK
				boost = math.max(0, boost - dt * 2.6)
				want = fh * f + rh * sd + (dnK and -UP or ZERO) + lv * boost
			elseif mode == "Glide" then
				want = lv * math.max(f, 0.35) + rh * sd * 0.6 + UP * (vert - (upK and 0 or 0.12))
			else
				want = lv * f + rv * sd + UP * vert
			end
			local target = want * state.flySpeed
			if k then cur = cur:Lerp(target, 1 - math.exp(-k * dt)) else cur = target end
			if cfm then
				local np = r.Position + cur * dt
				r.CFrame = CFrame.lookAt(np, np + (fh.Magnitude > 0 and fh or V3(0, 0, -1)))
				r.AssemblyLinearVelocity = ZERO
				return
			end
			flyBV.Velocity = cur
			local yaw = CFrame.lookAt(ZERO, fh.Magnitude > 0 and fh or V3(0, 0, -1))
			if mode == "Superman" and cur.Magnitude > 6 then
				flyBG.CFrame = CFrame.lookAt(ZERO, cur.Unit) * CFrame.Angles(-math.pi / 2, 0, 0)
			elseif mode == "Glide" then
				flyBG.CFrame = yaw * CFrame.Angles(cur.Magnitude > 4 and -0.9 or 0, 0, 0)
			elseif mode == "Hover" or mode == "Rocket" then
				flyBG.CFrame = yaw * CFrame.Angles(boost > 0.3 and -0.6 or 0, 0, 0)
			else
				flyBG.CFrame = c.CFrame
			end
		end)
	end
	local ncParts, ncChanged, ncChar, ncAdded = {}, {}, nil, nil
	local function ncStep()
		local ch = player.Character
		if not ch then return end
		if ncChar ~= ch then
			if ncAdded then ncAdded:Disconnect() end
			ncChar, ncParts, ncChanged = ch, {}, {}
			for _, p in ipairs(ch:GetDescendants()) do
				if p:IsA("BasePart") then table.insert(ncParts, p) end
			end
			ncAdded = ch.DescendantAdded:Connect(function(p)
				if p:IsA("BasePart") then table.insert(ncParts, p) end
			end)
		end
		for _, p in ipairs(ncParts) do
			if p.CanCollide then
				p.CanCollide = false
				ncChanged[p] = true
			end
		end
	end
	local ncSolid = { HumanoidRootPart = true, Torso = true, UpperTorso = true, LowerTorso = true, Head = true }
	function U.setNoclip(on)
		state.noclip = on
		if ncConn then ncConn:Disconnect() ncConn = nil end
		if ncAdded then ncAdded:Disconnect() ncAdded = nil end
		-- only the parts that normally collide get it back
		for p in pairs(ncChanged) do
			if p.Parent and ncSolid[p.Name] then p.CanCollide = true end
		end
		ncParts, ncChanged, ncChar = {}, {}, nil
		if on and not killed then ncConn = RunService.Stepped:Connect(ncStep) end
	end
	function U.setInfJump(on)
		state.infJump = on
		if jumpConn then jumpConn:Disconnect() jumpConn = nil end
		if on and not killed then
			jumpConn = UIS.JumpRequest:Connect(function()
				local _, ch = myRoot()
				local h = ch and ch:FindFirstChildOfClass("Humanoid")
				if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
			end)
		end
	end
	-- ---------- 3rd person (force third-person camera even if the game is first person) ----------
	function U.isFirstPerson()
		if player.CameraMode == Enum.CameraMode.LockFirstPerson then return true end
		if player.CameraMaxZoomDistance <= 1.5 then return true end
		local c, ch = workspace.CurrentCamera, player.Character
		local h = ch and ch:FindFirstChild("Head")
		return (c and h and (c.CFrame.Position - h.Position).Magnitude < 1.3) and true or false
	end
	-- 3rd person = ALLOWED to zoom out (third) and still allowed to zoom in (first). Does not force either one.
	function U.setThirdPerson(on, force)
		state.thirdPerson = on and true or false
		U.tpForce = (on and force) and true or false
		U.tpPin = nil
		pcall(function() RunService:UnbindFromRenderStep("rv_tp_pre") end)
		pcall(function() RunService:UnbindFromRenderStep("rv_tp_post") end)
		for _, c in ipairs(U.tpConns or {}) do c:Disconnect() end
		U.tpConns = {}
		if on and not killed then
			U.tpOrig = U.tpOrig or { max = player.CameraMaxZoomDistance, min = player.CameraMinZoomDistance, mode = player.CameraMode }
			local function dist()
				local c, ch = workspace.CurrentCamera, player.Character
				local head = ch and ch:FindFirstChild("Head")
				return c and head and (c.CFrame.Position - head.Position).Magnitude
			end
			local busy = false
			local function enforce()
				if busy then return end
				busy = true
				pcall(function()
					if player.CameraMode ~= Enum.CameraMode.Classic then player.CameraMode = Enum.CameraMode.Classic end
					if not U.tpPin and player.CameraMaxZoomDistance < 40 then player.CameraMaxZoomDistance = 128 end
					if U.tpForce then
						if not U.tpPin and player.CameraMinZoomDistance ~= 4 then player.CameraMinZoomDistance = 4 end
					elseif player.CameraMinZoomDistance > 0.5 then
						player.CameraMinZoomDistance = 0.5
					end
					local cam, d = workspace.CurrentCamera, dist()
					if cam and d and d < 2 and cam.CameraType == Enum.CameraType.Scriptable then cam.CameraType = Enum.CameraType.Custom end
				end)
				busy = false
			end
			-- put the camera back at the saved distance: pin min = max for a moment, then free it again
			local function restoreZoom()
				if not U.tpForce then return end
				local d = math.clamp(tonumber(state.tpDist) or 12, 4, 128)
				U.tpPin = true
				pcall(function()
					player.CameraMaxZoomDistance = math.max(d, player.CameraMaxZoomDistance)
					player.CameraMinZoomDistance = d
					player.CameraMaxZoomDistance = d
				end)
				task.delay(0.25, function()
					U.tpPin = nil
					if U.tpForce then
						pcall(function() player.CameraMaxZoomDistance = 128 player.CameraMinZoomDistance = 4 end)
					end
				end)
			end
			enforce()
			if U.tpForce then
				local zoomedAt, lastSet = 0, nil
				U.tpConns[#U.tpConns + 1] = UserInputService.InputChanged:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseWheel then zoomedAt = os.clock() end
				end)
				U.tpConns[#U.tpConns + 1] = UserInputService.TouchPinch:Connect(function() zoomedAt = os.clock() end)
				U.tpConns[#U.tpConns + 1] = UserInputService.InputBegan:Connect(function(input)
					if input.KeyCode == Enum.KeyCode.I or input.KeyCode == Enum.KeyCode.O then zoomedAt = os.clock() end
				end)
				U.tpConns[#U.tpConns + 1] = RunService.Heartbeat:Connect(function()
					-- only save after a real zoom gesture, so walls pushing the camera in are not saved
					if U.tpPin or os.clock() - zoomedAt > 0.8 then return end
					local cam = workspace.CurrentCamera
					if not cam then return end
					local d = math.floor((cam.CFrame.Position - cam.Focus.Position).Magnitude * 10 + 0.5) / 10
					if d >= 4 and d <= 128 and d ~= lastSet then
						lastSet, state.tpDist = d, d
						saveSoon()
					end
				end)
				U.tpConns[#U.tpConns + 1] = player.CharacterAdded:Connect(function() task.delay(1, restoreZoom) end)
				restoreZoom()
			end
			for _, prop in ipairs({ "CameraMode", "CameraMaxZoomDistance", "CameraMinZoomDistance" }) do
				U.tpConns[#U.tpConns + 1] = player:GetPropertyChangedSignal(prop):Connect(enforce)
			end
			RunService:BindToRenderStep("rv_tp_pre", Enum.RenderPriority.Camera.Value - 1, enforce)
			RunService:BindToRenderStep("rv_tp_post", Enum.RenderPriority.Camera.Value + 2, function()
				local d, ch = dist(), player.Character
				if d and d > 2 and ch then
					for _, p in ipairs(ch:GetChildren()) do
						if p:IsA("BasePart") and p.LocalTransparencyModifier > 0 then p.LocalTransparencyModifier = 0 end
					end
				end
			end)
		elseif U.tpOrig then
			pcall(function()
				player.CameraMaxZoomDistance = U.tpOrig.max
				player.CameraMinZoomDistance = U.tpOrig.min
				player.CameraMode = U.tpOrig.mode
			end)
			U.tpOrig = nil
		end
	end
	-- deteksi game first person -> tawarkan 3rd person (Terima / Tolak)
	task.spawn(function()
		task.wait(6)
		local hits = 0
		for _ = 1, 10 do
			if not alive() or killed or state.thirdPerson or state.fpAsk == false then return end
			if U.isFirstPerson() then hits += 1 else hits = 0 end
			if hits >= 2 then break end
			task.wait(2)
		end
		if hits < 2 or state.thirdPerson or state.fpAsk == false then return end
		U.toast("Game First Person", "This game is first person. Enable 3rd person (free zoom, first person still possible)?", "ask", {
			{ label = "Yes, enable", primary = true, fn = function() U.setThirdPerson(true) state.thirdPerson = true saveSoon() if U.syncAll then U.syncAll() end end },
			{ label = "No", fn = function() state.fpAsk = false saveSoon() end },
		})
	end)
	task.spawn(function()
		while alive() and not killed do
			task.wait(0.25)
			if state.moveOn then
				local _, ch = myRoot()
				local h = ch and ch:FindFirstChildOfClass("Humanoid")
				if h then
					pcall(function()
						h.WalkSpeed = state.walk
						h.UseJumpPower = true
						h.JumpPower = state.jump
					end)
				end
			end
		end
	end)
	-- ESP
	local espObj = {}
	local function espClear()
		for _, o in pairs(espObj) do
			pcall(function() o.hl:Destroy() end)
			pcall(function() o.bb:Destroy() end)
		end
		table.clear(espObj)
	end
	local espOn = false
	function U.setEsp(on)
		state.esp = on
		if not on then espOn = false espClear() return end
		if espOn then return end
		espOn = true
		task.spawn(function()
			while alive() and not killed and state.esp do
				local mine = myRoot()
				for _, pl in ipairs(Players:GetPlayers()) do
					local okp = pcall(function()
					local ch = pl ~= player and pl.Character
					local head = ch and (ch:FindFirstChild("Head") or ch:FindFirstChild("HumanoidRootPart") or ch.PrimaryPart)
					local o = espObj[pl]
					local mate = pl.Team ~= nil and pl.Team == player.Team
					if mate and state.espTeam == false then head = nil end
					if ch and head then
						if not o or not o.hl.Parent or not o.bb.Parent or o.ch ~= ch or o.bb.Parent ~= head or o.hl.Parent ~= ch or not o.bb:FindFirstChild("L") then
							if o then pcall(function() o.hl:Destroy() o.bb:Destroy() end) end
							local hl = tagged("Highlight")
							hl.FillColor, hl.OutlineColor = C3(255, 60, 60), WHITE
							hl.Name = "H"
							hl.FillTransparency, hl.OutlineTransparency = 0.65, 0
							hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
							hl.Parent = ch
							local bb = tagged("BillboardGui")
							bb.Size = UDim2.fromOffset(200, 28)
							bb.AlwaysOnTop = true
							bb.StudsOffset = V3(0, 2.8, 0)
							bb.Adornee = head
							bb.MaxDistance = 1e9
							local tl = Instance.new("TextLabel")
							tl.Name = "L"
							tl.Size = UDim2.new(1, 0, 0, 28)
							tl.BackgroundTransparency = 1
							tl.Font = Enum.Font.GothamBold
							tl.TextSize = 13
							tl.TextColor3 = WHITE
							tl.TextStrokeTransparency = 0.3
							tl.RichText = true
							tl.Parent = bb
							bb.Parent = head
							o = { hl = hl, bb = bb, ch = ch }
							local ic = Instance.new("ImageLabel")
							ic.Name = "I"
							ic.BackgroundTransparency, ic.BorderSizePixel, ic.Size, ic.Visible = 1, 0, UDim2.fromScale(1, 1), false
							ic.Image = "rbxthumb://type=AvatarHeadShot&id=" .. pl.UserId .. "&w=150&h=150"
							ic.Parent = bb
							espObj[pl] = o
						end
						-- profile icon mode: avatar headshot above the head WITHOUT outline/highlight; name, distance & HP still shown below the icon
						o.bb.L.Visible, o.bb.I.Visible = true, state.espIcon and true or false
						o.bb.StudsOffset = V3(0, state.espIcon and 3.4 or 2.8, 0)
						-- ESP color: custom (state.espCol) or team color
						local ecol
						if state.espCustom then
							local h6 = tostring(state.espCol or "FF5050")
							local okc, cc = pcall(function() return Color3.fromHex("#" .. h6) end)
							ecol = okc and cc or C3(255, 80, 80)
						else
							ecol = C3(255, 60, 60)
						end
						if mate and state.espTeamCol ~= false then ecol = C3(60, 140, 255) end
						if o.hl then o.hl.FillColor = ecol end
						local function hx(c) return string.format("%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5)) end
						local txtCol = (state.espCustom or (mate and state.espTeamCol ~= false)) and hx(ecol) or "FFFFFF"
						local parts = {}
						if state.espName ~= false then parts[#parts + 1] = '<font color="#' .. txtCol .. '">' .. pl.DisplayName:gsub("[<>&]", "") .. "</font>" end
						local d = mine and (mine.Position - head.Position).Magnitude or 0
						if state.espDist ~= false then parts[#parts + 1] = '<font color="#' .. txtCol .. '">' .. math.floor(d) .. "m</font>" end
						local hum = ch:FindFirstChildOfClass("Humanoid")
						local hp, maxHp = 0, 100
						if hum then
							hp = math.max(0, math.floor(hum.Health + 0.5))
							maxHp = math.max(1, math.floor(hum.MaxHealth + 0.5))
						end
						if state.espHp ~= false then
							-- n/n berwarna: hijau penuh -> kuning -> oranye -> merah sekarat
							local r = math.clamp(hp / maxHp, 0, 1)
							local hc
							if r > 0.75 then hc = "58E27C" elseif r > 0.5 then hc = "B8E04A" elseif r > 0.25 then hc = "FFB43C" else hc = "FF4B4B" end
							parts[#parts + 1] = '<font color="#' .. hc .. '">' .. hp .. "/" .. maxHp .. "</font>"
						end
						o.bb.L.Text = (#parts > 0) and table.concat(parts, "  \u{B7}  ") or "\u{B7}"
						if state.espIcon then
							o.bb.Size = UDim2.fromOffset(200, 74)
							o.bb.I.Size, o.bb.I.Position, o.bb.I.AnchorPoint = UDim2.fromOffset(44, 44), UDim2.new(0.5, 0, 0, 0), Vector2.new(0.5, 0)
							o.bb.L.Position, o.bb.L.Size = UDim2.fromOffset(0, 46), UDim2.new(1, 0, 0, 28)
						else
							o.bb.Size = UDim2.fromOffset(200, 28)
							o.bb.L.Position, o.bb.L.Size = UDim2.new(), UDim2.new(1, 0, 0, 28)
						end
						-- highlight & profile icon are independent: can have both, either one, or neither
						if o.hl then o.hl.Enabled = state.espHl ~= false end
						o.bb.Enabled = true
					elseif o then
						pcall(function() o.hl:Destroy() o.bb:Destroy() end)
						espObj[pl] = nil
					end
					end)
					if not okp then
						-- one broken player must never stop ESP for everyone: drop this entry, it is rebuilt next tick
						local o2 = espObj[pl]
						if o2 then pcall(function() o2.hl:Destroy() o2.bb:Destroy() end) espObj[pl] = nil end
					end
				end
				for pl2, o2 in pairs(espObj) do
					if not pl2.Parent then pcall(function() o2.hl:Destroy() o2.bb:Destroy() end) espObj[pl2] = nil end
				end
				task.wait(0.25)
			end
			espClear()
			espOn = false
		end)
	end

	-- ---------- toast tengah layar ----------
	-- ===== NOTIFICATIONS: use Roblox's built-in notification badge (SetCore SendNotification), only a FEW =====
	-- LANGUAGE RULE: all text shown to the player (title, body, button) MUST go through U.loc() / U.note() / U.toast()
	-- or a label from mk(); write in English, it will be automatically translated to the user's language (see looksEN above).
	function U.loc(s)
		s = tostring(s or "")
		if curLang ~= 1 and state.autoTr ~= false and looksEN(s) then TR.K[s] = true end
		return T(s)
	end
	-- names typed in ;mutenotif are matched inside the notification title
	function __rvT1_1.muted(which, title)
		local t = state[which]
		if type(t) ~= "table" then return false end
		if t.all then return true end
		title = tostring(title or ""):lower()
		for name in pairs(t) do
			if title:find(name, 1, true) then return true end
		end
		return false
	end
	function __rvT1_1.noted(title)
		title = tostring(title or ""):lower()
		if title == "" or title == "notifications" then return end
		local seen = __rvT1_1.seenNotes or {}
		__rvT1_1.seenNotes = seen
		local at = table.find(seen, title)
		if at then table.remove(seen, at) end
		table.insert(seen, 1, title)
		if #seen > 12 then table.remove(seen) end
	end
	function U.quiet() end -- notifications that are intentionally turned off (too frequent); do not add new notifications unless important
	local lastNoteAt, lastNoteTxt = 0, ""
	-- normal users see a plain message, the detail is sent to the creator
	local sentErr, sentN = {}, 0
	function U.friendly(text)
		text = tostring(text or "")
		if CONFIG.CREATORS[player.UserId] and not state.viewAsUser then return text end
		if text:sub(1, 1) == "@" then return text end
		local low = text:lower()
		if not (low:find("fail", 1, true) or low:find("error", 1, true) or low:find("http %d") or low:find(":%d+:") or low:find("attempt to", 1, true) or low:find("traceback", 1, true)) then return text end
		if sentN < 20 and os.clock() - (sentErr[text] or -999) > 300 and not CONFIG.CREATORS[player.UserId] then
			sentErr[text], sentN = os.clock(), sentN + 1
			task.spawn(function() if U.errReport then pcall(U.errReport, text) end end)
		end
		return "Something went wrong. Please try again."
	end
	-- buttons (optional, max 2): { {label=, fn=}, {label=, fn=} } -> badge with buttons
	function U.toast(title, text, kind, buttons)
		if not alive() then return end
		text = U.friendly(text)
		text = U.icoStrip(tostring(text or ""))
		title = title and U.icoStrip(title)
		if (not title or title == "RenVersal") and U.noteTitle then title = U.noteTitle(text) end
		local now = os.clock()
		if not buttons then
			if text == lastNoteTxt and now - lastNoteAt < 6 then return end -- do not spam the same notification
			if now - lastNoteAt < 1.5 then return end -- max 1 notification per 1.5 seconds
		end
		__rvT1_1.noted(title or "RenVersal")
		if __rvT1_1.muted("muteNotif", title or "RenVersal") then return end
		lastNoteAt, lastNoteTxt = now, text
		U.notifSound(nil, title or "RenVersal")
		pcall(function()
			local t = { Title = U.loc(title or "RenVersal"):sub(1, 40), Text = U.loc(text):sub(1, 200), Duration = buttons and 25 or 6 }
			if buttons and buttons[1] then
				t.rvButtons = {}
				for k = 1, math.min(2, #buttons) do t.rvButtons[k] = { label = U.loc(buttons[k].label), fn = buttons[k].fn } end
			end
			__rvT1_1.coreNotify(t)
		end)
	end

	-- ---------- highlight the selected player ----------
	local hlSel, hlObj, hlRun = {}, {}, false
	local HLC = { C3(255, 80, 80), C3(80, 200, 255), C3(255, 220, 80), C3(120, 255, 140), C3(255, 100, 220), C3(180, 130, 255) }
	local function hlClearOne(pl)
		local o = hlObj[pl]
		if o then pcall(function() o.hl:Destroy() o.bb:Destroy() end) hlObj[pl] = nil end
	end
	function U.hlIs(pl) return hlSel[pl] == true end
	function U.hlSet(pl, on)
		hlSel[pl] = on or nil
		if not on then hlClearOne(pl) return end
		if hlRun then return end
		hlRun = true
		task.spawn(function()
			while alive() and not killed and next(hlSel) do
				local mine = myRoot()
				for pl in pairs(hlSel) do
					if not pl.Parent then
						hlSel[pl] = nil
						hlClearOne(pl)
					else
						local ch = pl.Character
						local head = ch and ch:FindFirstChild("Head")
						local o = hlObj[pl]
						if head then
							if not o or not o.hl.Parent or o.ch ~= ch then
								hlClearOne(pl)
								local col = HLC[pl.UserId % #HLC + 1]
								local hl = tagged("Highlight")
								hl.FillColor, hl.OutlineColor, hl.FillTransparency, hl.OutlineTransparency = col, WHITE, 0.35, 0
								hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
								hl.Parent = ch
								local bb = tagged("BillboardGui")
								bb.Size = UDim2.fromOffset(180, 32)
								bb.AlwaysOnTop = true
								bb.StudsOffset = V3(0, 3, 0)
								bb.Adornee = head
								bb.MaxDistance = 1e9
								local tl = Instance.new("TextLabel")
								tl.Name = "L"
								tl.Size, tl.BackgroundTransparency, tl.Font, tl.TextSize, tl.TextColor3 = UDim2.fromScale(1, 1), 1, Enum.Font.GothamBlack, 14, col
								tl.TextStrokeTransparency = 0.2
								tl.Parent = bb
								bb.Parent = head
								o = { hl = hl, bb = bb, ch = ch }
								hlObj[pl] = o
							end
							local d = mine and (mine.Position - head.Position).Magnitude or 0
							o.bb.L.Text = pl.DisplayName .. "  [" .. math.floor(d) .. "m]"
							o.bb.Enabled = true
						elseif o then
							hlClearOne(pl)
						end
					end
				end
				task.wait(0.25)
			end
			for pl in pairs(hlObj) do hlClearOne(pl) end
			hlRun = false
		end)
	end
	function U.hlAll(on)
		for _, pl in ipairs(Players:GetPlayers()) do
			if pl ~= player then U.hlSet(pl, on) end
		end
	end

	-- join an online player (can be a different game)
	function U.note(text, kind)
		text = tostring(text)
		if not kind then
			local low = text:lower()
			if low:find("failed", 1, true) or low:find("error", 1, true) or low:find("unrecognized", 1, true) or low:find("not yet", 1, true) then kind = "warn"
			elseif low:find("success", 1, true) or low:find("saved", 1, true) or low:find("loaded", 1, true) or low:find("turned off", 1, true) then kind = "ok" end
		end
		U.toast("RenVersal", text:sub(1, 200), kind or "info")
	end
	function U.join(placeId, jobId, cb)
		cb = cb or function() end
		placeId = tonumber(placeId)
		if not placeId or type(jobId) ~= "string" or jobId == "" then cb(false, "incomplete server data (old user / not updated)") return end
		local qld = U.selfLoader(placeId)
		if queue_on_teleport and qld then pcall(queue_on_teleport, qld) end -- the script also runs in the destination game (also a different game)
		local TS = game:GetService("TeleportService")
		local link = "roblox://experiences/start?placeId=" .. placeId .. "&gameInstanceId=" .. jobId
		local function fallback(why)
			local okc = pcall(function() if setclipboard then setclipboard(link) elseif toclipboard then toclipboard(link) else error("x") end end)
			cb(false, tostring(why) .. (okc and "  |  join link copied to clipboard (paste in browser)" or ""))
		end
		-- server status (full / closed) so the reason for failure is clear
		local req = httpReq()
		local full = false
		if req then
			local ok, r = pcall(req, {
				Url = "https://gamejoin.roblox.com/v1/join-game-instance", Method = "POST",
				Headers = { ["Content-Type"] = "application/json", ["User-Agent"] = "Roblox/WinInet", ["Referer"] = "https://www.roblox.com/games/" .. placeId },
				Body = HttpService:JSONEncode({ placeId = placeId, isTeleport = true, gameId = jobId, gameJoinAttemptId = HttpService:GenerateGUID(false) }),
			})
			local d = ok and type(r) == "table" and type(r.Body) == "string" and jdecode(r.Body)
			if type(d) == "table" and d.status then
				if d.status == 6 then full = true
				elseif d.status == 12 or d.status == 11 then cb(false, "can't join: " .. tostring(d.message or "dilarang / game privat")) return
				elseif d.status == 5 or d.status == 4 then cb(false, "server closed / doesn't exist") return end
			end
		end
		if full then if CONFIG.CREATORS[player.UserId] then U.note("Server full — trying anyway, there may be a slot") end end
		local tries, done = 0, false
		local function attempt()
			tries = tries + 1
			local conn
			conn = TS.TeleportInitFailed:Connect(function(pl, res, msg)
				if pl ~= player or done then return end
				conn:Disconnect()
				local r = tostring(res)
				if tries < 4 and (r:find("Flooded") or r:find("IsTeleporting") or r:find("Failure") or r:find("GameFull")) then
					if CONFIG.CREATORS[player.UserId] then U.note("Teleport failed (" .. r .. "), trying again…") end
					task.delay(3, attempt)
				else
					done = true
					fallback(r .. ": " .. tostring(msg))
				end
			end)
			task.delay(25, function() if conn.Connected then conn:Disconnect() end end)
			local ok, err = pcall(function() TS:TeleportToPlaceInstance(placeId, jobId, player) end)
			if not ok then
				conn:Disconnect()
				if not done then done = true fallback(err) end
			elseif tries == 1 then
				cb(true)
				local job0 = game.JobId
				task.delay(14, function()
					if done or not alive() or game.JobId ~= job0 then return end
					pcall(function() if setclipboard then setclipboard(link) end end)
					U.note("The teleport did not start. Your executor may have disabled game teleports (some only allow the same place id). That is the executor's limit, not RenVersal. The join link was copied, paste it in your browser.")
				end)
			end
		end
		attempt()
	end
	U.tps = { side = 1, deg = "" }
	U.TPN = { "Front", "Behind", "Left", "Right", "Degrees" }
	function U.tpAngle()
		local s = U.tps.side
		if s <= 4 then return ({ 0, 180, 270, 90 })[s] end
		return math.clamp(tonumber(U.tps.deg) or 0, 0, 360)
	end
	-- deg: 0 = front, 90 = right, 180 = back, 270 = left (clockwise, seen from above, relative to the target's facing direction)
	function U.tpTo(uid, deg, dist)
		local pl = Players:GetPlayerByUserId(tonumber(uid))
		local tr = pl and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
		local mine = myRoot()
		if not (tr and mine) then return false end
		deg = math.clamp(tonumber(deg) or 0, 0, 360)
		local pos = (tr.CFrame * CFrame.Angles(0, -math.rad(deg), 0) * CFrame.new(0, 0, -(dist or 5))).Position
		mine.CFrame = CFrame.lookAt(pos, Vector3.new(tr.Position.X, pos.Y, tr.Position.Z))
		return true
	end
	local specOn
	function U.spectate(uid)
		local cam = workspace.CurrentCamera
		if uid == nil then
			specOn = nil
			local _, ch = myRoot()
			local h = ch and ch:FindFirstChildOfClass("Humanoid")
			if cam and h then cam.CameraSubject = h end
			return true
		end
		local pl = Players:GetPlayerByUserId(tonumber(uid))
		local h = pl and pl.Character and pl.Character:FindFirstChildOfClass("Humanoid")
		if not (cam and h) then return false end
		cam.CameraSubject = h
		specOn = uid
		return true
	end
	function U.isSpec(uid) return specOn == uid end
	function U.joinGame(placeId)
		pcall(function() game:GetService("TeleportService"):Teleport(tonumber(placeId), player) end)
	end

	-- ---------- presence (who is using the script) + creator broadcast ----------
	local PURL = CONFIG.PRESENCE_URL
	local function purl(method, path, body)
		if U.offline then return nil end
		local req = httpReq()
		if not PURL or not req then return nil end
		local base = __rvT1_1.dbBase(path, PURL)
		local url = base .. "/" .. path .. ".json"
		if base == PURL then url = U.fbSign(url) end
		local ok, r = pcall(req, { Url = url, Method = method, Headers = { ["Content-Type"] = "application/json" }, Body = body and HttpService:JSONEncode(body) or nil })
		if ok and type(r) == "table" and type(r.Body) == "string" then
			__rvT1_1.dbSeen(base, PURL, tonumber(r.StatusCode or r.status_code), r.Body)
			if r.Body == "null" then return {} end
			return jdecode(r.Body)
		end
	end
	local execName, myCC = nil, nil
	for _, get in ipairs({ identifyexecutor or false, getexecutorname or false }) do
		if get and not execName then
			pcall(function()
				local a, b = get()
				if type(a) == "string" and a ~= "" then execName = (a .. ((b and tostring(b) ~= "") and (" " .. tostring(b)) or "")):sub(1, 32) end
			end)
		end
	end
	execName = execName or "Unknown executor"
	task.spawn(function()
		for i = 1, 6 do
			local ok, cc = pcall(function() return game:GetService("LocalizationService"):GetCountryRegionForPlayerAsync(player) end)
			if ok and type(cc) == "string" and cc ~= "" then myCC = cc break end
			task.wait(5 * i)
		end
	end)
	local CC = { AE = "UAE", AR = "Argentina", AU = "Australia", BD = "Bangladesh", BR = "Brazil", CA = "Canada", CL = "Chile", CN = "China", CO = "Colombia", DE = "Germany", DZ = "Algeria", EG = "Egypt", ES = "Spain", FR = "France", GB = "United Kingdom", ID = "Indonesia", IN = "India", IQ = "Iraq", IT = "Italy", JP = "Japan", KH = "Cambodia", KR = "South Korea", MA = "Morocco", MM = "Myanmar", MX = "Mexico", MY = "Malaysia", NL = "Netherlands", PE = "Peru", PH = "Philippines", PK = "Pakistan", PL = "Poland", PT = "Portugal", RO = "Romania", RU = "Russia", SA = "Saudi Arabia", SG = "Singapore", TH = "Thailand", TL = "Timor-Leste", TR = "Turkey", TW = "Taiwan", UA = "Ukraine", US = "United States", VE = "Venezuela", VN = "Vietnam" }
	function U.comma(n)
		local t = tostring(n)
		local head, tail = t:match("^(-?%d+)(.*)$")
		if not head then return t end
		return (head:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^(-?),", "%1")) .. tail
	end
	function U.countryName(cc) return cc and (CC[cc] or tostring(cc)) or "Country hidden" end
	local names = {}
	function U.placeName(pid)
		pid = tonumber(pid)
		if not pid then return nil end
		if names[pid] then return names[pid] end
		local ok, n = pcall(function() return game:GetService("MarketplaceService"):GetProductInfo(pid).Name end)
		if ok and type(n) == "string" and n ~= "" then names[pid] = n return n end
	end
	-- "Game name (place id)", also for players whose own lookup failed
	function U.placeLabel(g, pid)
		local name = type(g) == "string" and not g:match("^%d+$") and g or U.placeName(pid)
		if not pid then return name or g end
		return (name or "Unknown game") .. " (" .. tostring(pid) .. ")"
	end
	local placeName = tostring(PLACE)
	task.spawn(function()
		for try = 1, 8 do
			local n = U.placeName(PLACE)
			if n then placeName = n return end
			task.wait(try * 3)
		end
	end)
	local function nowMs() return os.time() * 1000 end
	function U.serverNow() return os.time() * 1000 + (U.clockOff or 0) end
	if PURL then
		task.spawn(function()
			while alive() and not killed do
				local back = purl("PUT", "presence/" .. player.UserId, { n = player.Name, d = player.DisplayName, g = placeName, p = PLACE, j = game.JobId, tg = (state.tagMine == false) and 0 or 1, x = (function() local ok, t = pcall(function() return U.myTag() end) return (ok and t and t ~= "Free") and 1 or 0 end)(), v = "v28", t = { [".sv"] = "timestamp" }, ex = execName, cc = (state.showCC ~= false) and myCC or nil, rv = tostring(CONFIG.VERSION), hc = (state.showCC == false) and 1 or nil, k = tonumber(state.kills) or 0, e = state.selected, a = U.ccat and U.ccat.auraStyle or nil, c = U.ccatShare and U.ccatShare() or nil })
				if type(back) == "table" and type(back.t) == "number" then U.clockOff = back.t - nowMs() end
				task.wait(8)
			end
		end)
		task.spawn(function()
			while alive() and not killed do
				task.wait(2)
				pcall(function()
					local sm = purl("GET", "summon/" .. player.UserId)
					if type(sm) == "table" and type(sm.id) == "number" and sm.id > (U.lastSum or 0) then
						U.lastSum = sm.id
						purl("DELETE", "summon/" .. player.UserId)
						if CONFIG.CREATORS[player.UserId] or nowMs() - sm.id > 120000 then return end
						task.spawn(function() if U.doBring then U.doBring(sm) end end)
					end
				end)
				if U.pollTroll then pcall(U.pollTroll) end
				local a = purl("GET", "announce")
				if type(a) == "table" and type(a.id) == "number" and type(a.text) == "string" and a.id > (state.lastAnn or 0) and nowMs() - a.id < 6 * 3600 * 1000 then
					state.lastAnn = a.id
					saveSoon()
					if U.chatToast then U.chatToast("ann", "Announcement", a.text:sub(1, 200), { id = a.r ~= 0 and ("a" .. tostring(a.id)) or nil, sec = math.clamp(tonumber(a.sec) or 12, 3, 300) }) else U.toast("RenVersal", a.text:sub(1, 200)) end
				end
				if CONFIG.CREATORS[player.UserId] then
					local es = purl("GET", "errs")
					if type(es) == "table" then
						for k, v in pairs(es) do
							if type(v) == "table" then U.note("@" .. tostring(v.u) .. ": " .. tostring(v.m), "warn") end
							purl("DELETE", "errs/" .. tostring(k))
						end
					end
				end
			end
		end)
	end
	-- list of those online (heartbeat < 100 seconds)
	function U.presKick()
		purl("PATCH", "presence/" .. player.UserId, { tg = (state.tagMine == false) and 0 or 1 })
	end
	-- raw keeps name tags working while the count is hidden
	function U.presenceList(raw)
		if not PURL then return nil, "nourl" end
		local d = purl("GET", "presence")
		if type(d) ~= "table" then return nil, "fail" end
		local set = d._settings
		d._settings = nil
		U.onlineHidden = type(set) == "table" and set.hidden == 1
		if U.onlineHidden and not raw and not CONFIG.CREATORS[player.UserId] then return {} end
		local out, now = {}, U.serverNow()
		for uid, v in pairs(d) do
			if type(v) == "table" and type(v.t) == "number" and now - v.t < 30000 then
				out[#out + 1] = { uid = uid, n = v.n, d = v.d, g = U.placeLabel(v.g, v.p), p = v.p, ago = math.floor((now - v.t) / 1000), j = v.j, tg = v.tg, x = v.x, ex = v.ex, cc = v.cc, rv = v.rv, hc = v.hc }
			end
		end
		table.sort(out, function(a, b)
			local x, y = tostring(a.d or a.n or ""):lower(), tostring(b.d or b.n or ""):lower()
			if x ~= y then return x < y end
			return tostring(a.uid) < tostring(b.uid)
		end)
		return out
	end
	function U.setOnlineHidden(hidden)
		if not (PURL and CONFIG.CREATORS[player.UserId]) then return false end
		if purl("PUT", "presence/_settings", { hidden = hidden and 1 or 0 }) == nil then return false end
		U.onlineHidden = hidden
		return true
	end
	function U.errReport(msg)
		if not PURL then return end
		purl("POST", "errs", { u = player.Name, i = player.UserId, m = tostring(msg):sub(1, 400), t = nowMs() })
	end
	__rvT1_1.errReport = U.errReport
	function U.summon(uid)
		if CONFIG.CREATORS[tonumber(uid) or 0] then return false end -- the creator cannot be brought
		local root = myRoot()
		local p = root and root.Position
		purl("DELETE", "summonack/" .. player.UserId .. "/" .. uid)
		return purl("PUT", "summon/" .. uid, { id = nowMs(), uid = player.UserId, from = player.DisplayName, p = PLACE, j = game.JobId, x = p and p.X, y = p and p.Y, z = p and p.Z }) ~= nil
	end

	do
	-- ---------- TROLL (runs directly on the victim, no pop up) ----------
	-- Tipe asset (dicek lewat Roblox API): 139162107746216 = Audio "Jumpscare sound", 139128219805000 = Audio "sorry",
	-- 113737949733609 = Decal (wajib rbxthumb), 139058981038481 & 112133504152302 = Image.
	local TROLL = {
		JUMP_SND = "rbxassetid://139162107746216",
		SORRY_SND = "rbxassetid://139128219805000",
		JUMP_IMG = "rbxthumb://type=Asset&id=113737949733609&w=420&h=420",
		SORRY_IMG = "rbxassetid://139058981038481",
		SPARE_IMG = "rbxassetid://112133504152302", -- fallback: swap to SORRY_IMG if the sorry image turns out to be this one
	}
	U.TROLLS = {
		{ k = "creator", n = "Creator", d = "Gold 'from Creator' banner + gold glowing character" },
		{ k = "online", n = "Online", d = "Fake 'is online' notifications in a row" },
		{ k = "bring", n = "Bring", d = "You are pulled to the sender's position" },
		{ k = "freeze", n = "Freeze", d = "Ice freeze (empty duration = permanent until Unfreeze)" },
		{ k = "jail", n = "Jail", d = "Cage (empty duration = permanent until Unjail)" },
		{ k = "jumpscare", n = "Jumpscare", d = "Loud picture and sound, no warning" },
		{ k = "fling", n = "Fling", d = "Victim is flung far away (power set in the Power field)" },
		{ k = "reset", n = "Reset / Kill", d = "Force death & respawn even if the game blocks resetting" },
		{ k = "drunk", n = "Drunk camera", d = "Camera sways and zooms" },
		{ k = "flip", n = "Upside down", d = "Screen turns upside down" },
		{ k = "quake", n = "Earthquake", d = "Camera shakes" },
		{ k = "spin", n = "Spin", d = "Character spins in place" },
		{ k = "blur", n = "Blurry", d = "Everything goes out of focus" },
		{ k = "disco", n = "Disco", d = "World colours drift through the rainbow" },
		{ k = "hop", n = "Hop", d = "Character keeps jumping" },
		{ k = "confetti", n = "Confetti", d = "Confetti falls over the screen" },
	}
	local function trollKind(k) for _, t in ipairs(U.TROLLS) do if t.k == k then return t end end end
	local function trollGui(name, order)
		local ok, parent = pcall(function() return gethui() end)
		if not ok or typeof(parent) ~= "Instance" then parent = player:WaitForChild("PlayerGui") end
		local g = Instance.new("ScreenGui")
		g.Name, g.ResetOnSpawn, g.IgnoreGuiInset, g.DisplayOrder = name, false, true, order or 1002
		g.Parent = parent
		return g
	end
	local TC = { BG = Color3.fromRGB(13, 22, 28), CARD = Color3.fromRGB(21, 36, 44), TEAL = Color3.fromRGB(45, 212, 191), AMBER = Color3.fromRGB(255, 181, 71), RED = Color3.fromRGB(255, 77, 77), TXT = Color3.fromRGB(232, 245, 243), DIM = Color3.fromRGB(130, 160, 165) }
	local function trollBtn(parent, text, col, txtCol, pos, size, cb)
		local b = Instance.new("TextButton")
		b.Text, b.Font, b.TextSize, b.TextColor3, b.BackgroundColor3 = text, Enum.Font.GothamBold, 14, txtCol, col
		b.Position, b.Size, b.AutoButtonColor, b.BorderSizePixel = pos, size, true, 0
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
		b.Parent = parent
		b.MouseButton1Click:Connect(cb)
		return b
	end
	local function trollLabel(parent, text, size, font, col, pos, sz)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency, l.Text, l.TextSize, l.Font, l.TextColor3 = 1, text, size, font, col
		l.Position, l.Size, l.TextWrapped = pos, sz, true
		l.TextXAlignment, l.TextYAlignment = Enum.TextXAlignment.Left, Enum.TextYAlignment.Top
		l.Parent = parent
		return l
	end

	-- SENDER: send a troll (runs directly on the victim). extra = { dur = seconds, pw = fling power }
	function U.troll(uid, kind, extra)
		extra = extra or {}
		local root = myRoot()
		local p = root and root.Position
		return purl("PUT", "troll/" .. uid, { id = nowMs() + math.floor((os.clock() % 1) * 999), from = player.DisplayName, kind = kind, p = PLACE, j = game.JobId, x = p and p.X, y = p and p.Y, z = p and p.Z, dur = extra.dur, pw = extra.pw, md = extra.mode }) ~= nil
	end

	-- KORBAN: efek-efek
	local function holdChar(secs, fn)
		local ch = player.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		local root = myRoot()
		if not (hum and root) then return end
		fn(ch, hum, root)
	end
	local EFFECT = {}
	function EFFECT.creator(t)
		holdChar(8, function(ch)
			local h = Instance.new("Highlight")
			h.FillColor, h.OutlineColor, h.FillTransparency, h.Parent = TC.AMBER, Color3.fromRGB(255, 240, 180), 0.35, ch
			Debris:AddItem(h, 8)
		end)
	end
	function EFFECT.online(t)
		for i = 1, 5 do
			__rvT1_1.coreNotify({ Title = "Online", Text = tostring(t.from) .. " is online" .. string.rep("!", i), Duration = 4 })
			U.notifSound(nil, "Online")
			task.wait(0.9)
		end
	end
	function U.doBring(t)
		if t.j == game.JobId and t.x then
			local root = myRoot()
			if root then root.CFrame = CFrame.new(t.x, (t.y or 0) + 3, t.z) end
		else
			local function answer(ok, why)
				if t.uid then purl("PUT", "summonack/" .. t.uid .. "/" .. player.UserId, { ok = ok, why = why }) end
			end
			__rvT1_1.coreNotify({ Title = "Bring", Text = "Joining " .. tostring(t.from) .. "...", Duration = 6 })
			U.join(t.p, t.j, function(ok, err)
				if ok then task.spawn(answer, true) return end
				local why = tostring(err):sub(1, 140)
				task.spawn(answer, false, why)
				if U.errReport then U.errReport("Bring: could not join your server (" .. why .. ")") end
				-- second route some executors allow; then any server of that game
				pcall(function() game:GetService("ExperienceService"):LaunchExperience({ placeId = tonumber(t.p), gameInstanceId = t.j }) end)
				task.wait(5)
				U.joinGame(t.p)
			end)
		end
	end
	function U.bringStatus(uid)
		local last
		for _ = 1, 15 do
			task.wait(2)
			local a = purl("GET", "summonack/" .. player.UserId .. "/" .. uid)
			if type(a) == "table" and a.ok ~= nil then
				last = a
				if a.ok == false then break end
			end
		end
		return last
	end
	function EFFECT.bring(t) U.doBring(t) end
	-- ---------- FE for fellow script users: jail / freeze / kill effect broadcast through the database ----------
	-- (other clients cannot see parts created by our client, so each script user re-renders the effect themselves)
	-- iceFor: dur <= 0 = hold until the release function is called. Returns the release function.
	local function iceFor(ch, dur)
		local h = Instance.new("Highlight")
		h.FillColor, h.OutlineColor, h.FillTransparency, h.Parent = Color3.fromRGB(140, 220, 255), Color3.fromRGB(235, 250, 255), 0.25, ch
		local root = ch:FindFirstChild("HumanoidRootPart")
		local blk
		if root then
			blk = Instance.new("Part")
			blk.Anchored, blk.CanCollide, blk.CanTouch, blk.CanQuery, blk.Size = true, false, false, false, Vector3.new(5, 7, 5)
			blk.Material, blk.Color, blk.Transparency, blk.CFrame = Enum.Material.Ice, Color3.fromRGB(170, 230, 255), 0.55, root.CFrame
			blk.Parent = workspace
		end
		local gone = false
		local function release()
			if gone then return end
			gone = true
			pcall(function() h:Destroy() if blk then blk:Destroy() end end)
		end
		if dur and dur > 0 then task.delay(dur, release) end
		if blk then
			task.spawn(function()
				while not gone and blk.Parent and root and root.Parent do blk.CFrame = root.CFrame task.wait() end
				release()
			end)
		end
		return release
	end
	local function cageAt(c, dur, solid)
		local fold = Instance.new("Folder")
		fold.Name = ".jail"
		fold.Parent = workspace
		local function part(size, pos)
			local p = Instance.new("Part")
			p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.Size, p.Position = true, solid, false, false, size, c + pos
			p.Material, p.Color, p.Transparency = Enum.Material.Metal, Color3.fromRGB(70, 82, 92), 0.15
			p.Parent = fold
		end
		for s = -4, 4, 2 do
			part(Vector3.new(0.4, 10, 0.4), Vector3.new(s, 1, -4))
			part(Vector3.new(0.4, 10, 0.4), Vector3.new(s, 1, 4))
			part(Vector3.new(0.4, 10, 0.4), Vector3.new(-4, 1, s))
			part(Vector3.new(0.4, 10, 0.4), Vector3.new(4, 1, s))
		end
		part(Vector3.new(9, 0.5, 9), Vector3.new(0, 6, 0))
		part(Vector3.new(9, 0.5, 9), Vector3.new(0, -3.2, 0))
		if dur and dur > 0 then Debris:AddItem(fold, dur) end
		return fold
	end
	local function fxPublish(path, body)
		task.spawn(function()
			body.id, body.j = nowMs() + math.floor((os.clock() % 1) * 999), game.JobId
			purl("PUT", "fx/" .. player.UserId .. "/" .. path, body)
		end)
	end
	function U.kfxPublish(name, char, pos)
		if state.peerFx == false then return end
		if os.clock() - (U.lastKfx or 0) < 1 then return end
		U.lastKfx = os.clock()
		fxPublish("kfx", { name = name, vn = char and char.Name or "", x = pos.X, y = pos.Y, z = pos.Z })
	end
	local HELD = {} -- effects currently holding our character (freeze / jail), can be released manually
	local function durOf(t, default)
		local d = tonumber(t.dur)
		if d == nil then return default end
		return d
	end
	function EFFECT.freeze(t)
		holdChar(8, function(ch, hum, root)
			if HELD.freeze then HELD.freeze() end
			local dur = durOf(t, 0)
			local ws, jp, jh = hum.WalkSpeed, hum.JumpPower, hum.JumpHeight
			hum.WalkSpeed, hum.JumpPower, hum.JumpHeight, root.Anchored = 0, 0, 0, true
			local killIce = iceFor(ch, 0)
			local me
			me = function()
				if HELD.freeze ~= me then return end
				HELD.freeze = nil
				pcall(function() root.Anchored = false hum.WalkSpeed, hum.JumpPower, hum.JumpHeight = ws, jp, jh end)
				killIce()
			end
			HELD.freeze = me
			hum.Died:Connect(me)
			fxPublish("state", { kind = "freeze", dur = dur, from = t.from })
			if dur > 0 then task.delay(dur, me) end
		end)
	end
	function EFFECT.unfreeze(t)
		if HELD.freeze then HELD.freeze() end
		fxPublish("state", { kind = "unfreeze" })
	end
	function EFFECT.jail(t)
		holdChar(10, function(ch, hum, root)
			if HELD.jail then HELD.jail() end
			local dur = durOf(t, 0)
			local c = root.Position
			local fold = cageAt(c, dur > 0 and dur + 1 or 0, true)
			local stop = false
			local me
			me = function() if HELD.jail == me then HELD.jail = nil end stop = true end
			HELD.jail = me
			fxPublish("state", { kind = "jail", dur = dur, x = c.X, y = c.Y, z = c.Z, from = t.from })
			local t0 = os.clock()
			while not stop and alive() and (dur <= 0 or os.clock() - t0 < dur) and hum.Health > 0 do
				local r = myRoot()
				if r and (r.Position - c).Magnitude > 5 then r.CFrame = CFrame.new(c) end
				task.wait(0.2)
			end
			me()
			fold:Destroy()
		end)
	end
	function EFFECT.unjail(t)
		if HELD.jail then HELD.jail() end
		fxPublish("state", { kind = "unjail" })
	end
	-- FLING troll: the victim themselves is thrown (velocity is given to their character, not our body hitting them)
	-- ragdoll the victim: limp body (PlatformStand + Physics state) for secs seconds
	local function ragdoll(hum, secs)
		pcall(function() hum.PlatformStand = true hum:ChangeState(Enum.HumanoidStateType.Physics) end)
		task.delay(secs, function()
			pcall(function()
				if hum.Parent and hum.Health > 0 then hum.PlatformStand = false hum:ChangeState(Enum.HumanoidStateType.GettingUp) end
			end)
		end)
	end
	function EFFECT.fling(t)
		holdChar(1, function(ch, hum, root)
			U.trollFlingUntil = os.clock() + 5
			local pw = math.clamp(tonumber(t.pw) or 300, 20, 25000)
			local void = (t.md == "void")
			hum.Sit = false
			ragdoll(hum, void and 6 or 3.5)
			-- RANDOM direction (not always upward): random azimuth + random elevation angle
			local az = math.random() * math.pi * 2
			local v
			local coll = {}
			if void then
				-- VOID FLING: disable collision then throw downward so they fall into the void
				for _, d in ipairs(ch:GetDescendants()) do
					if d:IsA("BasePart") then coll[d] = d.CanCollide d.CanCollide = false end
				end
				v = Vector3.new(math.cos(az) * pw * 0.15, -(pw * 0.6 + 250), math.sin(az) * pw * 0.15)
			else
				local el = 0.1 + math.random() * 0.9 -- 0.1..1.0 (low to high)
				local h = pw * (1 - el * 0.5)
				v = Vector3.new(math.cos(az) * h, pw * el * 0.8 + 40, math.sin(az) * h)
			end
			local t0 = os.clock()
			while os.clock() - t0 < (void and 1.2 or 0.5) and root.Parent do
				root.AssemblyLinearVelocity = v
				root.AssemblyAngularVelocity = Vector3.new(math.random(-10, 10), math.random(-10, 10), math.random(-10, 10)) * (pw / 100)
				RunService.Heartbeat:Wait()
			end
			if void then
				task.delay(4, function() for d, c in pairs(coll) do if d.Parent then d.CanCollide = c end end end)
			end
		end)
	end
	-- RESET / forced KILL: still works even if the game disables the reset button
	function U.forceReset()
		local ch = player.Character
		if not ch then return false end
		local hum = ch:FindFirstChildOfClass("Humanoid")
		pcall(function() game:GetService("StarterGui"):SetCore("ResetButtonCallback", true) end)
		pcall(function() if hum then hum.Health = 0 end end)
		pcall(function()
			for _, d in ipairs(ch:GetDescendants()) do
				if d:IsA("Motor6D") and (d.Name == "Neck" or d.Name == "RootJoint") then d:Destroy() end
			end
		end)
		pcall(function() ch:BreakJoints() end)
		pcall(function() if hum then hum:ChangeState(Enum.HumanoidStateType.Dead) end end)
		pcall(function() local h = ch:FindFirstChild("Head") if h then h:Destroy() end end)
		return true
	end
	function U.unlockResetButton()
		return pcall(function() game:GetService("StarterGui"):SetCore("ResetButtonCallback", true) end)
	end
	function EFFECT.reset(t)
		U.forceReset()
	end
	-- FLING own body: we slam our character into the target at very high speed
	-- power = desired throw distance (studs). Ballistic launch speed at 45 degrees: R = V^2 / g (factor 1.5 for loss on collision)
	function U.flingSpeed(studs)
		studs = math.clamp(tonumber(studs) or 100, 0, 5000)
		return math.sqrt(studs * workspace.Gravity) * 1.05
	end
	-- fling with the tool / gear handle: the handle is the only part that collides
	function U.toolFling(pl, dur)
		if U.flinging then return false, "A fling is still running" end
		if not pl or pl == player then return false, "Pick another player" end
		local ch = player.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		local hrp = myRoot()
		local tch = pl.Character
		local troot = tch and tch:FindFirstChild("HumanoidRootPart")
		if not (hum and hrp and troot) then return false, "Character is not ready" end
		local tool = ch:FindFirstChildOfClass("Tool")
		if not (tool and tool:FindFirstChild("Handle")) then
			tool = nil
			local bp = player:FindFirstChildOfClass("Backpack")
			for _, t in ipairs(bp and bp:GetChildren() or {}) do
				if t:IsA("Tool") and t:FindFirstChild("Handle") then tool = t break end
			end
			if not tool then return false, "You need a tool or gear with a Handle" end
			hum:EquipTool(tool)
		end
		dur = math.clamp(tonumber(dur) or 2.5, 0.5, 10)
		U.flinging = true
		task.spawn(function()
			local saved = hrp.CFrame
			local coll = {}
			pcall(function()
				task.wait(0.12)
				local handle = tool:FindFirstChild("Handle")
				if not handle then return end
				for _, d in ipairs(ch:GetDescendants()) do
					if d:IsA("BasePart") then coll[d] = d.CanCollide d.CanCollide = (d == handle) end
				end
				hum.PlatformStand = true
				local t0, a = os.clock(), 0
				while os.clock() - t0 < dur and alive() and troot.Parent and hrp.Parent and handle.Parent do
					if troot.AssemblyLinearVelocity.Magnitude > 300 then break end
					a += 1.9
					local rel = hrp.CFrame:ToObjectSpace(handle.CFrame)
					local lead = troot.AssemblyLinearVelocity * 0.08
					hrp.CFrame = CFrame.new(troot.Position + lead) * CFrame.Angles(0, a, 0) * rel:Inverse()
					hrp.AssemblyLinearVelocity = Vector3.new(0, 60, 0)
					hrp.AssemblyAngularVelocity = Vector3.new(0, 90000, 0)
					RunService.Heartbeat:Wait()
				end
			end)
			pcall(function()
				for d, v in pairs(coll) do if d.Parent then d.CanCollide = v end end
				hum.PlatformStand = false
				for _ = 1, 10 do
					if not hrp.Parent then break end
					hrp.AssemblyLinearVelocity = Vector3.zero
					hrp.AssemblyAngularVelocity = Vector3.zero
					hrp.CFrame = saved
					RunService.Heartbeat:Wait()
				end
			end)
			U.flinging = false
		end)
		return true, tool.Name
	end
	function U.flingTarget(pl, power, dur)
		if U.flinging then return false, "previous fling is still running" end
		local tch = pl and pl.Character
		local troot = tch and tch:FindFirstChild("HumanoidRootPart")
		local mych = player.Character
		local hrp = myRoot()
		local hum = mych and mych:FindFirstChildOfClass("Humanoid")
		if not (troot and hrp and hum) then return false, "target character / yours is not ready" end
		local studs = math.clamp(tonumber(power) or 100, 0, 5000)
		power = U.flingSpeed(studs)
		dur = math.clamp(tonumber(dur) or 2.5, 0.5, 15)
		U.flinging = true
		local saved = hrp.CFrame
		local start = troot.Position
		local coll = {}
		for _, d in ipairs(mych:GetDescendants()) do
			if d:IsA("BasePart") then coll[d] = d.CanCollide d.CanCollide = (d == hrp) end
		end
		hum.PlatformStand = true
		local t0 = os.clock()
		local flip = 1
		-- 3D POSE (Fling tab): our body's position & rotation relative to the target; push direction = from our body toward the target. OFF = v67 default.
		local FPz = state.flingPose
		local usePose = false
		local poseOff = usePose and Vector3.new(FPz.x or 0, FPz.y or 0, FPz.z or 0) or Vector3.zero
		local poseRot = usePose and CFrame.Angles(FPz.rx or 0, FPz.ry or 0, FPz.rz or 0) or CFrame.new()
		if poseOff.Magnitude < 0.8 then usePose = usePose and (poseRot ~= CFrame.new()) end
		local away = Vector3.new(start.X - saved.Position.X, 0, start.Z - saved.Position.Z)
		away = away.Magnitude > 0.5 and away.Unit or Vector3.new(troot.CFrame.LookVector.X, 0, troot.CFrame.LookVector.Z).Unit
		local launch = (away * 0.7071 + Vector3.new(0, 0.7071, 0)) * power
		-- feedback: power is raised until the TARGET'S VELOCITY actually reaches the launch speed computed from the distance (studs)
		local fm, lastTs, stall = 1, 0, 0
		local c1 = RunService.Heartbeat:Connect(function()
			if not (troot.Parent and hrp.Parent) then return end
			flip = -flip
			-- ram from behind the target in the launch direction at the speed computed from the distance
			hrp.CFrame = CFrame.new(troot.Position - away * 0.9) * CFrame.Angles(0, math.atan2(-away.X, -away.Z), 0)
			local ts = troot.AssemblyLinearVelocity.Magnitude
			if ts >= power * 0.95 then hrp.AssemblyLinearVelocity = Vector3.zero return end
			if ts <= lastTs + 0.5 then
				stall += 1
				if stall >= 3 then fm = math.min(fm * 1.5, 80) stall = 0 end
			else
				stall = 0
			end
			lastTs = ts
			hrp.AssemblyLinearVelocity = launch * fm
			hrp.AssemblyAngularVelocity = Vector3.zero
		end)
		local c2 = RunService.RenderStepped:Connect(function()
			if hrp.Parent then
				hrp.AssemblyLinearVelocity = Vector3.zero
				hrp.AssemblyAngularVelocity = Vector3.zero
			end
		end)
		task.spawn(function()
			while os.clock() - t0 < dur and alive() and troot.Parent and hrp.Parent do
				-- one push is enough: stop once the target is already moving / has shifted (the rest flies ballistically)
				if studs <= 0 or (troot.Position - start).Magnitude > 60 or troot.AssemblyLinearVelocity.Magnitude >= power * 0.95 then task.wait(0.15) break end
				task.wait(0.1)
			end
			c1:Disconnect()
			c2:Disconnect()
			-- done: safe. If our body also gets thrown / dies -> automatic reset then return to the starting position
			local function home(r)
				for _ = 1, 8 do
					if r and r.Parent then
						r.AssemblyLinearVelocity = Vector3.zero
						r.AssemblyAngularVelocity = Vector3.zero
						r.CFrame = saved
					end
					RunService.Heartbeat:Wait()
				end
			end
			pcall(function()
				hrp.AssemblyLinearVelocity = Vector3.zero
				hrp.AssemblyAngularVelocity = Vector3.zero
				hum.PlatformStand = false
				for d, v in pairs(coll) do if d.Parent then d.CanCollide = v end end
				home(hrp)
			end)
			local far = hrp.Parent and (hrp.Position - saved.Position).Magnitude > 80
			local dead = (not hrp.Parent) or hum.Health <= 0
			if far or dead then
				local got
				local cn = player.CharacterAdded:Connect(function(c) got = c end)
				pcall(function() if hum.Health > 0 then hum.Health = 0 end end)
				local tw = os.clock()
				while not got and os.clock() - tw < 8 and alive() do task.wait(0.1) end
				cn:Disconnect()
				if got then
					local r = got:WaitForChild("HumanoidRootPart", 6)
					task.wait(0.15)
					pcall(function() home(r) end)
				end
			end
			U.flinging = false
		end)
		return true
	end
	-- receiver: see effects from other script users on the same server
	if PURL then
		task.spawn(function()
			local seen, shown = {}, {}
			local function clear(uid, k)
				local s = shown[uid]
				if s and s[k] then pcall(s[k]) s[k] = nil end
			end
			while alive() and not killed do
				task.wait(1.5)
				pcall(function()
					local d = purl("GET", "fx")
					if type(d) ~= "table" then return end
					local now = nowMs()
					for k, v in pairs(d) do
						local uid = tonumber(k)
						local pl = uid and uid ~= player.UserId and Players:GetPlayerByUserId(uid)
						if pl and type(v) == "table" then
							shown[uid] = shown[uid] or {}
							local s = v.state
							if type(s) == "table" and s.j == game.JobId and type(s.id) == "number" and s.id > (seen[uid .. "s"] or 0) and now - s.id < 9000 then
								seen[uid .. "s"] = s.id
								local ch = pl.Character
								local dur = tonumber(s.dur) or 0
								local hold = dur > 0 and dur or 600
								if s.kind == "freeze" and ch then
									clear(uid, "freeze")
									shown[uid].freeze = iceFor(ch, hold)
								elseif s.kind == "jail" and s.x then
									clear(uid, "jail")
									local fold = cageAt(Vector3.new(s.x, s.y, s.z), hold, false)
									shown[uid].jail = function() fold:Destroy() end
								elseif s.kind == "unfreeze" then clear(uid, "freeze")
								elseif s.kind == "unjail" then clear(uid, "jail") end
							end
							local f = v.kfx
							if type(f) == "table" and f.j == game.JobId and type(f.id) == "number" and f.id > (seen[uid .. "k"] or 0) and now - f.id < 10000 then
								seen[uid .. "k"] = f.id
								if U.kfxRemote then U.kfxRemote(f.name, f.vn, Vector3.new(f.x, f.y, f.z)) end
							end
						end
					end
				end)
			end
		end)
	end
	local jumpSnd
	local function jumpReady()
		if not (jumpSnd and jumpSnd.Parent) then
			jumpSnd = Instance.new("Sound")
			jumpSnd.SoundId, jumpSnd.Volume, jumpSnd.Parent = TROLL.JUMP_SND, 10, SoundService
			local pre = Instance.new("ImageLabel")
			pre.Image = TROLL.JUMP_IMG
			pcall(function() game:GetService("ContentProvider"):PreloadAsync({ pre, jumpSnd }) end)
		end
		return jumpSnd
	end
	task.spawn(jumpReady)
	function EFFECT.jumpscare(t)
		local snd = jumpReady()
		local g = trollGui(".jumpscare", 2000000)
		local face = Instance.new("ImageLabel")
		face.AnchorPoint, face.Position, face.Size, face.BackgroundTransparency = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(1.15, 1.15), 1
		face.Image, face.ScaleType = TROLL.JUMP_IMG, Enum.ScaleType.Fit
		face.Parent = g
		snd.TimePosition = 0
		snd:Play()
		local t0 = os.clock()
		while os.clock() - t0 < 2.2 do
			face.Position = UDim2.new(0.5, math.random(-18, 18), 0.5, math.random(-18, 18))
			task.wait(0.03)
		end
		snd:Stop()
		g:Destroy()
	end

	-- short pranks: every one ends by itself, 30 seconds at most
	local running = {}
	local function timed(t, key, default, step, done)
		local secs = math.clamp(durOf(t, 0) > 0 and durOf(t, 0) or default, 1, 30)
		if running[key] then running[key]() end
		local name, over = "rvfx_" .. key, false
		local RS = game:GetService("RunService")
		local t0 = os.clock()
		local function stop()
			if over then return end
			over = true
			running[key] = nil
			pcall(function() RS:UnbindFromRenderStep(name) end)
			if done then pcall(done) end
		end
		running[key] = stop
		RS:BindToRenderStep(name, Enum.RenderPriority.Camera.Value + 2, function(dt)
			local el = os.clock() - t0
			if el >= secs then return stop() end
			pcall(step, el, dt)
		end)
	end
	local function camTurn(cf)
		local cam = workspace.CurrentCamera
		if cam then cam.CFrame = cam.CFrame * cf end
	end
	function EFFECT.drunk(t)
		local cam = workspace.CurrentCamera
		local fov = cam.FieldOfView
		timed(t, "drunk", 10, function(el)
			camTurn(CFrame.Angles(math.sin(el * 1.7) * 0.05, math.sin(el * 1.1) * 0.07, math.sin(el * 2.1) * 0.18))
			cam.FieldOfView = fov + math.sin(el * 2.4) * 14
		end, function() cam.FieldOfView = fov end)
	end
	function EFFECT.flip(t)
		timed(t, "flip", 8, function() camTurn(CFrame.Angles(0, 0, math.pi)) end)
	end
	function EFFECT.quake(t)
		timed(t, "quake", 7, function()
			camTurn(CFrame.new(math.random() - 0.5, math.random() - 0.5, 0) * CFrame.Angles(0, 0, (math.random() - 0.5) * 0.08))
		end)
	end
	function EFFECT.spin(t)
		timed(t, "spin", 6, function(_, dt)
			local root = myRoot()
			if root then root.CFrame = root.CFrame * CFrame.Angles(0, dt * 14, 0) end
		end)
	end
	local function lightFx(t, key, class, default, step)
		local fx = Instance.new(class)
		fx.Name = ".rvfx"
		fx.Parent = game:GetService("Lighting")
		timed(t, key, default, function(el) step(fx, el) end, function() fx:Destroy() end)
	end
	function EFFECT.blur(t)
		lightFx(t, "blur", "BlurEffect", 8, function(fx, el) fx.Size = 18 + math.sin(el * 2) * 8 end)
	end
	function EFFECT.disco(t)
		-- slow drift on purpose, no flashing
		lightFx(t, "disco", "ColorCorrectionEffect", 10, function(fx, el)
			fx.TintColor = Color3.fromHSV((el * 0.12) % 1, 0.55, 1)
			fx.Saturation = 0.4
		end)
	end
	function EFFECT.hop(t)
		local last = 0
		timed(t, "hop", 8, function(el)
			if el - last < 0.45 then return end
			last = el
			local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
		end)
	end
	function EFFECT.confetti(t)
		local g = trollGui(".confetti", 1500000)
		local bits = {}
		for i = 1, 70 do
			local f = Instance.new("Frame")
			f.Size, f.BorderSizePixel = UDim2.fromOffset(math.random(6, 11), math.random(10, 16)), 0
			f.BackgroundColor3 = Color3.fromHSV(math.random(), 0.75, 1)
			f.Parent = g
			bits[i] = { f = f, x = math.random(), y = -math.random(), v = 0.18 + math.random() * 0.25, r = math.random(-200, 200) }
		end
		timed(t, "confetti", 8, function(el, dt)
			for _, b in ipairs(bits) do
				b.y += b.v * dt
				if b.y > 1.05 then b.y = -0.05 end
				b.f.Position = UDim2.fromScale(b.x + math.sin(el * 2 + b.r) * 0.015, b.y)
				b.f.Rotation = el * b.r
			end
		end, function() g:Destroy() end)
	end

	-- ---------- fling / orbit / control / proteksi ----------
	function U.antiFling(on)
		state.antiFling = on and true or false
		if U.afC then for _, c in ipairs(U.afC) do pcall(function() c:Disconnect() end) end U.afC = nil end
		if not on then return end
		U.afC = {
			RunService.Stepped:Connect(function() -- other players can't push us
				if U.flinging or U.tfOn then return end
				for _, pl in ipairs(Players:GetPlayers()) do
					local ch = pl ~= player and pl.Character
					if ch then
						for _, d in ipairs(ch:GetChildren()) do
							if d:IsA("BasePart") and d.CanCollide then d.CanCollide = false end
						end
					end
				end
			end),
			RunService.Heartbeat:Connect(function() -- unnatural speed = flung: discarded
				if U.flinging or U.tfOn or (U.trollFlingUntil or 0) > os.clock() then return end
				local r = myRoot()
				if not r then return end
				local v, w = r.AssemblyLinearVelocity, r.AssemblyAngularVelocity
				if Vector3.new(v.X, 0, v.Z).Magnitude > 350 or math.abs(v.Y) > 300 or w.Magnitude > 60 then
					r.AssemblyLinearVelocity = Vector3.zero
					r.AssemblyAngularVelocity = Vector3.zero
				end
			end),
		}
	end
	-- separate option: if suddenly thrown (fast/instant movement not from you), teleport back to the previous position
	function U.flingReturn(on)
		state.flingReturn = on and true or false
		if U.frC then pcall(function() U.frC:Disconnect() end) U.frC = nil end
		if not on then return end
		local hist, back, lastPos = {}, 0, nil
		U.frC = RunService.Heartbeat:Connect(function(dt)
			local now = os.clock()
			local r = myRoot()
			if not r then return end
			local own = U.flinging or U.tfOn or (U.trollFlingUntil or 0) > now or (U.selfMoveUntil or 0) > now or state.fly or (U.busyUntil or 0) > now or U.orbitPl or U.pushTgt or (U.annoyOn and U.annoyOn()) or (U.invisOn and U.invisOn())
			local hum = r.Parent and r.Parent:FindFirstChildOfClass("Humanoid")
			if own or not hum or hum.Health <= 0 then
				hist = {} lastPos = r.Position
				return
			end
			local v, w = r.AssemblyLinearVelocity, r.AssemblyAngularVelocity
			local pos = r.Position
			local step = lastPos and (pos - lastPos).Magnitude or 0
			lastPos = pos
			local spd = Vector3.new(v.X, 0, v.Z).Magnitude
			local flung = spd > 120 or math.abs(v.Y) > 160 or w.Magnitude > 40 or step > math.max(8, (hum.WalkSpeed + 10) * dt * 3)
			if flung and #hist > 0 and (U.afBackAt or 0) < now - 0.05 then
				local pick
				for i = #hist, 1, -1 do
					if now - hist[i].t >= 0.4 then pick = hist[i] break end
				end
				pick = pick or hist[1]
				back = now + 0.35
				U.afBackAt = now
				U.afTarget = pick.cf
			end
			if back > now and U.afTarget then
				r.AssemblyLinearVelocity = Vector3.zero
				r.AssemblyAngularVelocity = Vector3.zero
				r.CFrame = U.afTarget
			elseif not flung then
				hist[#hist + 1] = { t = now, cf = r.CFrame }
				while #hist > 0 and now - hist[1].t > 1.2 do table.remove(hist, 1) end
			end
		end)
	end
	function U.touchFling(on, power)
		U.tfOn = on and true or false
		U.tfStuds = math.clamp(tonumber(power) or 100, 0, 5000)
		if not on or U.tfRun then return end
		U.tfRun = true
		-- walkfling: a huge velocity is replicated for one frame, then put back before local physics
		task.spawn(function()
			local movel = 0.1
			while U.tfOn and alive() and not killed do
				RunService.Heartbeat:Wait()
				local r = myRoot()
				if r and U.tfStuds > 0 then
					local k = math.max(U.tfStuds * 100, 2000)
					local vel = r.AssemblyLinearVelocity
					r.AssemblyLinearVelocity = vel * k + Vector3.new(0, k, 0)
					RunService.RenderStepped:Wait()
					if r.Parent then r.AssemblyLinearVelocity = vel end
					RunService.Stepped:Wait()
					if r.Parent then r.AssemblyLinearVelocity = vel + Vector3.new(0, movel, 0) end
					movel = -movel
				end
			end
			U.tfRun = false
		end)
	end
	function U.orbitStop()
		if U.orbitConn then pcall(function() U.orbitConn:Disconnect() end) U.orbitConn = nil end
		U.orbitPl = nil
	end
	function U.orbitStart(pl, radius, speed)
		U.orbitStop()
		if not pl or pl == player then return false end
		radius, speed = math.clamp(tonumber(radius) or 6, 2, 60), math.clamp(tonumber(speed) or 3, 0.2, 30)
		local ang = 0
		U.orbitPl = pl
		local last = os.clock()
		local function stepO()
			local now = os.clock()
			local dt = math.min(now - last, 0.1)
			last = now
			if dt <= 0 then return end
			local tr = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
			local me = myRoot()
			if not pl.Parent then U.orbitStop() return end
			if not (tr and me) then return end
			ang += dt * speed
			local base = U.predCF and U.predCF(tr) or tr.CFrame
			local bp = base.Position
			local pos = bp + Vector3.new(math.cos(ang) * radius, 1.5, math.sin(ang) * radius)
			me.CFrame = CFrame.lookAt(pos, bp)
			me.AssemblyLinearVelocity = Vector3.zero
		end
		local cs = { RunService.RenderStepped:Connect(stepO), RunService.Stepped:Connect(stepO), RunService.Heartbeat:Connect(stepO) }
		U.orbitConn = { Disconnect = function() for _, c in ipairs(cs) do pcall(function() c:Disconnect() end) end end }
		return true
	end
	-- ---------- FOLLOW (victim is moved by the sender): orbit / carpet / control (grab + click area) ----------
	-- The sender sends position + velocity ~5x per second; the victim's character (owned by the victim, so visible to everyone)
	-- moves with PREDICTION (slightly ahead along the sender's velocity) so it looks right on the sender's screen despite delay.
	local LEAD = 0.35 -- prediction seconds (network + Roblox screen delay)
	function U.followStop(silent)
		local c = U.fol
		if not c then return end
		U.fol = nil
		pcall(function() c.conn:Disconnect() end)
		task.spawn(function() purl("PUT", "ctl/" .. c.uid, { on = false, id = nowMs() + math.floor((os.clock() % 1) * 999), j = game.JobId }) end)
		if not silent then U.quiet("Released: " .. tostring(c.mode)) end
	end
	function U.followActive(uid, mode)
		local c = U.fol
		return c ~= nil and tostring(c.uid) == tostring(uid) and (mode == nil or c.mode == mode)
	end
	function U.followStart(uid, mode, opts)
		U.followStop(true)
		opts = opts or {}
		local mouse = player:GetMouse()
		local c = { uid = uid, mode = mode, phase = (mode == "control") and "armed" or "run" }
		U.fol = c
		U.troll(uid, "follow")
		local function victimChar()
			local pl = Players:GetPlayerByUserId(tonumber(uid) or 0)
			return pl and pl.Character
		end
		local function pub(extra)
			local me = myRoot()
			local body = { on = true, id = nowMs() + math.floor((os.clock() % 1) * 999), j = game.JobId, mode = extra.mode or c.mode }
			if me then
				local p, v = me.Position, me.AssemblyLinearVelocity
				body.x, body.y, body.z = p.X, p.Y, p.Z
				body.vx, body.vy, body.vz = v.X, v.Y, v.Z
				local lk = me.CFrame.LookVector
				body.lx, body.lz = lk.X, lk.Z
			end
			for k, v in pairs(extra) do body[k] = v end
			purl("PUT", "ctl/" .. uid, body)
		end
		if mode == "control" then
			c.conn = UserInputService.InputBegan:Connect(function(input, gp)
				if gp then return end
				if not (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then return end
				if c.phase == "grabbed" then
					c.phase = "armed"
					task.spawn(pub, { mode = "idle" })
					U.quiet("Released. Click a player to grab again, or click an area to move directly.")
					return
				end
				local tgt = mouse.Target
				local vc = victimChar()
				if tgt and vc and tgt:IsDescendantOf(vc) then
					c.phase = "grabbed"
					U.quiet("Player held: move the cursor/finger, click again to release.")
				else
					local h = mouse.Hit
					if h then
						task.spawn(pub, { mode = "tp", tx = h.Position.X, ty = h.Position.Y + 3, tz = h.Position.Z })
						U.quiet("Moved to the clicked point.")
					end
				end
			end)
			U.quiet("Control: click a player to hold, then drag. Or click anywhere to move directly. Press the button again to stop.")
		elseif mode == "orbit" then
			U.quiet("Orbit: that player orbits you. Press the button again to stop.")
		elseif mode == "carpet" then
			U.quiet("Carpet: that player lies down as a platform under you. Press the button again to stop.")
		end
		task.spawn(function()
			while U.fol == c and alive() do
				if mode == "control" then
					if c.phase == "grabbed" then
						local h = mouse.Hit
						if h then pub({ mode = "grab", tx = h.Position.X, ty = h.Position.Y + 3, tz = h.Position.Z }) end
					else
						pub({ mode = "idle" })
					end
					task.wait(c.phase == "grabbed" and 0.15 or 1)
				else
					pub({ r = opts.r, s = opts.s })
					task.wait(0.18)
				end
			end
		end)
		return true
	end
	function EFFECT.follow(t)
		holdChar(1, function(ch, hum, root)
			local d, running = nil, true
			local lastId, gotAt = 0, 0
			local tpDone = 0
			task.spawn(function()
				local t0 = os.clock()
				while running and alive() and os.clock() - t0 < 900 do
					local r = purl("GET", "ctl/" .. player.UserId)
					if type(r) == "table" then
						if r.on == false then running = false
						elseif r.j == game.JobId and type(r.id) == "number" then
							if r.id ~= lastId then lastId, gotAt, d = r.id, os.clock(), r end
							if nowMs() - r.id > 15000 then running = false end
						end
					end
					task.wait(0.2)
				end
				running = false
			end)
			local ang = 0
			local savedPS = hum.PlatformStand
			local conn
			local function finish()
				running = false
				if conn then conn:Disconnect() conn = nil end
				pcall(function()
					hum.PlatformStand = false
					if root.Parent then root.AssemblyLinearVelocity = Vector3.zero root.AssemblyAngularVelocity = Vector3.zero end
					hum:ChangeState(Enum.HumanoidStateType.GettingUp)
				end)
			end
			conn = RunService.Heartbeat:Connect(function(dt)
				if not running or not root.Parent or hum.Health <= 0 then finish() return end
				if not d then return end
				local mode = d.mode
				if mode == "idle" then
					if hum.PlatformStand then hum.PlatformStand = false pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end) end
					return
				end
				hum.PlatformStand = (mode ~= "tp")
				local age = os.clock() - gotAt
				if mode == "tp" then
					if tpDone ~= d.id and d.tx then
						tpDone = d.id
						root.CFrame = CFrame.new(d.tx, d.ty, d.tz)
						root.AssemblyLinearVelocity = Vector3.zero
					end
					return
				end
				if mode == "grab" and d.tx then
					root.CFrame = root.CFrame:Lerp(CFrame.new(d.tx, d.ty, d.tz), math.clamp(dt * 14, 0, 1))
					root.AssemblyLinearVelocity = Vector3.zero
					root.AssemblyAngularVelocity = Vector3.zero
					return
				end
				if not d.x then return end
				-- predicted sender position: last position + velocity * (data age + LEAD)
				local lead = math.min(age, 0.6) + LEAD
				local P = Vector3.new(d.x + (d.vx or 0) * lead, d.y + (d.vy or 0) * lead, d.z + (d.vz or 0) * lead)
				if mode == "orbit" then
					local r, s = math.clamp(tonumber(d.r) or 6, 2, 40), math.clamp(tonumber(d.s) or 3, 0.3, 20)
					ang += dt * s
					local pos = P + Vector3.new(math.cos(ang) * r, 0.5, math.sin(ang) * r)
					root.CFrame = root.CFrame:Lerp(CFrame.lookAt(pos, P), math.clamp(dt * 18, 0, 1))
				elseif mode == "carpet" then
					local yaw = math.atan2(-(d.lx or 0), -(d.lz or 1))
					local target = CFrame.new(P.X, P.Y - 3.4, P.Z) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(math.rad(90), 0, 0)
					root.CFrame = root.CFrame:Lerp(target, math.clamp(dt * 20, 0, 1))
				end
				root.AssemblyLinearVelocity = Vector3.zero
				root.AssemblyAngularVelocity = Vector3.zero
			end)
			task.spawn(function()
				while running and alive() do task.wait(0.3) end
				finish()
			end)
		end)
	end
	if state.antiFling then task.defer(function() U.antiFling(true) end) end
	if state.flingReturn then task.defer(function() U.flingReturn(true) end) end
	function U.pollTroll()
		if CONFIG.CREATORS[player.UserId] then return end -- the script creator is never hit by trolls
		local t = purl("GET", "troll/" .. player.UserId)
		if type(t) ~= "table" or type(t.id) ~= "number" or t.id <= (U.lastTroll or 0) then return end
		U.lastTroll = t.id
		purl("DELETE", "troll/" .. player.UserId)
		if nowMs() - t.id > 120000 then return end
		if EFFECT[t.kind] then task.spawn(function() pcall(EFFECT[t.kind], t) end) end
	end
	end -- do troll

	-- ---------- fellow script users: notif, tag, visible aura, TP to target ----------
	function U.tpTarget(uid, p, j, cb)
		cb = cb or function() end
		uid = tonumber(uid)
		if not uid then cb(false, "invalid uid") return end
		if tostring(j) == tostring(game.JobId) then
			if U.tpTo(uid, 0, 4) then cb(true, "same") else cb(false, "target character does not exist yet") end
			return
		end
		state.tpAfter = { u = uid, t = os.time() }
		saveSoon()
		U.join(p, j, function(ok, err)
			if ok then cb(true, "join") else state.tpAfter = nil cb(false, err) end
		end)
	end
	task.spawn(function() -- TP continuation after switching servers
		local ta = state.tpAfter
		if type(ta) ~= "table" then return end
		state.tpAfter = nil
		if os.time() - (tonumber(ta.t) or 0) > 180 then return end
		for _ = 1, 40 do
			if not alive() then return end
			local pl = Players:GetPlayerByUserId(tonumber(ta.u) or 0)
			if pl and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart") and myRoot() then
				task.wait(1)
				U.tpTo(pl.UserId, 0, 4)
				U.quiet("TP ke " .. pl.DisplayName)
				return
			end
			task.wait(1.5)
		end
	end)
	if PURL then
		task.spawn(function()
			local seen, tags, auras = {}, {}, {}
			local function drop(uid)
				if U.ccatPeerClear then pcall(U.ccatPeerClear, uid) end
				if tags[uid] then pcall(function() tags[uid]:Destroy() end) tags[uid] = nil end
				if auras[uid] then
					pcall(function() U.auraStopFor(auras[uid], Players:GetPlayerByUserId(uid) or player) end)
					auras[uid] = nil
				end
			end
			while alive() and not killed do
				pcall(function()
					local d = purl("GET", "presence")
					if type(d) ~= "table" then return end
					local now, here = U.serverNow(), {}
					for k, v in pairs(d) do
						local uid = tonumber(k)
						if uid and uid ~= player.UserId and type(v) == "table" and type(v.t) == "number" and now - v.t < 30000 and v.j == game.JobId then
							local pl = Players:GetPlayerByUserId(uid)
							if pl then here[uid] = { pl = pl, v = v } end
						end
					end
					local nAura = 0
					for uid, h in pairs(here) do
						if not seen[uid] then
							seen[uid] = true
							if state.peerNote ~= false then
								U.toast("Script users in this server", tostring(h.pl.DisplayName) .. " (@" .. tostring(h.pl.Name) .. ")", "info")
							end
						end
						local ch = h.pl.Character
						local ch = h.pl.Character
						local head = ch and ch:FindFirstChild("Head")
						local tg = tags[uid]
						if CONFIG.CREATORS[uid] then
							if tg then pcall(function() tg:Destroy() end) tags[uid] = nil end
						elseif head and (not tg or not tg.Parent or tg.Adornee ~= head) then
							if tg then pcall(function() tg:Destroy() end) end
							local bb = Instance.new("BillboardGui")
							bb.Name = ".pt" .. uid
							bb.Adornee = head
							bb.Size = UDim2.fromOffset(150, 18)
							bb.StudsOffset = Vector3.new(0, 2.7, 0)
							bb.MaxDistance = 120
							bb.AlwaysOnTop = false
							bb.LightInfluence = 0
							bb:SetAttribute("_cb20ce54", true)
							local tl = Instance.new("TextLabel")
							tl.Size = UDim2.fromScale(1, 1)
							tl.BackgroundTransparency = 1
							tl.Text = "RenVersal user"
							tl.Font = Enum.Font.GothamBold
							tl.TextSize = 12
							tl.TextColor3 = Color3.fromRGB(80, 220, 200)
							tl.TextStrokeTransparency = 0.45
							tl.Parent = bb
							bb.Parent = head
							tags[uid] = bb
						end
						-- their aura (visible only to script users)
						local want = (type(h.v.a) == "string" and U.auraFor and U.ccatAuras) and h.v.a or nil
						if want then
							nAura = nAura + 1
							if nAura > 6 then want = nil end
						end
						if U.ccatPeer then pcall(U.ccatPeer, uid, h.pl, type(h.v.c) == "string" and h.v.c or nil) end
						local st = auras[uid]
						if want then
							if not st then st = {} auras[uid] = st end
							if st.auraStyle ~= want or not (ch and ch:FindFirstChild(".ccat_aura")) then
								if ch and ch:FindFirstChild("HumanoidRootPart") then U.auraFor(st, h.pl, want) end
							end
						elseif st then
							pcall(function() U.auraStopFor(st, h.pl) end)
							auras[uid] = nil
						end
					end
					for uid in pairs(seen) do
						if not here[uid] then drop(uid) seen[uid] = nil end
					end
				end)
				task.wait(6)
			end
			for uid in pairs(seen) do drop(uid) end
		end)
	end
	-- ---------- RV tags: tier colours, name above head, works even when phone clocks differ ----------
	;(function()
		local GOLD, MINT = Color3.fromRGB(245, 200, 96), Color3.fromRGB(66, 230, 190)
		local STYLE = {
			Creator = { text = "CREATOR", bg = Color3.fromRGB(18, 14, 6), edge = GOLD, edge2 = Color3.fromRGB(255, 244, 204), ink = Color3.fromRGB(255, 226, 140), hex = "#FFD871", name = Color3.fromRGB(255, 216, 113), fill = GOLD, fillT = 0.72, w = 112 },
			Premium = { text = "PREMIUM", bg = Color3.fromRGB(4, 30, 32), edge = MINT, edge2 = Color3.fromRGB(90, 190, 255), ink = Color3.fromRGB(150, 255, 224), hex = "#62F0C8", name = Color3.fromRGB(98, 240, 200), fill = MINT, fillT = 0.78, w = 112 },
			Free = { text = "RV", bg = Color3.fromRGB(24, 25, 28), edge = Color3.fromRGB(150, 154, 164), edge2 = Color3.fromRGB(220, 222, 228), ink = Color3.fromRGB(235, 236, 240), hex = "#E8E9ED", name = Color3.fromRGB(235, 236, 240), fill = Color3.new(1, 1, 1), fillT = 1, w = 58 },
		}
		U.tierStyle = STYLE
		U.premMap = U.premMap or {}
		function U.tierOf(uid)
			uid = tonumber(uid) or 0
			if CONFIG.CREATORS[uid] then return "Creator" end
			if uid == player.UserId then
				local ok, t = pcall(function() return U.myTag() end)
				if ok and t == "Exclusive" then return "Premium" end
			end
			if U.premMap[tostring(uid)] or (U.paidMap and U.paidMap[tostring(uid)]) then return "Premium" end
			return "Free"
		end
		-- rich text name in the colour of the tier
		function U.tierName(uid, name)
			if U.cleanName and name then name = U.cleanName(name) end
			local s = tostring(name or "?"):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
			local tier = U.tierOf(uid)
			if tier == "Free" then return s end
			return '<font color="' .. STYLE[tier].hex .. '"><b>' .. s .. "</b></font>"
		end

		local tags = {}
		local function make(class, props, parent)
			local o = Instance.new(class)
			for k, v in pairs(props) do o[k] = v end
			o.Parent = parent
			return o
		end
		local function dropTag(plr)
			local t = tags[plr]
			if t then pcall(function() t.bb:Destroy() end) tags[plr] = nil end
		end
		local gemId
		local function gemAsset()
			if gemId ~= nil then return gemId or nil end
			local ok, id = pcall(function()
				local abc, t, out, buf, bits = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/", {}, {}, 0, 0
				for i = 1, 64 do t[abc:sub(i, i)] = i - 1 end
				for ch in ("iVBORw0KGgoAAAANSUhEUgAAAEAAAAA4CAYAAABNGP5yAAAOcElEQVR42uWba5BcR3XHf+d035md1z60NsK2XlbZEn4BfpuCsJU4WA6kQkgwoSqhEipggysfSFIQCIZABfiA40CSCsEQSIFxCFguBxMcArGDQyJsCUHZkmWtJEpoV/KutO/Zx+zMvd0nH2akWlm7q129rCS3qr/szN57z7/P43e6e4TTu4Tz47KX4qHK+XPJuf5HAWz9ejpKGaqCRTv33nD0uTv6GGtNSDzrAtwB7iEIG9e4tzqRvwuGiCzFG+SMe7UZ0SkuZPbl3oPhjwEPZGdTAAXs8jVc6sT/WKELhDSEJbzvMsNUTq6pd3LMiGB2R29f2Hx0gs6GANID7mVgz652/+2c3GxGSNOone0F1MkiNhpIAiJLEELAIhbqre8vcDuB8ckGqmLSfPREsOyGvX3sb9m1pHDwS7W+B9yTkG1c4z7jVW5GNJuYbPhNr7+c+z71WzCboiInSmoRfBm6blya3tL07ca+fyLOHEFcAna8aCEaxXKOL23ezb0P7JIV7UkwrMvM/SOE17TushS1l+wBDggbV+vvOdV/AMnqafDdnSUee/Buul/WDo1snhkTiA3oeBWU1oE1Tv5IM/BFOPI06f5HkaTYFPFFXwHwieN3P/qfPLFtkM5ykoH5EO0Lu/vCXT3gn1xCPnBLjPu4cVVyjTp5BHAiorXZKJ/92Fu45rpLyao1BIEYIVprADGA5KG8sfW3uIRhEDLMV8hGnyekdSJywleyYDgnXLuxm+/8sJ9aI6oImVO5cUWZvu1V+0nLw+PpCCB3gPqVFGMij6nIKqcah0ZTvfsdN/POO28lG5/Ge4cIiMjxwzKktA4pXIwQTvx8oWERybdDWiVW9yMuj2CtZzSHqtBIIytfXuKSFQUe/o8+CnknMRJV5bbuivv2SDUOtmy0UxXA74LQtcLf75xsQiSbqmX+uqsv4r5PvA2XBhxNw+eXz0PlCtDklEhDfJkwtmvB91cVGrMZV23oZmikxtbnRqRYcGDkEXvd2qJ9ZWBq8TDQkyTIbONqf5dzvDNEshjNe6fce8+vU6q0QRYWMF7AMsh3Q64DLCzT+GbukNJFaPulsEhFEBHq9Yx73vUqNq6tMF0LChKcyjVTif9cKwTccj3AAeEVl/hb1PFINKJz6saqqXzy/bdz6+2vJpuo4b0ulsqhciW4UusdZPkcpA5xecLocyBuQa1CZpRKCdes7+KRHxxABDUj88p1XRWdGKnGLQvlA7dQZbhmDZ1R9d9E6HJOGK+m+iuvv5yPfOjNhKlZvFvEeSxA0g6Vja0MfgqULAIWkHwXcWIf1qiCugVDoV4PrFvXgWWRf996mHLBSYgEFTZdUNbvDU/GvvnywQlW9PTggJia/6JT1oPE2XrQS1ZW+PSf/QaWBsRODjIU1jRzwOk0ahbB5XAXXofFbFEhvRNmqnX+4O1X8oabX87YZCrOiSIojgevWUPXfK74YgH8k0+SbVjt3+ccv5lFMhVcIzX+/ANvovviLmI9RXWxGY3NOt62Ek7y0kvC4dBAOy5H27pa91s8bMyMj911LS/rytNITQ2iU9an5r8IWGuC5w2BZtyvdm9wKg9GI0u8uqGRVO5+x828892tkreY6yMQUyiuhcLFzUR4uk2iBSTXDukEoVUSF/IqkRNLYynvNAtk3nH1iorI9mftiZ4e/IEDzXzg5jY5V1/KymjuewglVZGpmUyXXPKOvYVrJj9JWi96BrpkAfGlZkm0uHCPcDQf1DKu3riCoZEZnn5uhHLBaYhkTuWXuttly/Znbd/RfDB3Oi0N/gFVVpoRs2Cq6rj3I2+hVCkiISKqHEcjxw1tlb4LIdc1p/ro6Q11EDOkvAptX98sj6qLgpQ6odEI3PPua9mwtp3JmQxVUQND5IHLLuNCmh2juh7wB8Besdrd6538TkspX5sNfPqDt9Hzi1eRTUyhykkQNoBFpLIBNAeWNquBZac/YgYSEZcjHdmFRcNiXHBgRpoGCm3KdZd18NiWQ2SZCRBVqUgmr1lbtG8MTJH5J8HuANkBXS2HNTNQJ4TxQ8Q9P6A6mbZqvi1et0Uo14fRXP6EDu60V/yckk5P079n35LuHSKU8sLIYIpTwYjNfsUAo1xztAGzMqd1jBvX+O97xy+HQBqNJE0DD374ldxyVSej1RTvF+n5RbAsI9/VTeHlqyALZ27JNBrkcgzu3MFwfx8uyTVnaQGICQZtiTA1G7n7/oMMjGYU8xoAF42hmGZX7hlgGJqObUe5S7Ls7SHYNqckTgneK+/9q+fZvmeS9lJCCCycAxDEOdLpKSzNWtCiZ2Y4T1abpTo8gvrkWMafb0SEnFem68aHvjbIwFigmNdo4AzGQuRXW8Y7IOrc9ardLzCSEDbFaD8WcInXMDmd8a57d3LgcI1y0RGCLeynqsS0QTo53tT2DISBmYH3VAcHaNRmUNVFlxKcggrc8+AgOw/MUspLjM3XGAuBTXsPZluPlvwXg1AE3I4+xgLhbRHGzMwV8i6OT6X84d/uZmIqoy2nHL3jvEtVqjQmx7GQLVqulk7EQmw0GB8YQJ1b0PWP/rUtUT777SGe2V+jo+gsRMwpGs3u3HMw23b99STMWTN8sZwBcHv62B8Dm4CxaKbloo8/3TvJu+7dSSMzvF9IhOZiXVabIcxMzYmwU55+8J6Z0RFmqhOIW7h7jxEqBeUzjw7xyFMTtBfVQrSgigtR7uztC5t7wG/fTnqyZsgAN1KNB1dU9AlVfjsavtTmbN+hmoxUG7zplgtJg2E23yQ3O0GLkVx71+nv2agy2NtLozaNLNAMhQhdZcfDWyb40uOjdJYcIRKc4kPgPb392Rdolvtsqe2wXQ/Jzmrsv6CdQ6rylhCJpYKTbb1VGZ5Iue3GC2ikcV4yFBFimpIrVZAkd+odofPUp6oc2bd3QeOzaHQUHd96uspfPjpEOa9EI3MOH6Ld39sfPt6zgPGLrggNQOwBv71qP+1udy+o8OYYCaWCky07J6Sr7Hndq1cwMxPmaY4EiwFUSModTf9cbj4wg8QzvG8v0+NjqPPzznxn0fHM/hof/8Zhcl5ByJzis2Bf7O0Pd7VmPpzSktgBiNdDsmMibutq14nE88YQyEptzj3x0xG62xNuuqKTmdkTRRARYpaSq3QsGruLuX42O8vgnt5mqM0HOm3Krr5Z/vTBQUIwnErqHEkIPNzbH95xB7hdzeR+ymuCDID1gP9JNW7pqsgl3smNBsE71ceeGuLyVUWu3dDB1EzAzRVBFctSXJLgiuVleYGZIUnCeH8f44MDOO/noTzl0GiDP/ryC0zPRnJegig+RtuWSHjbkQkau5awJbWkqTnQAqWRqj26oiKXqMoNIJlzov+1Y5wbNnSw7qICtXqc4wnSWtTJSCodJ+8iX+w9ITDY20vI0uOEiwb5FuV99OuHeWE0pXCM8mxbQtjU2ixd0u7Qcn3TjVTt0e52fZ1TLhPRdKYe3XefHuYXXtnFqgvaqDXmiNCq4UmhiOYLS0uGZpAkTA8PMXTg5+ic2Y8GXoUsGH/y1QGe65+l0qbBDGfGUNYIr919iJGjlHem9/iPITNZ9vYQbZuIJYW8hvHplA98fg/j0ynF/FxGaGJyfWJ0eRtRZowePHhcxJg1Ca8tJ/z1d4Z59uezdBRcjIajhbj7BhmaS3ln45BDnIvMFu3HFs1VCj7sOjDF7396J5O1QHIMlAxRJZuZJs7WlgZGzlOfrDI9OtLM/C3yM5oNzl/88xD/sq1KZ0lj1vxsXsQ9m6c8jkNma9Ki6yj5uHV3lY9+eR/FNtc8NdFqkS0G6tXR1krvSdzfKWP9/YQ5KB0irCg7HtoywcM/GqezpE3ElYURl2Vsep5yhz4ywWiLFt9qRrFUcPHZn03KkbFGE5SyiNgySuI8pS+L0FFUHnlqgr/5zgjtBbVoBBV8NLmzty/7Wg/4Hw0s72DE6QqwIDIX88627JyQehq5/ZYLma4F1J28JM5X+rJgrKh4Hn9mik9uPkIxpxgtxI2LI+65EGBeZI5GLLU52bp7XLorCbdc2cn0bJMRYpY1vWAhfJ5T+oIJ7UXHzr5ZPvHNw0hzwXPJiHuuBJgfmSEkTuVftw7Lxd1t3HRFB9OzEUKDpG2ekjin9A0f+DmmjlKbsm+gzvu/MsBMPZJ4yUTwYYmIe84EmA+ZvfJGIHMq7oc7xrjpik7WX1xsIrMZSXvniclQlcO9vdSmpynmPVO1wEe+PsjgWEoh71IVkrgMxD2nArwYmVdU5BKncqOqhkZm+t2tw9x8RQerVxaYnq7RVmk/vktsdX0De/eSyzlm6pEPfnWA3kN1ygUNsHzEPecCzI/M3JA4zSZngj61a5xfe+1KSjmhEYxcpaMpgAGJ58i+vdTGxyiXcnxq82F+tHuazpIP0XB2Coj7kggwHzKrcFku0XRovOGefn6C22+6gJxGXKEdVXes9A307qEtgfu+Ncx3fzJJZ8m1jD81xH0pj7uegMyGJeWCD9t7J3jvZ59HQoMwM4Gh4ByjLwxQcrN8/ntjbN4yTntRTxtxX2oPMECGJ5m5qMM2R5NbgVWFvAs/O1TT4WrKbdd1QbGDLMuoH9zLQz8c5kuPj9Fe0KOdxHgLcbedLePP9oHnE1aZo5nrLPv4te8P8uHPPYP6jCSd4puP93Hft0dpS8QMTM4A4r7UHrAwMkOx2ObiU7uqsrZTmRwZ4UN/vx/v1ZwShDODuOfbeX8HhA2r/I3O8QOgLURQouYTZboOiacFOryntz+7/1QOPp/PZ/7D9ZDsOZhtsxjvFmm2B4jabNo0XgUfo93f25/d33OOjD8XIbAoMhsEEYJTkuwMI+55e10PCcCG1f59V63zdtU6b69Y7R+C5m8RzqOf4Zy9vNNycTaudg9cscY9u3YtnXO2g/9fXEdnWa+8kPJ59gOs/10/evq/YPhLavz/AGo/7iAg/W73AAAAAElFTkSuQmCC"):gmatch("[%w+/]") do
					buf = (buf * 64 + t[ch]) % 16777216
					bits += 6
					if bits >= 8 then bits -= 8 out[#out + 1] = string.char(math.floor(buf / 2 ^ bits) % 256) end
				end
				if makefolder and isfolder and not isfolder("RenVersal") then makefolder("RenVersal") end
				writefile("RenVersal/gem_v1.png", table.concat(out))
				return (getcustomasset or getsynasset)("RenVersal/gem_v1.png")
			end)
			gemId = ok and id or false
			return gemId or nil
		end
		function U.tagSize() return 30, 27 end
		local function ensureTag(plr, tier)
			local ch = plr.Character
			local head = ch and ch:FindFirstChild("Head")
			if not head then return end
			local prem = tier ~= "Free"
			local ex = tags[plr]
			if ex and ex.bb.Parent == head and ex.prem == prem then return end
			if ex then dropTag(plr) end
			local bb = tagged("BillboardGui")
			bb.Name, bb.Adornee, bb.Size = "rvTag", head, UDim2.fromOffset(U.tagSize())
			bb.StudsOffsetWorldSpace, bb.SizeOffset = Vector3.new(0, 1.1, 0), Vector2.new(0, 0.5)
			bb.AlwaysOnTop, bb.MaxDistance, bb.LightInfluence = true, math.huge, 0
			bb.Parent = head
			local im = make("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.587), Size = UDim2.fromScale(0.615, 0.696), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, Image = (((getgenv and getgenv()) or _G).__rvLogo or "rbxassetid://106917090788608") }, bb)
			task.delay(5, function()
				if im.Parent and not im.IsLoaded then im.Image = "rbxthumb://type=Asset&id=106917090788608&w=150&h=150" end
			end)
			if prem then
				local at = { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.827, 0.196), Size = UDim2.fromScale(0.346, 0.348), BackgroundTransparency = 1, ZIndex = 3 }
				local id = gemAsset()
				if id then
					at.Image = id
					make("ImageLabel", at, bb)
				else
					at.Size, at.Rotation, at.BackgroundTransparency, at.BackgroundColor3, at.BorderSizePixel = UDim2.fromScale(0.192, 0.217), 45, 0, Color3.fromRGB(255, 208, 92), 0
					make("Frame", at, bb)
				end
			end
			tags[plr] = { bb = bb, prem = prem }
		end
		U.tagKill = function() for p in pairs(tags) do dropTag(p) end end

		-- premium holders (bought or granted), refreshed every minute
		task.spawn(function()
			while alive() do
				if not U.offline and U.fb then
					local d, ok = U.fb("GET", "access")
					if ok and type(d) == "table" then
						local m, now = {}, U.serverNow()
						for uid, v in pairs(d) do
							if type(v) == "table" and v.n and (type(v.exp) ~= "number" or v.exp > now) then m[tostring(uid)] = true end
						end
						U.premMap = m
					end
					task.wait(60)
				else
					task.wait(2)
				end
			end
		end)

		task.spawn(function()
			local seen, last = {}, -99
			while alive() do
				if not U.offline and os.clock() - last > 3 and state.rvTag ~= false then
					last = os.clock()
					local list = U.presenceList and U.presenceList(true)
					if type(list) == "table" then
						seen = {}
						for _, it in ipairs(list) do seen[tonumber(it.uid) or 0] = it end
					end
				end
				if state.tagMine ~= false then ensureTag(player, U.tierOf(player.UserId)) else dropTag(player) end
				for _, plr in ipairs(Players:GetPlayers()) do
					if plr ~= player then
						local it, uid = seen[plr.UserId], plr.UserId
						local show = false
						if state.rvTag ~= false then
							if CONFIG.CREATORS[uid] then
								-- creators are always marked, unless they switched their own tag off
								show = not (it and tonumber(it.tg) == 0)
							else
								show = it ~= nil and tostring(it.j) == tostring(game.JobId) and tonumber(it.tg) ~= 0
							end
						end
						if show then
							local tier = U.tierOf(uid)
							if tier == "Free" and it and tonumber(it.x) == 1 then tier = "Premium" end
							ensureTag(plr, tier)
						else
							dropTag(plr)
						end
					end
				end
				for plr in pairs(tags) do if not plr.Parent then dropTag(plr) end end
				task.wait(0.4)
			end
			U.tagKill()
		end)
		task.spawn(function()
			while alive() do
				for plr, t in pairs(tags) do
					local head, cam = t.bb.Parent, workspace.CurrentCamera
					-- own tag hides in first person
					if plr == player and head and cam and head:IsA("BasePart") then t.bb.Enabled = (cam.CFrame.Position - head.Position).Magnitude > 2 end
				end
				task.wait(0.1)
			end
		end)
	end)()

	function U.presenceAll()
		if not PURL then return nil, "nourl" end
		local d = purl("GET", "presence")
		if type(d) ~= "table" then return nil, "fail" end
		local out = {}
		for uid, v in pairs(d) do
			if type(v) == "table" and type(v.t) == "number" then
				out[#out + 1] = { uid = uid, n = v.n, d = v.d, g = v.g, j = v.j, k = tonumber(v.k) or 0, e = v.e, t = v.t }
			end
		end
		return out
	end
	function U.announce(text)
		if not PURL then return false end
		local r = purl("PUT", "announce", { id = nowMs(), text = text, from = player.DisplayName })
		return r ~= nil
	end
	-- ---------- search player (username / UserId) + status + join ----------
	local function rtrim(s) return (tostring(s):gsub("^%s+", ""):gsub("%s+$", "")) end
	U.apiErr = ""
	local apiCache = {}
	local function apiJson(method, url, body)
		local ck = (method == "GET") and url or nil
		if ck then
			local c = apiCache[ck]
			if c and os.clock() - c.t < 20 then return c.d end
		end
		local req = httpReq()
		local hosts = { url }
		local px = url:gsub("roblox%.com", "roproxy.com")
		if px ~= url then hosts[2] = px end
		local js = body and HttpService:JSONEncode(body) or nil
		local res, lastd
		local started, finished = #hosts, 0
		for i, u in ipairs(hosts) do
			task.spawn(function()
				local d
				if req then
					local ok, rs = pcall(req, { Url = u, Method = method, Headers = { ["Content-Type"] = "application/json" }, Body = js })
					if ok and type(rs) == "table" and type(rs.Body) == "string" then
						local dd = jdecode(rs.Body)
						if type(dd) == "table" and dd.errors == nil then d = dd else lastd = dd or lastd U.apiErr = "HTTP " .. tostring(rs.StatusCode or "?") .. (i == 2 and " (proxy)" or "") end
					else
						U.apiErr = ok and "empty response" or tostring(rs):sub(1, 60)
					end
				else
					U.apiErr = "executor without request function"
				end
				if not d and method == "GET" then
					local ok, bd = pcall(function() return __rvT1_1.get(u) end)
					if ok and type(bd) == "string" then
						local dd = jdecode(bd)
						if type(dd) == "table" and dd.errors == nil then d = dd end
					end
				end
				if d and not res then res = d end
				finished = finished + 1
			end)
		end
		local t0 = os.clock()
		while not res and finished < started and os.clock() - t0 < 12 do task.wait(0.02) end
		if res and ck then apiCache[ck] = { d = res, t = os.clock() } end
		return res or lastd
	end
	function U.ago(t)
		local s = math.max(0, os.time() - (tonumber(t) or 0))
		if s < 90 then return "just now" end
		if s < 3600 then return math.floor(s / 60) .. " min ago" end
		if s < 86400 then return math.floor(s / 3600) .. " hr ago" end
		if s < 86400 * 60 then return math.floor(s / 86400) .. " d ago" end
		return math.floor(s / 2592000) .. " mo ago"
	end
	function U.resolve(q)
		q = rtrim(q or "")
		if q == "" then return nil, "empty" end
		-- check players in this server first (instant, no API)
		do
			local ql, nq, part, nPart = q:lower(), tonumber(q), nil, 0
			for _, pl in ipairs(Players:GetPlayers()) do
				local n, d = pl.Name:lower(), pl.DisplayName:lower()
				if pl.UserId == nq or n == ql or d == ql then return { uid = pl.UserId, name = pl.Name, display = pl.DisplayName } end
				if #ql >= 3 and (n:sub(1, #ql) == ql or d:sub(1, #ql) == ql) then part, nPart = pl, nPart + 1 end
			end
			if part and nPart == 1 then return { uid = part.UserId, name = part.Name, display = part.DisplayName } end
		end
		local uid, name, display = tonumber(q), nil, nil
		if uid then
			local ok, n = pcall(function() return Players:GetNameFromUserIdAsync(uid) end)
			if ok and n then
				name = n
			else
				local d = apiJson("GET", "https://users.roblox.com/v1/users/" .. uid)
				if type(d) == "table" and d.name then name, display = d.name, d.displayName else return nil, "UserId not found" end
			end
		else
			local idA, enB, dB, doneA, doneB
			task.spawn(function()
				local okA, idv = pcall(function() return Players:GetUserIdFromNameAsync(q) end)
				if okA and idv then idA = idv end
				doneA = true
			end)
			task.spawn(function()
				dB = apiJson("POST", "https://users.roblox.com/v1/usernames/users", { usernames = { q }, excludeBannedUsers = false })
				local e1 = type(dB) == "table" and type(dB.data) == "table" and dB.data[1]
				if type(e1) == "table" and e1.id then enB = e1 end
				doneB = true
			end)
			local tR = os.clock()
			while not idA and not enB and not (doneA and doneB) and os.clock() - tR < 12 do task.wait(0.02) end
			local ok, id = idA ~= nil, idA
			local d = dB
			if ok and id then
				uid = id
				if enB and enB.id == id then name, display = enB.name, enB.displayName else name = q end
			else
				local en = enB
				if type(en) == "table" and en.id then
					uid, name, display = en.id, en.name, en.displayName
				else
					local sd = apiJson("GET", "https://users.roblox.com/v1/users/search?limit=10&keyword=" .. HttpService:UrlEncode(q))
					local hit
					if type(sd) == "table" and type(sd.data) == "table" then
						for _, u in ipairs(sd.data) do
							if type(u.name) == "string" and u.name:lower() == q:lower() then hit = u break end
						end
					end
					if hit then
						uid, name, display = hit.id, hit.name, hit.displayName
					else
						return nil, "username not found" .. ((d == nil and U.apiErr ~= "") and (" (Roblox API not responding: " .. U.apiErr .. ")") or "")
					end
				end
			end
		end
		return { uid = uid, name = name, display = display or name }
	end
	-- search similar names (for suggestions if the exact username is not found)
	function U.search(q)
		q = rtrim(q or "")
		if q == "" then return {} end
		local d = apiJson("GET", "https://users.roblox.com/v1/users/search?limit=10&keyword=" .. HttpService:UrlEncode(q))
		local out = {}
		if type(d) == "table" and type(d.data) == "table" then
			for _, u in ipairs(d.data) do out[#out + 1] = { uid = u.id, name = u.name, display = u.displayName or u.name } end
		end
		return out
	end
	local gameNameCache = {}
	local function gameNameOf(pid)
		pid = tonumber(pid)
		if not pid then return nil end
		if gameNameCache[pid] then return gameNameCache[pid] end
		local ok, n = pcall(function() return game:GetService("MarketplaceService"):GetProductInfo(pid).Name end)
		if ok and n then gameNameCache[pid] = n return n end
	end
	U.fdbg = ""
	local function friendsRaw()
		local ok, list = pcall(function() return player:GetFriendsOnlineAsync(200) end)
		local err1 = (not ok) and tostring(list) or nil
		if not ok or type(list) ~= "table" then ok, list = pcall(function() return player:GetFriendsOnline(200) end) end
		local good = ok and type(list) == "table"
		local on = 0
		if good then for _, f in ipairs(list) do if f.IsOnline then on = on + 1 end end end
		U.fdbg = good and string.format("friends list read: %d (online %d)", #list, on) or ("failed to read friends list: " .. tostring(err1 or list))
		return good and list or {}
	end
	function U.friends()
		local out = {}
		for _, f in ipairs(friendsRaw()) do
			if f.IsOnline then
				local jobOk = type(f.GameId) == "string" and f.GameId ~= ""
				out[#out + 1] = {
					uid = f.VisitorId, name = f.UserName, display = f.DisplayName or f.UserName,
					place = tonumber(f.PlaceId), job = jobOk and f.GameId or nil, loc = f.LocationType, where = f.LastLocation,
					ingame = (f.LocationType == 1 or f.LocationType == 4 or f.PlaceId ~= nil),
				}
			end
		end
		for _, f in ipairs(out) do f.game = f.place and gameNameOf(f.place) or nil end
		table.sort(out, function(a, b) return (a.ingame and 1 or 0) > (b.ingame and 1 or 0) end)
		return out
	end
	function __rvT1_2.ksInit(pass, salt)
		local s = { 0x9E3779B9, 0x243F6A88, 0xB7E15162, 0x85EBCA6B }
		local str = salt .. "|" .. pass
		for r = 1, 3000 do
			for i = 1, #str do
				local k = (r + i) % 4 + 1
				s[k] = bit32.bxor(bit32.lrotate(s[k], 5), str:byte(i) + r)
				s[k] = (s[k] * 40503 + s[k % 4 + 1]) % 4294967296
			end
		end
		return s
	end
	local function ksNext(s)
		local t = s[1]
		t = bit32.bxor(t, bit32.lshift(t, 11))
		t = bit32.bxor(t, bit32.rshift(t, 8))
		s[1], s[2], s[3] = s[2], s[3], s[4]
		local w = bit32.bxor(s[4], bit32.rshift(s[4], 19), t)
		s[4] = w
		return bit32.band(bit32.bxor(w, bit32.rshift(w, 13)), 255)
	end
	local function ksCrypt(pass, salt, data, dec)
		local s = __rvT1_2.ksInit(pass, salt)
		for _ = 1, 64 do ksNext(s) end
		local out = table.create(#data)
		if dec then
			for i = 1, #data, 2 do out[#out + 1] = string.char(bit32.bxor(tonumber(data:sub(i, i + 1), 16) or 0, ksNext(s))) end
			return table.concat(out)
		end
		for i = 1, #data do out[i] = string.format("%02x", bit32.bxor(data:byte(i), ksNext(s))) end
		return table.concat(out)
	end
	local ckOwner = tostring(game:GetService("Players").LocalPlayer.UserId)
	local sealBase, opened = nil, {}
	local function seal(data, salt, dec)
		sealBase = sealBase or __rvT1_2.ksInit(ckOwner, "rvck")
		local st = { bit32.bxor(sealBase[1], salt), sealBase[2], sealBase[3], sealBase[4] }
		for _ = 1, 32 do ksNext(st) end
		local out = {}
		if dec then
			for i = 1, #data, 2 do out[#out + 1] = string.char(bit32.bxor(tonumber(data:sub(i, i + 1), 16) or 0, ksNext(st))) end
		else
			for i = 1, #data do out[i] = string.format("%02x", bit32.bxor(data:byte(i), ksNext(st))) end
		end
		return table.concat(out)
	end
	-- ---------- cookie akun (opsional, lokal): presence lengkap seperti di web Roblox ----------
	-- Stored only in the executor's local file (ckcb20ce.txt), NOT in config/Firebase/logs, and only sent to *.roblox.com (never to a proxy).
	local COOKIE_FILE = "ckcb20ce.txt"
	local function cleanCookie(c)
		c = tostring(c or ""):gsub("^%s+", ""):gsub("%s+$", ""):gsub('^"', ""):gsub('"$', "")
		c = c:gsub("^%.?ROBLOSECURITY=", "")
		return c
	end
	-- Get the account cookie from the executor (runtime/memory ONLY — not written into the script code)
	function U.grabCookie()
		local found = nil
		local function accept(c)
			c = cleanCookie(c)
			if type(c) == "string" and #c > 50 then found = c return true end
			return false
		end
		for _, fn in ipairs({
			function() return getcookie and getcookie(".ROBLOSECURITY") end,
			function() return getcookie and getcookie("ROBLOSECURITY") end,
			function() return getcookie and getcookie("https://www.roblox.com") end,
			function() return getcookie and getcookie("https://roblox.com") end,
			function() return get_cookie and get_cookie(".ROBLOSECURITY") end,
			function() return GetCookie and GetCookie(".ROBLOSECURITY") end,
		}) do
			local ok, v = pcall(fn)
			if ok and accept(v) then return found, "getcookie" end
		end
		do
			local ok, t = pcall(function() return getcookies and getcookies() end)
			if ok and type(t) == "table" then
				for _, k in ipairs({ ".ROBLOSECURITY", "ROBLOSECURITY" }) do
					if accept(t[k]) then return found, "getcookies" end
				end
				for _, v in pairs(t) do
					if type(v) == "string" and (#v > 80 or v:find("WARNING:-DO-NOT-SHARE", 1, true)) then
						if accept(v) then return found, "getcookies" end
					end
				end
			elseif ok and type(t) == "string" then
				local m = t:match("%.ROBLOSECURITY=([^;]+)") or t:match("ROBLOSECURITY=([^;]+)")
				if accept(m or t) then return found, "getcookies" end
			end
		end
		pcall(function()
			if syn and type(syn) == "table" and syn.get_cookie then
				accept(syn.get_cookie(".ROBLOSECURITY"))
			end
		end)
		if found then return found, "syn" end
		pcall(function()
			local req = httpReq()
			if not req then return end
			local ok, r = pcall(req, { Url = "https://www.roblox.com/home", Method = "GET" })
			if ok and type(r) == "table" then
				if type(r.Cookies) == "table" then
					accept(r.Cookies[".ROBLOSECURITY"] or r.Cookies["ROBLOSECURITY"])
				end
			end
		end)
		if found then return found, "request" end
		return nil, "executor doesn't expose the cookie — paste it manually or use an executor that supports getcookie"
	end
	function U.cookieMask(c)
		c = tostring(c or "")
		if #c < 16 then return "(empty)" end
		return c:sub(1, 8) .. "…" .. c:sub(-6) .. " (" .. #c .. " char)"
	end
	U.cookie = nil
	U.cookieSource = nil
	-- local file (not from the script)
	pcall(function()
		if isfile and readfile and isfile(COOKIE_FILE) then
			local raw = readfile(COOKIE_FILE)
			local uid, body = raw:match("^u(%d+)\n(.*)$")
			local c = cleanCookie(body or raw)
			if (uid == nil or uid == ckOwner) and #c > 50 then
				U.cookie, U.cookieSource = c, "file"
				if uid == nil and writefile then writefile(COOKIE_FILE, "u" .. ckOwner .. "\n" .. c) end
			end
		end
	end)
	-- auto fetch from the executor → memory only (no writefile, not in the .lua)
	if not U.cookie then
		local c, src = U.grabCookie()
		if c then U.cookie = c U.cookieSource = "executor:" .. tostring(src) end
	end
	function U.setCookie(c, src)
		c = cleanCookie(c)
		if c == "" then
			U.cookie = nil
			U.cookieSource = nil
			pcall(function()
				if delfile and isfile and readfile and isfile(COOKIE_FILE) then
					local uid = readfile(COOKIE_FILE):match("^u(%d+)\n")
					if uid == nil or uid == ckOwner then delfile(COOKIE_FILE) end
				end
			end)
			return true
		end
		if #c < 50 then return false, "cookie too short" end
		U.cookie = c
		U._poolDirty = true
		U.cookieSource = src or "manual"
		-- auto from the executor: do not write to disk; manual/save: local file allowed
		if src ~= "executor" and writefile then pcall(writefile, COOKIE_FILE, "u" .. ckOwner .. "\n" .. c) end
		return true
	end
	local function authReq1(method, url, body, ckx)
		if not ckx then return nil, "no cookie" end
		if not url:match("^https://[%w%-%.]*roblox%.com/") then return nil, "host is not roblox.com" end
		local req = httpReq()
		if not req then return nil, "executor without request" end
		local hdr = { ["Content-Type"] = "application/json", Cookie = ".ROBLOSECURITY=" .. ckx, ["User-Agent"] = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/124.0 Safari/537.36", Referer = "https://www.roblox.com/", Origin = "https://www.roblox.com" }
		local js = body and HttpService:JSONEncode(body) or nil
		local variant = 1
		local function go()
			local o = { Url = url, Method = method, Headers = hdr, Body = js }
			if variant == 2 then o.Cookies = { [".ROBLOSECURITY"] = ckx } end
			return pcall(req, o)
		end
		local ok, res = go()
		if ok and type(res) == "table" and tonumber(res.StatusCode) == 401 then variant = 2 ok, res = go() end
		if ok and type(res) == "table" and tonumber(res.StatusCode) == 403 and type(res.Headers) == "table" then
			local tok
			for k, v in pairs(res.Headers) do if tostring(k):lower() == "x-csrf-token" then tok = v end end
			if tok then hdr["X-CSRF-TOKEN"] = tok ok, res = go() end
		end
		if not ok or type(res) ~= "table" then return nil, "request failed" end
		local d = type(res.Body) == "string" and jdecode(res.Body) or nil
		return d, "HTTP " .. tostring(res.StatusCode or "?")
	end
	-- multi-cookie rotation: if state.ckMulti is active, each request uses the next cookie (those hit by 429/401 are skipped temporarily)
	U._badUntil, U._rr = {}, 0
	function U.cookiePool()
		if not U._pool or U._poolDirty then
			local pool, seen = {}, {}
			local function add(c) if c and c ~= "" and not seen[c] then seen[c] = true pool[#pool + 1] = c end end
			add(U.cookie)
			for _, e in ipairs(U.ckLoad()) do add(e.c) end
			U._pool, U._poolDirty = pool, false
		end
		return U._pool
	end
	function U.cookieCur()
		if not state.ckMulti then return U.cookie end
		local pool = U.cookiePool()
		if #pool == 0 then return U.cookie end
		local now = os.clock()
		for _ = 1, #pool do
			U._rr = U._rr % #pool + 1
			local c = pool[U._rr]
			if (U._badUntil[c] or 0) < now then return c end
		end
		return pool[1]
	end
	function U.cookieBad(c, secs) if c then U._badUntil[c] = os.clock() + (secs or 30) end end
	local function authReq(method, url, body)
		local tries = state.ckMulti and math.min(#U.cookiePool(), 4) or 1
		local d, info
		for _ = 1, math.max(1, tries) do
			local ck = U.cookieCur()
			d, info = authReq1(method, url, body, ck)
			if type(info) == "string" and (info:find("429") or info:find("401")) then
				U.cookieBad(ck, info:find("429") and 25 or 600)
			else
				break
			end
		end
		return d, info
	end
	function U.cookieTestFor(c)
		local d, info = authReq1("GET", "https://users.roblox.com/v1/users/authenticated", nil, c)
		if type(d) == "table" and d.name then return true, d.name end
		return false, tostring(info)
	end
	U.cleanCookie = cleanCookie
	function U.cookieTest()
		local d, info = authReq("GET", "https://users.roblox.com/v1/users/authenticated")
		if type(d) == "table" and d.name then return true, d.name end
		return false, tostring(info)
	end
	local CK_LIST = "ckcb20ces.json"
	function U.ckLoad()
		local out = {}
		pcall(function()
			if isfile and readfile and isfile(CK_LIST) then
				local d = jdecode(readfile(CK_LIST))
				if d and type(d.list) == "table" then
					local legacy = false
					for _, e in ipairs(d.list) do
						if type(e) == "table" then
							local row = { n = e.n, t = e.t, o = e.o, k = e.k, x = e.x }
							if e.c then
								row.c, row.o, legacy = e.c, ckOwner, true
							elseif e.o == ckOwner and e.x then
								opened[e.x] = opened[e.x] or seal(e.x, tonumber(e.k) or 0, true)
								row.c = opened[e.x]
							else
								row.locked = true
							end
							out[#out + 1] = row
						end
					end
					if legacy and U.ckMigrate then U.ckMigrate(out) end
				end
			end
		end)
		return out
	end
	local function ckSave(l)
		U._poolDirty = true
		local disk = {}
		for _, e in ipairs(l) do
			local row = { n = e.n, t = e.t, o = e.o or ckOwner, k = e.k, x = e.x }
			if e.c and not row.x then
				row.k = math.random(1, 2147483647)
				row.x = seal(e.c, row.k, false)
				opened[row.x] = e.c
				e.o, e.k, e.x = row.o, row.k, row.x
			end
			disk[#disk + 1] = row
		end
		if writefile then pcall(writefile, CK_LIST, HttpService:JSONEncode({ list = disk })) end
		if U.ckAutoPush then U.ckAutoPush() end
	end
	function U.ckMigrate(l) U.ckMigrate = nil ckSave(l) end
	function U.ckClear() ckSave({}) end
	function U.ckAdd(name, c)
		c = cleanCookie(c)
		local l = U.ckLoad()
		for i, e in ipairs(l) do if e.c == c then table.remove(l, i) break end end
		table.insert(l, 1, { n = name, c = c, t = os.time() })
		while #l > 300 do table.remove(l) end
		ckSave(l)
	end
	function U.ckDel(i) local l = U.ckLoad() table.remove(l, i) ckSave(l) end
	function U.ckUse(i)
		local l = U.ckLoad()
		local e = l[i]
		if not (e and e.c) then return false end
		U.setCookie(e.c)
		e.t = os.time()
		table.remove(l, i)
		table.insert(l, 1, e)
		ckSave(l)
		return true, e.n
	end
	-- ---------- cookie sync between devices: ALWAYS encrypted with your own password; the password is only in the device's local file, not in the cloud / script ----------
	local CK_PASS_FILE = "ckcb20cp.txt"
	local ckUid = tostring(game:GetService("Players").LocalPlayer.UserId)
	function U.ckPassGet()
		local p = ""
		pcall(function() if isfile and readfile and isfile(CK_PASS_FILE) then p = readfile(CK_PASS_FILE) end end)
		return p
	end
	function U.ckPassSet(p)
		p = tostring(p or "")
		pcall(function()
			if p == "" then if delfile and isfile and isfile(CK_PASS_FILE) then delfile(CK_PASS_FILE) end
			elseif writefile then writefile(CK_PASS_FILE, p) end
		end)
	end
	function U.ckCloudPush(pass)
		pass = tostring(pass or "")
		if #pass < 8 then return false, "Password must be at least 8 characters" end
		if not (CONFIG.PRESENCE_URL and U.fb) then return false, "cloud unavailable" end
		local l, out = U.ckLoad(), {}
		for i, e in ipairs(l) do if e.c and #out < 40 then out[#out + 1] = { n = e.n, c = e.c, t = e.t } end end
		local plain = "CKv1:" .. HttpService:JSONEncode({ list = out, cur = U.cookie })
		local salt = string.format("%08x%08x", math.random(0, 2147483647), math.random(0, 2147483647))
		local _, ok = U.fb("PUT", "ckc/" .. ckUid, { t = os.time(), s = salt, v = ksCrypt(pass, salt, plain) })
		return ok and true or false, ok and #out or "failed to send"
	end
	function U.ckCloudPull(pass)
		pass = tostring(pass or "")
		if #pass < 8 then return false, "Password must be at least 8 characters" end
		if not (CONFIG.PRESENCE_URL and U.fb) then return false, "cloud unavailable" end
		local d, ok = U.fb("GET", "ckc/" .. ckUid)
		if not ok then return false, "failed to fetch" end
		if type(d) ~= "table" or type(d.v) ~= "string" then return false, "no cookie in the cloud yet" end
		local plain = ksCrypt(pass, tostring(d.s or ""), d.v, true)
		if plain:sub(1, 5) ~= "CKv1:" then return false, "wrong password" end
		local js = jdecode(plain:sub(6))
		if type(js) ~= "table" then return false, "data rusak" end
		local have, n = {}, 0
		local l = U.ckLoad()
		for _, e in ipairs(l) do if e.c then have[e.c] = true end end
		for _, e in ipairs(type(js.list) == "table" and js.list or {}) do
			if type(e) == "table" and type(e.c) == "string" and #e.c > 50 and not have[e.c] then
				l[#l + 1] = { n = tostring(e.n or "?"), c = e.c, t = tonumber(e.t) or os.time() }
				have[e.c] = true
				n += 1
			end
		end
		if n > 0 then
			table.sort(l, function(a, b) return (a.t or 0) > (b.t or 0) end)
			ckSave(l)
		end
		if not U.cookie and type(js.cur) == "string" and #js.cur > 50 then U.setCookie(js.cur, "cloud") end
		return true, n
	end
	-- automatic: if a password is already saved on this device, pull at start & push after changes
	task.spawn(function()
		task.wait(6)
		local p = U.ckPassGet()
		if #p >= 8 then pcall(U.ckCloudPull, p) end
	end)
	local ckPushTok = 0
	function U.ckAutoPush()
		local p = U.ckPassGet()
		if #p < 8 then return end
		ckPushTok += 1
		local my = ckPushTok
		task.delay(4, function() if my == ckPushTok then pcall(U.ckCloudPush, p) end end)
	end
	function U.authPresence(uid)
		local d, info = authReq("POST", "https://presence.roblox.com/v1/presence/users", { userIds = { uid } })
		local u = type(d) == "table" and type(d.userPresences) == "table" and d.userPresences[1]
		if type(u) == "table" then return { t = u.userPresenceType, place = u.placeId or u.rootPlaceId, job = u.gameId, loc = u.lastLocation, last = u.lastOnline, root = u.rootPlaceId } end
		return nil, info
	end
	-- ---------- search player in ALL servers of this game: parallel + avatar & identity match ----------
	U.fnd = {
		running = false, cancel = false, found = false, scanned = 0, total = 0, checked = 0, players = 0,
		status = "", hit = nil, uid = nil, paused = false,
		_seen = nil, _pending = nil, _scanPlace = nil, _target = nil, _incomplete = false,
	}
	function __rvT1_2.httpPost(url, body)
		local req = httpReq()
		if not req then return nil end
		local ok, r = pcall(req, { Url = url, Method = "POST", Headers = { ["Content-Type"] = "application/json" }, Body = HttpService:JSONEncode(body) })
		if ok and type(r) == "table" and type(r.Body) == "string" then return jdecode(r.Body) end
	end
	function U.findInGame(uid, onProgress, scanPlace, resume)
		-- Find v2 (2026): target headshot icon → match against ALL playerTokens in each server.
		-- DUAL path: (A) app/public API  (B) cookie-based Roblox WEB (.ROBLOSECURITY) so tokens
		-- are not just ~5 avatars like in the app UI. Presence is still the fastest path if joins are public.
		scanPlace = tonumber(scanPlace) or PLACE
		local F = U.fnd
		F.running = true
		F.cancel = false
		F.found = false
		F.hit = nil
		F.uid = uid
		F.paused = false
		if not resume then
			F.scanned, F.total, F.checked, F.players, F.incomplete = 0, 0, 0, 0, false
			F._seen, F._pending, F._scanPlace, F._target = {}, {}, scanPlace, nil
		else
			F._scanPlace = scanPlace
			F._seen = type(F._seen) == "table" and F._seen or {}
		end
		local lastP = 0
		local gname = (scanPlace ~= PLACE and gameNameOf(scanPlace)) or nil
		local function prog(t, force)
			if gname and tostring(gname) ~= "" then t = "[" .. tostring(gname) .. "] " .. t end
			F.status = t
			local now = os.clock()
			if onProgress and (force or now - lastP > 0.2) then lastP = now pcall(onProgress) end
		end
		local function finish(a, b)
			F.running = false
			return a, b
		end
		local function normUrl(u)
			if type(u) ~= "string" then return "" end
			local base = u:match("^(.-)%?") or u
			return base:lower()
		end

		-- ===== 1) target headshot (2 size: app + web sering beda cache) =====
		prog("Fetching target headshot icon...", true)
		local targetSet = {}
		local targetUrl = nil
		-- headshot + full body + bust (3 endpoint paralel size)
		local endpoints = {
			{ "https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds=%s&size=%s&format=Png&isCircular=false", { "150x150", "48x48", "60x60" } },
			{ "https://thumbnails.roblox.com/v1/users/avatar?userIds=%s&size=%s&format=Png&isCircular=false", { "150x150", "48x48" } },
			{ "https://thumbnails.roblox.com/v1/users/avatar-bust?userIds=%s&size=%s&format=Png&isCircular=false", { "150x150", "48x48" } },
		}
		local pending = 0
		for _, ep in ipairs(endpoints) do
			for _, size in ipairs(ep[2]) do
				pending = pending + 1
				task.spawn(function()
					for attempt = 1, 4 do
						if F.cancel then break end
						local body = http(string.format(ep[1], tostring(uid), size))
						local d = jdecode(body or "")
						local it = d and d.data and d.data[1]
						if it and it.state == "Completed" and type(it.imageUrl) == "string" and it.imageUrl ~= "" then
							targetSet[it.imageUrl] = true
							targetSet[normUrl(it.imageUrl)] = true
							if not targetUrl then targetUrl = it.imageUrl end
							break
						end
						task.wait(0.2)
					end
					pending = pending - 1
				end)
			end
		end
		local tWait = os.clock()
		while pending > 0 and os.clock() - tWait < 8 and not F.cancel do task.wait(0.05) end
		-- fallback rbxthumb (kadang beda CDN path)
		if targetUrl then
			targetSet["https://www.roblox.com/headshot-thumbnail/image?userId=" .. tostring(uid) .. "&width=150&height=150&format=png"] = true
		end
		if not targetUrl then return finish(nil, "target avatar failed to load") end
		F._target = targetUrl
		local function isTargetUrl(url)
			if type(url) ~= "string" then return false end
			return targetSet[url] == true or targetSet[normUrl(url)] == true
		end
		prog("Headshot OK · scan server (app + web)...", true)

		local function rGet(url, useCookie)
			local req = httpReq()
			local hdr = {
				["User-Agent"] = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/124.0 Safari/537.36",
				["Accept"] = "application/json",
				Referer = "https://www.roblox.com/games/" .. tostring(scanPlace),
				Origin = "https://www.roblox.com",
			}
			for try = 1, 8 do
				if F.cancel or F.found then return nil end
				if req then
					local ck = useCookie and (U.cookieCur and U.cookieCur() or U.cookie) or nil
					if ck and ck ~= "" then hdr["Cookie"] = ".ROBLOSECURITY=" .. ck else hdr["Cookie"] = nil end
					local opts = { Url = url, Method = "GET", Headers = hdr }
					if ck and ck ~= "" then
						opts.Cookies = { [".ROBLOSECURITY"] = ck }
					end
					local ok, r = pcall(req, opts)
					if ok and type(r) == "table" then
						local code = tonumber(r.StatusCode or r.status_code)
						if code == 429 then
							if ck and U.cookieBad then U.cookieBad(ck, 20) end
							task.wait(0.45 + try * 0.12)
						elseif type(r.Body) == "string" and #r.Body > 2 then
							return r.Body
						else
							task.wait(0.1 * try)
						end
					else
						task.wait(0.1 * try)
					end
				else
					local b = http(url)
					if b then return b end
					task.wait(0.12 * try)
				end
			end
			return http(url)
		end
		local function rPost(url, payload)
			local req = httpReq()
			if not req then return nil end
			local ok, r = pcall(req, {
				Url = url,
				Method = "POST",
				Headers = { ["Content-Type"] = "application/json", ["Accept"] = "application/json" },
				Body = HttpService:JSONEncode(payload),
			})
			if not ok or type(r) ~= "table" then return nil end
			local code = tonumber(r.StatusCode or r.status_code)
			if code == 429 then return nil, 429 end
			if type(r.Body) == "string" and #r.Body > 2 then
				return jdecode(r.Body)
			end
			return nil
		end

		-- fast presence (bonus, not the main reliance) — cookie = WEB path
		local lastPres = 0
		local function tryPresence()
			local now = os.clock()
			if now - lastPres < 0.9 then return nil end
			lastPres = now
			local job, place = nil, nil
			if U.cookie and U.cookie ~= "" then
				local pr = U.authPresence and U.authPresence(uid)
				if type(pr) == "table" and type(pr.job) == "string" and pr.job ~= "" then
					job, place = pr.job, tonumber(pr.place) or tonumber(pr.root)
				end
			end
			if not job then
				local okP, pd = pcall(apiJson, "POST", "https://presence.roblox.com/v1/presence/users", { userIds = { uid } })
				local u = okP and type(pd) == "table" and type(pd.userPresences) == "table" and pd.userPresences[1]
				if type(u) == "table" and type(u.gameId) == "string" and u.gameId ~= "" then
					job = u.gameId
					place = tonumber(u.placeId) or tonumber(u.rootPlaceId)
				end
			end
			if job then
				return { jobId = job, place = place or scanPlace, avatar = false, verified = true, fromPresence = true }
			end
			return nil
		end

		-- try presence first (instant)
		do
			local ph0 = tryPresence()
			if ph0 then
				F.hit = ph0
				F.found = true
				prog("KETEMU via presence · JobId " .. tostring(ph0.jobId):sub(1, 13) .. "…", true)
				return finish(ph0)
			end
		end

		-- ===== 2+3) scan pages + match tokens (APP public + WEB cookie) =====
		local t0 = os.clock()
		local tokenToServer = {}
		local queue = {} -- { token, playing }
		local inflight = 0
		local MAX_INFLIGHT = 40
		local foundHit = nil

		local function onMatch(server, verified)
			if foundHit or not server then return end
			foundHit = {
				jobId = server.id,
				place = scanPlace,
				playing = server.playing,
				maxPlayers = server.maxPlayers,
				avatar = true,
				verified = verified == true,
			}
			F.hit = foundHit
			F.found = true
			prog("KETEMU · headshot match · JobId " .. tostring(server.id):sub(1, 13) .. "… · " .. tostring(server.playing or "?") .. "/" .. tostring(server.maxPlayers or "?"), true)
		end

		local function runBatch(tokens)
			-- Headshot + full body + bust: app/web often differ in which one matches
			local payload = {}
			for _, tk in ipairs(tokens) do
				local base = tostring(tk)
				payload[#payload + 1] = {
					requestId = base .. "|H",
					type = "AvatarHeadShot",
					targetId = 0,
					token = tk,
					format = "png",
					size = "150x150",
				}
				payload[#payload + 1] = {
					requestId = base .. "|B",
					type = "Avatar",
					targetId = 0,
					token = tk,
					format = "png",
					size = "150x150",
				}
				payload[#payload + 1] = {
					requestId = base .. "|U",
					type = "AvatarBust",
					targetId = 0,
					token = tk,
					format = "png",
					size = "150x150",
				}
			end
			local data
			for try = 1, 6 do
				if F.cancel or F.found then break end
				local res, code = rPost("https://thumbnails.roblox.com/v1/batch", payload)
				if code == 429 then
					task.wait(0.35 + try * 0.15)
				elseif res and type(res.data) == "table" then
					data = res.data
					break
				else
					task.wait(0.12 * try)
				end
			end
			if data then
				for _, item in ipairs(data) do
					F.checked = (F.checked or 0) + 1
					if item.state == "Completed" and type(item.imageUrl) == "string" then
						if isTargetUrl(item.imageUrl) then
							local rid = tostring(item.requestId or "")
							local pure = rid:match("^(.-)|") or rid
							local sv = tokenToServer[pure]
							if sv then
								local ok2 = false
								-- verifikasi ulang headshot + body
								for _, typ in ipairs({ "AvatarHeadShot", "Avatar", "AvatarBust" }) do
									local res2 = select(1, rPost("https://thumbnails.roblox.com/v1/batch", {
										{
											requestId = pure,
											type = typ,
											targetId = 0,
											token = pure,
											format = "png",
											size = "150x150",
										},
									}))
									if res2 and type(res2.data) == "table" and res2.data[1]
										and res2.data[1].state == "Completed"
										and isTargetUrl(res2.data[1].imageUrl)
									then
										ok2 = true
										break
									end
								end
								onMatch(sv, ok2)
							end
						end
					elseif item.state == "Pending" then
						local rid = tostring(item.requestId or "")
						local pure = rid:match("^(.-)|") or rid
						if pure and tokenToServer[pure] then
							queue[#queue + 1] = { pure, tokenToServer[pure].playing or 0 }
						end
					end
				end
			else
				for _, tk in ipairs(tokens) do
					queue[#queue + 1] = { tk, tokenToServer[tk] and tokenToServer[tk].playing or 0 }
				end
			end
			inflight = math.max(0, inflight - 1)
		end

		local function pump()
			if #queue > 1 then
				table.sort(queue, function(a, b) return (a[2] or 0) > (b[2] or 0) end)
			end
			while inflight < MAX_INFLIGHT and #queue >= 1 and not F.cancel and not F.found do
				local batch = {}
				for _ = 1, math.min(100, #queue) do
					local row = table.remove(queue, 1)
					if row then batch[#batch + 1] = row[1] end
				end
				if #batch == 0 then break end
				inflight = inflight + 1
				task.spawn(runBatch, batch)
			end
		end

		-- presence background
		task.spawn(function()
			while F.running and not F.found and not F.cancel do
				local ph = tryPresence()
				if ph then
					foundHit = ph
					F.hit = ph
					F.found = true
					prog("KETEMU via presence (background)", true)
					return
				end
				task.wait(0.9)
			end
		end)

		local producers = 0
		local function ingestServer(sv)
			if type(sv) ~= "table" or type(sv.id) ~= "string" then return end
			if not F._seen[sv.id] then
				F._seen[sv.id] = true
				F.total = (F.total or 0) + 1
				F.players = (F.players or 0) + (tonumber(sv.playing) or 0)
			end
			local playing = tonumber(sv.playing) or 0
			-- playerTokens = ALL tokens the API gives (app often ≤5; web+cookie can be more)
			local toks = type(sv.playerTokens) == "table" and sv.playerTokens or {}
			-- some web responses use a "players" field with playerToken inside
			if type(sv.players) == "table" then
				for _, p in ipairs(sv.players) do
					if type(p) == "table" and type(p.playerToken) == "string" then
						toks[#toks + 1] = p.playerToken
					end
				end
			end
			for _, tk in ipairs(toks) do
				if type(tk) == "string" and not tokenToServer[tk] then
					tokenToServer[tk] = sv
					queue[#queue + 1] = { tk, playing }
				end
			end
		end

		local function produce(order, useCookie, label)
			producers = producers + 1
			local cursor = nil
			local fails = 0
			local pages = 0
			-- max 200 pages × 100 = 20,000 servers/producer (not 40)
			local MAX_PAGES = 200
			while not F.cancel and not F.found and pages < MAX_PAGES do
				-- try excludeFullGames first; if the page is empty, repeat without exclude
				local base = "https://games.roblox.com/v1/games/"
					.. scanPlace
					.. "/servers/Public?sortOrder="
					.. order
					.. "&limit=100"
				local url = base .. "&excludeFullGames=true"
				if cursor then
					url = url .. "&cursor=" .. HttpService:UrlEncode(tostring(cursor))
				end
				local body = rGet(url, useCookie)
				local d = jdecode(body or "")
				if (not d or type(d.data) ~= "table" or #d.data == 0) and pages == 0 and not cursor then
					-- fallback without excludeFullGames
					url = base
					body = rGet(url, useCookie)
					d = jdecode(body or "")
				end
				if not (d and type(d.data) == "table") then
					fails = fails + 1
					if fails >= 25 then break end
					-- pause only on error/rate-limit, not on every successful page
					task.wait(math.min(0.15 * fails, 1.2))
				else
					fails = 0
					pages = pages + 1
					for _, sv in ipairs(d.data) do ingestServer(sv) end
					pump()
					local nextC = d.nextPageCursor
					if type(nextC) ~= "string" or nextC == "" then break end
					cursor = nextC
					-- without task.wait on successful pages → faster
				end
				local el = math.max(os.clock() - t0, 0.25)
				local mode = useCookie and "web" or "app"
				prog(string.format(
					"Scan %s %d server · %d avatar · antrian %d · x%d · %.0f/dtk · p%d",
					mode, F.total or 0, F.checked or 0, #queue, inflight, (F.checked or 0) / el, pages
				))
			end
			producers = producers - 1
		end

		-- APP (public, no cookie): 2 directions
		task.spawn(produce, "Desc", false, "app")
		task.spawn(produce, "Asc", false, "app")
		-- WEB (cookie): 2 more directions — tokens are often more complete than the app UI (which only shows ~5)
		if U.cookie and U.cookie ~= "" then
			task.delay(0.15, function()
				if not F.found and not F.cancel then task.spawn(produce, "Desc", true, "web") end
			end)
			task.delay(0.3, function()
				if not F.found and not F.cancel then task.spawn(produce, "Asc", true, "web") end
			end)
		else
			-- without cookie, still do a double public pass to increase coverage
			task.delay(0.4, function()
				if not F.found and not F.cancel then task.spawn(produce, "Desc", false, "app2") end
			end)
		end

		local idle = 0
		while not F.cancel and not F.found do
			pump()
			local el = math.max(os.clock() - t0, 0.25)
			prog(string.format(
				"Scan %d server · %d headshot · antrian %d · x%d · %.0f/dtk",
				F.total or 0, F.checked or 0, #queue, inflight, (F.checked or 0) / el
			))
			if producers <= 0 and #queue == 0 and inflight == 0 then
				idle = idle + 1
				if idle == 1 then
					prog("Pass 1 done · recovery (app+web) retrying token...", true)
					tokenToServer = {}
					task.spawn(produce, "Desc", false, "app")
					task.spawn(produce, "Asc", false, "app")
					if U.cookie and U.cookie ~= "" then
						task.spawn(produce, "Desc", true, "web")
						task.spawn(produce, "Asc", true, "web")
					end
				else
					break
				end
			else
				idle = 0
			end
			task.wait(0.05)
		end
		local tDead = os.clock() + 12
		while inflight > 0 and not F.found and not F.cancel and os.clock() < tDead do
			pump()
			task.wait(0.05)
		end

		F.running = false
		if F.cancel then
			F.paused = true
			F.cancel = false
			prog("Di-stop · " .. tostring(F.checked) .. " headshot / " .. tostring(F.total) .. " server", true)
			return nil, "stopped"
		end
		if foundHit then
			if not foundHit.verified then
				local ph = tryPresence()
				if ph and ph.jobId then
					foundHit.jobId = ph.jobId
					foundHit.place = ph.place or foundHit.place
					foundHit.verified = true
				end
			end
			F.hit = foundHit
			F.paused = false
			prog("Done · FOUND" .. (foundHit.verified and " (verified)" or " (headshot match)"), true)
			-- save the summary to a txt file if the executor supports it
			pcall(function()
				if not writefile then return end
				local path = "find_" .. tostring(uid) .. "_" .. tostring(os.time()) .. ".txt"
				local L = {
					"=== RenVersal Find Result ===",
					"Time: " .. os.date("%Y-%m-%d %H:%M:%S"),
					"UserId: " .. tostring(uid),
					"PlaceId: " .. tostring(foundHit.place or scanPlace),
					"JobId: " .. tostring(foundHit.jobId),
					"Playing: " .. tostring(foundHit.playing),
					"MaxPlayers: " .. tostring(foundHit.maxPlayers),
					"Verified: " .. tostring(foundHit.verified),
					"FromPresence: " .. tostring(foundHit.fromPresence),
					"CookieUsed: " .. tostring(U.cookie ~= nil and U.cookie ~= ""),
					"",
					'game:GetService("TeleportService"):TeleportToPlaceInstance('
						.. tostring(foundHit.place or scanPlace) .. ', "'
						.. tostring(foundHit.jobId) .. '", game.Players.LocalPlayer)',
				}
				writefile(path, table.concat(L, "\n"))
			end)
			return foundHit
		end
		local tip = (U.cookie and U.cookie ~= "")
			and "Not found · all app+web tokens were checked. Target is offline / VIP / another place."
			or "Not found · set the cookie (Creator → Find) for fuller WEB tokens (the app UI only shows ~5 avatars)."
		prog(tip .. " · " .. tostring(F.total) .. " server · " .. tostring(F.checked) .. " headshot", true)
		return nil, "not found"
	end

	-- find PlaceId from the game name (via Roblox search), for locations that are only readable as a name
	function U.placeFromName(name)
		name = tostring(name or ""):gsub("^%s*[Pp]laying%s+", "")
		local lname = name:lower()
		if #name < 3 or lname == "website" or lname == "online" or lname == "offline" or lname:find("studio", 1, true) or lname == "in game" then return nil end
		local d = jdecode(http("https://apis.roblox.com/search-api/omni-search?searchQuery=" .. HttpService:UrlEncode(name) .. "&pageToken=&sessionId=" .. HttpService:GenerateGUID(false) .. "&pageType=all") or "")
		if not (d and type(d.searchResults) == "table") then return nil end
		local nn = lname:gsub("[^%w]", "")
		for _, grp in ipairs(d.searchResults) do
			if tostring(grp.contentGroupType) == "Game" and type(grp.contents) == "table" then
				for _, c in ipairs(grp.contents) do
					local cn = tostring(c.name or ""):lower():gsub("[^%w]", "")
					if cn == nn or (#nn >= 5 and cn:find(nn, 1, true)) then return tonumber(c.rootPlaceId or c.placeId) end
				end
			end
		end
	end
	-- popular games (for cross-game scan)
	function U.popularPlaces(n)
		n = math.clamp(tonumber(n) or 5, 1, 30)
		local sd = jdecode(http("https://games.roblox.com/v1/games/sorts?gameSortsContext=GamesDefaultSorts") or "")
		local tok = sd and type(sd.sorts) == "table" and sd.sorts[1] and sd.sorts[1].token
		if not tok then return {} end
		local d = jdecode(http("https://games.roblox.com/v1/games/list?model.sortToken=" .. HttpService:UrlEncode(tok) .. "&model.startRows=0&model.maxRows=" .. n) or "")
		local out = {}
		if d and type(d.games) == "table" then
			for _, g in ipairs(d.games) do
				if tonumber(g.placeId) then out[#out + 1] = tonumber(g.placeId) end
			end
		end
		return out
	end
	function U.autoFind(r, onProgress, onDone, resumeOrPlace, extraPlaces)
		local F = U.fnd
		local resume = resumeOrPlace == true
		local forcePlace = (type(resumeOrPlace) == "number") and resumeOrPlace or nil
		task.spawn(function()
			-- if still running, request stop first then wait
			if F.running then
				F.cancel = true
				for _ = 1, 50 do if not F.running then break end task.wait(0.05) end
				F.running = false
				F.cancel = false
			end
			local function fin() if onDone then pcall(onDone) end end
			if not resume then
				F.hit, F.status, F.uid = nil, "", r.uid
				if not forcePlace then
					F.paused, F._seen, F._pending, F._target = false, nil, nil, nil
				end
			else
				F.hit = nil
				F.uid = r.uid
			end
			if r.src == "this server" and not forcePlace and not resume then fin() return end

			-- ===== HIGH ACCURACY: presence first (cookie > API), then avatar scan =====
			if not resume and not forcePlace then
				F.status = "Checking presence (most accurate)..."
				if onProgress then pcall(onProgress) end
				local job, place, srcP = nil, nil, nil
				-- 1) cookie auth presence (can read almost all players)
				if U.cookie and U.cookie ~= "" then
					local pr = U.authPresence(r.uid)
					if type(pr) == "table" and type(pr.job) == "string" and pr.job ~= "" then
						job, place, srcP = pr.job, tonumber(pr.place) or tonumber(pr.root), "presence cookie"
					elseif type(pr) == "table" and tonumber(pr.place) then
						place = tonumber(pr.place) or tonumber(pr.root)
						srcP = "presence cookie (place only)"
					end
				end
				-- 2) presence publik / session
				if not job then
					local okP, pd = pcall(apiJson, "POST", "https://presence.roblox.com/v1/presence/users", { userIds = { r.uid } })
					local u = okP and type(pd) == "table" and type(pd.userPresences) == "table" and pd.userPresences[1]
					if type(u) == "table" then
						if type(u.gameId) == "string" and u.gameId ~= "" then
							job = u.gameId
							place = tonumber(u.placeId) or tonumber(u.rootPlaceId) or place
							srcP = srcP or "presence API"
						elseif not place then
							place = tonumber(u.placeId) or tonumber(u.rootPlaceId)
						end
					end
				end
				-- 3) existing lookup data
				if not job and type(r.job) == "string" and r.job ~= "" then
					job, place = r.job, tonumber(r.place) or place
					srcP = "lookup"
				end
				if job and (place or tonumber(r.place) or PLACE) then
					local hp = place or tonumber(r.place) or PLACE
					r.status, r.place, r.job, r.src, r.unknown = "ingame", hp, job, srcP or "presence", nil
					F.status = "Done · FOUND (presence verified)"
					F.hit = { jobId = job, place = hp, avatar = false, verified = true, instant = true }
					fin()
					task.spawn(function()
						pcall(function() r.game = gameNameOf(hp) end)
						fin()
						pcall(U.geoTo, r, job, hp, fin)
						fin()
					end)
					return
				end
				-- save the place from presence for an accurate scan target
				if place then r.place = place end
			end

			local rp = forcePlace or tonumber(r.place)
			if r.status == "ingame" and rp and type(r.job) == "string" and r.job ~= "" and not forcePlace and not resume then
				F.status = "Done · FOUND (presence)"
				F.hit = { jobId = r.job, place = rp, avatar = false, verified = true, instant = true }
				fin()
				task.spawn(function() pcall(U.geoTo, r, r.job, rp, fin) fin() end)
				return
			end
			local targets, seenP = {}, {}
			local function add(pl) pl = tonumber(pl) if pl and not seenP[pl] then seenP[pl] = true targets[#targets + 1] = pl end end
			-- ACCURACY: scan the target game first (if known), then the game you are playing
			if rp then add(rp) end
			add(PLACE)
			if not forcePlace then
				for _, nm in ipairs({ r.where, r.rolo and r.rolo.loc }) do
					if type(nm) == "string" and nm ~= "" then
						local okN, pidN = pcall(U.placeFromName, nm)
						if okN and pidN then add(pidN) end
					end
				end
				local a = r.act
				if a and a.place and os.time() - (a.t or 0) < 7200 then add(a.place) end
				local sn = state.lookSeen and state.lookSeen[tostring(r.uid)]
				if sn and tonumber(sn.p) then add(sn.p) end
				for _, e in ipairs(r.actList or {}) do add(e.place) end
			end
			for _, pl in ipairs(extraPlaces or {}) do add(pl) end
			F.status = resume and "Resuming scan..." or ("Scan avatar di " .. #targets .. " games (high accuracy)...")
			if onProgress then pcall(onProgress) end
			local hit
			local myTok = (U.fndTok or 0) + 1
			U.fndTok = myTok
			-- one round; no auto-repeat
			for idx, pl in ipairs(targets) do
				if U.fndTok ~= myTok then break end
				hit = U.findInGame(r.uid, onProgress, pl, resume and idx == 1)
				-- only accept verified / non-weak hits; weak ones continue scanning the next game
				if hit and (hit.verified or not hit.weak) then break end
				if hit and hit.weak then
					-- save as a backup, continue to other games
					F._weakHit = hit
					hit = nil
				end
				if F.paused or U.fndTok ~= myTok then break end
			end
			if not hit and F._weakHit then
				hit = F._weakHit
				F._weakHit = nil
			end
			if U.fndTok == myTok then F.running = false end
			if F.paused and not hit then
				F.status = "Di-stop · " .. tostring(F.checked or 0) .. " players / " .. tostring(F.total or 0) .. " server. Choose Continue or Restart."
			elseif not hit and not F.paused then
				F.status = "Done · NOT FOUND (" .. tostring(F.checked or 0) .. " players)."
			end
			if hit then
				local hp = hit.place or rp or PLACE
				r.status, r.place, r.job, r.src, r.unknown = "ingame", hp, hit.jobId, "scan server game", nil
				F.status = "Done · FOUND"
				fin() -- Join button appears immediately; game name & location follow behind (does not hold up the UI)
				task.spawn(function()
					pcall(function() r.game = gameNameOf(hp) end)
					fin()
					pcall(U.geoTo, r, hit.jobId, hp, fin)
					fin()
				end)
				return
			end
			fin()
		end)
	end
	function U.lookup(q, onBasic, onLate)
		local r, err = U.resolve(q)
		if not r then return nil, err end
		r.status = "offline"
		if onBasic then pcall(onBasic, r) end
		local req = httpReq()
		local cand = {}
		local pending = 0
		local crit = 0
		local function parC(fn)
			crit = crit + 1
			pending = pending + 1
			task.spawn(function()
				pcall(fn)
				pending = pending - 1
				crit = crit - 1
			end)
		end
		local function par(fn)
			pending = pending + 1
			task.spawn(function()
				pcall(fn)
				pending = pending - 1
			end)
		end
		-- 1) this server (instant)
		for _, pl in ipairs(Players:GetPlayers()) do
			if pl.UserId == r.uid then cand.server = { place = game.PlaceId, job = game.JobId, display = pl.DisplayName } end
		end
		-- all other sources run concurrently
		par(function()
			local d = apiJson("GET", "https://users.roblox.com/v1/users/" .. r.uid)
			if type(d) == "table" then
				if d.displayName then r.display = d.displayName end
				if type(d.name) == "string" then r.name = d.name end
				r.created = d.created
				if type(d.description) == "string" and d.description:gsub("%s", "") ~= "" then r.bio = d.description end
				r.banned = d.isBanned
			end
		end)
		-- sumber tambahan 2: Rolimons (API lama), endpoint onlinestatus lama, grup utama, game buatan
		parC(function()
			local d = apiJson("GET", "https://www.rolimons.com/playerapi/player/" .. r.uid)
			if type(d) == "table" and d.success ~= false then
				local lo = tonumber(d.last_online or d.lastOnline)
				if lo and lo > 1e12 then lo = lo / 1000 end
				r.rolo2 = { rap = d.rap, value = d.value, rank = d.rank, last = lo, loc = d.last_location }
			end
		end)
		parC(function()
			local d = apiJson("GET", "https://api.roblox.com/users/" .. r.uid .. "/onlinestatus/")
			if type(d) == "table" and (d.IsOnline ~= nil or d.LastOnline) then cand.leg = d end
		end)
		par(function()
			local d = apiJson("GET", "https://groups.roblox.com/v1/users/" .. r.uid .. "/groups/primary/role")
			if type(d) == "table" and type(d.group) == "table" then r.group = d.group.name .. (d.role and d.role.name and (" (" .. d.role.name .. ")") or "") end
		end)
		par(function()
			local d = apiJson("GET", "https://games.roblox.com/v2/users/" .. r.uid .. "/games?limit=3&sortOrder=Desc")
			if type(d) == "table" and type(d.data) == "table" and #d.data > 0 then
				local t = {}
				for _, g in ipairs(d.data) do t[#t + 1] = tostring(g.name) end
				r.made = table.concat(t, ", ")
			end
		end)
		-- additional sources (no API key, no need to be in the same server): Rolimons, latest badges, friend/follower counts
		parC(function()
			local d = apiJson("GET", "https://api.rolimons.com/players/v1/playerinfo/" .. r.uid)
			if type(d) == "table" and d.success ~= false then
				local lo = tonumber(d.last_online or d.lastOnline or d.last_seen)
				if lo and lo > 1e12 then lo = lo / 1000 end
				r.rolo = { rap = d.rap, value = d.value, rank = d.rank, premium = d.premium, last = lo, loc = d.last_location }
			end
		end)
		par(function()
			local d = apiJson("GET", "https://badges.roblox.com/v1/users/" .. r.uid .. "/badges?limit=25&sortOrder=Desc")
			if type(d) ~= "table" or type(d.data) ~= "table" or #d.data == 0 then return end
			local ids, byId = {}, {}
			for _, b in ipairs(d.data) do ids[#ids + 1] = tostring(b.id) byId[tostring(b.id)] = b end
			local dd = apiJson("GET", "https://badges.roblox.com/v1/users/" .. r.uid .. "/badges/awarded-dates?badgeIds=" .. table.concat(ids, ","))
			local best
			if type(dd) == "table" and type(dd.data) == "table" then
				for _, e in ipairs(dd.data) do
					local okT, ts = pcall(function() return DateTime.fromIsoDate(e.awardedDate).UnixTimestamp end)
					if okT and ts and (not best or ts > best.t) then best = { t = ts, id = tostring(e.badgeId) } end
				end
			end
			if best then
				local b = byId[best.id] or {}
				local au = b.awardingUniverse
				local gname, rpid = au and au.name, au and au.rootPlaceId
				if not gname and au and au.id then
					local gd = apiJson("GET", "https://games.roblox.com/v1/games?universeIds=" .. tostring(au.id))
					local it = type(gd) == "table" and type(gd.data) == "table" and gd.data[1]
					if it then gname = it.name rpid = rpid or it.rootPlaceId end
				end
				if not gname and type(b.awarder) == "table" and tostring(b.awarder.type) == "Place" and tonumber(b.awarder.id) then
					rpid = rpid or tonumber(b.awarder.id)
					gname = gameNameOf(rpid)
				end
				r.act = { t = best.t, badge = b.name, game = gname, place = rpid }
				-- game list from latest badges (for cross-game scan)
				local arr, lst, seenU = {}, {}, {}
				for _, e in ipairs(dd.data) do
					local okT, ts = pcall(function() return DateTime.fromIsoDate(e.awardedDate).UnixTimestamp end)
					if okT and ts then arr[#arr + 1] = { t = ts, id = tostring(e.badgeId) } end
				end
				table.sort(arr, function(x, y) return x.t > y.t end)
				for _, e in ipairs(arr) do
					local bb = byId[e.id]
					local au2 = bb and bb.awardingUniverse
					local rp2 = au2 and tonumber(au2.rootPlaceId)
					if rp2 and not seenU[rp2] and #lst < 8 then
						seenU[rp2] = true
						lst[#lst + 1] = { place = rp2, game = au2.name, t = e.t }
					end
				end
				r.actList = lst
			end
		end)
		par(function()
			local f = apiJson("GET", "https://friends.roblox.com/v1/users/" .. r.uid .. "/friends/count")
			local fo = apiJson("GET", "https://friends.roblox.com/v1/users/" .. r.uid .. "/followers/count")
			r.nFriends = type(f) == "table" and f.count or nil
			r.nFollowers = type(fo) == "table" and fo.count or nil
		end)
		if PURL and not cand.server then
			parC(function()
				local d = purl("GET", "presence/" .. r.uid)
				if type(d) == "table" and type(d.t) == "number" then
					if U.serverNow() - d.t < 30000 and d.j and d.p then cand.db = { place = d.p, job = d.j } else cand.seen = d end
				end
			end)
		end
		if req and not cand.server then
			parC(function()
				if U.cookie then
					local a, info = U.authPresence(r.uid)
					if a then cand.api = a cand.apiAuth = true if a.last then r.lastOnlineIso = a.last end else r.authErr = info end
				end
				if not cand.api then
					local d = apiJson("POST", "https://presence.roblox.com/v1/presence/users", { userIds = { r.uid } })
					local u = type(d) == "table" and type(d.userPresences) == "table" and d.userPresences[1]
					if type(u) == "table" then cand.api = { t = u.userPresenceType, place = u.placeId, job = u.gameId } end
				end
			end)
		end
		if not cand.server then
			parC(function()
				local lname = r.name:lower()
				for _, f in ipairs(friendsRaw()) do
					if f.VisitorId == r.uid or (type(f.UserName) == "string" and f.UserName:lower() == lname) then cand.fr = f end
				end
			end)
		end
		local t0 = os.clock()
		while crit > 0 and os.clock() - t0 < 3.5 do
			-- sources that are definitely enough: show immediately, the rest follow via onLate
			if cand.server or cand.db or (cand.api and cand.apiAuth and (cand.api.t ~= 2 or cand.api.place or os.clock() - t0 > 0.6)) then break end
			if cand.api and cand.api.t == 2 and cand.api.place and cand.api.job then break end
			task.wait(0.02)
		end
		task.spawn(function()
			local t1 = os.clock()
			while pending > 0 and os.clock() - t1 < 10 do task.wait(0.1) end
			r.late = true
			if onLate then pcall(onLate, r) end
		end)
		local function setGame(src, label, status)
			r.place, r.job, r.status, r.src = tonumber(src.place), src.job, status or "ingame", label
			r.game = gameNameOf(src.place)
		end
		if cand.server then
			setGame(cand.server, "this server")
			r.display = cand.server.display or r.display
		elseif cand.db then
			setGame(cand.db, "script users")
		elseif cand.api and cand.api.t == 2 and cand.api.place then
			setGame(cand.api, cand.apiAuth and "API presence (akunmu)" or "API presence")
			r.game = r.game or cand.api.loc
		elseif cand.api and cand.api.t == 2 then
			r.status, r.src, r.game = "ingame", cand.apiAuth and "API presence (akunmu)" or "API presence", cand.api.loc
		elseif cand.fr and cand.fr.IsOnline and (cand.fr.LocationType == 1 or cand.fr.LocationType == 4 or cand.fr.PlaceId) then
			local gid = (type(cand.fr.GameId) == "string" and cand.fr.GameId ~= "") and cand.fr.GameId or nil
			setGame({ place = cand.fr.PlaceId, job = gid }, "friends online")
			r.game = r.game or cand.fr.LastLocation
			r.where = cand.fr.LastLocation
		elseif cand.leg and cand.leg.IsOnline == true and cand.leg.PlaceId and not cand.api then
			setGame({ place = cand.leg.PlaceId, job = (type(cand.leg.GameId) == "string" and cand.leg.GameId ~= "") and cand.leg.GameId or nil }, "API lama")
		elseif cand.api and cand.api.t == 1 then
			r.status, r.src = "online", cand.apiAuth and "API presence (akunmu)" or "API presence"
		elseif cand.api and cand.api.t == 3 then
			r.status, r.src = "studio", cand.apiAuth and "API presence (akunmu)" or "API presence"
		elseif cand.fr then
			r.status, r.src, r.where = cand.fr.IsOnline and "online" or "offline", "friends online", cand.fr.LastLocation
			r.loc = cand.fr.LocationType
			if cand.fr.LocationType == 3 or cand.fr.LocationType == 6 then r.status = "studio" end
		else
			r.src, r.unknown = "unreadable (not a friend / the API needs login)", true
		end
		if cand.fr then r.lastOnline = cand.fr.LastOnline end
		if not r.lastOnline and cand.leg and cand.leg.LastOnline then r.lastOnline = cand.leg.LastOnline end
		if cand.leg and cand.leg.IsOnline == true and r.status == "offline" then r.status, r.src = "online", "API lama" end
		if cand.apiAuth and cand.api then
			r.where = r.where or cand.api.loc
			if not r.lastOnline and r.lastOnlineIso then r.lastOnline = r.lastOnlineIso end
		end
		if r.rolo2 then
			r.rolo = r.rolo or {}
			for k, v in pairs(r.rolo2) do if r.rolo[k] == nil then r.rolo[k] = v end end
		end
		if (r.status == "offline" or r.unknown) and r.rolo and r.rolo.last and r.rolo.loc then
			local ll, age = tostring(r.rolo.loc):lower(), os.time() - r.rolo.last
			if ll ~= "offline" and age < 1200 then
				r.status = ll:find("stud") and "studio" or ((ll:find("game") or ll:find("play")) and "ingame" or "online")
				r.src, r.unknown = "Rolimons (may be delayed by a few minutes)", nil
				r.where = r.where or ("Rolimons: " .. tostring(r.rolo.loc))
			elseif r.unknown then
				r.status, r.src, r.unknown = "offline", "Rolimons", nil
			end
		end
		if r.status == "offline" and cand.seen and not r.where then
			local mins = math.max(1, math.floor((nowMs() - cand.seen.t) / 60000))
			r.where = "last seen using the script " .. (mins >= 60 and (math.floor(mins / 60) .. " hr") or (mins .. " mnt")) .. " ago" .. (cand.seen.g and (" di " .. tostring(cand.seen.g)) or "")
			r.unknown = nil
		end
		local okF, isF = pcall(function() return player:IsFriendsWith(r.uid) end)
		if okF then r.isFriend = isF end
		r.dbg = U.fdbg .. (r.authErr and (" | cookie failed: " .. tostring(r.authErr)) or "")
		return r
	end

	-- akses creator (disimpan di database presence)
	function U.accessList()
		local d = purl("GET", "access")
		if type(d) ~= "table" then return nil end
		local out = {}
		for uid, v in pairs(d) do
			if type(v) == "table" then out[#out + 1] = { uid = uid, n = v.n, by = v.by, t = v.t or 0, exp = v.exp, perm = type(v.perm) == "table" and v.perm or {} } end
		end
		table.sort(out, function(a, b) return a.t > b.t end)
		return out
	end
	function U.accessGrant(uid, name, expMs)
		pcall(purl, "DELETE", "revoked/" .. uid) -- reopened by the creator: remove the purchase block mark
		local ex = purl("GET", "access/" .. uid)
		local perm = type(ex) == "table" and type(ex.perm) == "table" and ex.perm or { online = true, find = true }
		return purl("PUT", "access/" .. uid, { n = name, by = player.Name, t = nowMs(), exp = expMs, perm = perm }) ~= nil
	end
	function U.accessPerm(uid, perm) return purl("PUT", "access/" .. uid .. "/perm", perm) ~= nil end
	function U.accessRevoke(uid)
		local ex = purl("GET", "access/" .. uid)
		if type(ex) == "table" and ex.by == "gamepass" then
			-- buyer manually revoked: do not give again automatically when they verify / open the script
			purl("PUT", "revoked/" .. uid, { t = nowMs(), by = player.Name })
		end
		return purl("DELETE", "access/" .. uid) ~= nil
	end

	-- ---------- auto execute ----------
	__rvT1_2.AUTO_PATHS = { "../autoexec/axcb20ce.lua", "autoexec/axcb20ce.lua" }
	-- this script's file in the executor workspace (used if SELF_URL is empty)
	function U.selfFile()
		if not (isfile and readfile) then return nil end
		if U._sf and pcall(isfile, U._sf) and isfile(U._sf) then return U._sf end
		local f = CONFIG.SELF_FILE
		if f and isfile(f) then U._sf = f return f end
		if listfiles then
			for _, dir in ipairs({ ".", "" }) do
				local ok, fl = pcall(listfiles, dir)
				if ok and type(fl) == "table" then
					local best
					for _, p in ipairs(fl) do
						local nm = (tostring(p):match("([^/\\]+)$") or ""):lower()
						if nm:match("^ultimatekillfx.*%.lua$") or nm:match("^ultimatekillfx.*%.txt$") then
							local path = isfile(tostring(p)) and tostring(p) or (isfile(nm) and nm or nil)
							if path and (not best or path > best) then best = path end
						end
					end
					if best then U._sf = best return best end
				end
			end
		end
	end
	-- code for queue_on_teleport: URL if SELF_URL is set, otherwise use the local file. Only runs in the same destination game (PlaceId),
	-- and only once on the next teleport (not universal like the autoexec folder).
	function U.selfLoader(pid, auto)
		local body
		if CONFIG.SELF_URL then
			body = 'loadstring(game:HttpGet("' .. CONFIG.SELF_URL .. '"))()'
		else
			local f = U.selfFile()
			if f then body = string.format("loadstring(readfile(%q))()", f) end
		end
		if not body then return nil end
		return "if not game:IsLoaded() then game.Loaded:Wait() end if game.PlaceId == " .. tostring(tonumber(pid) or PLACE) .. " then " .. (auto and "getgenv().aucb20ce54=true " or "") .. body .. " end"
	end
	function U.autoLoader() return U.selfLoader(PLACE, true) end
	function U.autoApply()
		local ld = U.autoLoader()
		-- clean up old autoexec files: the script must not run in all games (anti-cheat risk)
		if delfile and isfile then
			for _, p in ipairs(__rvT1_2.AUTO_PATHS) do pcall(function() if isfile(p) then delfile(p) end end) end
		end
		if not ld then return false, "nourl" end
		if state.autoExec and queue_on_teleport then pcall(queue_on_teleport, ld) end
		return true
	end
	-- prompt Yes/No di kanan atas
	local promptGui
	function U.prompt(title, text, onYes, onNo, secs)
		secs = secs or 10
		pcall(function()
			if promptGui then promptGui:Destroy() end
			local ok, parent = pcall(function() return gethui() end)
			if not ok or typeof(parent) ~= "Instance" then parent = player:WaitForChild("PlayerGui") end
			local g = Instance.new("ScreenGui")
			g.Name, g.ResetOnSpawn, g.IgnoreGuiInset, g.DisplayOrder = ".pcb20ce", false, true, 1002
			g.Parent = parent
			promptGui = g
			local f = Instance.new("Frame")
			f.AnchorPoint, f.Position, f.Size = Vector2.new(1, 0), UDim2.new(1.5, 0, 0, 18), UDim2.fromOffset(300, 118)
			f.BackgroundColor3, f.BorderSizePixel, f.ClipsDescendants = WHITE, 0, true
			f.Parent = g
			Instance.new("UICorner", f).CornerRadius = UDim.new(0, 14)
			local st = Instance.new("UIStroke", f)
			st.Color, st.Thickness, st.Transparency = WHITE, 1, 0.75
			local gr = Instance.new("UIGradient", f)
			gr.Rotation = 90
			gr.Color = ColorSequence.new(C3(36, 36, 40), C3(9, 9, 11))
			local function tl(txt, y, h, size, font, col)
				local l = Instance.new("TextLabel")
				l.BackgroundTransparency, l.Font, l.TextSize, l.TextColor3 = 1, font, size, col
				l.Text, l.Position, l.Size = txt, UDim2.fromOffset(14, y), UDim2.new(1, -28, 0, h)
				l.TextXAlignment, l.TextWrapped, l.TextYAlignment = Enum.TextXAlignment.Left, true, Enum.TextYAlignment.Top
				l.Parent = f
			end
