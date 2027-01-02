  end)
  reg("shlowest", "Serverhop to server with FEWEST players", "", function()
    if type(_G._shHop) == "function" then
      _G._shHop("lowest")
    else
      _nvL.notify("Serverhop", "Panel not ready yet ,  try again in a moment")
    end
  end)
  do
    local fg = { running = false }
    function fg.panel()
      if fg.pnl and fg.pnl.Parent then
        return fg.pnl
      end
      local Pk = _cs.nvPop
      local W, H = 320, 380
      local pnl = makeFloatingPanel(W, H, 0.5, 0.45)
      pnl.Name = "FriendGroupsPanel"
      local bar = makePanelTitleBar(pnl, "FRIEND GROUPS", function()
        pnl.Visible = false
      end)
      if _cs and _cs.makePanelDraggable then
        _cs.makePanelDraggable(pnl, bar)
      end
      local head = Pk.group(pnl, 18, 50, W - 36, 52)
      Pk.tile(head, "people", 11, 11, Pk.TINT.gray)
      fg.title = Pk.text(
        head,
        "Looking for friends",
        Enum.Font.GothamBold,
        13,
        C.TEXT,
        52,
        9,
        W - 36 - 64,
        16
      )
      fg.status =
        Pk.text(head, "Starting", Enum.Font.GothamMedium, 11, Pk.SUBTLE, 52, 27, W - 36 - 64, 14)
      local list = createInstance(
        "ScrollingFrame",
        {
          Parent = pnl,
          Name = "Groups",
          BackgroundTransparency = 1,
          BorderSizePixel = 0,
          ZIndex = 152,
          Position = UDim2.fromOffset(18, 112),
          Size = UDim2.new(1, -36, 1, -126),
          ScrollBarThickness = 0,
          CanvasSize = UDim2.new(),
        }
      )
      pcall(function()
        list.AutomaticCanvasSize = Enum.AutomaticSize.Y
      end)
      local layout = createInstance(
        "UIListLayout",
        { Parent = list, Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }
      )
      fg.pnl, fg.list, fg.W = pnl, list, W
      pcall(function()
        _nvL.applyThemeTo(pnl)
      end)
      return pnl
    end
    function fg.clear()
      for _, c in fg.list:GetChildren() do
        if c:IsA("GuiObject") then
          c:Destroy()
        end
      end
    end
    function fg.card(n, group)
      local Pk = _cs.nvPop
      local w = fg.W - 36
      local ROW = 38
      local card = Pk.group(fg.list, 0, 0, w, 50 + #group * ROW + 6)
      card.LayoutOrder = n
      Pk.text(card, "Group " .. n, Enum.Font.GothamBold, 13, C.TEXT, 16, 12, w - 120, 16)
      Pk.text(
        card,
        #group .. " friends together",
        Enum.Font.GothamMedium,
        11,
        Pk.SUBTLE,
        16,
        29,
        w - 32,
        14
      )
      Pk.line(card, 16, 49, w - 32)
      for i, p in group do
        local y = 50 + (i - 1) * ROW + 3
        local face = createInstance(
          "ImageLabel",
          {
            Parent = card,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 156,
            Position = UDim2.fromOffset(16, y + 4),
            Size = UDim2.fromOffset(28, 28),
            Image = "",
          }
        )
        Pk.round(face)
        local ring = createInstance(
          "UIStroke",
          { Parent = face, Color = Color3.new(1, 1, 1), Transparency = 0.86, Thickness = 1 }
        )
        pcall(function()
          _G._nv_setThumb(face, p.UserId, "AvatarHeadShot", 48)
        end)
        Pk.text(card, p.DisplayName, Enum.Font.GothamBold, 12, C.TEXT, 54, y + 4, w - 70, 15)
        Pk.text(card, "@" .. p.Name, Enum.Font.GothamMedium, 11, Pk.SUBTLE, 54, y + 19, w - 70, 14)
      end
      return card
    end
    function fg.empty(text)
      local Pk = _cs.nvPop
      local holder = Pk.group(fg.list, 0, 0, fg.W - 36, 96)
      local i = Pk.icon(holder, "people", 24, (fg.W - 36) / 2 - 12, 20, Pk.SUBTLE)
      i.ZIndex = 157
      Pk.text(
        holder,
        text,
        Enum.Font.GothamMedium,
        12,
        Pk.SUBTLE,
        0,
        56,
        fg.W - 36,
        16,
        Enum.TextXAlignment.Center
      )
    end
    reg("findfriendgroups", "Find groups of friends in the server", "", function()
      local pnl = fg.panel()
      pnl.Visible = true
      if fg.running then
        return
      end
      fg.running = true
      fg.clear()
      fg.title.Text = "Looking for friends"
      task.spawn(function()
        local serverPlayers = players:GetPlayers()
        local graph, seen, groups = {}, {}, {}
        for _, p in serverPlayers do
          graph[p] = {}
        end
        local total = #serverPlayers * (#serverPlayers - 1) / 2
        local done = 0
        fg.status.Text = "Checking " .. total .. " pairs"
        for i = 1, #serverPlayers do
          for j = i + 1, #serverPlayers do
            local p1, p2 = serverPlayers[i], serverPlayers[j]
            local ok, isFriends = false, false
            local resolved = false
            task.spawn(function()
              ok, isFriends = pcall(function()
                return p1:IsFriendsWithAsync(p2.UserId)
              end)
              resolved = true
            end)
            local t0 = tick()
            repeat
              task.wait(0.05)
            until resolved or (tick() - t0 >= 3)
            if ok and isFriends then
              table.insert(graph[p1], p2)
              table.insert(graph[p2], p1)
            end
            done = done + 1
            if fg.status.Parent then
              fg.status.Text = "Checked " .. done .. " of " .. total .. " pairs"
            end
            task.wait()
          end
        end
        local function walk(player, group)
          seen[player] = true
          table.insert(group, player)
          for _, other in graph[player] do
            if not seen[other] then
              walk(other, group)
            end
          end
        end
        for _, p in serverPlayers do
          if not seen[p] then
            local group = {}
            walk(p, group)
            if #group >= 2 then
              table.insert(groups, group)
            end
          end
        end
        fg.running = false
        if not (fg.pnl and fg.pnl.Parent) then
          return
        end
        fg.clear()
        if #groups == 0 then
          fg.title.Text = "No friend groups"
          fg.status.Text = "Nobody here is friends with each other"
          fg.empty("No friend groups in this server")
        else
          table.sort(groups, function(a, b)
            return #a > #b
          end)
          fg.title.Text = #groups == 1 and "1 friend group" or (#groups .. " friend groups")
          fg.status.Text = "Checked " .. #serverPlayers .. " players"
          for n, group in groups do
            fg.card(n, group)
          end
        end
        if _G._nv_reveal then
          pcall(_G._nv_reveal, fg.list, 0, 8)
        end
      end)
    end)
  end
  reg("gravity", "Set workspace gravity", "<n>", { "grav" }, function(a)
    local v = tonumber(a[2])
    if v then
      workspace.Gravity = v
      _nvL.notify("Gravity", "Set to " .. v)
    end
  end)
  reg("nogravity", "Remove gravity (float)", "", { "ng" }, function()
    workspace.Gravity = 0
    _nvL.notify("Gravity", "Removed")
  end)
  reg("resetgravity", "Restore default gravity", "", { "rg" }, function()
    workspace.Gravity = 196.2
    _nvL.notify("Gravity", "Restored")
  end)
  reg("ping", "Show your current ping", "", function()
    _nvL.notify("Ping", _nvL.getClientPingMs() .. " ms")
  end)
  reg("fps", "Show current framerate", "", function()
    local fps = math.round(1 / runService.RenderStepped:Wait())
    _nvL.notify("FPS", tostring(fps) .. " fps")
  end)
  reg("age", "Show a player's account age", "<p>", function(a)
    local targets = findPlayers(a[2])
    if #targets == 0 then
      return
    end
    for _, p in targets do
      local accountAge = p.AccountAge
      local t = os.date("*t", os.time())
      t.day = t.day - accountAge
      local created = os.date("%d/%m/%y", os.time(t))
      _nvL.notify("Age", p.Name .. ": " .. accountAge .. " days (" .. created .. ")")
    end
  end)
  reg("volume", "Set master volume (0-10)", "<n>", function(a)
    local v = tonumber(a[2])
    if not v or v < 0 or v > 10 then
      _nvL.notify("Volume", "Enter a number 0 to 10")
      return
    end
    local us = UserSettings()
    us:GetService("UserGameSettings").MasterVolume = v / 10
    _nvL.notify("Volume", "Set to " .. v)
  end)
  do
    local _unlockcamSaved = {}
    local _unlockcamConns = {}
    local function applyUnlockCam()
      _nvL.lp.CameraMode = Enum.CameraMode.Classic
      _nvL.lp.CameraMinZoomDistance = 0.5
      _nvL.lp.CameraMaxZoomDistance = math.huge
    end
    local function startUnlockCam()
      if _unlockcamConns[1] then
        _nvL.notify("UnlockCam", "Already active")
        return
      end
      _unlockcamSaved.mode = _nvL.lp.CameraMode
      _unlockcamSaved.max = _nvL.lp.CameraMaxZoomDistance
      _unlockcamSaved.min = _nvL.lp.CameraMinZoomDistance
      applyUnlockCam()
      _unlockcamConns[1] = _nvL.lp:GetPropertyChangedSignal("CameraMode"):Connect(function()
        if _nvL.lp.CameraMode == Enum.CameraMode.LockFirstPerson then
          _nvL.lp.CameraMode = Enum.CameraMode.Classic
        end
      end)
      _unlockcamConns[2] = _nvL.lp
        :GetPropertyChangedSignal("CameraMaxZoomDistance")
        :Connect(function()
          if _nvL.lp.CameraMaxZoomDistance ~= math.huge then
            _nvL.lp.CameraMaxZoomDistance = math.huge
          end
        end)
      _unlockcamConns[3] = _nvL.lp
        :GetPropertyChangedSignal("CameraMinZoomDistance")
        :Connect(function()
          if _nvL.lp.CameraMinZoomDistance ~= 0.5 then
            _nvL.lp.CameraMinZoomDistance = 0.5
          end
        end)
      _unlockcamConns[4] = _nvL.lp.CharacterAdded:Connect(function()
        task.wait(0.1)
        if _unlockcamConns[1] then
          applyUnlockCam()
        end
      end)
      _nvL.notify("UnlockCam", "Enabled")
    end
    local function stopUnlockCam()
      for i, c in _unlockcamConns do
        c:Disconnect()
        _unlockcamConns[i] = nil
      end
      if _unlockcamSaved.mode then
        _nvL.lp.CameraMode = _unlockcamSaved.mode
      end
      if _unlockcamSaved.max then
        _nvL.lp.CameraMaxZoomDistance = _unlockcamSaved.max
      end
      if _unlockcamSaved.min then
        _nvL.lp.CameraMinZoomDistance = _unlockcamSaved.min
      end
      _unlockcamSaved = {}
      _nvL.notify("UnlockCam", "Disabled")
    end
    reg(
      "unlockcam",
      "Bypass forced first person and zoom limits",
      "",
      { "unlockcamera" },
      function()
        startUnlockCam()
      end
    )
    reg("ununlockcam", "Stop unlock camera", "", { "uuc" }, function()
      stopUnlockCam()
    end)
  end
  local _plasticSaved = {}
  reg("plastic", "Set all parts to Plastic (FPS boost)", "", { "plas" }, function()
    _plasticSaved = {}
    local count = 0
    for _, v in workspace:GetDescendants() do
      if v:IsA("Part") and v.Material ~= Enum.Material.Plastic then
        _plasticSaved[v] = v.Material
        v.Material = Enum.Material.Plastic
        count = count + 1
      end
    end
    _nvL.notify("Plastic", count .. " parts changed")
  end)
  reg("unplastic", "Restore original materials", "", { "uplas" }, function()
    local count = 0
    for part, mat in _plasticSaved do
      pcall(function()
        part.Material = mat
      end)
      count = count + 1
    end
    _plasticSaved = {}
    _nvL.notify("Plastic", "Restored " .. count .. " parts")
  end)
  local _untexSaved = {}
  reg("untexturebp", "Remove all textures/decals from workspace parts", "", function()
    _untexSaved = {}
    local removed = 0
    for _, v in workspace:GetDescendants() do
      if v:IsA("Texture") or v:IsA("Decal") then
        local saved = { inst = v, parent = v.Parent, name = v.Name }
        pcall(function()
          saved.face = v.Face
        end)
        _untexSaved[#_untexSaved + 1] = saved
        v.Parent = nil
        removed = removed + 1
      elseif v:IsA("BasePart") and v.TextureID ~= nil and v.TextureID ~= "" then
        _untexSaved[#_untexSaved + 1] = { inst = v, prop = "TextureID", val = v.TextureID }
        pcall(function()
          v.TextureID = ""
        end)
        removed = removed + 1
      elseif v:IsA("SpecialMesh") and v.TextureId ~= "" then
        _untexSaved[#_untexSaved + 1] = { inst = v, prop = "TextureId", val = v.TextureId }
        pcall(function()
          v.TextureId = ""
        end)
        removed = removed + 1
      end
    end
    _nvL.notify("UntextureBP", removed .. " textures removed")
  end)
  reg("texturebp", "Restore textures removed by untexturebp", "", function()
    local restored = 0
    for _, s in _untexSaved do
      pcall(function()
        if s.parent then
          s.inst.Parent = s.parent
        elseif s.prop then
          s.inst[s.prop] = s.val
        end
        restored = restored + 1
      end)
    end
    _untexSaved = {}
    _nvL.notify("UntextureBP", "Restored " .. restored .. " textures")
  end)
  local _fbSaved = {}
  reg("fullbright", "Maximize all light ranges", "", function()
    _fbSaved = {}
    local lighting = game:GetService("Lighting")
    lighting.GlobalShadows = false
    for _, v in game:GetDescendants() do
      if v:IsA("PointLight") or v:IsA("SurfaceLight") or v:IsA("SpotLight") then
        _fbSaved[v] = { range = v.Range, enabled = v.Enabled }
        v.Enabled = true
        v.Range = 999
      end
    end
    _nvL.notify("Fullbright", "On")
  end)
  reg("nofullbright", "Restore original lighting", "", function()
    game:GetService("Lighting").GlobalShadows = true
    for light, data in _fbSaved do
      pcall(function()
        light.Range = data.range
        light.Enabled = data.enabled
      end)
    end
    _fbSaved = {}
    _nvL.notify("Fullbright", "Off")
  end)
  local _nlParents = {}
  reg("nolights", "Remove all in-world lights", "", function()
    _nlParents = {}
    for _, v in game:GetDescendants() do
      if v:IsA("PointLight") or v:IsA("SurfaceLight") or v:IsA("SpotLight") then
        _nlParents[v] = v.Parent
        v.Parent = nil
      end
    end
    _nvL.notify("Lights", "All lights removed")
  end)
  reg("lights", "Restore removed lights", "", function()
    for light, parent in _nlParents do
      pcall(function()
        light.Parent = parent
      end)
    end
    _nlParents = {}
    _nvL.notify("Lights", "Restored")
  end)
  reg("whisper", "Whisper to a player in chat", "<p> <s>", { "wh2" }, function(a)
    local targets = findPlayers(a[2])
    if #targets == 0 then
      return
    end
    local msg = table.concat(a, " ", 3)
    if msg == "" then
      _nvL.notify("Whisper", "No message provided")
      return
    end
    local ok, remote = pcall(function()
      return game:GetService("ReplicatedStorage").DefaultChatSystemChatEvents.SayMessageRequest
    end)
    if ok and remote then
      for _, p in targets do
        remote:FireServer("/w " .. p.Name .. " " .. msg, "All")
      end
      _nvL.notify("Whisper", "Sent to " .. targets[1].Name)
    else
      _nvL.notify("Whisper", "Chat remote not found in this game")
    end
  end)
  reg("viewpart", "Focus camera on a named part/model", "<s>", function(a)
    local name = table.concat(a, " ", 2):lower()
    if name == "" then
      _nvL.notify("ViewPart", "Provide a part name")
      return
    end
    local cam = workspace.CurrentCamera
    for _, obj in workspace:GetDescendants() do
      if obj.Name:lower() == name then
        if obj:IsA("BasePart") then
          cam.CameraSubject = obj
          _nvL.notify("ViewPart", "Viewing " .. obj.Name)
          return
        elseif obj:IsA("Model") or obj:IsA("Folder") then
          local part = obj:FindFirstChildWhichIsA("BasePart", true)
          if part then
            cam.CameraSubject = part
            _nvL.notify("ViewPart", "Viewing " .. obj.Name)
            return
          end
        end
      end
    end
    _nvL.notify("ViewPart", "No part found: " .. name)
  end)
  reg("unviewpart", "Reset camera to your character", "", function()
    local cam = workspace.CurrentCamera
    local hum = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
    if hum then
      cam.CameraSubject = hum
    end
    _nvL.notify("ViewPart", "Reset")
  end)
  reg("droptools", "Drop all tools from your backpack", "", { "dt" }, function()
    local bp = _nvL.lp:FindFirstChildOfClass("Backpack")
    local char = _nvL.lp.Character
    local count = 0
    if char then
      for _, v in char:GetChildren() do
        if v:IsA("Tool") then
          v.Parent = bp
          count = count + 1
        end
      end
    end
    if bp then
      for _, v in bp:GetChildren() do
        if v:IsA("Tool") then
          pcall(function()
            v.Parent = workspace
          end)
          count = count + 1
        end
      end
    end
    _nvL.notify("DropTools", "Dropped " .. count .. " tool(s)")
  end)
  reg("equiptools", "Equip every tool from backpack", "", { "et" }, function()
    local bp = _nvL.lp:FindFirstChildOfClass("Backpack")
    local char = _nvL.lp.Character
    if not bp or not char then
      return
    end
    local count = 0
    for _, v in bp:GetChildren() do
      if v:IsA("Tool") then
        v.Parent = char
        count = count + 1
      end
    end
    _nvL.notify("EquipTools", "Equipped " .. count)
  end)
  reg("unequiptools", "Unequip all held tools", "", { "uet" }, function()
    local hum = _nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid")
    if hum then
      hum:UnequipTools()
    end
    _nvL.notify("EquipTools", "Unequipped")
  end)
  reg("grabtools", "Grab dropped tools from workspace", "", { "gt" }, function()
    local bp = _nvL.lp:FindFirstChildOfClass("Backpack")
    if not bp then
      return
    end
    local count = 0
    for _, v in workspace:GetChildren() do
      if v:IsA("Tool") then
        v.Parent = bp
        count = count + 1
      end
    end
    _nvL.notify("GrabTools", "Grabbed " .. count)
  end)
  local _autoGrabConn = nil
  reg("autograbtools", "Auto-grab tools dropped into workspace", "", function()
    if _autoGrabConn then
      _nvL.notify("AutoGrab", "Already active")
      return
    end
    local bp = _nvL.lp:FindFirstChildOfClass("Backpack")
    _autoGrabConn = workspace.ChildAdded:Connect(function(v)
      if v:IsA("Tool") and bp then
        v.Parent = bp
      end
    end)
    _nvL.notify("AutoGrab", "Enabled")
  end)
  reg("unautograbtools", "Stop auto-grabbing tools", "", function()
    if _autoGrabConn then
      _autoGrabConn:Disconnect()
      _autoGrabConn = nil
    end
    _nvL.notify("AutoGrab", "Disabled")
  end)
  reg("btools", "Give client building tools. Does not replicate.", "", { "bt" }, function()
    local bp = _nvL.lp:FindFirstChildWhichIsA("Backpack")
    if not bp then
      _nvL.notify("Btools", "No backpack")
      return
    end
    local given = 0
    local kinds = { { 3, "Clone" }, { 4, "Hammer" } }
    for _, kind in kinds do
      local ok = pcall(function()
        local tool = createInstance("HopperBin", { BinType = kind[1], Name = kind[2], Parent = bp })
      end)
      if ok then
        given = given + 1
      end
    end
    if given > 0 then
      _nvL.notify("Btools", "Gave Clone and Hammer")
    else
      _nvL.notify("Btools", "Failed to create btools")
    end
  end)
  do
    local _noeffectSaved = {}
    reg("noeffect", "Disable all post-processing effects", "", { "nfx" }, function()
      local lighting = game:GetService("Lighting")
      for _, v in lighting:GetDescendants() do
        if v:IsA("PostEffect") then
          _noeffectSaved[v] = v.Enabled
          v.Enabled = false
        elseif v:IsA("Atmosphere") then
          _noeffectSaved[v] = { v.Density, v.Haze, v.Glare }
          v.Density = 0
          v.Haze = 0
          v.Glare = 0
        end
      end
      local cam = workspace.CurrentCamera
      if cam then
        for _, v in cam:GetDescendants() do
          if v:IsA("PostEffect") then
            _noeffectSaved[v] = v.Enabled
            v.Enabled = false
          end
        end
      end
      _nvL.notify("NoEffect", "Effects disabled")
    end)
    local _loopNoEffectConn = nil
    reg("loopnoeffect", "Keep post-processing effects disabled", "", function()
      if _loopNoEffectConn then
        _nvL.notify("LoopNoEffect", "Already active")
        return
      end
      _loopNoEffectConn = runService.RenderStepped:Connect(function()
        local lighting = game:GetService("Lighting")
        for _, v in lighting:GetDescendants() do
          if v:IsA("PostEffect") and v.Enabled then
            v.Enabled = false
          end
          if v:IsA("Atmosphere") then
            v.Density = 0
            v.Haze = 0
            v.Glare = 0
          end
        end
      end)
      _nvL.notify("LoopNoEffect", "Enabled")
    end)
    reg("unloopnoeffect", "Stop loop disabling effects", "", function()
      if _loopNoEffectConn then
        _loopNoEffectConn:Disconnect()
        _loopNoEffectConn = nil
      end
      for inst, saved in _noeffectSaved do
        pcall(function()
          if type(saved) == "table" then
            inst.Density = saved[1]
            inst.Haze = saved[2]
            inst.Glare = saved[3]
          else
            inst.Enabled = saved
          end
        end)
      end
      _noeffectSaved = {}
      _nvL.notify("LoopNoEffect", "Disabled")
    end)
  end
  do
    local _fogSaved = {}
    reg("nofog", "Remove all fog from the game", "", { "nf" }, function()
      local lighting = game:GetService("Lighting")
      _fogSaved = { FogEnd = lighting.FogEnd, FogStart = lighting.FogStart }
      lighting.FogEnd = 786543
      lighting.FogStart = 0
      _nvL.notify("NoFog", "Fog removed")
    end)
    local _loopNofogConn = nil
    reg("loopnofog", "Keep fog removed", "", function()
      if _loopNofogConn then
        _nvL.notify("LoopNoFog", "Already active")
        return
      end
      local lighting = game:GetService("Lighting")
      _loopNofogConn = runService.RenderStepped:Connect(function()
        if lighting.FogEnd ~= 786543 then
          lighting.FogEnd = 786543
        end
        if lighting.FogStart ~= 0 then
          lighting.FogStart = 0
        end
      end)
      _nvL.notify("LoopNoFog", "Enabled")
    end)
    reg("unloopnofog", "Restore fog", "", function()
      if _loopNofogConn then
        _loopNofogConn:Disconnect()
        _loopNofogConn = nil
      end
      local lighting = game:GetService("Lighting")
      if _fogSaved.FogEnd then
        lighting.FogEnd = _fogSaved.FogEnd
      end
      if _fogSaved.FogStart then
        lighting.FogStart = _fogSaved.FogStart
      end
      _fogSaved = {}
      _nvL.notify("LoopNoFog", "Disabled")
    end)
  end
  reg("gamma", "Set lighting exposure/gamma", "<n>", function(a)
    local v = tonumber(a[2]) or 0
    game:GetService("Lighting").ExposureCompensation = v
    _nvL.notify("Gamma", "Set to " .. v)
  end)
  do
    local _loopGammaConn = nil
    local _loopGammaVal = 0
    reg("loopgamma", "Lock lighting exposure value", "<n>", function(a)
      _loopGammaVal = tonumber(a[2]) or 0
      if _loopGammaConn then
        _loopGammaConn:Disconnect()
      end
      local lighting = game:GetService("Lighting")
      lighting.ExposureCompensation = _loopGammaVal
      _loopGammaConn = lighting:GetPropertyChangedSignal("ExposureCompensation"):Connect(function()
        if lighting.ExposureCompensation ~= _loopGammaVal then
          lighting.ExposureCompensation = _loopGammaVal
        end
      end)
      _nvL.notify("LoopGamma", "Locked at " .. _loopGammaVal)
    end)
    reg("unloopgamma", "Unlock looped gamma", "", function()
      if _loopGammaConn then
        _loopGammaConn:Disconnect()
        _loopGammaConn = nil
      end
      _nvL.notify("LoopGamma", "Unlocked")
    end)
  end
  reg("brightness", "Set lighting brightness", "<n>", function(a)
    local v = tonumber(a[2])
    if not v then
      _nvL.notify("Brightness", "Enter a number")
      return
    end
    game:GetService("Lighting").Brightness = v
    _nvL.notify("Brightness", "Set to " .. v)
  end)
  do
    local _loopBrightnessConn = nil
    local _loopBrightnessVal = 1
    reg("loopbrightness", "Lock lighting brightness", "<n>", function(a)
      _loopBrightnessVal = tonumber(a[2]) or 1
      if _loopBrightnessConn then
        _loopBrightnessConn:Disconnect()
      end
      local lighting = game:GetService("Lighting")
      lighting.Brightness = _loopBrightnessVal
      _loopBrightnessConn = lighting:GetPropertyChangedSignal("Brightness"):Connect(function()
        if lighting.Brightness ~= _loopBrightnessVal then
          lighting.Brightness = _loopBrightnessVal
        end
      end)
      _nvL.notify("LoopBrightness", "Locked at " .. _loopBrightnessVal)
    end)
    reg("unloopbrightness", "Unlock looped brightness", "", function()
      if _loopBrightnessConn then
        _loopBrightnessConn:Disconnect()
        _loopBrightnessConn = nil
      end
      _nvL.notify("LoopBrightness", "Unlocked")
    end)
  end
  reg("globalshadows", "Enable global shadows", "", { "gs" }, function()
    game:GetService("Lighting").GlobalShadows = true
    _nvL.notify("Shadows", "Enabled")
  end)
  reg("unglobalshadows", "Disable global shadows", "", { "ugs" }, function()
    game:GetService("Lighting").GlobalShadows = false
    _nvL.notify("Shadows", "Disabled")
  end)
  do
    local SKY_FACES = {
      "SkyboxBk",
      "SkyboxDn",
      "SkyboxFt",
      "SkyboxLf",
      "SkyboxRt",
      "SkyboxUp",
    }
    local _sky = {
      url = nil,
      skies = {},
      atmos = {},
      conns = {},
    }
    local function skyImageFromUrl(url)
      local ok, body = pcall(function()
        return game:HttpGet(url)
      end)
      if not ok or type(body) ~= "string" then
        return nil, "Could not download that image"
      end
      local ext
      if body:sub(1, 8) == "\137PNG\r\n\26\n" then
        ext = "png"
      elseif body:sub(1, 3) == "\255\216\255" then
        ext = "jpg"
      else
        return nil, "That link isn't a PNG or JPG image"
      end
      if type(writefile) ~= "function" or type(getcustomasset) ~= "function" then
        return nil, "Your executor can't load images from links"
      end
      local h = 0
      for i = 1, #url do
        h = (h * 31 + url:byte(i)) % 4294967296
      end
      local path = "Novoline/skybox/" .. string.format("%08x", h) .. "." .. ext
      local asset
      pcall(function()
        if isfolder and not isfolder("Novoline") and makefolder then
          makefolder("Novoline")
        end
        if isfolder and not isfolder("Novoline/skybox") and makefolder then
          makefolder("Novoline/skybox")
        end
        writefile(path, body)
        asset = getcustomasset(path)
      end)
      if type(asset) ~= "string" or asset == "" then
        return nil, "Could not load that image"
      end
      return asset
    end
    local function skyImageFromInput(input)
      input = tostring(input):match("^%s*(.-)%s*$")
      if input:match("^https?://") then
        return skyImageFromUrl(input)
      end
      if input:match("^rbxasset") or input:match("^rbxthumb://") then
        return input
      end
      local id = input:match("%d+")
      if not id then
        return nil, "Enter an image ID or an image link"
      end
      local okObj, objs = pcall(function()
        return game:GetObjects("rbxassetid://" .. id)
      end)
      local obj = okObj and type(objs) == "table" and objs[1]
      if obj and (obj:IsA("Decal") or obj:IsA("Texture")) and obj.Texture ~= "" then
        return obj.Texture
      end
      return "rbxassetid://" .. id
    end
    local function skyRemember(sky, created)
      if _sky.skies[sky] then
        return
      end
      local saved = { _created = created }
      for _, f in SKY_FACES do
        saved[f] = sky[f]
      end
      _sky.skies[sky] = saved
    end
    local function skyPaint(sky)
      skyRemember(sky, false)
      for _, f in SKY_FACES do
        if sky[f] ~= _sky.url then
          sky[f] = _sky.url
        end
      end
      _sky.conns[#_sky.conns + 1] = sky.Changed:Connect(function(prop)
        if _sky.url and table.find(SKY_FACES, prop) and sky[prop] ~= _sky.url then
          sky[prop] = _sky.url
        end
      end)
    end
    reg("skybox", "Replace the skybox with an image ID or link", "<id|url>", function(a)
      local input = a[2] and table.concat(a, " ", 2)
      if not input then
        _nvL.notify("Skybox", "Usage: skybox <image id or link>")
        return
      end
      if input:match("^https?://") then
        _nvL.notify("Skybox", "Downloading image", 2)
      end
      local url, err = skyImageFromInput(input)
      if not url then
        _nvL.notify("Skybox", err)
        return false
      end
      for _, c in _sky.conns do
        c:Disconnect()
      end
      _sky.conns = {}
      _sky.url = url
      local lighting = game:GetService("Lighting")
      local found = false
      for _, ch in lighting:GetChildren() do
        if ch:IsA("Sky") then
          found = true
          skyPaint(ch)
        end
      end
      if not found then
        local sky = createInstance("Sky", { Parent = lighting })
        skyRemember(sky, true)
        skyPaint(sky)
      end
      for _, ch in lighting:GetChildren() do
        if ch:IsA("Atmosphere") and not _sky.atmos[ch] then
          _sky.atmos[ch] = { Density = ch.Density, Haze = ch.Haze, Glare = ch.Glare }
          ch.Density, ch.Haze, ch.Glare = 0, 0, 0
        end
      end
      _sky.conns[#_sky.conns + 1] = lighting.ChildAdded:Connect(function(ch)
        if not _sky.url then
          return
        end
        if ch:IsA("Sky") then
          task.defer(skyPaint, ch)
        elseif ch:IsA("Atmosphere") and not _sky.atmos[ch] then
          _sky.atmos[ch] = { Density = ch.Density, Haze = ch.Haze, Glare = ch.Glare }
          ch.Density, ch.Haze, ch.Glare = 0, 0, 0
        end
      end)
      _nvL.notify("Skybox", "Applied")
    end)
    reg("unskybox", "Restore the original skybox", "", function()
      if not _sky.url then
        _nvL.notify("Skybox", "No skybox active")
        return
      end
      _sky.url = nil
      for _, c in _sky.conns do
        c:Disconnect()
      end
      _sky.conns = {}
      for sky, saved in _sky.skies do
        if sky.Parent then
          if saved._created then
            sky:Destroy()
          else
            for _, f in SKY_FACES do
              sky[f] = saved[f]
            end
          end
        end
      end
      for atm, saved in _sky.atmos do
        if atm.Parent then
          atm.Density, atm.Haze, atm.Glare = saved.Density, saved.Haze, saved.Glare
        end
      end
      _sky.skies, _sky.atmos = {}, {}
      _nvL.notify("Skybox", "Restored")
    end)
  end
  reg("copyname", "Copy a player's username to clipboard", "<p>", { "cn" }, function(a)
    local targets = findPlayers(a[2])
    if #targets == 0 then
      return
    end
    setclipboard(targets[1].Name)
    _nvL.notify("CopyName", "Copied: " .. targets[1].Name)
  end)
  reg("copyid", "Copy a player's UserID to clipboard", "<p>", { "cid" }, function(a)
    local targets = findPlayers(a[2])
    if #targets == 0 then
      return
    end
    setclipboard(tostring(targets[1].UserId))
    _nvL.notify("CopyID", "Copied: " .. targets[1].UserId)
  end)
  reg("switchteam", "Switch your team (client-side)", "<s>", { "team" }, function(a)
    local name = table.concat(a, " ", 2):lower()
    local teams = game:GetService("Teams")
    local found
    for _, t in teams:GetTeams() do
      if t.Name:lower():find(name) then
        found = t
        break
      end
    end
    if not found then
      _nvL.notify("SwitchTeam", "Team not found")
      return
    end
    local root = _nvL.lp.Character and _nvL.lp.Character:FindFirstChild("HumanoidRootPart")
    if root then
      for _, v in workspace:GetDescendants() do
        if v:IsA("SpawnLocation") and v.BrickColor == found.TeamColor then
          pcall(firetouchinterest, v, root, 0)
          pcall(firetouchinterest, v, root, 1)
          break
        end
      end
    end
    task.wait(0.1)
    _nvL.notify(
      "SwitchTeam",
      _nvL.lp.Team == found and "Joined " .. found.Name or "Could not join " .. found.Name
    )
  end)
  reg("nosales", "Disable purchase prompt popups", "", { "ns" }, function()
    pcall(function()
      game:GetService("CoreGui").PurchasePrompt.Enabled = false
    end)
    _nvL.notify("NoSales", "Purchase prompts disabled")
  end)
  local _inviscamSaved = {}
  reg("inviscam", "See through walls (InvisiCam mode)", "", { "ic" }, function()
    _inviscamSaved.zoom = _nvL.lp.CameraMaxZoomDistance
    _inviscamSaved.mode = _nvL.lp.DevCameraOcclusionMode
    _nvL.lp.CameraMaxZoomDistance = 600
    _nvL.lp.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Invisicam
    _nvL.notify("InvisCam", "Enabled")
  end)
  reg("uninviscam", "Restore camera from InvisiCam", "", {
    "uic",
  }, function()
    if _inviscamSaved.zoom then
      _nvL.lp.CameraMaxZoomDistance = _inviscamSaved.zoom
    end
    if _inviscamSaved.mode then
      _nvL.lp.DevCameraOcclusionMode = _inviscamSaved.mode
    end
    _inviscamSaved = {}
    _nvL.notify("InvisCam", "Disabled")
  end)
  reg("maxzoom", "Set max camera zoom distance", "<n>", {
    "mz",
  }, function(a)
    local v = tonumber(a[2]) or 128
    _nvL.lp.CameraMaxZoomDistance = v
    _nvL.notify("MaxZoom", "Set to " .. v)
  end)
  reg("time", "Set lighting time", "<s>", { "t" }, function(a)
    local times = { day = 14, night = 0, dawn = 6, noon = 14, sunset = 18 }
    local v = tonumber(a[2]) or times[(a[2] or ""):lower()]
    if not v then
      _nvL.notify("Time", "Use: day, night, dawn, or a number 0-24")
      return
    end
    game:GetService("Lighting").ClockTime = v
    _nvL.notify("Time", "Set to " .. tostring(a[2]))
  end)
  reg("day", "Set time to day", "", function()
    game:GetService("Lighting").ClockTime = 14
    _nvL.notify("Time", "Day")
  end)
  reg("night", "Set time to night", "", function()
    game:GetService("Lighting").ClockTime = 0
    _nvL.notify("Time", "Night")
  end)
  reg("serverinfo", "Show server info", "", { "sinfo", "info" }, function()
    local plrs = game:GetService("Players")
    local info = ("JobID: %s | Players: %d/%d | PlaceID: %d"):format(
      tostring(game.JobId):sub(1, 8) .. "...",
      #plrs:GetPlayers(),
      plrs.MaxPlayers,
      game.PlaceId
    )
    _nvL.notify("Server Info", info)
  end)
  reg("position", "Show your current position", "", { "pos" }, function()
    local root = _nvL.lp.Character and _nvL.lp.Character:FindFirstChild("HumanoidRootPart")
    if not root then
      return
    end
    local p = root.Position
    local str = ("%.1f, %.1f, %.1f"):format(p.X, p.Y, p.Z)
    _nvL.notify("Position", str)
    setclipboard(str)
  end)
  reg(
    "copycoords",
    "Copy current xyz and cframe",
    "",
    { "copycoord", "coords", "copycframe" },
    function()
      local root = _nvL.lp.Character and _nvL.lp.Character:FindFirstChild("HumanoidRootPart")
      if not root then
        _nvL.notify("Coords", "No character found")
        return
      end
      local p = root.Position
      local xyz = ("%.3f, %.3f, %.3f"):format(p.X, p.Y, p.Z)
      local cb = setclipboard or toclipboard
      if cb then
        pcall(cb, xyz)
        _nvL.notify("Coords", "Copied: " .. xyz)
      else
        _nvL.notify("Coords", "Clipboard not supported on this executor")
      end
    end
  )
  local _selfLight = nil
  reg("light", "Attach a light to yourself", "<n>", { "li" }, function(a)
    local char = _nvL.lp.Character
    if not char then
      return
    end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then
      return
    end
    if _selfLight then
      _selfLight:Destroy()
    end
    local pl = createInstance(
      "PointLight",
      { Parent = root, Range = 30, Brightness = tonumber(a[2]) or 5, Shadows = true }
    )
    _selfLight = pl
    _nvL.notify("Light", "Enabled")
  end)
  reg("unlight", "Remove your attached light", "", { "uli" }, function()
    if _selfLight then
      _selfLight:Destroy()
      _selfLight = nil
    end
    _nvL.notify("Light", "Disabled")
  end)
  reg("r", "repeat last command", "", function()
    local last = _G._nv_lastGameCmd
    if last and last ~= "" then
      _nvL.execCmd(last, false)
    end
  end)
  reg("clearprofiles", "Delete every saved Novoline profile", "", { "cpf" }, function()
    _nv_profileStore.data = { version = 1, order = {}, profiles = {} }
    _nv_profileStore:save()
    _nvL.notify("Profiles", "All profiles cleared")
  end)
  reg("autoexecute", "Toggle a command on/off the auto-run list", "<s>", { "ae" }, function(parts)
    local sub = parts[2]
    if not sub then
      if #_nvL._nv_autoexec == 0 then
        _nvL.notify("Autoexecute", "Nothing queued")
      else
        _nvL.notify("Autoexecute", table.concat(_nvL._nv_autoexec, ", "))
      end
      return
    end
    if sub:lower() == "remove" and parts[3] then
      local target = table.concat(parts, " ", 3)
      for i, v in _nvL._nv_autoexec do
        if v:lower() == target:lower() then
          table.remove(_nvL._nv_autoexec, i)
          saveAutoExec()
          _nvL.notify("Autoexecute", "Removed: " .. target)
          return
        end
      end
      _nvL.notify("Autoexecute", "Not found: " .. target)
      return
    end
    local cmd = table.concat(parts, " ", 2)
    for i, v in _nvL._nv_autoexec do
      if v:lower() == cmd:lower() then
        table.remove(_nvL._nv_autoexec, i)
        saveAutoExec()
        _nvL.notify("Autoexecute", "Removed: " .. cmd)
        return
      end
    end
    _nvL._nv_autoexec[#_nvL._nv_autoexec + 1] = cmd
    saveAutoExec()
    _nvL.notify("Autoexecute", "Added: " .. cmd)
  end)
  do
    reg(
      "firework",
      [[Launch into the air spinning like a firework then explode and reset]],
      "",
      function()
        local char = _nvL.lp.Character
        if not char then
          return
        end
        local root = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not root or not hum then
          return
        end
        hum.PlatformStand = true
        local spinPart = createInstance(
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
        local bav = createInstance(
          "BodyAngularVelocity",
          {
            MaxTorque = Vector3.new(0, math.huge, 0),
            AngularVelocity = Vector3.new(0, 160, 0),
            Parent = spinPart,
          }
        )
        local weld =
          createInstance("WeldConstraint", { Part0 = spinPart, Part1 = root, Parent = spinPart })
        local bv = createInstance(
          "BodyVelocity",
          { MaxForce = Vector3.new(0, 1e5, 0), Velocity = Vector3.new(0, 80, 0), Parent = root }
        )
        task.delay(0.3, function()
          if bv and bv.Parent then
            bv:Destroy()
          end
        end)
        local peakConn
        local exploded = false
        peakConn = runService.Heartbeat:Connect(function()
          if exploded then
            peakConn:Disconnect()
            return
          end
          if not root or not root.Parent then
            peakConn:Disconnect()
            return
          end
          if root.AssemblyLinearVelocity.Y <= 0 then
            exploded = true
            peakConn:Disconnect()
            local origin = root.Position
            for _, part in char:GetDescendants() do
              if part:IsA("BasePart") and not part.Anchored then
                pcall(function()
                  local dir = (part.Position - origin)
                  if dir.Magnitude < 0.1 then
                    dir = Vector3.new(
                      math.random() - 0.5,
                      math.random() * 0.5 + 0.3,
                      math.random() - 0.5
                    )
                  end
                  dir = dir.Unit
                  part.AssemblyLinearVelocity = dir * math.random(100, 160)
                  part.AssemblyAngularVelocity =
                    Vector3.new(math.random(-60, 60), math.random(-60, 60), math.random(-60, 60))
                end)
              end
            end
            task.delay(0.1, function()
              if spinPart and spinPart.Parent then
                spinPart:Destroy()
              end
            end)
            task.delay(0.6, function()
              local h = char and char:FindFirstChildOfClass("Humanoid")
              if h then
                h.Health = 0
              end
            end)
          end
        end)
      end
    )
  end
  reg("unraknet", "Disable RakNet desync", "", { "urk", "nord" }, function()
    if _G._nvRaknetSetEnable then
      pcall(_G._nvRaknetSetEnable, false, true)
    end
  end)
  do
    local _cfConn = nil
    reg("clickfling", "Click a player to fling them (SkidFling)", "", { "cf" }, function()
      if _cfConn then
        _nvL.notify("ClickFling", "Already active")
        return
      end
      local mouse = _nvL.lp:GetMouse()
      _cfConn = mouse.Button1Down:Connect(function()
        local target = mouse.Target
        if target and target.Parent then
          local TargetPlayer = game:GetService("Players"):GetPlayerFromCharacter(target.Parent)
          if TargetPlayer and TargetPlayer ~= _nvL.lp then
            local Character = _nvL.lp.Character
            local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
            local RootPart = Humanoid and Humanoid.RootPart
            local TCharacter = TargetPlayer.Character
            local THumanoid = TCharacter and TCharacter:FindFirstChildOfClass("Humanoid")
            local TRootPart = THumanoid and THumanoid.RootPart
            local THead = TCharacter and TCharacter:FindFirstChild("Head")
            if Character and Humanoid and RootPart and TRootPart then
              _nvL.notify("ClickFling", "SkidFlinging " .. TargetPlayer.Name)
              task.spawn(function()
                local flingPart = createInstance(
                  "Part",
                  {
                    Anchored = false,
                    CanCollide = false,
                    Transparency = 1,
                    Size = Vector3.new(1, 1, 1),
                    CFrame = RootPart.CFrame,
                    Parent = workspace,
                  }
                )
                local flingWeld = createInstance(
                  "WeldConstraint",
                  { Part0 = flingPart, Part1 = RootPart, Parent = flingPart }
                )
                local function cleanupFlingPart()
                  if flingPart then
                    flingPart:Destroy()
                    flingPart = nil
                  end
                end
                local cFlingOldPos = RootPart.CFrame
                if THead then
                  workspace.CurrentCamera.CameraSubject = THead
                elseif TRootPart then
                  workspace.CurrentCamera.CameraSubject = THumanoid
                end
                local BV = createInstance(
                  "BodyVelocity",
                  {
                    Parent = flingPart,
                    Velocity = Vector3.new(0, 9e4, 0),
                    MaxForce = Vector3.new(1 / 0, 1 / 0, 1 / 0),
                  }
                )
                local bAV = createInstance(
                  "BodyAngularVelocity",
                  {
                    Parent = flingPart,
                    AngularVelocity = Vector3.new(0, 9e4, 0),
                    MaxTorque = Vector3.new(1 / 0, 1 / 0, 1 / 0),
                  }
                )
                local function FPos(BasePart, Pos, Ang)
                  local targetCFrame = CFrame.new(BasePart.Position) * Pos * Ang
                  flingPart.CFrame = targetCFrame
                  Character:SetPrimaryPartCFrame(targetCFrame)
                  flingPart.Velocity = Vector3.new(0, 9e4, 0)
                  flingPart.RotVelocity = Vector3.new(0, 9e4, 0)
                end
                local function SFBasePart(BasePart)
                  local TimeToWait = 2
                  local Time = tick()
                  local Angle = 0
                  repeat
                    if RootPart and THumanoid then
                      Angle = Angle + 100
                      FPos(
                        BasePart,
                        CFrame.new(0, 1.5, 0) + THumanoid.MoveDirection,
                        CFrame.Angles(math.rad(Angle), 0, 0)
                      )
                      task.wait()
                      FPos(
                        BasePart,
                        CFrame.new(0, -1.5, 0) + THumanoid.MoveDirection,
                        CFrame.Angles(math.rad(Angle), 0, 0)
                      )
                      task.wait()
                      FPos(
                        BasePart,
                        CFrame.new(2.25, 1.5, -2.25) + THumanoid.MoveDirection,
                        CFrame.Angles(math.rad(Angle), 0, 0)
                      )
                      task.wait()
                      FPos(
                        BasePart,
                        CFrame.new(-2.25, -1.5, 2.25) + THumanoid.MoveDirection,
                        CFrame.Angles(math.rad(Angle), 0, 0)
                      )
                      task.wait()
                    else
                      break
                    end
                  until BasePart.Parent ~= TargetPlayer.Character
                    or TargetPlayer.Parent ~= game:GetService("Players")
                    or THumanoid.Sit
                    or Humanoid.Health <= 0
                    or tick() > Time + TimeToWait
                end
                local OrgDestroyHeight = workspace.FallenPartsDestroyHeight
                workspace.FallenPartsDestroyHeight = 0 / 0
                Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
                if TRootPart then
                  SFBasePart(TRootPart)
                elseif THead then
                  SFBasePart(THead)
                end
                cleanupFlingPart()
                Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
                workspace.CurrentCamera.CameraSubject = Humanoid
                repeat
                  RootPart.CFrame = cFlingOldPos * CFrame.new(0, 0.5, 0)
                  Character:SetPrimaryPartCFrame(cFlingOldPos * CFrame.new(0, 0.5, 0))
                  Humanoid:ChangeState("GettingUp")
                  for _, x in Character:GetChildren() do
                    if x:IsA("BasePart") then
                      x.Velocity = Vector3.new()
                      x.RotVelocity = Vector3.new()
                    end
                  end
                  task.wait()
                until (RootPart.Position - cFlingOldPos.p).Magnitude < 25
                workspace.FallenPartsDestroyHeight = OrgDestroyHeight
              end)
            end
          end
        end
      end)
      _nvL.notify("ClickFling", "Enabled ,  Click a player to fling")
    end)
    reg("unclickfling", "Disable clickfling", "", { "ucf" }, function()
      if _cfConn then
        pcall(function()
          _cfConn:Disconnect()
        end)
        _cfConn = nil
      end
      _nvL.notify("ClickFling", "Disabled")
    end)
  end
  reg("chatmute", "Mute a player in your chat", "<p>", { "cm" }, function(a)
    local targets = findPlayers(a[2] or "")
    if #targets == 0 then
      _nvL.notify("ChatMute", "Player not found")
      return
    end
    local req = game:GetService("ReplicatedStorage"):FindFirstChild("DefaultChatSystemChatEvents")
    req = req and req:FindFirstChild("MutePlayerRequest")
    if not req then
      _nvL.notify("ChatMute", "Legacy chat not found")
      return
    end
    for _, plr in targets do
      if req then
        pcall(function()
          req:InvokeServer(plr.Name)
        end)
      end
      _nvL.notify("ChatMute", "Muted " .. plr.Name)
    end
  end)
  reg("unchatmute", "Unmute a player in your chat", "<p>", { "ucm" }, function(a)
    local targets = findPlayers(a[2] or "")
    if #targets == 0 then
      _nvL.notify("ChatMute", "Player not found")
      return
    end
    local req = game:GetService("ReplicatedStorage"):FindFirstChild("DefaultChatSystemChatEvents")
    req = req and req:FindFirstChild("UnMutePlayerRequest")
    if not req then
      _nvL.notify("ChatMute", "Legacy chat not found")
      return
    end
    for _, plr in targets do
      if req then
        pcall(function()
          req:InvokeServer(plr.Name)
        end)
      end
      _nvL.notify("ChatMute", "Unmuted " .. plr.Name)
    end
  end)
  do
    local _hoverGui = nil
    local _hoverConn = nil
    reg("hoverinventory", "Show a player's inventory on hover", "", { "hi" }, function()
      if _hoverConn then
        _nvL.notify("HoverInv", "Already active")
        return
      end
      local mouse = _nvL.lp:GetMouse()
      _hoverGui = createInstance("ScreenGui")
      _G._nv_stealthParent(_hoverGui)
      local label = createInstance(
        "TextLabel",
        {
          Parent = _hoverGui,
          Size = UDim2.new(0, 200, 0, 40),
          BackgroundTransparency = 0,
          BackgroundColor3 = Color3.fromRGB(26, 28, 38),
          TextColor3 = Color3.new(1, 1, 1),
          TextSize = 13,
          Font = font,
          Visible = false,
        }
      )
      local corner = createInstance("UICorner", { Parent = label, CornerRadius = UDim.new(0, 10) })
      _hoverConn = runService.RenderStepped:Connect(function()
        local target = mouse.Target
        local found = false
        if target and target.Parent then
          local player = game:GetService("Players"):GetPlayerFromCharacter(target.Parent)
          if player and player ~= _nvL.lp and player:FindFirstChild("Backpack") then
            found = true
            label.Visible = true
            label.Position = UDim2.new(0, mouse.X + 15, 0, mouse.Y + 15)
            local items = {}
            for _, v in player.Backpack:GetChildren() do
              if v:IsA("Tool") then
                items[#items + 1] = v.Name
              end
            end
            if player.Character then
              local eq = player.Character:FindFirstChildOfClass("Tool")
              if eq then
                items[#items + 1] = eq.Name .. " (Equipped)"
              end
            end
            if #items == 0 then
              label.Text = " " .. player.Name .. "'s Inventory:\n [Empty]"
              label.Size = UDim2.new(0, 200, 0, 35)
            else
              local text = " "
                .. player.Name
                .. "'s Inventory:\n - "
                .. table.concat(items, "\n - ")
              label.Text = text
              label.Size = UDim2.new(0, 220, 0, 25 + (#items * 15))
            end
          end
        end
        if not found then
          label.Visible = false
        end
      end)
      _nvL.notify("HoverInv", "Enabled")
    end)
    reg("unhoverinventory", "Disable hoverinventory", "", { "uhi" }, function()
      if _hoverConn then
        pcall(function()
          _hoverConn:Disconnect()
        end)
        _hoverConn = nil
      end
      if _hoverGui then
        pcall(function()
          _hoverGui:Destroy()
        end)
        _hoverGui = nil
      end
      _nvL.notify("HoverInv", "Disabled")
    end)
  end
  local extra = { speed = 60, guis = {}, boxes = setmetatable({}, { __mode = "k" }) }
  local function body()
    local char = _nvL.lp.Character
    return char and char:FindFirstChild("HumanoidRootPart"),
      char and char:FindFirstChildOfClass("Humanoid")
  end
  local function settle(char, spot)
    local root = char:WaitForChild("HumanoidRootPart", 10)
    if not root then
      return
    end
    local held, started = 0, os.clock()
    while root.Parent and held < 0.5 and os.clock() - started < 4 do
      if (root.Position - spot.Position).Magnitude > 5 then
        root.AssemblyLinearVelocity = Vector3.zero
        root.CFrame = spot
        held = 0
      else
        held += runService.Heartbeat:Wait()
      end
    end
  end
  local function copy(title, value)
    local cb = setclipboard or toclipboard
    if not cb then
      _nvL.notify(title, "Clipboard not supported on this executor")
      return
    end
    pcall(cb, tostring(value))
    _nvL.notify(title, "Copied: " .. tostring(value))
  end
  reg("antivoid", "Put you back on the ground when you fall into the void", "", { "av" }, function()
    if extra.void then
      _nvL.notify("AntiVoid", "Already on")
      return
    end
    local safe
    extra.void = runService.Heartbeat:Connect(function()
      local root, hum = body()
      if not (root and hum) then
        return
      end
      if hum.FloorMaterial ~= Enum.Material.Air then
        safe = root.CFrame
      elseif safe and root.Position.Y < workspace.FallenPartsDestroyHeight + 30 then
        root.AssemblyLinearVelocity = Vector3.zero
        root.CFrame = safe + Vector3.new(0, 4, 0)
      end
    end)
    _nvL.notify("AntiVoid", "On")
  end)
  reg("unantivoid", "Stop antivoid", "", { "uav" }, function()
    if extra.void then
      extra.void:Disconnect()
      extra.void = nil
    end
    _nvL.notify("AntiVoid", "Off")
  end)
  reg("hitbox", "Enlarge player hitboxes on your screen", "<p> <n>", { "hb" }, function(a)
    local query, size = a[2], tonumber(a[3])
    if tonumber(query) and not size then
      query, size = "others", tonumber(query)
    end
    size = math.clamp(size or 10, 2, 50)
    local count = 0
    for _, p in findPlayers(query or "others") do
      local root = p ~= _nvL.lp and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
      if root then
        if not extra.boxes[root] then
          extra.boxes[root] = { root.Size, root.Transparency, root.CanCollide }
        end
        root.Size = Vector3.new(size, size, size)
        root.Transparency = 0.7
        root.CanCollide = false
        count += 1
      end
    end
    _nvL.notify(
      "Hitbox",
      count > 0 and ("Size " .. size .. " on " .. count .. (count == 1 and " player" or " players"))
        or "No players found"
    )
  end)
  reg("unhitbox", "Restore player hitboxes", "", { "unhb" }, function()
    for root, was in extra.boxes do
      if root.Parent then
        root.Size, root.Transparency, root.CanCollide = was[1], was[2], was[3]
      end
      extra.boxes[root] = nil
    end
    _nvL.notify("Hitbox", "Restored")
  end)
  reg("tweengoto", "Glide to a player", "<p>", { "tweento", "tgoto" }, function(a)
    local target = findPlayers(a[2] or "")[1]
    local goal = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
    local root = body()
    if not (goal and root) then
      _nvL.notify("TweenGoto", "Player not found")
      return
    end
    if extra.glide then
      extra.glide:Cancel()
    end
    local seconds = math.max((goal.Position - root.Position).Magnitude / extra.speed, 0.1)
    extra.glide = tweenService:Create(
      root,
      TweenInfo.new(seconds, Enum.EasingStyle.Linear),
      { CFrame = goal.CFrame }
    )
    extra.glide:Play()
    _nvL.notify("TweenGoto", "Gliding to " .. target.DisplayName)
  end)
  reg("tweenspeed", "Set tweengoto speed in studs per second", "<n>", function(a)
    extra.speed = math.clamp(tonumber(a[2]) or 60, 5, 500)
    _nvL.notify("TweenGoto", "Speed " .. extra.speed)
  end)
  reg("hideguis", "Hide the game's own interface", "", { "hidegui" }, function()
    local gui = _nvL.lp:FindFirstChildOfClass("PlayerGui")
    local count = 0
    for _, g in gui and gui:GetChildren() or {} do
      if g:IsA("ScreenGui") and g.Enabled then
        g.Enabled = false
        extra.guis[#extra.guis + 1] = g
        count += 1
      end
    end
    _nvL.notify("Guis", "Hid " .. count)
  end)
  reg("showguis", "Show the game's interface again", "", { "showgui" }, function()
    for _, g in extra.guis do
      if g.Parent then
        g.Enabled = true
      end
    end
    extra.guis = {}
    _nvL.notify("Guis", "Shown")
  end)
  reg("norender", "Turn 3D rendering off to save FPS", "", function()
    runService:Set3dRenderingEnabled(false)
    _nvL.notify("Render", "3D rendering off")
  end)
  reg("render", "Turn 3D rendering back on", "", function()
    runService:Set3dRenderingEnabled(true)
    _nvL.notify("Render", "3D rendering on")
  end)
  reg("firstperson", "Lock the camera to first person", "", { "firstp", "fp" }, function()
    _nvL.lp.CameraMode = Enum.CameraMode.LockFirstPerson
    _nvL.notify("Camera", "First person")
  end)
  reg("thirdperson", "Unlock the camera from first person", "", {
    "thirdp",
  }, function()
    _nvL.lp.CameraMode = Enum.CameraMode.Classic
    _nvL.notify("Camera", "Third person")
  end)
  reg("anchor", "Freeze yourself in place", "", function()
    local root = body()
    if not root then
      _nvL.notify("Anchor", "No character found")
      return
    end
    root.Anchored = true
    _nvL.notify("Anchor", "Anchored")
  end)
  reg("unanchor", "Unfreeze yourself", "", function()
    local root = body()
    if not root then
      _nvL.notify("Anchor", "No character found")
      return
    end
    root.Anchored = false
    _nvL.notify("Anchor", "Released")
  end)
  reg("trip", "Fall over", "", function()
    local root, hum = body()
    if not (root and hum) then
      _nvL.notify("Trip", "No character found")
      return
    end
    hum:ChangeState(Enum.HumanoidStateType.FallingDown)
    root.AssemblyLinearVelocity = root.CFrame.LookVector * 30
  end)
  reg("maxslope", "Set the steepest slope you can walk up", "<n>", { "slope" }, function(a)
    local _, hum = body()
    if not hum then
      _nvL.notify("Slope", "No character found")
      return
    end
    hum.MaxSlopeAngle = math.clamp(tonumber(a[2]) or 89, 0, 89)
    _nvL.notify("Slope", "Max slope " .. hum.MaxSlopeAngle)
  end)
  reg("autoclick", "Click on a timer at your mouse position", "<n>", { "ac" }, function(a)
    local vim = game:GetService("VirtualInputManager")
    local input = game:GetService("UserInputService")
    local every = math.clamp(tonumber(a[2]) or 0.1, 0.05, 10)
    extra.click = (extra.click or 0) + 1
    local token = extra.click
    task.spawn(function()
      while extra.click == token do
        local at = input:GetMouseLocation()
        pcall(vim.SendMouseButtonEvent, vim, at.X, at.Y, 0, true, game, 1)
        pcall(vim.SendMouseButtonEvent, vim, at.X, at.Y, 0, false, game, 1)
        task.wait(every)
      end
    end)
    _nvL.notify("AutoClick", "Every " .. every .. "s")
  end)
  reg("unautoclick", "Stop autoclick", "", { "unac" }, function()
    extra.click = (extra.click or 0) + 1
    _nvL.notify("AutoClick", "Off")
  end)
  reg("autojump", "Jump again every time you land", "", { "aj" }, function()
    if extra.hop then
      _nvL.notify("AutoJump", "Already on")
      return
    end
    extra.hop = runService.Heartbeat:Connect(function()
      local _, hum = body()
      if
        hum
        and hum.FloorMaterial ~= Enum.Material.Air
        and hum:GetState() ~= Enum.HumanoidStateType.Jumping
      then
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
      end
    end)
    _nvL.notify("AutoJump", "On")
  end)
  reg("unautojump", "Stop autojump", "", { "unaj" }, function()
    if extra.hop then
      extra.hop:Disconnect()
      extra.hop = nil
    end
    _nvL.notify("AutoJump", "Off")
  end)
  reg("lay", "Lie down", "", { "laydown" }, function()
    local root, hum = body()
    if not (root and hum) then
      _nvL.notify("Lay", "No character found")
      return
    end
    hum.Sit = true
    task.delay(0.1, function()
      if not root.Parent then
        return
      end
      root.CFrame = root.CFrame * CFrame.Angles(math.rad(90), 0, 0)
      for _, track in hum:GetPlayingAnimationTracks() do
        track:Stop()
      end
    end)
  end)
  reg("norotate", "Stop your character turning with the camera", "", function()
    local _, hum = body()
    if not hum then
      _nvL.notify("Rotate", "No character found")
      return
    end
    hum.AutoRotate = false
    _nvL.notify("Rotate", "Locked")
  end)
  reg("unnorotate", "Let your character turn again", "", function()
    local _, hum = body()
    if not hum then
      _nvL.notify("Rotate", "No character found")
      return
    end
    hum.AutoRotate = true
    _nvL.notify("Rotate", "Free")
  end)
  reg("animspeed", "Play your animations faster or slower", "<n>", function(a)
    extra.pace = math.clamp(tonumber(a[2]) or 2, 0, 10)
    if not extra.paceConn then
      extra.paceConn = runService.Heartbeat:Connect(function()
        local _, hum = body()
        if not hum then
          return
        end
        for _, track in hum:GetPlayingAnimationTracks() do
          track:AdjustSpeed(extra.pace)
        end
      end)
    end
    _nvL.notify("AnimSpeed", "x" .. extra.pace)
  end)
  reg("unanimspeed", "Play your animations at normal speed", "", function()
    if extra.paceConn then
      extra.paceConn:Disconnect()
      extra.paceConn = nil
    end
    local _, hum = body()
    for _, track in hum and hum:GetPlayingAnimationTracks() or {} do
      track:AdjustSpeed(1)
    end
    _nvL.notify("AnimSpeed", "Normal")
  end)
  reg("refresh", "Respawn and return to the same spot", "", { "re" }, function()
    local root, hum = body()
    if not (root and hum) then
      _nvL.notify("Refresh", "No character found")
      return
    end
    local spot = root.CFrame
    local once
    once = _nvL.lp.CharacterAdded:Connect(function(char)
      once:Disconnect()
      settle(char, spot)
    end)
    hum.Health = 0
    _nvL.notify("Refresh", "Respawning here")
  end)
  reg("spawnpoint", "Respawn where you are standing now", "", {
    "setspawn",
  }, function()
    local root = body()
    if not root then
      _nvL.notify("Spawn", "No character found")
      return
    end
    extra.spawn = root.CFrame
    if not extra.spawnConn then
      extra.spawnConn = _nvL.lp.CharacterAdded:Connect(function(char)
        if extra.spawn then
          settle(char, extra.spawn)
        end
      end)
    end
    _nvL.notify("Spawn", "Set to this spot")
  end)
  reg("nospawnpoint", "Respawn at the game's spawn again", "", { "removespawn" }, function()
    if extra.spawnConn then
      extra.spawnConn:Disconnect()
      extra.spawnConn = nil
    end
    extra.spawn = nil
    _nvL.notify("Spawn", "Cleared")
  end)
  reg("clicktp", "Hold Ctrl and click to teleport there", "", { "ctp", "clickteleport" }, function()
    if extra.jump then
      _nvL.notify("ClickTP", "Already on")
      return
    end
    local mouse = _nvL.lp:GetMouse()
    local input = game:GetService("UserInputService")
    extra.jump = input.InputBegan:Connect(function(press, handled)
      local root = body()
      if handled or press.UserInputType ~= Enum.UserInputType.MouseButton1 or not root then
        return
      end
      if input:IsKeyDown(Enum.KeyCode.LeftControl) and mouse.Target then
        root.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 3, 0)) * root.CFrame.Rotation
      end
    end)
    _nvL.notify("ClickTP", "Hold Ctrl and click")
  end)
  reg("unclicktp", "Stop click teleport", "", { "unctp" }, function()
    if extra.jump then
      extra.jump:Disconnect()
      extra.jump = nil
    end
    _nvL.notify("ClickTP", "Off")
  end)
  reg("pausemusic", "Pause the song that is playing", "", { "pause", "stopmusic" }, function()
    if _G._nv_mp3IsPlaying ~= true then
      _nvL.notify("Music", "Nothing is playing")
      return
    end
    if _G._nv_mp3Toggle then
      _G._nv_mp3Toggle()
    end
  end)
  reg("playmusic", "Resume the paused song", "", { "resume", "resumemusic" }, function()
    if _G._nv_mp3IsPlaying == true then
      _nvL.notify("Music", "Already playing")
      return
    end
    if _G._nv_mp3Toggle then
      _G._nv_mp3Toggle()
    end
  end)
  reg("nextsong", "Skip to the next song", "", { "skip", "skipsong" }, function()
    if _G._nv_mp3Next then
      _G._nv_mp3Next()
    end
  end)
  reg("prevsong", "Go back to the previous song", "", {
    "previoussong",
  }, function()
    if _G._nv_mp3Prev then
      _G._nv_mp3Prev()
    end
  end)
  reg("newchat", "Start a fresh conversation with the assistant", "", { "clearchat" }, function()
    if _G._nv_assist then
      _G._nv_assist.fresh()
    end
    _nvL.notify("Assistant", "New chat started, the old one is saved")
  end)
  reg("chats", "Open your saved assistant chats", "", { "chathistory" }, function()
    if _G._nv_islandBar then
      task.defer(_G._nv_islandBar.show, { chat = true, browse = true })
    end
  end)
  reg("copyplaceid", "Copy this game's place id", "", { "placeid" }, function()
    copy("Place", game.PlaceId)
  end)
  reg("copyuserid", "Copy a player's user id", "<p>", {
    "userid",
  }, function(a)
    local target = findPlayers(a[2] or "me")[1]
    if not target then
      _nvL.notify("UserId", "Player not found")
      return
    end
    copy("UserId", target.UserId)
  end)
  reg(
    "themepack",
    "Pack a folder from Novoline/themes into a .nvtheme file",
    "<s>",
    { "packtheme" },
    function(a)
      local _, said = false, "Themes are unavailable"
      if _G._nv_themePack then
        _, said = _G._nv_themePack(table.concat(a, " ", 2))
      end
      _nvL.notify("Themes", said)
    end
  )
  reg("themereload", "Load the themes in Novoline/themes again", "", { "reloadthemes" }, function()
    local count = _G._nv_themeScan and _G._nv_themeScan() or 0
    _nvL.notify("Themes", count .. " loaded from Novoline/themes")
  end)
end

]===] }
	NVSRC[#NVSRC + 1] = { "m097_aR", [===[
return function(env)
  local _nvL = env._nvL
  local reg = env.reg
  local lighting = game:GetService("Lighting")
  local players = game:GetService("Players")
  local runService = game:GetService("RunService")
  local BUDGET = 0.003
  local A = { on = false, saved = {}, queue = {}, head = 1, token = 0 }
  local OFF_CLASSES = {
    "ParticleEmitter",
    "Trail",
    "Beam",
    "Fire",
    "Smoke",
    "Sparkles",
  }
  local function isCharacterPart(d)
    local model = d:FindFirstAncestorWhichIsA("Model")
    while model do
      if players:GetPlayerFromCharacter(model) then
        return true
      end
      model = model:FindFirstAncestorWhichIsA("Model")
    end
    return false
  end
  local function set(d, prop, value)
    local ok, cur = pcall(function()
      return d[prop]
    end)
    if not ok or cur == value then
      return
    end
    local s = A.saved[d]
    if not s then
      s = {}
      A.saved[d] = s
    end
    if s[prop] == nil then
      s[prop] = cur
    end
    pcall(function()
      d[prop] = value
    end)
  end
  local function lower(d)
    if d:IsA("BasePart") then
      set(d, "CastShadow", false)
      if not isCharacterPart(d) then
        set(d, "Material", Enum.Material.Plastic)
        set(d, "Reflectance", 0)
      end
      return
    end
    if d:IsA("Decal") then
      if not isCharacterPart(d) then
        set(d, "Transparency", 1)
      end
      return
    end
    for _, class in OFF_CLASSES do
      if d:IsA(class) then
        set(d, "Enabled", false)
        return
      end
    end
    if d:IsA("ForceField") or d:IsA("Explosion") then
      set(d, "Visible", false)
    elseif d:IsA("Clouds") then
      set(d, "Enabled", false)
    end
  end
  local function lowerWorld()
    set(lighting, "GlobalShadows", false)
    set(lighting, "EnvironmentDiffuseScale", 0)
    set(lighting, "EnvironmentSpecularScale", 0)
    set(lighting, "FogStart", 9e9)
    set(lighting, "FogEnd", 9e9)
    for _, d in lighting:GetDescendants() do
      if d:IsA("PostEffect") and d.Name:sub(1, 3) ~= "_NV" then
        set(d, "Enabled", false)
      end
    end
    local terrain = workspace:FindFirstChildWhichIsA("Terrain")
    if terrain then
      set(terrain, "WaterWaveSize", 0)
      set(terrain, "WaterWaveSpeed", 0)
      set(terrain, "WaterReflectance", 0)
      set(terrain, "WaterTransparency", 1)
      set(terrain, "Decoration", false)
    end
    pcall(function()
      local rendering = settings().Rendering
      A.quality = rendering.QualityLevel
      rendering.QualityLevel = Enum.QualityLevel.Level01
    end)
  end
  local drain
  drain = function(token)
    if A.draining then
      return
    end
    A.draining = true
    task.spawn(function()
      while A.token == token and A.head <= #A.queue do
        local start = os.clock()
        while A.head <= #A.queue and os.clock() - start < BUDGET do
          pcall(lower, A.queue[A.head])
          A.head += 1
        end
        if A.head <= #A.queue then
          runService.Heartbeat:Wait()
        end
      end
      A.draining = false
      if A.token == token then
        A.queue, A.head = {}, 1
      elseif A.on and A.head <= #A.queue then
        drain(A.token)
      end
    end)
  end
  local function start()
    if A.on then
      return
    end
    A.on = true
    A.token += 1
    local token = A.token
    lowerWorld()
    A.queue, A.head = workspace:GetDescendants(), 1
    A.added = workspace.DescendantAdded:Connect(function(d)
      A.queue[#A.queue + 1] = d
      drain(token)
    end)
    drain(token)
  end
  local function stop()
    if not A.on then
      return
    end
    A.on = false
    A.token += 1
    if A.added then
      A.added:Disconnect()
      A.added = nil
    end
    A.queue, A.head = {}, 1
    local saved = A.saved
    A.saved = {}
    if A.quality then
      pcall(function()
        settings().Rendering.QualityLevel = A.quality
      end)
      A.quality = nil
    end
    task.spawn(function()
      local begin = os.clock()
      for d, props in saved do
        if A.on then
          local s = A.saved[d] or {}
          for prop, value in props do
            s[prop] = value
          end
          A.saved[d] = s
        elseif d.Parent then
          for prop, value in props do
            pcall(function()
              d[prop] = value
            end)
          end
        end
        if os.clock() - begin > BUDGET then
          runService.Heartbeat:Wait()
          begin = os.clock()
        end
      end
    end)
  end
  reg(
    "antilag",
    "Lower graphics for more FPS, undo with unantilag",
    "",
    { "boostfps", "lowgraphics" },
    function()
      start()
      _nvL.notify("Low Graphics", "On")
    end
  )
  reg("unantilag", "Restore graphics after antilag", "", { "uantilag" }, function()
    stop()
    _nvL.notify("Low Graphics", "Off")
  end)
  local gui = _G._nv_stageGui
  if gui then
    gui.Destroying:Connect(stop)
  end
end

]===] }
	NVSRC[#NVSRC + 1] = { "m098_aS", [===[
return function(env)
  local _cs = env._cs
  local _nvL = env._nvL
  local cmdReg = env.cmdReg
  local findPlayers = env.findPlayers
  local getRootPart = env.getRootPart
  local players = env.players
  local reg = env.reg
  local runService = env.runService
  local userInputService = env.userInputService
  local live = {}
  local function add(cat, name, desc, args, aliases, fn)
    reg(name, desc, args, aliases, fn)
    cmdReg[#cmdReg].cat = cat
    cmdReg[#cmdReg].exact = true
  end
  local function toggle(cat, name, aliases, desc, args, title, start)
    add(cat, name, desc, args, aliases, function(a)
      if live[name] then
        live[name]()
        live[name] = nil
      end
      local undo = start(a)
      if not undo then
        return false
      end
      live[name] = undo
      _nvL.notify(title, "On")
    end)
    add(cat, "un" .. name, "Turn off " .. title:lower(), "", {}, function()
      local undo = live[name]
      live[name] = nil
      if undo then
        undo()
      end
      _nvL.notify(title, "Off")
    end)
  end
  local function me()
    local char = _nvL.lp.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    return char, hum, char and getRootPart(char)
  end
  local function num(v, default, lo, hi)
    return math.clamp(tonumber(v) or default, lo, hi)
  end
  local function typing()
    return userInputService:GetFocusedTextBox() ~= nil
  end
  local function key(k)
    return not typing() and userInputService:IsKeyDown(k)
  end
  local function other(q)
    if not q or q == "" then
      return nil
    end
    for _, p in findPlayers(q) do
      if p ~= _nvL.lp then
        return p
      end
    end
    return nil
  end
  local function rootOf(p)
    local char = p and p.Character
    return char and getRootPart(char)
  end
  local function place(cf)
    local _, _, root = me()
    if not root then
      return false
    end
    root.AssemblyLinearVelocity = Vector3.zero
    root.CFrame = cf
    return true
  end
  local function needPlayer(title, a)
    local p = other(a[2])
    if not p then
      _nvL.notify(title, "Player not found")
      return nil
    end
    if not rootOf(p) then
      _nvL.notify(title, p.DisplayName .. " has no character")
      return nil
    end
    return p
  end
  local function steer(hum, seat)
    local cam = workspace.CurrentCamera
    local look = cam.CFrame.LookVector
    local right = cam.CFrame.RightVector
    local flat = Vector3.new(look.X, 0, look.Z)
    flat = flat.Magnitude > 0.01 and flat.Unit or Vector3.zAxis
    local fwd, side = 0, 0
    local md = hum.MoveDirection
    if md.Magnitude > 0.05 then
      fwd, side = md:Dot(flat), md:Dot(right)
    elseif seat and seat:IsA("VehicleSeat") and (seat.Throttle ~= 0 or seat.Steer ~= 0) then
      fwd, side = seat.Throttle, seat.Steer
    else
      fwd = (key(Enum.KeyCode.W) and 1 or 0) - (key(Enum.KeyCode.S) and 1 or 0)
      side = (key(Enum.KeyCode.D) and 1 or 0) - (key(Enum.KeyCode.A) and 1 or 0)
    end
    local up = ((key(Enum.KeyCode.E) or key(Enum.KeyCode.Space)) and 1 or 0)
      - ((key(Enum.KeyCode.Q) or key(Enum.KeyCode.LeftControl)) and 1 or 0)
    local dir = look * fwd + right * side + Vector3.yAxis * up
    if dir.Magnitude > 1 then
      dir = dir.Unit
    end
    return dir, flat
  end
  toggle(
    "movement",
    "cframefly",
    { "cfly" },
    [[Fly by moving your position directly, gets past some anticheats]],
    "<speed>",
    "CFrame fly",
    function(a)
      local speed = num(a[2], 60, 5, 800)
      local pos
      local conn = runService.Heartbeat:Connect(function(dt)
        local _, hum, root = me()
        if not (hum and root) then
          return
        end
        hum.PlatformStand = true
        local dir, flat = steer(hum)
        if not pos or (root.Position - pos).Magnitude > 4 then
          pos = root.Position
        end
        pos += dir * speed * dt
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        root.CFrame = CFrame.lookAt(pos, pos + flat)
      end)
      return function()
        conn:Disconnect()
        local _, hum, root = me()
        if hum then
          hum.PlatformStand = false
        end
        if root then
          root.AssemblyLinearVelocity = Vector3.zero
        end
      end
    end
  )
  toggle(
    "movement",
    "vfly",
    { "vehiclefly", "carfly" },
    "Fly the vehicle you are sitting in",
    "<speed>",
    "Vehicle fly",
    function(a)
      local speed = num(a[2], 80, 5, 800)
      local _, hum = me()
      if not (hum and hum.SeatPart) then
        _nvL.notify("Vehicle fly", "Sit in a vehicle first")
        return nil
      end
      local pos
      local conn = runService.Heartbeat:Connect(function(dt)
        local _, h = me()
        local seat = h and h.SeatPart
        if not seat then
          return
        end
        local base = seat.AssemblyRootPart or seat
        local dir = steer(h, seat)
        if not pos or (base.Position - pos).Magnitude > 4 then
          pos = base.Position
        end
        pos += dir * speed * dt
        base.AssemblyLinearVelocity = Vector3.zero
        base.AssemblyAngularVelocity = Vector3.zero
        base.CFrame = base.CFrame.Rotation + pos
      end)
      return function()
        conn:Disconnect()
      end
    end
  )
  toggle(
    "movement",
    "vehiclespeed",
    { "vspeed", "carspeed" },
    "Raise the top speed of the car you drive",
    "<n>",
    "Vehicle speed",
    function(a)
      local top = num(a[2], 120, 10, 1000)
      local saved = {}
      local conn = runService.Heartbeat:Connect(function(dt)
        local _, hum = me()
        local seat = hum and hum.SeatPart
        if not (seat and seat:IsA("VehicleSeat")) then
          return
        end
        if saved[seat] == nil then
          saved[seat] = seat.MaxSpeed
        end
        seat.MaxSpeed = top
        if seat.Throttle == 0 then
          return
        end
        local base = seat.AssemblyRootPart or seat
        local heading = seat.CFrame.LookVector * seat.Throttle
        local v = base.AssemblyLinearVelocity
        local along = v:Dot(heading)
        if along < top then
          base.AssemblyLinearVelocity = v + heading * math.min(top - along, top * dt * 1.5)
        end
      end)
      return function()
        conn:Disconnect()
        for seat, was in saved do
          if seat.Parent then
            seat.MaxSpeed = was
          end
        end
      end
    end
  )
  local function shift(title, a, fn)
    local _, _, root = me()
    if not root then
      _nvL.notify(title, "No character")
      return false
    end
    place(fn(root, num(a[2], 10, -100000, 100000)))
    _nvL.notify(title, "Moved")
  end
  add("movement", "tpup", "Teleport straight up", "<n>", {}, function(a)
    return shift("TP up", a, function(root, n)
      return root.CFrame + Vector3.new(0, n, 0)
    end)
  end)
  add("movement", "tpdown", "Teleport straight down", "<n>", {}, function(a)
    return shift("TP down", a, function(root, n)
      return root.CFrame - Vector3.new(0, n, 0)
    end)
  end)
  add("movement", "thru", "Teleport forward through a wall", "<n>", { "through" }, function(a)
    return shift("Thru", a, function(root, n)
      return root.CFrame + root.CFrame.LookVector * n
    end)
  end)
  local function xyz(a)
    local x, y, z = tonumber(a[2]), tonumber(a[3]), tonumber(a[4])
    if not (x and y and z) then
      local packed = a[2] and string.split(a[2], ",")
      if packed and #packed == 3 then
        x, y, z = tonumber(packed[1]), tonumber(packed[2]), tonumber(packed[3])
      end
    end
    if x and y and z then
      return Vector3.new(x, y, z)
    end
    return nil
  end
  add(
    "movement",
    "tppos",
    "Teleport to x y z coordinates",
    "<x> <y> <z>",
    { "tpcoords" },
    function(a)
      local pos = xyz(a)
      if not pos then
        _nvL.notify("TP pos", "Give x y z, like tppos 0 50 0")
        return false
      end
      local _, _, root = me()
      if not root then
        return false
      end
      place(root.CFrame.Rotation + pos)
      _nvL.notify("TP pos", string.format("%d, %d, %d", pos.X, pos.Y, pos.Z))
    end
  )
  add("movement", "offset", "Move yourself by x y z studs", "<x> <y> <z>", {}, function(a)
    local by = xyz(a)
    if not by then
      _nvL.notify("Offset", "Give x y z, like offset 0 10 0")
      return false
    end
    local _, _, root = me()
    if not root then
      return false
    end
    place(root.CFrame + by)
    _nvL.notify("Offset", "Moved")
  end)
  local lastDeath
  local function watchDeath(char)
    local hum = char:WaitForChild("Humanoid", 10)
    if not hum then
      return
    end
    hum.Died:Connect(function()
      local root = getRootPart(char) or char:FindFirstChild("HumanoidRootPart")
      if root and root.Position.Y > workspace.FallenPartsDestroyHeight + 5 then
        lastDeath = root.CFrame
      end
    end)
  end
  if _nvL.lp.Character then
    task.spawn(watchDeath, _nvL.lp.Character)
  end
  _nvL.lp.CharacterAdded:Connect(function(char)
    task.spawn(watchDeath, char)
  end)
  local function backTo(spot, char)
    local root = char:WaitForChild("HumanoidRootPart", 10)
    if not root then
      return
    end
    local held, began = 0, os.clock()
    while root.Parent and held < 0.4 and os.clock() - began < 4 do
      if (root.Position - spot.Position).Magnitude > 4 then
        root.AssemblyLinearVelocity = Vector3.zero
        root.CFrame = spot
        held = 0
      else
        held += runService.Heartbeat:Wait()
      end
    end
  end
  add("movement", "flashback", "Teleport to where you last died", "", { "lastdeath" }, function()
    if not lastDeath then
      _nvL.notify("Flashback", "You have not died yet")
      return false
    end
    place(lastDeath)
    _nvL.notify("Flashback", "Back where you died")
  end)
  toggle(
    "movement",
    "autoflashback",
    { "autofb" },
    "Go back to where you died every time you respawn",
    "",
    "Auto flashback",
    function()
      local conn = _nvL.lp.CharacterAdded:Connect(function(char)
        local spot = lastDeath
        if spot then
          task.spawn(backTo, spot, char)
        end
      end)
      return function()
        conn:Disconnect()
      end
    end
  )
  toggle(
    "movement",
    "edgejump",
    { "ej" },
    "Jump by itself when you walk off an edge",
    "",
    "Edge jump",
    function()
      local grounded = false
      local conn = runService.Heartbeat:Connect(function()
        local _, hum = me()
        if not hum then
          return
        end
        local now = hum.FloorMaterial ~= Enum.Material.Air
        if grounded and not now and hum:GetState() == Enum.HumanoidStateType.Freefall then
          hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
        grounded = now
      end)
      return function()
        conn:Disconnect()
      end
    end
  )
  toggle("movement", "flyjump", { "fj" }, "Hold jump to keep rising", "", "Fly jump", function()
    local conn = runService.Heartbeat:Connect(function()
      local _, hum, root = me()
      if not (hum and root) or hum.Sit then
        return
      end
      if hum.Jump or key(Enum.KeyCode.Space) then
        local rise = hum.UseJumpPower and hum.JumpPower
          or math.sqrt(2 * workspace.Gravity * hum.JumpHeight)
        local v = root.AssemblyLinearVelocity
        root.AssemblyLinearVelocity = Vector3.new(v.X, math.max(v.Y, math.max(rise, 30) * 0.8), v.Z)
      end
    end)
    return function()
      conn:Disconnect()
    end
  end)
  toggle(
    "movement",
    "climb",
    { "wallclimb" },
    "Climb any wall you walk into",
    "",
    "Climb",
    function()
      local params = RaycastParams.new()
      params.FilterType = Enum.RaycastFilterType.Exclude
      local conn = runService.Heartbeat:Connect(function()
        local char, hum, root = me()
        if not (hum and root) or hum.MoveDirection.Magnitude < 0.1 then
          return
        end
        params.FilterDescendantsInstances = {
          char,
        }
        local hit = workspace:Raycast(root.Position, hum.MoveDirection.Unit * 2.8, params)
        if hit and math.abs(hit.Normal.Y) < 0.5 then
          local v = root.AssemblyLinearVelocity
          root.AssemblyLinearVelocity = Vector3.new(v.X, math.max(v.Y, hum.WalkSpeed), v.Z)
        end
      end)
      return function()
        conn:Disconnect()
      end
    end
  )
  toggle(
    "movement",
    "jumpboost",
    {
      "jb",
    },
    "Add extra height to every jump",
    "<n>",
    "Jump boost",
    function(a)
      local extra = num(a[2], 40, 1, 500)
      local was
      local conn = runService.Heartbeat:Connect(function()
        local _, hum, root = me()
        if not (hum and root) then
          return
        end
        local now = hum:GetState()
        if now == Enum.HumanoidStateType.Jumping and was ~= now then
          task.defer(function()
            if root.Parent then
              root.AssemblyLinearVelocity += Vector3.new(0, extra, 0)
            end
          end)
        end
        was = now
      end)
      return function()
        conn:Disconnect()
      end
    end
  )
  toggle(
    "character",
    "instantdeath",
    { "instantdeathscreen", "instantdeatscreen" },
    [[Skip the death animation and show a clean death screen until you respawn]],
    "",
    "Instant death screen",
    function()
      local plr = game:GetService("Players").LocalPlayer
      local conns, screen = {}, nil
      local function clear()
        if screen then
          screen:Destroy()
          screen = nil
        end
      end
      local function show()
        clear()
        local ok, host = pcall(function()
          return gethui()
        end)
        if not ok or typeof(host) ~= "Instance" then
          host = plr:WaitForChild("PlayerGui")
        end
        local g = Instance.new("ScreenGui")
        g.Name, g.IgnoreGuiInset, g.ResetOnSpawn, g.DisplayOrder = "rvDeath", true, false, 990
        local bg = Instance.new("Frame")
        bg.Size, bg.BackgroundColor3 = UDim2.fromScale(1, 1), Color3.new(1, 1, 1)
        bg.BorderSizePixel = 0
        bg.Parent = g
        local shade = Instance.new("UIGradient")
        shade.Color = ColorSequence.new(Color3.fromRGB(8, 14, 26), Color3.fromRGB(70, 14, 30))
        shade.Rotation = 90
        shade.Parent = bg
        local function text(y, size, font, color)
          local l = Instance.new("TextLabel")
          l.BackgroundTransparency, l.AnchorPoint = 1, Vector2.new(0.5, 0.5)
          l.Position, l.Size = UDim2.new(0.5, 0, 0.5, y), UDim2.new(1, -20, 0, size + 10)
          l.Font, l.TextSize, l.TextColor3, l.Text = font, size, color, ""
          l.Parent = bg
          return l
        end
        text(-22, 40, Enum.Font.GothamBlack, Color3.fromRGB(255, 232, 214)).Text = "YOU DIED"
        local left = text(22, 16, Enum.Font.GothamMedium, Color3.fromRGB(126, 226, 255))
        g.Parent = host
        screen = g
        local until_ = os.clock() + game:GetService("Players").RespawnTime
        task.spawn(function()
          while screen == g and g.Parent do
            left.Text = string.format("Respawning in %.1f s", math.max(0, until_ - os.clock()))
            task.wait(0.1)
          end
        end)
      end
      local function watch(char)
        clear()
        local hum = char:WaitForChild("Humanoid", 10)
        if not hum then
          return
        end
        table.insert(
          conns,
          hum.Died:Connect(function()
            for _, track in hum:GetPlayingAnimationTracks() do
              track:Stop(0)
            end
            for _, d in char:GetDescendants() do
              if d:IsA("BasePart") or d:IsA("Decal") then
                d.LocalTransparencyModifier = 1
              end
            end
            show()
          end)
        )
      end
      table.insert(conns, plr.CharacterAdded:Connect(watch))
      if plr.Character then
        task.spawn(watch, plr.Character)
      end
      return function()
        for _, c in conns do
          c:Disconnect()
        end
        clear()
      end
    end
  )
  toggle(
    "character",
    "nofall",
    { "nofalldamage" },
    [[Fall at normal speed and take no fall damage]],
    "",
    "No fall",
    function()
      -- same trick as the ring parts script: hide the fall speed for one frame, then give it back
      local g = (getgenv and getgenv()) or _G
      local conn = runService.Heartbeat:Connect(function()
        local _, hum, root = me()
        if not (hum and root) or g.__rvVelHide then
          return
        end
        g.__rvVelHide = true
        local v = root.AssemblyLinearVelocity
        root.AssemblyLinearVelocity = Vector3.zero
        runService.RenderStepped:Wait()
        if root.Parent then
          root.AssemblyLinearVelocity = v
        end
        g.__rvVelHide = false
      end)
      return function()
        conn:Disconnect()
      end
    end
  )
  local function pushed(root)
    for _, d in root:GetChildren() do
      if
        d:IsA("BodyMover")
        or d:IsA("LinearVelocity")
        or d:IsA("VectorForce")
        or d:IsA("AlignPosition")
      then
        return true
      end
    end
    return false
  end
  toggle(
    "character",
    "antiknockback",
    { "akb", "nokb" },
    "Cancel hits that knock you around",
    "",
    "Anti knockback",
    function()
      local conn = runService.Heartbeat:Connect(function()
        local _, hum, root = me()
        if
          not (hum and root)
          or hum.PlatformStand
          or hum.Sit
          or _cs.flingActive
          or pushed(root)
        then
          return
        end
        local v = root.AssemblyLinearVelocity
        local flat = Vector3.new(v.X, 0, v.Z)
        local cap = math.max(hum.WalkSpeed * 1.6, 30)
        if flat.Magnitude > cap or v.Y > 90 then
          local walk = hum.MoveDirection * hum.WalkSpeed
          root.AssemblyLinearVelocity = Vector3.new(walk.X, math.min(v.Y, 50), walk.Z)
          root.AssemblyAngularVelocity = Vector3.zero
        end
      end)
      return function()
        conn:Disconnect()
      end
    end
  )
  toggle(
    "character",
    "antianchor",
    { "aa" },
    "Stop the game from anchoring you in place",
    "",
    "Anti anchor",
    function()
      local acc = 0
      local conn = runService.Heartbeat:Connect(function(dt)
        acc += dt
        if acc < 0.1 then
          return
        end
        acc = 0
        local char = _nvL.lp.Character
        if not char then
          return
        end
        for _, d in char:GetDescendants() do
          if d:IsA("BasePart") and d.Anchored then
            d.Anchored = false
          end
        end
      end)
      return function()
        conn:Disconnect()
      end
    end
  )
  local tripStates = {
    Enum.HumanoidStateType.FallingDown,
    Enum.HumanoidStateType.Ragdoll,
  }
  toggle(
    "character",
    "antitrip",
    { "notrip" },
    "Never fall over or ragdoll",
    "",
    "Anti trip",
    function()
      local conn = runService.Heartbeat:Connect(function()
        local _, hum = me()
        if not hum then
          return
        end
        for _, s in tripStates do
          if hum:GetStateEnabled(s) then
            hum:SetStateEnabled(s, false)
          end
        end
        local now = hum:GetState()
        if now == Enum.HumanoidStateType.FallingDown or now == Enum.HumanoidStateType.Ragdoll then
          hum:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
      end)
      return function()
        conn:Disconnect()
        local _, hum = me()
        if hum then
          for _, s in tripStates do
            hum:SetStateEnabled(s, true)
          end
        end
      end
    end
  )
  local weight = {}
  local function setWeight(title, d)
    local char = _nvL.lp.Character
    if not char then
      return false
    end
    for _, part in char:GetDescendants() do
      if part:IsA("BasePart") then
        if weight[part] == nil then
          weight[part] = part.CustomPhysicalProperties or false
        end
        part.CustomPhysicalProperties = PhysicalProperties.new(d, 0.3, 0.5)
      end
    end
    _nvL.notify(title, "Density " .. d)
  end
  local function resetWeight()
    for part, was in weight do
      if part.Parent then
        part.CustomPhysicalProperties = was or nil
      end
    end
    table.clear(weight)
    _nvL.notify("Density", "Back to normal")
  end
  add(
    "character",
    "strengthen",
    "Make your character heavier and harder to push",
    "<n>",
    { "heavy" },
    function(a)
      return setWeight("Strengthen", num(a[2], 100, 0.01, 100))
    end
  )
  add("character", "weaken", "Make your character lighter", "<n>", {}, function(a)
    return setWeight("Weaken", num(a[2], 0.01, 0.01, 100))
  end)
  add("character", "unstrengthen", "Turn off strengthen", "", {}, resetWeight)
  add("character", "unweaken", "Turn off weaken", "", {}, resetWeight)
  toggle(
    "movement",
    "loopgoto",
    { "lgoto", "looptp" },
    "Keep teleporting behind a player",
    "<p>",
    "Loop goto",
    function(a)
      local p = needPlayer("Loop goto", a)
      if not p then
        return nil
      end
      local conn = runService.Heartbeat:Connect(function()
        local troot = rootOf(p)
        if troot then
          place(troot.CFrame * CFrame.new(0, 0, 3))
        end
      end)
      local gone = players.PlayerRemoving:Connect(function(left)
        if left == p and live.loopgoto then
          live.loopgoto()
          live.loopgoto = nil
        end
      end)
      return function()
        conn:Disconnect()
        gone:Disconnect()
      end
    end
  )
  add(
    "movement",
    "pulsetp",
    "Teleport to a player for a moment, then come back",
    "<p> <secs>",
    { "ptp" },
    function(a)
      local p = needPlayer("Pulse TP", a)
      local _, _, root = me()
      if not (p and root) then
        return false
      end
      local home = root.CFrame
      local secs = num(a[3], 1, 0.05, 30)
      place(rootOf(p).CFrame * CFrame.new(0, 0, 3))
      task.delay(secs, function()
        place(home)
      end)
      _nvL.notify("Pulse TP", p.DisplayName .. " for " .. secs .. "s")
    end
  )
  add("movement", "torandom", "Teleport to a random player", "", { "tprandom" }, function()
    local pool = {}
    for _, p in players:GetPlayers() do
      if p ~= _nvL.lp and rootOf(p) then
        pool[#pool + 1] = p
      end
    end
    if #pool == 0 then
      _nvL.notify("Random", "Nobody to go to")
      return false
    end
    local p = pool[math.random(#pool)]
    place(rootOf(p).CFrame * CFrame.new(0, 0, 3))
    _nvL.notify("Random", p.DisplayName)
  end)
  local scaring = false
  add(
    "troll",
    "scare",
    "Jump into a player's face or rush past them, then go back",
    "<p> [jump|walk]",
    { "jumpscare" },
    function(a)
      local p = needPlayer("Scare", a)
      local _, _, root = me()
      if not (p and root) or scaring then
        return false
      end
      local mode = tostring(a[3] or "jump"):lower()
      local walk = mode:sub(1, 1) == "w"
      local home = root.CFrame
      scaring = true
      task.spawn(function()
        local span, t0 = walk and 0.35 or 0.45, os.clock()
        while os.clock() - t0 < span do
          local troot = rootOf(p)
          if not (troot and root.Parent) then
            break
          end
          local look = troot.CFrame.LookVector * Vector3.new(1, 0, 1)
          look = look.Magnitude > 0.01 and look.Unit or Vector3.zAxis
          if walk then
            local side = look:Cross(Vector3.yAxis)
            local k = math.min((os.clock() - t0) / span, 1)
            local at = troot.Position + look * 3 + side * (9 - 18 * k)
            place(CFrame.lookAt(at, at - side))
          else
            place(CFrame.lookAt(troot.Position + look * 2, troot.Position))
          end
          runService.Heartbeat:Wait()
        end
        place(home)
        scaring = false
      end)
      _nvL.notify("Scare", (walk and "Walk past " or "Jumpscare ") .. p.DisplayName)
    end
  )
  add("troll", "creep", "Teleport right behind a player", "<p>", {
    "behind",
  }, function(a)
    local p = needPlayer("Creep", a)
    if not p then
      return false
    end
    place(rootOf(p).CFrame * CFrame.new(0, 0, 2.2))
    _nvL.notify("Creep", "Behind " .. p.DisplayName)
  end)
  toggle(
    "misc",
    "lookat",
    { "camlock", "lockon" },
    "Keep your camera pointed at a player",
    "<p>",
    "Look at",
    function(a)
      local p = needPlayer("Look at", a)
      if not p then
        return nil
      end
      local bind = "NvLookAt"
      runService:BindToRenderStep(bind, Enum.RenderPriority.Camera.Value + 1, function()
        local char = p.Character
        local aim = char and (char:FindFirstChild("Head") or getRootPart(char))
        local cam = workspace.CurrentCamera
        if aim and cam then
          cam.CFrame = CFrame.lookAt(cam.CFrame.Position, aim.Position)
        end
      end)
      return function()
        pcall(function()
          runService:UnbindFromRenderStep(bind)
        end)
      end
    end
  )
  local heads = {}
  toggle(
    "exploit",
    "headsize",
    { "bighead" },
    "Make players' heads bigger on your screen",
    "<p> <n>",
    "Head size",
    function(a)
      local q, n = a[2], tonumber(a[3])
      if tonumber(q) and not n then
        q, n = "others", tonumber(q)
      end
      n = math.clamp(n or 5, 1, 50)
      q = q or "others"
      local acc = 0
      local function apply()
        for _, p in findPlayers(q) do
          local head = p ~= _nvL.lp and p.Character and p.Character:FindFirstChild("Head")
          if head and head:IsA("BasePart") then
            if not heads[head] then
              heads[head] = { head.Size, head.CanCollide, head.Massless }
            end
            head.Size = Vector3.new(n, n, n)
            head.CanCollide = false
            head.Massless = true
          end
        end
        for head in heads do
          if not head.Parent then
            heads[head] = nil
          end
        end
      end
      apply()
      local conn = runService.Heartbeat:Connect(function(dt)
        acc += dt
        if acc < 0.5 then
          return
        end
        acc = 0
        apply()
      end)
      return function()
        conn:Disconnect()
        for head, was in heads do
          if head.Parent then
            head.Size, head.CanCollide, head.Massless = was[1], was[2], was[3]
          end
        end
        table.clear(heads)
      end
    end
  )
  add(
    "misc",
    "gotocamera",
    "Teleport to where your camera is",
    "",
    { "gotocam", "tpcam" },
    function()
      local cam = workspace.CurrentCamera
      local _, _, root = me()
      if not (cam and root) then
        return false
      end
      place(root.CFrame.Rotation + cam.CFrame.Position)
      _nvL.notify("Go to camera", "Moved")
    end
  )
  add("misc", "fixcam", "Put your camera back to normal", "", { "resetcam" }, function()
    local cam = workspace.CurrentCamera
    local _, hum = me()
    local sp = game:GetService("StarterPlayer")
    pcall(function()
      runService:UnbindFromRenderStep("NvLookAt")
    end)
    if live.lookat then
      live.lookat()
      live.lookat = nil
    end
    if live.loopfov then
      live.loopfov()
      live.loopfov = nil
    end
    cam.CameraType = Enum.CameraType.Custom
    if hum then
      cam.CameraSubject = hum
    end
    cam.FieldOfView = 70
    _nvL.lp.CameraMode = Enum.CameraMode.Classic
    _nvL.lp.CameraMinZoomDistance = sp.CameraMinZoomDistance
    _nvL.lp.CameraMaxZoomDistance = math.max(sp.CameraMaxZoomDistance, 128)
    _nvL.notify("Camera", "Reset")
  end)
  add(
    "misc",
    "camdistance",
    "Set how far your camera sits from you",
    "<n>",
    { "camdist", "zoom" },
    function(a)
      local n = tonumber(a[2])
      if not n then
        _nvL.notify("Camera", "Give a distance")
        return false
      end
      n = math.clamp(n, 0.5, 100000)
      local lp = _nvL.lp
      local min = lp.CameraMinZoomDistance
      if lp.CameraMaxZoomDistance < n then
        lp.CameraMaxZoomDistance = n
      end
      lp.CameraMinZoomDistance = n
      task.delay(0.15, function()
        lp.CameraMinZoomDistance = math.min(min, n)
      end)
      _nvL.notify("Camera", "Distance " .. n)
    end
  )
  add("misc", "minzoom", "Set your closest camera zoom", "<n>", {}, function(a)
    local n = tonumber(a[2])
    if not n then
      _nvL.notify("Camera", "Give a distance")
      return false
    end
    _nvL.lp.CameraMinZoomDistance = math.clamp(n, 0.5, _nvL.lp.CameraMaxZoomDistance)
    _nvL.notify("Camera", "Min zoom " .. _nvL.lp.CameraMinZoomDistance)
  end)
  toggle(
    "misc",
    "loopfov",
    { "lfov" },
    "Keep your field of view locked",
    "<n>",
    "Loop FOV",
    function(a)
      local n = num(a[2], 90, 1, 120)
      local conn = runService.RenderStepped:Connect(function()
        local cam = workspace.CurrentCamera
        if cam and cam.FieldOfView ~= n then
          cam.FieldOfView = n
        end
      end)
      return function()
        conn:Disconnect()
        workspace.CurrentCamera.FieldOfView = 70
      end
    end
  )
  local function bag()
    return _nvL.lp:FindFirstChildOfClass("Backpack")
  end
  local function held()
    local char = _nvL.lp.Character
    return char and char:FindFirstChildOfClass("Tool")
  end
  add(
    "misc",
    "equiptool",
    "Hold a tool from your backpack by name",
    "<name>",
    { "holdtool" },
    function(a)
      local q = table.concat(a, " ", 2):lower()
      local _, hum = me()
      local pack = bag()
      if q == "" or not (hum and pack) then
        _nvL.notify("Equip", "Give a tool name")
        return false
      end
      local found
      for _, t in pack:GetChildren() do
        if t:IsA("Tool") then
          local n = t.Name:lower()
          if n == q then
            found = t
            break
          end
          if not found and n:find(q, 1, true) then
            found = t
          end
        end
      end
      if not found then
        _nvL.notify("Equip", "No tool called " .. q)
        return false
      end
      hum:EquipTool(found)
      _nvL.notify("Equip", found.Name)
    end
  )
  add(
    "misc",
    "usetools",
    "Use every tool in your backpack at once",
    "",
    { "activatetools" },
    function()
      local char = _nvL.lp.Character
      local pack = bag()
      if not (char and pack) then
        return false
      end
      local used = {}
      for _, t in pack:GetChildren() do
        if t:IsA("Tool") then
          t.Parent = char
          used[#used + 1] = t
        end
      end
      local h = held()
      if h and not table.find(used, h) then
        used[#used + 1] = h
      end
      if #used == 0 then
        _nvL.notify("Use tools", "No tools")
        return false
      end
      for _, t in used do
        pcall(function()
          t:Activate()
        end)
      end
      task.delay(0.25, function()
        for _, t in used do
          if t.Parent == char then
            t.Parent = pack
          end
        end
      end)
      _nvL.notify("Use tools", #used .. " used")
    end
  )
  add(
    "misc",
    "grippos",
    "Move the tool in your hand by x y z",
    "<x> <y> <z>",
    { "grip" },
    function(a)
      local t = held()
      local by = xyz(a)
      if not t then
        _nvL.notify("Grip", "Hold a tool first")
        return false
      end
      if not by then
        _nvL.notify("Grip", "Give x y z")
        return false
      end
      local pack, char = bag(), t.Parent
      t.Grip = CFrame.new(by)
      t.Parent = pack
      task.defer(function()
        t.Parent = char
      end)
      _nvL.notify("Grip", "Moved")
    end
  )
  local function hitWith(tool, char)
    local handle = tool:FindFirstChild("Handle")
    if not (handle and handle:IsA("BasePart")) then
      return
    end
    pcall(function()
      tool:Activate()
    end)
    for _, part in char:GetChildren() do
      if part:IsA("BasePart") then
        firetouchinterest(handle, part, 0)
        firetouchinterest(handle, part, 1)
      end
    end
  end
  local function canTouch(title)
    if typeof(firetouchinterest) ~= "function" then
      _nvL.notify(title, "Your executor has no firetouchinterest")
      return false
    end
    return true
  end
  toggle(
    "troll",
    "aura",
    { "killaura", "toolaura" },
    "Hit everyone near you with the tool you hold",
    "<range>",
    "Aura",
    function(a)
      if not canTouch("Aura") then
        return nil
      end
      local range = num(a[2], 14, 2, 60)
      local acc = 0
      local conn = runService.Heartbeat:Connect(function(dt)
        acc += dt
        if acc < 0.1 then
          return
        end
        acc = 0
        local _, _, root = me()
        local tool = held()
        if not (root and tool) then
          return
        end
        for _, p in players:GetPlayers() do
          local char = p ~= _nvL.lp and p.Character
          local hum = char and char:FindFirstChildOfClass("Humanoid")
          local troot = char and getRootPart(char)
          if
            hum
            and troot
            and hum.Health > 0
            and (troot.Position - root.Position).Magnitude <= range
          then
            hitWith(tool, char)
          end
        end
      end)
      return function()
        conn:Disconnect()
      end
    end
  )
  add(
    "troll",
    "handlekill",
    "Hit a player with your tool until they die",
    "<p>",
    { "hkill" },
    function(a)
      if not canTouch("Handle kill") then
        return false
      end
      local p = needPlayer("Handle kill", a)
      if not p then
        return false
      end
      if not held() then
        _nvL.notify("Handle kill", "Hold a tool first")
        return false
      end
      task.spawn(function()
        local began = os.clock()
        while os.clock() - began < 10 do
          local char = p.Character
          local hum = char and char:FindFirstChildOfClass("Humanoid")
          local tool = held()
          if not (hum and tool) or hum.Health <= 0 then
            break
          end
          hitWith(tool, char)
          task.wait(0.1)
        end
      end)
      _nvL.notify("Handle kill", p.DisplayName)
    end
  )
end

]===] }
	NVSRC[#NVSRC + 1] = { "m099_aT", [===[
return function(env)
  local C = env.C
  local _nvL = env._nvL
  local cmdReg = env.cmdReg
  local createInstance = env.createInstance
  local findPlayers = env.findPlayers
  local getRootPart = env.getRootPart
  local mouse = env.mouse
  local players = env.players
  local reg = env.reg
  local runService = env.runService
  local screen = env.screen
  local userInputService = env.userInputService
  local live = {}
  local function add(cat, name, desc, args, aliases, fn)
    reg(name, desc, args, aliases, fn)
    cmdReg[#cmdReg].cat = cat
    cmdReg[#cmdReg].exact = true
  end
  local function toggle(cat, name, aliases, desc, args, title, start)
    add(cat, name, desc, args, aliases, function(a)
      if live[name] then
        live[name]()
        live[name] = nil
      end
      local undo = start(a)
      if not undo then
        return false
      end
      live[name] = undo
      _nvL.notify(title, "On")
    end)
    add(cat, "un" .. name, "Turn off " .. title:lower(), "", {}, function()
      local undo = live[name]
      live[name] = nil
      if undo then
        undo()
      end
      _nvL.notify(title, "Off")
    end)
  end
  local function myRoot()
    local char = _nvL.lp.Character
    return char and getRootPart(char)
  end
  local function place(cf)
    local root = myRoot()
    if not root then
      return false
    end
    root.AssemblyLinearVelocity = Vector3.zero
    root.CFrame = cf
    return true
  end
  local function words(a)
    local q = table.concat(a, " ", 2):lower()
    return q ~= "" and q ~= "all" and q or nil
  end
  local function hits(inst, q)
    if not q then
      return true
    end
    if inst.Name:lower():find(q, 1, true) then
      return true
    end
    local parent = inst.Parent
    return parent ~= nil and parent ~= workspace and parent.Name:lower():find(q, 1, true) ~= nil
  end
  local function inCharacter(inst)
    local model = inst:FindFirstAncestorOfClass("Model")
    while model do
      if model:FindFirstChildOfClass("Humanoid") then
        return true
      end
      model = model:FindFirstAncestorOfClass("Model")
    end
    return false
  end
  local function partOf(inst)
    local p = inst.Parent
    if p and p:IsA("Attachment") then
      p = p.Parent
    end
    if p and p:IsA("Model") then
      p = p.PrimaryPart or p:FindFirstChildWhichIsA("BasePart")
    end
    return p and p:IsA("BasePart") and p or nil
  end
  local function gather(class, q)
    local out = {}
    for _, d in workspace:GetDescendants() do
      if d:IsA(class) and hits(d, q) then
        local part = partOf(d)
        if part then
          out[#out + 1] = { obj = d, part = part }
        end
      end
    end
    return out
  end
  local function nearest(list)
    local root = myRoot()
    if not root then
      return nil
    end
    local best, bestD = nil, math.huge
    for _, e in list do
      local d = (e.part.Position - root.Position).Magnitude
      if d < bestD then
        best, bestD = e, d
      end
    end
    return best
  end
  local function above(part)
    return CFrame.new(part.Position + Vector3.new(0, part.Size.Y / 2 + 3, 0))
  end
  local function need(fn, title)
    if typeof(fn) ~= "function" then
      _nvL.notify(title, "Your executor does not support this")
      return false
    end
    return true
  end
  local function touch(part, root)
    firetouchinterest(root, part, 0)
    firetouchinterest(root, part, 1)
  end
  add(
    "exploit",
    "firetouchinterests",
    "Touch every touch part, or ones matching a name",
    "<name>",
    { "touchall", "fti" },
    function(a)
      if not need(firetouchinterest, "Touch") then
        return false
      end
      local root = myRoot()
      if not root then
        return false
      end
      local list = gather("TouchTransmitter", words(a))
      if #list == 0 then
        _nvL.notify("Touch", "Nothing to touch")
        return false
      end
      task.spawn(function()
        for i, e in list do
          if e.part.Parent and root.Parent then
            pcall(touch, e.part, root)
          end
          if i % 40 == 0 then
            task.wait()
          end
        end
      end)
      _nvL.notify("Touch", "Touched " .. #list)
    end
  )
  local function goNear(title, class, a)
    local hit = nearest(gather(class, words(a)))
    if not hit then
      _nvL.notify(title, "None found")
      return false
    end
    place(above(hit.part))
    _nvL.notify(title, hit.part.Name)
  end
  add(
    "exploit",
    "touchgoto",
    "Teleport to the nearest touch part",
    "<name>",
    { "gototouch" },
    function(a)
      return goNear("Touch goto", "TouchTransmitter", a)
    end
  )
  add(
    "exploit",
    "promptgoto",
    "Teleport to the nearest proximity prompt",
    "<name>",
    { "gotoprompt" },
    function(a)
      return goNear("Prompt goto", "ProximityPrompt", a)
    end
  )
  add(
    "exploit",
    "clickgoto",
    "Teleport to the nearest click detector",
    "<name>",
    { "gotoclick" },
    function(a)
      return goNear("Click goto", "ClickDetector", a)
    end
  )
  local function autoFire(title, class, fire, a)
    if not need(fire, title) then
      return nil
    end
    local q = words(a)
    if not q and table.concat(a, " ", 2):lower() ~= "all" then
      _nvL.notify(title, "Give a name, or all")
      return nil
    end
    local list, acc, rescan = gather(class, q), 0, 0
    local conn = runService.Heartbeat:Connect(function(dt)
      acc += dt
      rescan += dt
      if acc < 0.4 then
        return
      end
      acc = 0
      if rescan > 3 then
        rescan = 0
        list = gather(class, q)
      end
      local root = myRoot()
      if not root then
        return
      end
      for _, e in list do
        if e.obj.Parent then
          pcall(fire, e, root)
        end
      end
    end)
    return function()
      conn:Disconnect()
    end
  end
  toggle(
    "exploit",
    "autoprompt",
    { "autoproxi" },
    "Keep firing proximity prompts matching a name",
    "<name|all>",
    "Auto prompt",
    function(a)
      return autoFire("Auto prompt", "ProximityPrompt", fireproximityprompt and function(e)
        fireproximityprompt(e.obj)
      end, a)
    end
  )
  toggle(
    "exploit",
    "autofireclick",
    { "autocd" },
    "Keep firing click detectors matching a name",
    "<name|all>",
    "Auto click detector",
    function(a)
      return autoFire("Auto click detector", "ClickDetector", fireclickdetector and function(e)
        fireclickdetector(e.obj)
      end, a)
    end
  )
  toggle(
    "exploit",
    "autotouch",
    { "autoti" },
    "Keep touching touch parts matching a name",
    "<name|all>",
    "Auto touch",
    function(a)
      return autoFire("Auto touch", "TouchTransmitter", firetouchinterest and function(e, root)
        touch(e.part, root)
      end, a)
    end
  )
  add(
    "exploit",
    "noclickdetectorlimits",
    "Click any click detector from any distance",
    "",
    { "nocdlimits" },
    function()
      local n = 0
      for _, d in workspace:GetDescendants() do
        if d:IsA("ClickDetector") then
          d.MaxActivationDistance = math.huge
          n += 1
        end
      end
      _nvL.notify("Click detectors", n .. " unlocked")
    end
  )
  local function sweep(test)
    local n = 0
    for _, d in workspace:GetDescendants() do
      if d.Parent and test(d) and not inCharacter(d) then
        pcall(function()
          d:Destroy()
        end)
        n += 1
      end
    end
    return n
  end
  add(
    "misc",
    "deletepart",
    "Delete parts with a name, on your screen",
    "<name>",
    { "delpart" },
    function(a)
      local q = words(a)
      if not q then
        _nvL.notify("Delete", "Give a part name")
        return false
      end
      local n = sweep(function(d)
        return (d:IsA("BasePart") or d:IsA("Model")) and d.Name:lower() == q
      end)
      if n == 0 then
        n = sweep(function(d)
          return d:IsA("BasePart") and d.Name:lower():find(q, 1, true) ~= nil
        end)
      end
      _nvL.notify("Delete", n .. " removed")
    end
  )
  add(
    "misc",
    "deleteclass",
    "Delete everything of one class, on your screen",
    "<class>",
    { "delclass" },
    function(a)
      local class = a[2]
      if not class then
        _nvL.notify("Delete", "Give a class like Part or Decal")
        return false
      end
      local n = sweep(function(d)
        return d:IsA(class)
      end)
      _nvL.notify("Delete", n .. " " .. class .. " removed")
    end
  )
  toggle(
    "misc",
    "autodelete",
    { "autodel" },
    "Keep deleting parts with a name as they appear",
    "<name>",
    "Auto delete",
    function(a)
      local q = words(a)
      if not q then
        _nvL.notify("Auto delete", "Give a part name")
        return nil
      end
      local function test(d)
        return (d:IsA("BasePart") or d:IsA("Model")) and d.Name:lower() == q
      end
      sweep(test)
      local conn = workspace.DescendantAdded:Connect(function(d)
        task.defer(function()
          if d.Parent and test(d) and not inCharacter(d) then
            pcall(function()
              d:Destroy()
            end)
          end
        end)
      end)
      return function()
        conn:Disconnect()
      end
    end
  )
  local function invisible(d)
    return d:IsA("BasePart")
      and d.Transparency >= 1
      and d.Name ~= "HumanoidRootPart"
      and not inCharacter(d)
  end
  add("misc", "deleteinvis", "Delete invisible walls and parts", "", { "delinvis" }, function()
    local n = sweep(function(d)
      return invisible(d) and d.CanCollide
    end)
    _nvL.notify("Invisible parts", n .. " removed")
  end)
  toggle(
    "misc",
    "showinvis",
    { "invisparts" },
    "Show invisible parts",
    "",
    "Invisible parts",
    function()
      local saved = {}
      for _, d in workspace:GetDescendants() do
        if invisible(d) then
          saved[d] = d.Transparency
          d.Transparency = 0.55
        end
      end
      return function()
        for part, was in saved do
          if part.Parent then
            part.Transparency = was
          end
        end
      end
    end
  )
  local function goFind(title, a, class)
    local q = words(a)
    if not q then
      _nvL.notify(title, "Give a name")
      return false
    end
    local exact, loose
    for _, d in workspace:GetDescendants() do
      if d:IsA(class) and not inCharacter(d) then
        local n = d.Name:lower()
        if n == q then
          exact = d
          break
        end
        if not loose and n:find(q, 1, true) then
          loose = d
        end
      end
    end
    local found = exact or loose
    if not found then
      _nvL.notify(title, "Nothing called " .. q)
      return false
    end
    local cf = found:IsA("Model") and found:GetPivot() or found.CFrame
    place(CFrame.new(cf.Position + Vector3.new(0, 4, 0)))
    _nvL.notify(title, found.Name)
  end
  add("movement", "gotopart", "Teleport to a part by name", "<name>", { "topart" }, function(a)
    return goFind("Go to part", a, "BasePart")
  end)
  add("movement", "gotomodel", "Teleport to a model by name", "<name>", { "tomodel" }, function(a)
    return goFind("Go to model", a, "Model")
  end)
  local function owned(part)
    if typeof(isnetworkowner) == "function" then
      local ok, yes = pcall(isnetworkowner, part)
      return ok and yes
    end
    return true
  end
  local function loose(q)
    local out = {}
    for _, d in workspace:GetDescendants() do
      if
        d:IsA("BasePart")
        and not d.Anchored
        and d.AssemblyRootPart == d
        and not d:IsGrounded()
        and (not q or d.Name:lower():find(q, 1, true))
        and not inCharacter(d)
        and owned(d)
      then
        out[#out + 1] = d
      end
    end
    return out
  end
  local function noneYours(title)
    _nvL.notify(title, "No loose parts you control here")
    return false
  end
  add(
    "misc",
    "bringparts",
    "Bring loose parts you control to you",
    "<name>",
    { "bringpart" },
    function(a)
      local root = myRoot()
      if not root then
        return false
      end
      local list = loose(words(a))
      if #list == 0 then
        return noneYours("Bring parts")
      end
      for _, part in list do
        part.AssemblyLinearVelocity = Vector3.zero
        part.CFrame = root.CFrame * CFrame.new(math.random(-4, 4), 2, -6)
      end
      _nvL.notify("Bring parts", #list .. " brought")
    end
  )
  toggle(
    "misc",
    "freezeparts",
    { "freezeloose" },
    "Freeze loose parts you control in place",
    "",
    "Freeze parts",
    function()
      local list = loose()
      if #list == 0 then
        noneYours("Freeze parts")
        return nil
      end
      for _, part in list do
        part.Anchored = true
      end
      return function()
        for _, part in list do
          if part.Parent then
            part.Anchored = false
          end
        end
      end
    end
  )
  add(
    "troll",
    "tpparts",
    "Throw loose parts you control at a player",
    "<p>",
    { "partsto" },
    function(a)
      local target
      for _, p in findPlayers(a[2]) do
        if p ~= _nvL.lp then
          target = p
          break
        end
      end
      if not target then
        _nvL.notify("Parts", "Player not found")
        return false
      end
      local list = loose()
      if #list == 0 then
        return noneYours("Parts")
      end
      task.spawn(function()
        local began = os.clock()
        while os.clock() - began < 1.5 do
          local troot = target.Character and getRootPart(target.Character)
          if not troot then
            break
          end
          for _, part in list do
            if part.Parent then
              part.AssemblyLinearVelocity = Vector3.zero
              part.CFrame = troot.CFrame
            end
          end
          runService.Heartbeat:Wait()
        end
      end)
      _nvL.notify("Parts", #list .. " sent at " .. target.DisplayName)
    end
  )
  toggle(
    "troll",
    "blackhole",
    { "bh" },
    "Pull loose parts you control into a spinning ring above you",
    "",
    "Black hole",
    function()
      local list = loose()
      if #list == 0 then
        noneYours("Black hole")
        return nil
      end
      local rescan = 0
      local conn = runService.Heartbeat:Connect(function(dt)
        rescan += dt
        if rescan > 2 then
          rescan = 0
          list = loose()
        end
        local root = myRoot()
        if not root then
          return
        end
        local center = root.Position + Vector3.new(0, 10, 0)
        for _, part in list do
          if part.Parent then
            local off = part.Position - center
            local flat = Vector3.new(off.X, 0, off.Z)
            local spin = flat.Magnitude > 0.1 and Vector3.yAxis:Cross(flat).Unit * 45
              or Vector3.xAxis * 45
            part.AssemblyLinearVelocity = -off * 4 + spin
          end
        end
      end)
      return function()
        conn:Disconnect()
      end
    end
  )
  add("misc", "removeterrain", "Clear the terrain on your screen", "", { "noterrain" }, function()
    workspace.Terrain:Clear()
    _nvL.notify("Terrain", "Cleared")
  end)
  add("misc", "removeads", "Remove in-game ad boards", "", { "noads" }, function()
    local n = 0
    for _, d in workspace:GetDescendants() do
      if d:IsA("AdGui") or d:IsA("AdPortal") then
        pcall(function()
          d:Destroy()
        end)
        n += 1
      end
    end
    _nvL.notify("Ads", n .. " removed")
  end)
  local FONT = "rbxasset://fonts/families/Montserrat.json"
  local function tint()
    return typeof(_G._nv_themeColor) == "Color3" and _G._nv_themeColor or C.ACCENT
  end
  local function chip(parent, size)
    local f = createInstance(
      "Frame",
      {
        Parent = parent,
        Name = "Pill",
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, size),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 0.12,
        BorderSizePixel = 0,
      }
    )
    createInstance("UICorner", { Parent = f, CornerRadius = UDim.new(1, 0) })
    createInstance(
      "UIGradient",
      {
        Parent = f,
        Rotation = 90,
        Color = ColorSequence.new(Color3.fromRGB(8, 8, 9), Color3.fromRGB(26, 26, 28)),
      }
    )
    createInstance(
      "UIStroke",
      { Parent = f, Color = Color3.new(1, 1, 1), Thickness = 1, Transparency = 0.86 }
    )
    createInstance(
      "UIPadding",
      { Parent = f, PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 11) }
    )
    createInstance(
      "UIListLayout",
      {
        Parent = f,
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 7),
      }
    )
    return f
  end
  local function text(parent, order, size, weight, color)
    return createInstance(
      "TextLabel",
      {
        Parent = parent,
        LayoutOrder = order,
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, size + 2),
        BackgroundTransparency = 1,
        FontFace = Font.new(FONT, weight),
        TextSize = size,
        TextColor3 = color,
        TextXAlignment = Enum.TextXAlignment.Left,
      }
    )
  end
  local MAX_GLOW = 12
  local function tagger(match)
    local set, conns, count = {}, {}, 0
    local function drop(key)
      local e = set[key]
      if not e then
        return
      end
      set[key] = nil
      count -= 1
      pcall(function()
        e.bb:Destroy()
      end)
      if e.hl then
        pcall(function()
          e.hl:Destroy()
        end)
      end
    end
    local function track(d)
      if set[d] or count >= 300 then
        return
      end
      local spot, label = match(d)
      if not spot then
        return
      end
      local bb = createInstance(
        "BillboardGui",
        {
          Name = "NV_Tag",
          AlwaysOnTop = true,
          LightInfluence = 0,
          Size = UDim2.fromOffset(240, 28),
          StudsOffsetWorldSpace = Vector3.new(0, 2.6, 0),
          Adornee = spot,
          Parent = _nvL.coreGui,
        }
      )
      local pill = chip(bb, 24)
      pill.AnchorPoint = Vector2.new(0.5, 0.5)
      pill.Position = UDim2.fromScale(0.5, 0.5)
      local dot = createInstance(
        "Frame",
        {
          Parent = pill,
          LayoutOrder = 1,
          Size = UDim2.fromOffset(8, 8),
          BackgroundColor3 = tint(),
          BorderSizePixel = 0,
        }
      )
      createInstance("UICorner", { Parent = dot, CornerRadius = UDim.new(1, 0) })
      local name = text(pill, 2, 12, Enum.FontWeight.Bold, Color3.fromRGB(242, 242, 244))
      name.Text = label
      local far = text(pill, 3, 11, Enum.FontWeight.Medium, Color3.fromRGB(154, 154, 162))
      count += 1
      set[d] = { bb = bb, spot = spot, dot = dot, far = far, scale = createInstance(
        "UIScale",
        { Parent = pill }
      ) }
    end
    for _, d in workspace:GetDescendants() do
      pcall(track, d)
    end
    conns[1] = workspace.DescendantAdded:Connect(function(d)
      task.defer(function()
        pcall(track, d)
      end)
    end)
    conns[2] = workspace.DescendantRemoving:Connect(drop)
    local acc = 0
    conns[3] = runService.Heartbeat:Connect(function(dt)
      acc += dt
      if acc < 0.3 then
        return
      end
      acc = 0
      local cam = workspace.CurrentCamera
      local from = cam and cam.CFrame.Position or Vector3.zero
      local col = tint()
      local order = {}
      for key, e in set do
        local spot, _, whole = match(key)
        if not e.spot.Parent then
          drop(key)
        elseif not spot then
          e.bb.Enabled = false
          if e.hl then
            e.hl.Enabled = false
          end
        else
          if spot ~= e.spot then
            e.spot = spot
            e.bb.Adornee = spot
          end
          local dist = math.floor((spot.Position - from).Magnitude + 0.5)
          e.bb.Enabled = true
          e.far.Text = dist .. " studs"
          e.dot.BackgroundColor3 = col
          e.scale.Scale = math.clamp(1 - (dist - 40) / 500, 0.6, 1)
          e.dist = dist
          e.whole = whole or spot
          order[#order + 1] = e
        end
      end
      table.sort(order, function(x, y)
        return x.dist < y.dist
      end)
      for i, e in order do
        if i <= MAX_GLOW then
          if not e.hl then
            e.hl = createInstance(
              "Highlight",
              {
                Name = "NV_TagGlow",
                DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
                Parent = _nvL.coreGui,
              }
            )
          end
          e.hl.Adornee = e.whole
          e.hl.FillColor = col
          e.hl.OutlineColor = col:Lerp(Color3.new(1, 1, 1), 0.55)
          e.hl.FillTransparency = 0.7
          e.hl.OutlineTransparency = 0
          e.hl.Enabled = true
        elseif e.hl then
          e.hl:Destroy()
          e.hl = nil
        end
      end
    end)
    return function()
      for _, c in conns do
        c:Disconnect()
      end
      for key in set do
        drop(key)
      end
    end
  end
  local function npcOf(hum)
    local model = hum.Parent
    if
      not (model and model:IsA("Model"))
      or players:GetPlayerFromCharacter(model)
      or hum.Health <= 0
    then
      return nil
    end
    local spot = hum.RootPart
      or model:FindFirstChild("Head")
      or model:FindFirstChildWhichIsA("BasePart")
    return spot, model
  end
  toggle(
    "exploit",
    "npcesp",
    { "espnpc" },
    "Show every NPC through walls",
    "",
    "NPC ESP",
    function()
      return tagger(function(d)
        if not d:IsA("Humanoid") then
          return nil
        end
        local spot, model = npcOf(d)
        if not spot then
          return nil
        end
        return spot, model.Name, model
      end)
    end
  )
  toggle(
    "exploit",
    "itemesp",
    { "espitem", "toolesp" },
    "Show dropped tools through walls",
    "",
    "Item ESP",
    function()
      return tagger(function(d)
        if not d:IsA("Tool") or not d:IsDescendantOf(workspace) or inCharacter(d) then
          return nil
        end
        local spot = d:FindFirstChild("Handle") or d:FindFirstChildWhichIsA("BasePart", true)
        if not (spot and spot:IsA("BasePart")) then
          return nil
        end
        return spot, d.Name, d
      end)
    end
  )
  toggle(
    "exploit",
    "partesp",
    { "esppart" },
    "Show parts with a name through walls",
    "<name>",
    "Part ESP",
    function(a)
      local q = words(a)
      if not q then
        _nvL.notify("Part ESP", "Give a part name")
        return nil
      end
      return tagger(function(d)
        if not (d:IsA("BasePart") and d.Name:lower():find(q, 1, true)) or inCharacter(d) then
          return nil
        end
        return d, d.Name
      end)
    end
  )
  add("exploit", "chams", "Turn on chams from the ESP panel", "", {}, function()
    if not _G._visSetMode then
      _nvL.notify("Chams", "ESP is still loading")
      return false
    end
    _G._visSetMode("chams")
    if _G._nvEspPanelSync then
      pcall(_G._nvEspPanelSync, "chams")
    end
    _nvL.notify("Chams", "Enabled")
  end)
  add("exploit", "unchams", "Turn off chams", "", {}, function()
    if _G._visGetMode and _G._visGetMode() == "chams" then
      _G._visSetMode("off")
    end
    if _G._nvEspPanelSync then
      pcall(_G._nvEspPanelSync, "off")
    end
    _nvL.notify("Chams", "Disabled")
  end)
  local function boxes(on)
    if not _G._visSetHitboxes then
      _nvL.notify("Hitboxes", "ESP is still loading")
      return false
    end
    _G._visSetHitboxes(on)
    pcall(function()
      settings():GetService("RenderSettings").ShowBoundingBoxes = on
    end)
    _nvL.notify("Hitboxes", on and "Enabled" or "Disabled")
  end
  add("exploit", "showhitboxes", "Turn on hitboxes from the ESP panel", "", {
    "hitboxes",
  }, function()
    return boxes(true)
  end)
  add("exploit", "unshowhitboxes", "Turn off hitboxes", "", { "unhitboxes" }, function()
    return boxes(false)
  end)
  toggle(
    "misc",
    "hovername",
    { "hovertag" },
    "Show who a player is when your mouse is on them",
    "",
    "Hover name",
    function()
      local host = screen and screen.Parent
      if not host then
        return nil
      end
      local layer = createInstance(
        "ScreenGui",
        {
          Name = "NV_Hover",
          IgnoreGuiInset = true,
          ResetOnSpawn = false,
          DisplayOrder = 5,
          ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
          Parent = host,
        }
      )
      local pill = chip(layer, 34)
      pill.Visible = false
      local face = createInstance(
        "ImageLabel",
        {
          Parent = pill,
          LayoutOrder = 1,
          Size = UDim2.fromOffset(24, 24),
          BackgroundColor3 = Color3.fromRGB(40, 40, 44),
          BorderSizePixel = 0,
        }
      )
      createInstance("UICorner", { Parent = face, CornerRadius = UDim.new(1, 0) })
      local ring = createInstance("UIStroke", { Parent = face, Color = tint(), Thickness = 1.25 })
      local name = text(pill, 2, 13, Enum.FontWeight.Bold, Color3.fromRGB(242, 242, 244))
      local user = text(pill, 3, 11, Enum.FontWeight.Medium, Color3.fromRGB(154, 154, 162))
      local shown
      local conn = runService.RenderStepped:Connect(function()
        local hit = mouse.Target
        local model = hit and hit:FindFirstAncestorOfClass("Model")
        local p = model and players:GetPlayerFromCharacter(model)
        if not p and model then
          local outer = model:FindFirstAncestorOfClass("Model")
          p = outer and players:GetPlayerFromCharacter(outer)
        end
        if not p or p == _nvL.lp then
          pill.Visible = false
          shown = nil
          return
        end
        if shown ~= p then
          shown = p
          name.Text = p.DisplayName
          user.Text = "@" .. p.Name
          face.Image = "rbxthumb://type=AvatarHeadShot&id=" .. p.UserId .. "&w=48&h=48"
          ring.Color = tint()
        end
        local at = userInputService:GetMouseLocation()
        pill.Position = UDim2.fromOffset(at.X + 16, at.Y + 10)
        pill.Visible = true
      end)
      return function()
        conn:Disconnect()
        layer:Destroy()
      end
    end
  )
  local function npcs()
    local out = {}
    for _, d in workspace:GetDescendants() do
      if d:IsA("Humanoid") then
        local spot, model = npcOf(d)
        local root = spot and (d.RootPart or spot)
        if root then
          out[#out + 1] = { hum = d, model = model, root = root, mine = owned(root) }
        end
      end
    end
    return out
  end
  local function onNpcs(title, fn)
    local all = npcs()
    if #all == 0 then
      _nvL.notify(title, "No NPCs here")
      return false
    end
    local n = 0
    for _, e in all do
      if e.mine then
        pcall(fn, e)
        n += 1
      end
    end
    if n == 0 then
      _nvL.notify(title, "The server controls all " .. #all .. " NPCs here")
      return false
    end
    _nvL.notify(title, n .. " of " .. #all .. " NPCs")
  end
  add("troll", "bringnpcs", "Bring NPCs you control to you", "", { "bringnpc" }, function()
    local root = myRoot()
    if not root then
      return false
    end
    return onNpcs("Bring NPCs", function(e)
      e.root.AssemblyLinearVelocity = Vector3.zero
      e.root.CFrame = root.CFrame * CFrame.new(math.random(-5, 5), 0, -6)
    end)
  end)
  add("troll", "killnpcs", "Kill NPCs you control", "", {
    "killnpc",
  }, function()
    local deep = workspace.FallenPartsDestroyHeight - 100
    return onNpcs("Kill NPCs", function(e)
      e.hum.Health = 0
      e.hum:ChangeState(Enum.HumanoidStateType.Dead)
      e.root.CFrame = CFrame.new(e.root.Position.X, deep, e.root.Position.Z)
    end)
  end)
  add("troll", "flingnpcs", "Fling NPCs you control", "", {
    "flingnpc",
  }, function()
    return onNpcs("Fling NPCs", function(e)
      e.root.AssemblyLinearVelocity =
        Vector3.new(math.random(-1, 1) * 400, 900, math.random(-1, 1) * 400)
      e.root.AssemblyAngularVelocity = Vector3.new(0, 500, 0)
    end)
  end)
  add("troll", "sitnpcs", "Make NPCs you control sit", "", { "sitnpc" }, function()
    return onNpcs("Sit NPCs", function(e)
      e.hum.Sit = true
    end)
  end)
  toggle(
    "troll",
    "npcfollow",
    {
      "followme",
    },
    "Make NPCs you control walk after you",
    "",
    "NPC follow",
    function()
      local all = npcs()
      local any = false
      for _, e in all do
        if e.mine then
          any = true
          break
        end
      end
      if not any then
        _nvL.notify(
          "NPC follow",
          #all == 0 and "No NPCs here" or "The server controls every NPC here"
        )
        return nil
      end
      local acc, rescan = 0, 0
      local conn = runService.Heartbeat:Connect(function(dt)
        acc += dt
        rescan += dt
        if acc < 0.4 then
          return
        end
        acc = 0
        if rescan > 4 then
          rescan = 0
          all = npcs()
        end
        local root = myRoot()
        if not root then
          return
        end
        for _, e in all do
          if e.mine and e.hum.Parent then
            e.hum:MoveTo(root.Position)
          end
        end
      end)
      return function()
        conn:Disconnect()
      end
    end
  )
end

]===] }
	NVSRC[#NVSRC + 1] = { "m100_aU", [===[
return function(env)
  local _nvL = env._nvL
  local _request = env._request
  local cmdReg = env.cmdReg
  local findPlayers = env.findPlayers
  local players = env.players
  local reg = env.reg
  local runService = env.runService
  local teleportService = env.teleportService
  local http = game:GetService("HttpService")
  local live = {}
  local function add(cat, name, desc, args, aliases, fn)
    reg(name, desc, args, aliases, fn)
    cmdReg[#cmdReg].cat = cat
    cmdReg[#cmdReg].exact = true
  end
  local function toggle(cat, name, aliases, desc, args, title, start)
    add(cat, name, desc, args, aliases, function(a)
      if live[name] then
        live[name]()
        live[name] = nil
      end
      local undo = start(a)
      if not undo then
        return false
      end
      live[name] = undo
      _nvL.notify(title, "On")
    end)
    add(cat, "un" .. name, "Turn off " .. title:lower(), "", {}, function()
      local undo = live[name]
      live[name] = nil
      if undo then
        undo()
      end
      _nvL.notify(title, "Off")
    end)
  end
  local function copy(title, value)
    local cb = setclipboard or toclipboard
    if not cb then
      _nvL.notify(title, "Clipboard not supported on this executor")
      return false
    end
    pcall(cb, tostring(value))
    _nvL.notify(title, "Copied")
  end
  local function logLine(file, line)
    if typeof(writefile) ~= "function" then
      return
    end
    pcall(function()
      if not isfolder("Novoline") then
        makefolder("Novoline")
      end
      if not isfolder("Novoline/logs") then
        makefolder("Novoline/logs")
      end
      local path = "Novoline/logs/" .. file
      if typeof(appendfile) == "function" and isfile(path) then
        appendfile(path, line .. "\n")
      else
        writefile(path, (isfile(path) and readfile(path) or "") .. line .. "\n")
      end
    end)
  end
  local function stamp()
    return os.date("%Y-%m-%d %H:%M:%S")
  end
  local function one(q, title)
    for _, p in findPlayers(q) do
      return p
    end
    _nvL.notify(title, "Player not found")
    return nil
  end
  toggle(
    "misc",
    "autorejoin",
    { "arj" },
    "Rejoin by itself when you get kicked or disconnected",
    "",
    "Auto rejoin",
    function()
      local gs = game:GetService("GuiService")
      local busy = false
      local conn = gs.ErrorMessageChanged:Connect(function(msg)
        if busy or msg == "" then
          return
        end
        busy = true
        task.wait(2)
        pcall(function()
          teleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, _nvL.lp)
        end)
        task.wait(8)
        pcall(function()
          teleportService:Teleport(game.PlaceId, _nvL.lp)
        end)
        task.wait(15)
        busy = false
      end)
      return function()
        conn:Disconnect()
      end
    end
  )
  add("misc", "updates", "See what's new in Novoline", "", {
    "changelog",
    "whatsnew",
  }, function()
    if not _G._nv_updates then
      return false
    end
    return _G._nv_updates.open()
  end)
  add(
    "misc",
    "suggested",
    "Show the suggested scripts for this game again",
    "",
    { "topscripts" },
    function()
      if not _G._nv_suggest then
        return false
      end
      _G._nv_suggest.registry = nil
      return _G._nv_suggest.show()
    end
  )
  add("misc", "cancelteleport", "Cancel a teleport that is starting", "", { "canceltp" }, function()
    pcall(function()
      teleportService:TeleportCancel()
    end)
    _nvL.notify("Teleport", "Cancelled")
  end)
  local function fetch(url)
    local req = _request or request or http_request
    if req then
      local res = req({ Url = url, Method = "GET" })
      return type(res) == "table" and res.Body or nil
    end
    return game:HttpGet(url)
  end
  local function servers(pages)
    local out, cursor = {}, nil
    for _ = 1, pages do
      local url = "https://games.roblox.com/v1/games/"
        .. game.PlaceId
        .. "/servers/Public?limit=100&excludeFullGames=true"
        .. (cursor and ("&cursor=" .. cursor) or "")
      local ok, body = pcall(function()
        return http:JSONDecode(fetch(url))
      end)
      if not (ok and type(body) == "table" and type(body.data) == "table") then
        break
      end
      for _, s in body.data do
        if
          type(s) == "table"
          and s.id ~= game.JobId
          and tonumber(s.playing)
          and tonumber(s.maxPlayers)
          and s.playing < s.maxPlayers
        then
          out[#out + 1] = s
        end
      end
      cursor = body.nextPageCursor
      if not cursor then
        break
      end
    end
    return out
  end
  add("misc", "pinghop", "Join the server with the lowest ping", "", { "lowping" }, function()
    task.spawn(function()
      local best
      for _, s in servers(3) do
        local ping = tonumber(s.ping)
        if ping and (not best or ping < best.ping) then
          best = { id = s.id, ping = ping }
        end
      end
      if not best then
        _nvL.notify("Ping hop", "No other server found")
        return
      end
      _nvL.notify("Ping hop", "Joining a " .. best.ping .. " ms server")
      teleportService:TeleportToPlaceInstance(game.PlaceId, best.id, _nvL.lp)
    end)
  end)
  add(
    "misc",
    "clearerror",
    "Clear the kick or error box from your screen",
    "",
    { "noerror" },
    function()
      pcall(function()
        game:GetService("GuiService"):ClearError()
      end)
      _nvL.notify("Error", "Cleared")
    end
  )
  add(
    "misc",
    "gameinfo",
    "Show who made this game and when it was updated",
    "",
    { "ginfo" },
    function()
      task.spawn(function()
        local ok, info = pcall(function()
          return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
        end)
        if not (ok and info) then
          _nvL.notify("Game", "Could not load game info")
          return
        end
        local by = info.Creator and info.Creator.Name or "unknown"
        local updated = tostring(info.Updated or ""):sub(1, 10)
        _nvL.notify(
          tostring(info.Name),
          "By " .. by .. ", updated " .. updated .. ", version " .. game.PlaceVersion,
          8
        )
      end)
    end
  )
  add(
    "misc",
    "creatorid",
    "Copy the user or group id that owns this game",
    "",
    { "copycreatorid" },
    function()
      return copy("Creator id", game.CreatorId)
    end
  )
  local function say(msg)
    local tcs = game:GetService("TextChatService")
    if tcs.ChatVersion == Enum.ChatVersion.TextChatService then
      local folder = tcs:FindFirstChild("TextChannels")
      local ch = folder
        and (folder:FindFirstChild("RBXGeneral") or folder:FindFirstChildWhichIsA("TextChannel"))
      if not ch then
        return false
      end
      task.spawn(function()
        pcall(function()
          ch:SendAsync(msg)
        end)
      end)
      return true
    end
    local events =
      game:GetService("ReplicatedStorage"):FindFirstChild("DefaultChatSystemChatEvents")
    local req = events and events:FindFirstChild("SayMessageRequest")
    if not req then
      return false
    end
    req:FireServer(msg, "All")
    return true
  end
  add("misc", "chat", "Say something in chat", "<text>", { "say" }, function(a)
    local msg = table.concat(a, " ", 2)
    if msg == "" then
      _nvL.notify("Chat", "Type a message")
      return false
    end
    if not say(msg) then
      _nvL.notify("Chat", "No chat in this game")
      return false
    end
    _nvL.notify("Chat", "Sent")
  end)
  local spamGap = 2
  toggle("misc", "spam", {}, "Keep saying something in chat", "<text>", "Spam", function(a)
    local msg = table.concat(a, " ", 2)
    if msg == "" then
      _nvL.notify("Spam", "Type a message")
      return nil
    end
    local on = true
    task.spawn(function()
      while on do
        if not say(msg) then
          break
        end
        task.wait(spamGap)
      end
    end)
    return function()
      on = false
    end
  end)
  add("misc", "spamspeed", "Seconds between spam messages", "<secs>", {}, function(a)
    spamGap = math.clamp(tonumber(a[2]) or 2, 0.5, 60)
    _nvL.notify("Spam", "Every " .. spamGap .. "s")
  end)
  local function nameOf(userId)
    local p = userId and players:GetPlayerByUserId(userId)
    return p and (p.DisplayName .. " @" .. p.Name) or tostring(userId)
  end
  toggle(
    "misc",
    "chatlogs",
    { "logchat" },
    "Save everything said in chat to Novoline/logs/chat.txt",
    "",
    "Chat logs",
    function()
      local tcs = game:GetService("TextChatService")
      local conns = {}
      logLine(
        "chat.txt",
        "--- " .. stamp() .. " place " .. game.PlaceId .. " server " .. game.JobId
      )
      if tcs.ChatVersion == Enum.ChatVersion.TextChatService then
        conns[1] = tcs.MessageReceived:Connect(function(m)
          local src = m.TextSource
          logLine(
            "chat.txt",
            stamp() .. " " .. nameOf(src and src.UserId) .. ": " .. tostring(m.Text)
          )
        end)
      else
        local function hook(p)
          conns[#conns + 1] = p.Chatted:Connect(function(msg)
            logLine("chat.txt", stamp() .. " " .. nameOf(p.UserId) .. ": " .. msg)
          end)
        end
        for _, p in players:GetPlayers() do
          hook(p)
        end
        conns[#conns + 1] = players.PlayerAdded:Connect(hook)
      end
      return function()
        for _, c in conns do
          c:Disconnect()
        end
      end
    end
  )
  toggle(
    "misc",
    "joinlogs",
    { "logjoins" },
    "Tell you when people join or leave",
    "",
    "Join logs",
    function()
      local a = players.PlayerAdded:Connect(function(p)
        _nvL.notify("Joined", p.DisplayName .. " @" .. p.Name, 4)
        logLine("joins.txt", stamp() .. " joined " .. p.Name .. " " .. p.UserId)
      end)
      local b = players.PlayerRemoving:Connect(function(p)
        _nvL.notify("Left", p.DisplayName .. " @" .. p.Name, 4)
        logLine("joins.txt", stamp() .. " left " .. p.Name .. " " .. p.UserId)
      end)
      return function()
        a:Disconnect()
        b:Disconnect()
      end
    end
  )
  local function soundsOf(p)
    local out = {}
    local char = p.Character
    if not char then
      return out
    end
    for _, d in char:GetDescendants() do
      if d:IsA("Sound") and d.SoundId:sub(1, 11) ~= "rbxasset://" then
        out[#out + 1] = d
      end
    end
    return out
  end
  local quiet = {}
  toggle(
    "misc",
    "muteboombox",
    { "mutebb", "mutesounds" },
    "Mute sounds coming from a player on your side",
    "<p>",
    "Mute boombox",
    function(a)
      local q = a[2] or "others"
      local hush = Instance.new("SoundGroup")
      hush.Name = "NvMuted"
      hush.Volume = 0
      hush.Parent = game:GetService("SoundService")
      local acc = 0
      local function apply()
        for _, p in findPlayers(q) do
          if p ~= _nvL.lp then
            for _, s in soundsOf(p) do
              if quiet[s] == nil then
                quiet[s] = s.SoundGroup or false
              end
              if s.SoundGroup ~= hush then
                s.SoundGroup = hush
              end
            end
          end
        end
      end
      apply()
      local conn = runService.Heartbeat:Connect(function(dt)
        acc += dt
        if acc < 0.3 then
          return
        end
        acc = 0
        apply()
      end)
      return function()
        conn:Disconnect()
        for snd, was in quiet do
          if snd.Parent then
            snd.SoundGroup = was or nil
          end
        end
        table.clear(quiet)
        hush:Destroy()
      end
    end
  )
  add("misc", "stealaudio", "Copy the sound ids a player is playing", "<p>", {
    "getaudio",
  }, function(a)
    local p = one(a[2], "Audio")
    if not p then
      return false
    end
    local ids, seen = {}, {}
    for _, s in soundsOf(p) do
      local id = s.SoundId:match("^%s*(.-)%s*$")
      if id ~= "" and not seen[id] and (s.IsPlaying or s.TimePosition > 0) then
        seen[id] = true
        ids[#ids + 1] = id
      end
    end
    if #ids == 0 then
      _nvL.notify("Audio", p.DisplayName .. " is not playing anything")
      return false
    end
    logLine("audio.txt", stamp() .. " " .. p.Name .. " " .. table.concat(ids, " "))
    return copy("Audio", table.concat(ids, "\n"))
  end)
  add(
    "character",
    "copyanimid",
    "Copy the animation ids a player is playing",
    "<p>",
    { "animid" },
    function(a)
      local p = one(a[2] or "me", "Animation")
      if not p then
        return false
      end
      local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
      local animator = hum and hum:FindFirstChildOfClass("Animator")
      if not animator then
        _nvL.notify("Animation", "No animator")
        return false
      end
      local ids, seen = {}, {}
      for _, t in animator:GetPlayingAnimationTracks() do
        local id = t.Animation and t.Animation.AnimationId
        if id and id ~= "" and not seen[id] then
          seen[id] = true
          ids[#ids + 1] = id
        end
      end
      if #ids == 0 then
        _nvL.notify("Animation", "Nothing playing")
        return false
      end
      return copy("Animation", table.concat(ids, "\n"))
    end
  )
  local ALIAS_FILE = "Novoline/aliases.json"
  local custom = {}
  local function findCmd(name)
    for _, c in cmdReg do
      if c.name == name then
        return c
      end
    end
    for _, c in cmdReg do
      for _, al in c.aliases or {} do
        if al:lower() == name then
          return c
        end
      end
    end
    return nil
  end
  local function taken(alias)
    for _, c in cmdReg do
      if c.name:sub(1, #alias) == alias then
        return c.name
      end
      for _, al in c.aliases or {} do
        if al:lower() == alias then
          return c.name
        end
      end
    end
    return nil
  end
  local function saveAliases()
    if typeof(writefile) ~= "function" then
      return
    end
    pcall(function()
      if not isfolder("Novoline") then
        makefolder("Novoline")
      end
      writefile(ALIAS_FILE, http:JSONEncode(custom))
    end)
  end
  local function attach(alias, c)
    c.aliases = c.aliases or {}
    if not table.find(c.aliases, alias) then
      table.insert(c.aliases, alias)
    end
  end
  task.defer(function()
    local ok, data = pcall(function()
      return isfile(ALIAS_FILE) and http:JSONDecode(readfile(ALIAS_FILE))
    end)
    if not (ok and type(data) == "table") then
      return
    end
    for alias, name in data do
      local c = type(alias) == "string" and type(name) == "string" and findCmd(name)
      if c and not taken(alias) then
        custom[alias] = c.name
        attach(alias, c)
      end
    end
  end)
  add("misc", "addalias", "Give a command another name", "<cmd> <alias>", { "alias" }, function(a)
    local name, alias = (a[2] or ""):lower(), (a[3] or ""):lower()
    if name == "" or alias == "" then
      _nvL.notify("Alias", "Use addalias <cmd> <alias>")
      return false
    end
    local c = findCmd(name)
    if not c then
      _nvL.notify("Alias", "No command called " .. name)
      return false
    end
    local clash = taken(alias)
    if clash then
      _nvL.notify("Alias", alias .. " already opens " .. clash)
      return false
    end
    custom[alias] = c.name
    attach(alias, c)
    saveAliases()
    _nvL.notify("Alias", alias .. " now runs " .. c.name)
  end)
  add(
    "misc",
    "removealias",
    "Remove a name you added with addalias",
    "<alias>",
    { "unalias" },
    function(a)
      local alias = (a[2] or ""):lower()
      local name = custom[alias]
      if not name then
        _nvL.notify("Alias", "You did not add " .. alias)
        return false
      end
      local c = findCmd(name)
      local i = c and c.aliases and table.find(c.aliases, alias)
      if i then
        table.remove(c.aliases, i)
      end
      custom[alias] = nil
      saveAliases()
      _nvL.notify("Alias", alias .. " removed")
    end
  )
  local loops = {}
  local held, keep = 0, nil
  local function hush(raw)
    if held == 0 then
      keep = _nvL.notify
    end
    held += 1
    _nvL.notify = function() end
    pcall(_nvL.execCmd, raw)
    held -= 1
    if held == 0 then
      _nvL.notify = keep
    end
  end
  local function inner(a, from)
    local raw = table.concat(a, " ", from)
    local first = (raw:match("^%s*(%S+)") or ""):lower()
    if first == "" then
      return nil
    end
    if first == "loop" or first == "repeat" or first == "breakloops" then
      return nil
    end
    return raw
  end
  add("misc", "loop", "Run a command again every few seconds", "<secs> <cmd>", {}, function(a)
    local secs = tonumber(a[2])
    local raw = inner(a, 3)
    if not (secs and raw) then
      _nvL.notify("Loop", "Use loop <secs> <cmd>")
      return false
    end
    secs = math.clamp(secs, 0.1, 3600)
    local job = { on = true }
    loops[#loops + 1] = job
    task.spawn(function()
      _nvL.execCmd(raw)
      while job.on do
        task.wait(secs)
        if job.on then
          hush(raw)
        end
      end
    end)
    _nvL.notify("Loop", raw .. " every " .. secs .. "s")
  end)
  add("misc", "breakloops", "Stop every loop", "", { "stoploops" }, function()
    local n = #loops
    for _, job in loops do
      job.on = false
    end
    table.clear(loops)
    _nvL.notify("Loop", n .. " stopped")
  end)
  add("misc", "repeat", "Run a command a number of times", "<n> <cmd>", { "rep" }, function(a)
    local n = tonumber(a[2])
    local raw = inner(a, 3)
    if not (n and raw) then
      _nvL.notify("Repeat", "Use repeat <n> <cmd>")
      return false
    end
    n = math.clamp(math.floor(n), 1, 100)
    task.spawn(function()
      _nvL.execCmd(raw)
      for _ = 2, n do
        task.wait(0.1)
        hush(raw)
      end
    end)
    _nvL.notify("Repeat", raw .. " x" .. n)
  end)
end

]===] }
	NVSRC[#NVSRC + 1] = { "m102_aW", [===[
return function(env)
  local C = env.C
  local _nvL = env._nvL
  local cmdReg = env.cmdReg
  local createInstance = env.createInstance
  local getRootPart = env.getRootPart
  local reg = env.reg
  local runService = env.runService
  local live = {}
  local function add(cat, name, desc, args, aliases, fn)
    reg(name, desc, args, aliases, fn)
    cmdReg[#cmdReg].cat = cat
    cmdReg[#cmdReg].exact = true
  end
  local function toggle(cat, name, aliases, desc, args, title, start)
    add(cat, name, desc, args, aliases, function(a)
      if live[name] then
        live[name]()
        live[name] = nil
      end
      local undo = start(a)
      if not undo then
        return false
      end
      live[name] = undo
      _nvL.notify(title, "On")
    end)
    add(cat, "un" .. name, "Turn off " .. title:lower(), "", {}, function()
      local undo = live[name]
      live[name] = nil
      if undo then
        undo()
      end
      _nvL.notify(title, "Off")
    end)
  end
  local function me()
    local char = _nvL.lp.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    return char, hum, char and getRootPart(char)
  end
  local function num(v, default, lo, hi)
    return math.clamp(tonumber(v) or default, lo, hi)
  end
  local function accent()
    return typeof(_G._nv_themeColor) == "Color3" and _G._nv_themeColor or C.ACCENT
  end
  local function persist(apply, revert)
    local current = _nvL.lp.Character
    if current then
      apply(current)
    end
    local conn = _nvL.lp.CharacterAdded:Connect(function(char)
      current = char
      char:WaitForChild("Humanoid", 10)
      task.wait(0.3)
      if char.Parent then
        apply(char)
      end
    end)
    return function()
      conn:Disconnect()
      if current and current.Parent then
        revert(current)
      end
    end
  end
  local function bodyParts(char)
    local out = {}
    for _, d in char:GetDescendants() do
      if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
        out[#out + 1] = d
      end
    end
    return out
  end
  local function faces(char)
    local head = char:FindFirstChild("Head")
    local out = {}
    if not head then
      return out
    end
    for _, d in head:GetChildren() do
      if d:IsA("Decal") then
        out[#out + 1] = d
      end
    end
    return out
  end
  local function joint(char, names)
    for _, d in char:GetDescendants() do
      if (d:IsA("Motor6D") or d:IsA("AnimationConstraint")) and table.find(names, d.Name) then
        return d
      end
    end
    return nil
  end
  local function pose(j)
    if j:IsA("Motor6D") then
      return j.C0
    end
    return j.Attachment0 and j.Attachment0.CFrame
  end
  local function setPose(j, cf)
    if j:IsA("Motor6D") then
      j.C0 = cf
    elseif j.Attachment0 then
      j.Attachment0.CFrame = cf
    end
  end
  local function scaled(cat, name, aliases, desc, title, size)
    toggle(cat, name, aliases, desc, "", title, function()
      local char = _nvL.lp.Character
      if not char then
        return nil
      end
      local ok = pcall(function()
        char:ScaleTo(size)
      end)
      if not ok then
        _nvL.notify(title, "Your character cannot be scaled")
        return nil
      end
      return function()
        local c = _nvL.lp.Character
        if c then
          pcall(function()
            c:ScaleTo(1)
          end)
        end
      end
    end)
  end
  scaled("character", "giant", { "big" }, "Grow your whole body, only you see it", "Giant", 2.5)
  scaled(
    "character",
    "tinymode",
    { "tiny", "small" },
    "Shrink your whole body, only you see it",
    "Tiny",
    0.4
  )
  local headSizes = {}
  toggle(
    "character",
    "headscale",
    {},
    "Scale your own head, only you see it",
    "<n>",
    "Head scale",
    function(a)
      local n = num(a[2], 2, 0.2, 10)
      return persist(function(char)
        local head = char:FindFirstChild("Head")
        if not (head and head:IsA("BasePart")) then
          return
        end
        local mesh = head:FindFirstChildOfClass("SpecialMesh")
        headSizes[head] = {
          head.Size,
          mesh and mesh.Scale,
        }
        head.Size *= n
        if mesh then
          mesh.Scale *= n
        end
      end, function(char)
        for head, was in headSizes do
          if head.Parent then
            head.Size = was[1]
            local mesh = head:FindFirstChildOfClass("SpecialMesh")
            if mesh and was[2] then
              mesh.Scale = was[2]
            end
          end
        end
        table.clear(headSizes)
      end)
    end
  )
  toggle(
    "character",
    "longneck",
    { "neck" },
    "Stretch your neck, only you see it",
    "<n>",
    "Long neck",
    function(a)
      local n = num(a[2], 2.5, 0.5, 20)
      local saved = {}
      return persist(function(char)
        local neck = joint(char, { "Neck" })
        local was = neck and pose(neck)
        if not was then
          return
        end
        saved[neck] = was
        setPose(neck, was * CFrame.new(0, n, 0))
      end, function()
        for j, cf in saved do
          if j.Parent then
            setPose(j, cf)
          end
        end
        table.clear(saved)
      end)
    end
  )
  toggle(
    "character",
    "outline",
    { "glowme" },
    "Draw a glowing outline around you, only you see it",
    "",
    "Outline",
    function()
      local hl
      local paint
      local undo = persist(function(char)
        if hl then
          hl:Destroy()
        end
        hl = createInstance(
          "Highlight",
          {
            Name = "NvOutline",
            Adornee = char,
            FillTransparency = 1,
            OutlineColor = accent(),
            OutlineTransparency = 0,
            DepthMode = Enum.HighlightDepthMode.Occluded,
            Parent = char,
          }
        )
      end, function()
        if hl then
          hl:Destroy()
          hl = nil
        end
      end)
      paint = runService.Heartbeat:Connect(function()
        if hl then
          hl.OutlineColor = accent()
        end
      end)
      return function()
        paint:Disconnect()
        undo()
      end
    end
  )
  toggle(
    "character",
    "rainbowbody",
    { "rainbowme" },
    "Cycle your body colours, only you see it",
    "",
    "Rainbow body",
    function()
      local saved = {}
      local t = 0
      local conn = runService.Heartbeat:Connect(function(dt)
        t += dt
        local char = _nvL.lp.Character
        if not char then
          return
        end
        local col = Color3.fromHSV((t * 0.25) % 1, 0.75, 1)
        for _, p in bodyParts(char) do
          if not p:FindFirstAncestorOfClass("Accessory") then
            if saved[p] == nil then
              saved[p] = p.Color
            end
            p.Color = col
          end
        end
      end)
      return function()
        conn:Disconnect()
        for p, was in saved do
          if p.Parent then
            p.Color = was
          end
        end
      end
    end
  )
  local function transparencyLook(cat, name, aliases, desc, title, pick, amount)
    toggle(cat, name, aliases, desc, "", title, function()
      local char = _nvL.lp.Character
      if char and #pick(char) == 0 then
        _nvL.notify(title, "Your avatar's face is part of its head, try headless")
        return nil
      end
      local saved = {}
      return persist(function(char)
        for _, obj in pick(char) do
          if saved[obj] == nil then
            saved[obj] = obj.Transparency
          end
          obj.Transparency = math.max(obj.Transparency, amount)
        end
      end, function()
        for obj, was in saved do
          if obj.Parent then
            obj.Transparency = was
          end
        end
        table.clear(saved)
      end)
    end)
  end
  transparencyLook(
    "character",
    "ghostbody",
    { "ghostme" },
    "Make your body see-through, only you see it",
    "Ghost body",
    bodyParts,
    0.65
  )
  transparencyLook(
    "character",
    "noface",
    { "faceless" },
    "Remove your face, only you see it",
    "No face",
    faces,
    1
  )
  transparencyLook(
    "character",
    "headless",
    { "nohead" },
    "Hide your head, only you see it",
    "Headless",
    function(char)
      local out = faces(char)
      local head = char:FindFirstChild("Head")
      if head and head:IsA("BasePart") then
        out[#out + 1] = head
      end
      return out
    end,
    1
  )
  toggle(
    "character",
    "potato",
    { "potatohead" },
    "Swap your head for a potato, only you see it",
    "",
    "Potato",
    function()
      local saved, spud = {}, nil
      return persist(function(char)
        local head = char:FindFirstChild("Head")
        if not (head and head:IsA("BasePart")) then
          return
        end
        for _, obj in faces(char) do
          saved[obj] = obj.Transparency
          obj.Transparency = 1
        end
        saved[head] = head.Transparency
        head.Transparency = 1
        if spud then
          spud:Destroy()
        end
        spud = createInstance("Part", {
          Name = "NvPotato",
          Shape = Enum.PartType.Ball,
          Size = Vector3.new(1.9, 1.4, 1.4),
          Color = Color3.fromRGB(176, 128, 74),
          Material = Enum.Material.Sand,
          CanCollide = false,
          Massless = true,
          CFrame = head.CFrame,
          Parent = char,
        })
        createInstance("WeldConstraint", { Part0 = head, Part1 = spud, Parent = spud })
      end, function()
        for obj, was in saved do
          if obj.Parent then
            obj.Transparency = was
          end
        end
        table.clear(saved)
        if spud then
          spud:Destroy()
          spud = nil
        end
      end)
    end
  )
  toggle(
    "character",
    "bodyangle",
    { "lean" },
    "Lean your upper body by degrees, only you see it",
    "<deg>",
    "Body angle",
    function(a)
      local deg = num(a[2], 25, -90, 90)
      local saved = {}
      return persist(function(char)
        local waist = joint(char, { "Waist", "RootJoint" })
        local was = waist and pose(waist)
        if not was then
          return
        end
        saved[waist] = was
        setPose(waist, was * CFrame.Angles(math.rad(deg), 0, 0))
      end, function()
        for j, cf in saved do
          if j.Parent then
            setPose(j, cf)
          end
        end
        table.clear(saved)
      end)
    end
  )
  toggle(
    "character",
    "ragdollself",
    { "ragdoll", "flop" },
    "Go limp like a ragdoll",
    "",
    "Ragdoll",
    function()
      local char, hum = me()
      if not (char and hum) then
        return nil
      end
      local made, motors, collide, sockets = {}, {}, {}, {}
      local function loosen(part)
        if
          part
          and not part.CanCollide
          and part.Name ~= "Head"
          and part.Name ~= "HumanoidRootPart"
          and collide[part] == nil
        then
          collide[part] = false
          part.CanCollide = true
        end
      end
      for _, m in char:GetDescendants() do
        if
          m:IsA("Motor6D")
          and m.Part0
          and m.Part1
          and m.Name ~= "Root"
          and m.Name ~= "RootJoint"
        then
          local a0 =
            createInstance("Attachment", { Name = "NvRag0", CFrame = m.C0, Parent = m.Part0 })
          local a1 =
            createInstance("Attachment", { Name = "NvRag1", CFrame = m.C1, Parent = m.Part1 })
          local socket = createInstance(
            "BallSocketConstraint",
            {
              Name = "NvRagSocket",
              Attachment0 = a0,
              Attachment1 = a1,
              LimitsEnabled = true,
              TwistLimitsEnabled = true,
              UpperAngle = 70,
              TwistLowerAngle = -45,
              TwistUpperAngle = 45,
              Parent = m.Part0,
            }
          )
          made[#made + 1] = a0
          made[#made + 1] = a1
          made[#made + 1] = socket
          motors[#motors + 1] = m
          m.Enabled = false
          loosen(m.Part1)
        elseif
          m:IsA("AnimationConstraint")
          and m.Name ~= "Root"
          and m.Attachment0
          and m.Attachment1
        then
          local socket = m.Parent:FindFirstChild(m.Name .. "BallSocket")
          if socket and socket:IsA("BallSocketConstraint") then
            sockets[socket] = socket.Enabled
            socket.Enabled = true
          else
            socket = createInstance(
              "BallSocketConstraint",
              {
                Name = "NvRagSocket",
                Attachment0 = m.Attachment0,
                Attachment1 = m.Attachment1,
                LimitsEnabled = true,
                UpperAngle = 70,
                Parent = m.Parent,
              }
            )
            made[#made + 1] = socket
          end
          motors[#motors + 1] = m
          m.Enabled = false
          loosen(m.Attachment1.Parent)
        end
      end
      if #motors == 0 then
        _nvL.notify("Ragdoll", "Your character has no joints to loosen")
        return nil
      end
      hum:SetStateEnabled(Enum.HumanoidStateType.GettingUp, false)
      hum.PlatformStand = true
      return function()
        for _, obj in made do
          obj:Destroy()
        end
        for _, m in motors do
          if m.Parent then
            m.Enabled = true
          end
        end
        for socket, was in sockets do
          if socket.Parent then
            socket.Enabled = was
          end
        end
        for p, was in collide do
          if p.Parent then
            p.CanCollide = was
          end
        end
        if hum.Parent then
          hum.PlatformStand = false
          hum:SetStateEnabled(Enum.HumanoidStateType.GettingUp, true)
          hum:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
      end
    end
  )
  toggle(
    "character",
    "spinhats",
    { "hatspin" },
    "Spin your accessories, only you see it",
    "<speed>",
    "Spin hats",
    function(a)
      local speed = num(a[2], 4, 0.5, 40)
      local saved = {}
      local t = 0
      local conn = runService.Heartbeat:Connect(function(dt)
        t += dt
        local char = _nvL.lp.Character
        if not char then
          return
        end
        for _, acc in char:GetChildren() do
          local handle = acc:IsA("Accessory") and acc:FindFirstChild("Handle")
          local weld = handle and handle:FindFirstChildWhichIsA("Weld")
          local rigid = handle and not weld and handle:FindFirstChildWhichIsA("RigidConstraint")
          local spot = rigid
            and (
              (rigid.Attachment0 and rigid.Attachment0.Parent == handle and rigid.Attachment0)
              or (rigid.Attachment1 and rigid.Attachment1.Parent == handle and rigid.Attachment1)
            )
          if weld then
            if saved[weld] == nil then
              saved[weld] = weld.C0
            end
            weld.C0 = saved[weld] * CFrame.Angles(0, t * speed, 0)
          elseif spot then
            if saved[spot] == nil then
              saved[spot] = spot.CFrame
            end
            spot.CFrame = saved[spot] * CFrame.Angles(0, t * speed, 0)
          end
        end
      end)
      return function()
        conn:Disconnect()
        for obj, cf in saved do
          if obj.Parent then
            if obj:IsA("Weld") then
              obj.C0 = cf
            else
              obj.CFrame = cf
            end
          end
        end
      end
    end
  )
  local emoteTrack
  local function emote(name, title)
    local char, hum = me()
    local animate = char and char:FindFirstChild("Animate")
    local folder = animate and animate:FindFirstChild(name)
    local list = {}
    if folder then
      for _, d in folder:GetChildren() do
        if d:IsA("Animation") then
          list[#list + 1] = d
        end
      end
    end
    local animator = hum and hum:FindFirstChildOfClass("Animator")
    if #list == 0 or not animator then
      _nvL.notify(title, "This game has no " .. name .. " animation")
      return false
    end
    if emoteTrack then
      emoteTrack:Stop(0.2)
    end
    local track = animator:LoadAnimation(list[math.random(#list)])
    emoteTrack = track
    track.Priority = Enum.AnimationPriority.Action
    track:Play(0.2)
    task.spawn(function()
      while track.IsPlaying do
        if hum.MoveDirection.Magnitude > 0.1 then
          track:Stop(0.2)
          break
        end
        task.wait(0.1)
      end
    end)
    _nvL.notify(title, "Playing")
  end
  add("character", "dance", "Dance with your character's own dance", "", { "dance1" }, function()
    return emote("dance", "Dance")
  end)
  add("character", "wave", "Wave", "", {}, function()
    return emote("wave", "Wave")
  end)
  add("character", "point", "Point forward", "", {}, function()
    return emote("point", "Point")
  end)
  add("character", "cheer", "Cheer", "", {}, function()
    return emote("cheer", "Cheer")
  end)
  add("character", "laugh", "Laugh", "", { "lol" }, function()
    return emote("laugh", "Laugh")
  end)
  add("character", "frontflip", "Do a front flip", "", { "fflip" }, function()
    local _, hum, root = me()
    if not (hum and root) then
      return false
    end
    local yaw = root.CFrame.LookVector
    hum.PlatformStand = true
    root.AssemblyLinearVelocity = Vector3.new(0, 48, 0) + yaw * 14
    root.AssemblyAngularVelocity = root.CFrame.RightVector * -11.5
    task.delay(0.55, function()
      if not root.Parent then
        return
      end
      root.AssemblyAngularVelocity = Vector3.zero
      local flat = Vector3.new(yaw.X, 0, yaw.Z)
      root.CFrame =
        CFrame.lookAt(root.Position, root.Position + (flat.Magnitude > 0 and flat or Vector3.zAxis))
      hum.PlatformStand = false
      hum:ChangeState(Enum.HumanoidStateType.Freefall)
    end)
    _nvL.notify("Front flip", "Flip")
  end)
  add("misc", "confetti", "Burst confetti around you", "", { "party" }, function()
    local _, _, root = me()
    if not root then
      return false
    end
    local at = createInstance("Attachment", { Name = "NvConfetti", Parent = root })
    local base = accent()
    local fx = createInstance(
      "ParticleEmitter",
      {
        Parent = at,
        Rate = 0,
        Lifetime = NumberRange.new(1.6, 2.6),
        Speed = NumberRange.new(22, 36),
        SpreadAngle = Vector2.new(180, 180),
        Acceleration = Vector3.new(0, -30, 0),
        Drag = 1.5,
        RotSpeed = NumberRange.new(-300, 300),
        Rotation = NumberRange.new(0, 360),
        Size = NumberSequence.new(0.35),
        LightEmission = 0.3,
        Color = ColorSequence.new({
          ColorSequenceKeypoint.new(0, base),
          ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 214, 92)),
          ColorSequenceKeypoint.new(1, Color3.fromRGB(110, 210, 255)),
        }),
      }
    )
    fx:Emit(160)
    task.delay(3, function()
      at:Destroy()
    end)
    _nvL.notify("Confetti", "Pop")
  end)
  local function grade(name)
    local lighting = game:GetService("Lighting")
    local fx = lighting:FindFirstChild(name)
    if not fx then
      fx = createInstance("ColorCorrectionEffect", { Name = name, Parent = lighting })
    end
    return fx
  end
  toggle(
    "misc",
    "discoball",
    {},
    "Flash the world in party colours, only you see it",
    "",
    "Disco",
    function()
      local fx = grade("NvDisco")
      local t = 0
      local conn = runService.Heartbeat:Connect(function(dt)
        t += dt
        fx.TintColor = Color3.fromHSV(math.floor(t * 4) / 8 % 1, 0.55, 1)
      end)
      return function()
        conn:Disconnect()
        fx:Destroy()
      end
    end
  )
  toggle("misc", "earthquake", { "shake" }, "Shake your screen", "<n>", "Earthquake", function(a)
    local power = num(a[2], 1, 0.1, 5)
    local bind = "NvQuake"
    runService:BindToRenderStep(bind, Enum.RenderPriority.Camera.Value + 2, function()
      local cam = workspace.CurrentCamera
      local r = function(s)
        return (math.random() - 0.5) * s * power
      end
      cam.CFrame = cam.CFrame
        * CFrame.new(r(0.6), r(0.6), 0)
        * CFrame.Angles(r(0.02), r(0.02), r(0.03))
    end)
    return function()
      pcall(function()
        runService:UnbindFromRenderStep(bind)
      end)
    end
  end)
  toggle(
    "misc",
    "snow",
    { "letitsnow" },
    "Make snow fall around you, only you see it",
    "",
    "Snow",
    function()
      local cloud = createInstance(
        "Part",
        {
          Name = "NvSnow",
          Anchored = true,
          CanCollide = false,
          CanQuery = false,
          CanTouch = false,
          Transparency = 1,
          Size = Vector3.new(160, 1, 160),
          Parent = workspace.CurrentCamera,
        }
      )
      createInstance(
        "ParticleEmitter",
        {
          Parent = cloud,
          Rate = 260,
          Lifetime = NumberRange.new(7, 9),
          Speed = NumberRange.new(6, 10),
          EmissionDirection = Enum.NormalId.Bottom,
          SpreadAngle = Vector2.new(12, 12),
          Acceleration = Vector3.new(1.5, 0, 0.8),
          Size = NumberSequence.new(0.28),
          Color = ColorSequence.new(Color3.new(1, 1, 1)),
          LightEmission = 0.4,
        }
      )
      local conn = runService.Heartbeat:Connect(function()
        local cam = workspace.CurrentCamera
        if cam then
          cloud.CFrame = CFrame.new(cam.CFrame.Position + Vector3.new(0, 45, 0))
        end
      end)
      return function()
        conn:Disconnect()
        cloud:Destroy()
      end
    end
  )
  toggle(
    "misc",
    "trail",
    { "mytrail" },
    "Leave a glowing trail behind you, only you see it",
    "",
    "Trail",
    function()
      local made = {}
      local undo = persist(function(char)
        local root = getRootPart(char)
        if not root then
          return
        end
        for _, obj in made do
          obj:Destroy()
        end
        table.clear(made)
        local a0 = createInstance(
          "Attachment",
          { Name = "NvTrail0", Position = Vector3.new(0, 1, 0), Parent = root }
        )
        local a1 = createInstance(
          "Attachment",
          { Name = "NvTrail1", Position = Vector3.new(0, -1.2, 0), Parent = root }
        )
        local tr = createInstance(
          "Trail",
          {
            Name = "NvTrail",
            Attachment0 = a0,
            Attachment1 = a1,
            Lifetime = 0.7,
            LightEmission = 0.8,
            FaceCamera = true,
            Color = ColorSequence.new(accent(), Color3.new(1, 1, 1)),
            Transparency = NumberSequence.new(0.15, 1),
            Parent = root,
          }
        )
        made = { a0, a1, tr }
      end, function()
        for _, obj in made do
          obj:Destroy()
        end
        table.clear(made)
      end)
      return undo
    end
  )
  local clones = {}
  add(
    "misc",
    "clone",
    "Leave a frozen copy of yourself here, only you see it",
    "",
    { "copyme" },
    function()
      local char = _nvL.lp.Character
      if not char then
        return false
      end
      local was = char.Archivable
      char.Archivable = true
      local copy = char:Clone()
      char.Archivable = was
      if not copy then
        return false
      end
      for _, d in copy:GetDescendants() do
        if d:IsA("BaseScript") or d:IsA("ModuleScript") then
          d:Destroy()
        elseif d:IsA("BasePart") then
          d.Anchored = true
          d.CanCollide = false
        end
      end
      local hum = copy:FindFirstChildOfClass("Humanoid")
      if hum then
        hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
      end
      copy.Name = "NvClone"
      copy.Parent = workspace
      clones[#clones + 1] = copy
      _nvL.notify("Clone", #clones .. " here, unclone removes them")
    end
  )
  add("misc", "unclone", "Remove your clones", "", {}, function()
    for _, c in clones do
      c:Destroy()
    end
    local n = #clones
    table.clear(clones)
    _nvL.notify("Clone", n .. " removed")
  end)
  toggle(
    "movement",
    "balloonfloat",
    {
      "balloon",
    },
    "Float up slowly holding a balloon",
    "",
    "Balloon",
    function()
      local made = {}
      local lift
      local undo = persist(function(char)
        local root = getRootPart(char)
        local head = char:FindFirstChild("Head")
        if not (root and head) then
          return
        end
        for _, obj in made do
          obj:Destroy()
        end
        local ball = createInstance(
          "Part",
          {
            Name = "NvBalloon",
            Shape = Enum.PartType.Ball,
            Size = Vector3.new(2.6, 2.6, 2.6),
            Color = accent(),
            Material = Enum.Material.SmoothPlastic,
            CanCollide = false,
            Massless = true,
            CFrame = head.CFrame * CFrame.new(1.4, 4.5, 0),
            Parent = char,
          }
        )
        createInstance("WeldConstraint", { Part0 = head, Part1 = ball, Parent = ball })
        local cord = createInstance(
          "Part",
          {
            Name = "NvBalloonString",
            Size = Vector3.new(0.06, 3.6, 0.06),
            Color = Color3.new(1, 1, 1),
            CanCollide = false,
            Massless = true,
            CFrame = head.CFrame * CFrame.new(1.1, 2.4, 0) * CFrame.Angles(0, 0, math.rad(-12)),
            Parent = char,
          }
        )
        createInstance("WeldConstraint", { Part0 = head, Part1 = cord, Parent = cord })
        local at = createInstance("Attachment", { Name = "NvLift", Parent = root })
        lift = createInstance(
          "VectorForce",
          {
            Name = "NvLiftForce",
            Attachment0 = at,
            RelativeTo = Enum.ActuatorRelativeTo.World,
            ApplyAtCenterOfMass = true,
            Force = Vector3.new(0, root.AssemblyMass * workspace.Gravity * 1.08, 0),
            Parent = root,
          }
        )
        made = { ball, cord, at, lift }
      end, function()
        for _, obj in made do
          obj:Destroy()
        end
        table.clear(made)
      end)
      local keep = runService.Heartbeat:Connect(function()
        local _, hum, root = me()
        if not (lift and lift.Parent and root) then
          return
        end
        lift.Force = Vector3.new(0, root.AssemblyMass * workspace.Gravity * 1.08, 0)
        local v = root.AssemblyLinearVelocity
        if v.Y > 7 then
          root.AssemblyLinearVelocity = Vector3.new(v.X, 7, v.Z)
        end
        if
          hum
          and hum.FloorMaterial ~= Enum.Material.Air
          and hum:GetState() ~= Enum.HumanoidStateType.Freefall
        then
          hum:ChangeState(Enum.HumanoidStateType.Freefall)
        end
      end)
      return function()
        keep:Disconnect()
        undo()
      end
    end
  )
end

]===] }
	NVSRC[#NVSRC + 1] = { "m103_aX", [===[
return function(env)
  local _cs = env._cs
  local _nvL = env._nvL
  local cmdReg = env.cmdReg
  local createInstance = env.createInstance
  local getRootPart = env.getRootPart
  local makeFloatingPanel = env.makeFloatingPanel
  local makePanelTitleBar = env.makePanelTitleBar
  local players = env.players
  local reg = env.reg
  local runService = env.runService
  local userInputService = env.userInputService
  local live = {}
  local lighting = game:GetService("Lighting")
  local function add(cat, name, desc, args, aliases, fn)
    reg(name, desc, args, aliases, fn)
    cmdReg[#cmdReg].cat = cat
    cmdReg[#cmdReg].exact = true
  end
  local function toggle(cat, name, aliases, desc, args, title, start)
    add(cat, name, desc, args, aliases, function(a)
      if live[name] then
        live[name]()
        live[name] = nil
      end
      local undo = start(a)
      if not undo then
        return false
      end
      live[name] = undo
      _nvL.notify(title, "On")
    end)
    add(cat, "un" .. name, "Turn off " .. title:lower(), "", {}, function()
      local undo = live[name]
      live[name] = nil
      if undo then
        undo()
      end
      _nvL.notify(title, "Off")
    end)
  end
  local function me()
    local char = _nvL.lp.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    return char, hum, char and getRootPart(char)
  end
  local function num(v, default, lo, hi)
    return math.clamp(tonumber(v) or default, lo, hi)
  end
  local function typing()
    return userInputService:GetFocusedTextBox() ~= nil
  end
  local function xyz(a)
    local x, y, z = tonumber(a[2]), tonumber(a[3]), tonumber(a[4])
    if x and y and z then
      return Vector3.new(x, y, z)
    end
    local p = a[2] and string.split(a[2], ",")
    if p and #p == 3 and tonumber(p[1]) and tonumber(p[2]) and tonumber(p[3]) then
      return Vector3.new(tonumber(p[1]), tonumber(p[2]), tonumber(p[3]))
    end
    return nil
  end
  local function camStep(name, fn)
    runService:BindToRenderStep(name, Enum.RenderPriority.Camera.Value + 1, fn)
    return function()
      pcall(function()
        runService:UnbindFromRenderStep(name)
      end)
    end
  end
  local function onKey(code, down, up)
    local a = userInputService.InputBegan:Connect(function(i, gp)
      if gp or typing() or i.KeyCode ~= code then
        return
      end
      down()
    end)
    local b = up
      and userInputService.InputEnded:Connect(function(i)
        if i.KeyCode == code then
          up()
        end
      end)
    return function()
      a:Disconnect()
      if b then
        b:Disconnect()
      end
    end
  end
  toggle(
    "misc",
    "topdown",
    { "birdseye" },
    "Look straight down on yourself from above",
    "<height>",
    "Top down",
    function(a)
      local h = num(a[2], 45, 10, 300)
      return camStep("NvTopDown", function()
        local _, _, root = me()
        if root then
          workspace.CurrentCamera.CFrame =
            CFrame.lookAt(root.Position + Vector3.new(0, h, 0.01), root.Position)
        end
      end)
    end
  )
  toggle(
    "misc",
    "sidecam",
    {
      "sideview",
    },
    "Watch yourself from the side like a 2D game",
    "<distance>",
    "Side camera",
    function(a)
      local d = num(a[2], 30, 8, 200)
      return camStep("NvSideCam", function()
        local _, _, root = me()
        if root then
          workspace.CurrentCamera.CFrame =
            CFrame.lookAt(root.Position + Vector3.new(d, 4, 0), root.Position)
        end
      end)
    end
  )
  toggle(
    "misc",
    "tiltcam",
    { "rollcam" },
    "Tilt your camera sideways by degrees",
    "<deg>",
    "Tilt camera",
    function(a)
      local r = math.rad(num(a[2], 15, -180, 180))
      return camStep("NvTilt", function()
        local cam = workspace.CurrentCamera
        cam.CFrame = cam.CFrame * CFrame.Angles(0, 0, r)
      end)
    end
  )
  add(
    "misc",
    "cameraoffset",
    "Nudge your camera by x y z, 0 0 0 resets it",
    "<x> <y> <z>",
    { "camoffset" },
    function(a)
      local _, hum = me()
      local by = xyz(a)
      if not hum then
        return false
      end
      if not by then
        _nvL.notify("Camera offset", "Give x y z, like cameraoffset 2 1 0")
        return false
      end
      hum.CameraOffset = by
      _nvL.notify(
        "Camera offset",
        by == Vector3.zero and "Reset" or string.format("%g, %g, %g", by.X, by.Y, by.Z)
      )
    end
  )
  toggle(
    "misc",
    "viewloop",
    { "cyclespec" },
    "Spectate everyone in turn",
    "<secs>",
    "View loop",
    function(a)
      local secs = num(a[2], 5, 1, 120)
      local on, i = true, 0
      task.spawn(function()
        while on do
          local pool = {}
          for _, p in players:GetPlayers() do
            local h = p ~= _nvL.lp and p.Character and p.Character:FindFirstChildOfClass("Humanoid")
            if h then
              pool[#pool + 1] = { p, h }
            end
          end
          if #pool > 0 then
            i = i % #pool + 1
            workspace.CurrentCamera.CameraSubject = pool[i][2]
            _nvL.notify("Viewing", pool[i][1].DisplayName, 2)
          end
          task.wait(secs)
        end
      end)
      return function()
        on = false
        local _, hum = me()
        if hum then
          workspace.CurrentCamera.CameraSubject = hum
        end
      end
    end
  )
  toggle(
    "misc",
    "zoomfov",
    {
      "scope",
    },
    "Hold Z to zoom in like a scope",
    "<fov>",
    "Zoom",
    function(a)
      local fov = num(a[2], 20, 5, 60)
      local was
      return onKey(Enum.KeyCode.Z, function()
        local cam = workspace.CurrentCamera
        was = was or cam.FieldOfView
        cam.FieldOfView = fov
      end, function()
        if was then
          workspace.CurrentCamera.FieldOfView = was
          was = nil
        end
      end)
    end
  )
  toggle(
    "misc",
    "lookback",
    { "rearview" },
    "Hold C to look behind you",
    "",
    "Look back",
    function()
      local held = false
      local stopKey = onKey(Enum.KeyCode.C, function()
        held = true
      end, function()
        held = false
      end)
      local stopCam = camStep("NvLookBack", function()
        if not held then
          return
        end
        local cam = workspace.CurrentCamera
        local f = cam.Focus.Position
        cam.CFrame = CFrame.new(f) * CFrame.Angles(0, math.pi, 0) * CFrame.new(-f) * cam.CFrame
      end)
      return function()
        stopKey()
        stopCam()
      end
    end
  )
  toggle(
    "misc",
    "cinematic",
    { "letterbox" },
    "Film mode with black bars and Roblox buttons hidden",
    "",
    "Cinematic",
    function()
      local host = _nvL.lp:FindFirstChildOfClass("PlayerGui")
      local gui = createInstance(
        "ScreenGui",
        {
          Name = "NvCinematic",
          IgnoreGuiInset = true,
          ResetOnSpawn = false,
          DisplayOrder = 50,
          Parent = gethui and gethui() or host,
        }
      )
      for _, top in { true, false } do
        createInstance(
          "Frame",
          {
            Parent = gui,
            AnchorPoint = Vector2.new(0, top and 0 or 1),
            Position = UDim2.fromScale(0, top and 0 or 1),
            Size = UDim2.fromScale(1, 0.11),
            BackgroundColor3 = Color3.new(0, 0, 0),
            BorderSizePixel = 0,
          }
        )
      end
      local sg = game:GetService("StarterGui")
      pcall(function()
        sg:SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
      end)
      return function()
        gui:Destroy()
        pcall(function()
          sg:SetCoreGuiEnabled(Enum.CoreGuiType.All, true)
        end)
      end
    end
  )
  toggle(
    "misc",
    "orbitcam",
    { "spincam" },
    "Slowly circle the camera around you",
    "<speed>",
    "Orbit camera",
    function(a)
      local speed = num(a[2], 0.4, 0.05, 5)
      local angle = 0
      return camStep("NvOrbitCam", function(dt)
        local _, _, root = me()
        if not root then
          return
        end
        angle += dt * speed
        local at = root.Position + Vector3.new(math.cos(angle) * 18, 6, math.sin(angle) * 18)
        workspace.CurrentCamera.CFrame = CFrame.lookAt(at, root.Position + Vector3.new(0, 1.5, 0))
      end)
    end
  )
  local look = {}
  local function effect(class, name)
    local fx = lighting:FindFirstChild(name)
    if not fx then
      fx = createInstance(class, { Name = name, Parent = lighting })
    end
    return fx
  end
  local function remember(prop)
    if look[prop] == nil then
      look[prop] = lighting[prop]
    end
  end
  local function pct(v, lo, hi)
    local n = tonumber(v)
    if not n then
      return nil
    end
    if math.abs(n) > 1 then
      n /= 100
    end
    return math.clamp(n, lo, hi)
  end
  local L = {}
  function L.grade(prop, v)
    effect("ColorCorrectionEffect", "NvGrade")[prop] = v
  end
  function L.blur(v)
    if v <= 0 then
      local b = lighting:FindFirstChild("NvBlur")
      if b then
        b:Destroy()
      end
    else
      effect("BlurEffect", "NvBlur").Size = v
    end
  end
  function L.clock(v)
    remember("ClockTime")
    lighting.ClockTime = v
  end
  function L.sun(v)
    remember("GeographicLatitude")
    lighting.GeographicLatitude = v
  end
  add(
    "misc",
    "colorcorrect",
    [[Set brightness and contrast of the screen, no numbers resets it]],
    "<brightness> <contrast>",
    { "grade" },
    function(a)
      local b, c = pct(a[2], -1, 1), pct(a[3], -1, 2)
      if not b and not c then
        local fx = lighting:FindFirstChild("NvGrade")
        if fx then
          fx:Destroy()
        end
        _nvL.notify("Colour", "Reset")
        return
      end
      if b then
        L.grade("Brightness", b)
      end
      if c then
        L.grade("Contrast", c)
      end
      _nvL.notify("Colour", "Updated")
    end
  )
  add(
    "misc",
    "saturation",
    "Make colours stronger or greyer, -100 to 100",
    "<n>",
    { "sat" },
    function(a)
      local s = pct(a[2], -1, 1)
      if not s then
        _nvL.notify("Saturation", "Give a number from -100 to 100")
        return false
      end
      L.grade("Saturation", s)
      _nvL.notify("Saturation", tostring(math.round(s * 100)))
    end
  )
  add("misc", "blur", "Blur the screen, 0 removes it", "<n>", {}, function(a)
    local n = num(a[2], 12, 0, 56)
    L.blur(n)
    _nvL.notify("Blur", n == 0 and "Off" or tostring(n))
  end)
  toggle(
    "misc",
    "nightvision",
    { "nvision" },
    "See in the dark with a green tint",
    "",
    "Night vision",
    function()
      remember("Ambient")
      remember("ExposureCompensation")
      local fx = effect("ColorCorrectionEffect", "NvNightVision")
      fx.TintColor = Color3.fromRGB(170, 255, 170)
      fx.Brightness = 0.12
      fx.Contrast = 0.15
      lighting.Ambient = Color3.fromRGB(150, 150, 150)
      lighting.ExposureCompensation = 1.2
      return function()
        fx:Destroy()
        lighting.Ambient = look.Ambient
        lighting.ExposureCompensation = look.ExposureCompensation
      end
    end
  )
  local function colour(s)
    s = tostring(s or ""):lower()
    local named = {
      red = Color3.fromRGB(255, 80, 80),
      orange = Color3.fromRGB(255, 150, 60),
      yellow = Color3.fromRGB(255, 220, 80),
      green = Color3.fromRGB(80, 220, 120),
      blue = Color3.fromRGB(70, 150, 255),
      purple = Color3.fromRGB(160, 100, 255),
      pink = Color3.fromRGB(255, 110, 200),
      white = Color3.new(1, 1, 1),
      black = Color3.new(0, 0, 0),
      gray = Color3.fromRGB(140, 140, 140),
    }
    if named[s] then
      return named[s]
    end
    local hex = s:match("^#?(%x%x%x%x%x%x)$")
    if hex then
      return Color3.fromHex(hex)
    end
    local r, g, b = s:match("^(%d+),(%d+),(%d+)$")
    if r then
      return Color3.fromRGB(
        math.min(255, tonumber(r)),
        math.min(255, tonumber(g)),
        math.min(255, tonumber(b))
      )
    end
    return nil
  end
  _G._nv_colour = colour
  add(
    "misc",
    "foghue",
    "Recolour the fog, reset puts it back",
    "<colour>",
    { "fogcolor" },
    function(a)
      local atmo = lighting:FindFirstChildOfClass("Atmosphere")
      if (a[2] or ""):lower() == "reset" then
        if look.FogColor then
          lighting.FogColor = look.FogColor
        end
        if atmo and look.AtmoColor then
          atmo.Color = look.AtmoColor
        end
        _nvL.notify("Fog", "Reset")
        return
      end
      local c = colour(a[2])
      if not c then
        _nvL.notify("Fog", "Give a colour like blue, #ff8800 or 255,120,0")
        return false
      end
      remember("FogColor")
      lighting.FogColor = c
      if atmo then
        if look.AtmoColor == nil then
          look.AtmoColor = atmo.Color
        end
        atmo.Color = c
      end
      _nvL.notify("Fog", "Recoloured")
    end
  )
  add("misc", "sunangle", "Move the sun higher or lower, 0 to 90", "<deg>", {
    "sunheight",
  }, function(a)
    local n = tonumber(a[2])
    if not n then
      _nvL.notify("Sun", "Give a number from 0 to 90")
      return false
    end
    L.sun(math.clamp(n, -90, 90))
    _nvL.notify("Sun", tostring(n))
  end)
  toggle(
    "misc",
    "daycycle",
    { "timelapse" },
    "Run the day and night quickly",
    "<speed>",
    "Day cycle",
    function(a)
      local speed = num(a[2], 1, 0.05, 20)
      remember("ClockTime")
      local conn = runService.Heartbeat:Connect(function(dt)
        lighting.ClockTime = (lighting.ClockTime + dt * 0.2 * speed) % 24
      end)
      return function()
        conn:Disconnect()
      end
    end
  )
  toggle(
    "misc",
    "rainbowsky",
    { "rainbowatmo" },
    "Cycle the sky colour, only you see it",
    "",
    "Rainbow sky",
    function()
      local atmo = lighting:FindFirstChildOfClass("Atmosphere")
      local made = false
      if not atmo then
        atmo =
          createInstance("Atmosphere", { Name = "NvAtmosphere", Density = 0.32, Parent = lighting })
        made = true
      end
      local was = { atmo.Color, atmo.Decay }
      local t = 0
      local conn = runService.Heartbeat:Connect(function(dt)
        t += dt
        local c = Color3.fromHSV((t * 0.12) % 1, 0.6, 1)
        atmo.Color = c
        atmo.Decay = c
      end)
      return function()
        conn:Disconnect()
        if made then
          atmo:Destroy()
        else
          atmo.Color, atmo.Decay = was[1], was[2]
        end
      end
    end
  )
  toggle(
    "misc",
    "nosky",
    { "plainsky" },
    "Swap the game's sky for the plain Roblox sky",
    "",
    "No sky",
    function()
      local moved = {}
      for _, s in lighting:GetChildren() do
        if s:IsA("Sky") then
          moved[#moved + 1] = s
          s.Parent = nil
        end
      end
      local plain = createInstance(
        "Sky",
        { Name = "NvPlainSky", CelestialBodiesShown = false, StarCount = 0, Parent = lighting }
      )
      return function()
        plain:Destroy()
        for _, s in moved do
          s.Parent = lighting
        end
      end
    end
  )
  local panel
  add("misc", "lighting", "Open the lighting panel with sliders", "", { "lightpanel" }, function()
    if panel and panel.Parent then
      panel.Visible = true
      return
    end
    local K = _G._nv_popKit
    if not K then
      return false
    end
    panel = makeFloatingPanel(300, 512, 0.72, 0.45)
    panel.Name = "LightingPanel"
    panel.BackgroundTransparency = 0
    local bar = makePanelTitleBar(panel, "Lighting", function()
      panel.Visible = false
    end)
    _cs.makePanelDraggable(panel, bar)
    local body = K.body(panel)
    local W = 264
    local g1 = K.group(body, 18, 8, W, 52 * 6)
    local fx = lighting:FindFirstChild("NvGrade")
    K.slider(
      g1,
      0,
      0,
      W,
      "Brightness",
      -50,
      50,
      fx and math.round(fx.Brightness * 100) or 0,
      function(v)
        L.grade("Brightness", v / 100)
      end
    )
    K.slider(
      g1,
      0,
      52,
      W,
      "Contrast",
      -50,
      100,
      fx and math.round(fx.Contrast * 100) or 0,
      function(v)
        L.grade("Contrast", v / 100)
      end
    )
    K.slider(
      g1,
      0,
      104,
      W,
      "Saturation",
      -100,
      100,
      fx and math.round(fx.Saturation * 100) or 0,
      function(v)
        L.grade("Saturation", v / 100)
      end
    )
    local blur = lighting:FindFirstChild("NvBlur")
    K.slider(g1, 0, 156, W, "Blur", 0, 40, blur and blur.Size or 0, L.blur)
    K.slider(
      g1,
      0,
      208,
      W,
      "Time of day",
      0,
      24,
      math.round(lighting.ClockTime),
      L.clock,
      function(v)
        return v .. ":00"
      end
    )
    K.slider(g1, 0, 260, W, "Sun height", 0, 90, math.round(lighting.GeographicLatitude), L.sun)
    local g2 = K.group(body, 18, 8 + 52 * 6 + 10, W, 132)
    local function flip(name)
      return function(v)
        _nvL.execCmd((v and "" or "un") .. name)
      end
    end
    K.toggleRow(g2, 0, W, "Night vision", nil, live.nightvision ~= nil, flip("nightvision"), true)
    K.toggleRow(g2, 44, W, "Day cycle", nil, live.daycycle ~= nil, flip("daycycle"), true)
    K.toggleRow(g2, 88, W, "Rainbow sky", nil, live.rainbowsky ~= nil, flip("rainbowsky"))
    panel.Visible = true
  end)
  toggle(
    "movement",
    "glide",
    { "glider" },
    "Hold jump in the air to glide down slowly",
    "",
    "Glide",
    function()
      local conn = runService.Heartbeat:Connect(function()
        local _, hum, root = me()
        if not (hum and root) or hum.FloorMaterial ~= Enum.Material.Air then
          return
        end
        if hum.Jump or (not typing() and userInputService:IsKeyDown(Enum.KeyCode.Space)) then
          local v = root.AssemblyLinearVelocity
          if v.Y < -7 then
            local flat = hum.MoveDirection * hum.WalkSpeed * 1.4
            root.AssemblyLinearVelocity = Vector3.new(flat.X, -7, flat.Z)
          end
        end
      end)
      return function()
        conn:Disconnect()
      end
    end
  )
  toggle(
    "movement",
    "moonwalk",
    {
      "mj",
    },
    "Walk backwards while facing forward",
    "",
    "Moonwalk",
    function()
      local conn = runService.Heartbeat:Connect(function()
        local _, hum, root = me()
        if not (hum and root) then
          return
        end
        hum.AutoRotate = false
        local md = hum.MoveDirection
        if md.Magnitude > 0.1 then
          root.CFrame = CFrame.lookAt(root.Position, root.Position - Vector3.new(md.X, 0, md.Z))
        end
      end)
      return function()
        conn:Disconnect()
        local _, hum = me()
        if hum then
          hum.AutoRotate = true
        end
      end
    end
  )
  add(
    "movement",
    "tweenpos",
    "Glide smoothly to x y z coordinates",
    "<x> <y> <z> <speed>",
    {},
    function(a)
      local goal = xyz(a)
      if not goal then
        _nvL.notify("Tween", "Give x y z, like tweenpos 0 20 0")
        return false
      end
      local speed = num(tonumber(a[2]) and a[5] or a[3], 60, 5, 1000)
      local _, hum, root = me()
      if not (hum and root) then
        return false
      end
      local token = {}
      live.tweenposToken = token
      task.spawn(function()
        hum.PlatformStand = true
        while live.tweenposToken == token and root.Parent do
          local dt = runService.Heartbeat:Wait()
          local gap = goal - root.Position
          if gap.Magnitude <= speed * dt then
            root.CFrame = root.CFrame.Rotation + goal
            break
          end
          root.AssemblyLinearVelocity = Vector3.zero
          root.CFrame = root.CFrame.Rotation + (root.Position + gap.Unit * speed * dt)
        end
        root.AssemblyLinearVelocity = Vector3.zero
        hum.PlatformStand = false
      end)
      _nvL.notify("Tween", string.format("Going to %d, %d, %d", goal.X, goal.Y, goal.Z))
    end
  )
  toggle("movement", "sprint", {}, "Hold Shift to run faster", "<times>", "Sprint", function(a)
    local mult = num(a[2], 1.6, 1.1, 5)
    local base
    local stop = onKey(Enum.KeyCode.LeftShift, function()
      local _, hum = me()
      if hum and not base then
        base = hum.WalkSpeed
        hum.WalkSpeed = base * mult
      end
    end, function()
      local _, hum = me()
      if hum and base then
        hum.WalkSpeed = base
      end
      base = nil
    end)
    return function()
      stop()
      local _, hum = me()
      if hum and base then
        hum.WalkSpeed = base
      end
    end
  end)
  toggle("movement", "wiggle", { "shimmy" }, "Wiggle side to side", "", "Wiggle", function()
    local t = 0
    local conn = runService.Heartbeat:Connect(function(dt)
      t += dt
      local _, hum, root = me()
      if not (hum and root) or hum.MoveDirection.Magnitude > 0.1 then
        return
      end
      root.CFrame = root.CFrame * CFrame.Angles(0, math.sin(t * 14) * 0.09, 0)
    end)
    return function()
      conn:Disconnect()
    end
  end)
  add(
    "movement",
    "velocity",
    "Push yourself with a velocity of x y z",
    "<x> <y> <z>",
    { "vel" },
    function(a)
      local v = xyz(a)
      local _, _, root = me()
      if not root then
        return false
      end
      if not v then
        _nvL.notify("Velocity", "Give x y z, like velocity 0 100 0")
        return false
      end
      root.AssemblyLinearVelocity = v
      _nvL.notify("Velocity", "Pushed")
    end
  )
  local function launch(fn)
    local _, hum, root = me()
    if not (hum and root) then
      return false
    end
    return fn(hum, root)
  end
  add("movement", "groundpound", "Slam down hard from the air", "", {
    "slam",
  }, function()
    return launch(function(hum, root)
      if hum.FloorMaterial ~= Enum.Material.Air then
        _nvL.notify("Ground pound", "Jump first")
        return false
      end
      root.AssemblyLinearVelocity = Vector3.new(0, -170, 0)
      _nvL.notify("Ground pound", "Slam")
    end)
  end)
  add("movement", "rocketjump", "Blast up and forward", "<power>", {}, function(a)
    local p = num(a[2], 1, 0.2, 5)
    return launch(function(hum, root)
      hum:ChangeState(Enum.HumanoidStateType.Jumping)
      root.AssemblyLinearVelocity = root.CFrame.LookVector * 45 * p + Vector3.new(0, 115 * p, 0)
      _nvL.notify("Rocket jump", "Up")
    end)
  end)
  add("movement", "lunge", "Burst forward", "<power>", {}, function(a)
    local p = num(a[2], 1, 0.2, 5)
    return launch(function(_, root)
      local look = root.CFrame.LookVector
      root.AssemblyLinearVelocity = Vector3.new(look.X, 0, look.Z).Unit * 95 * p
        + Vector3.new(0, 18, 0)
      _nvL.notify("Lunge", "Go")
    end)
  end)
  toggle(
    "movement",
    "dash",
    { "dashkey" },
    "Press X to dash forward",
    "<power>",
    "Dash",
    function(a)
      local p = num(a[2], 1, 0.2, 5)
      local ready = 0
      return onKey(Enum.KeyCode.X, function()
        if os.clock() < ready then
          return
        end
        ready = os.clock() + 0.6
        local _, hum, root = me()
        if not (hum and root) then
          return
        end
        local dir = hum.MoveDirection.Magnitude > 0.1 and hum.MoveDirection
          or root.CFrame.LookVector
        dir = Vector3.new(dir.X, 0, dir.Z)
        if dir.Magnitude < 0.01 then
          return
        end
        root.AssemblyLinearVelocity = dir.Unit * 110 * p + Vector3.new(0, 6, 0)
      end)
    end
  )
  toggle(
    "movement",
    "walkonwalls",
    { "wallwalk" },
    [[Walk on walls and ceilings. Walk into a wall to climb it, right drag to look, scroll to zoom]],
    "",
    "Walk on walls",
    function()
      local char, hum, root = me()
      if not (char and hum and root) then
        return nil
      end
      local cam = workspace.CurrentCamera
      local params = RaycastParams.new()
      params.FilterType = Enum.RaycastFilterType.Exclude
      params.FilterDescendantsInstances = { char }
      local function cast(from, dir)
        return workspace:Raycast(from, dir, params)
      end
      local function flat(v, n)
        local p = v - n * v:Dot(n)
        return p.Magnitude > 1e-3 and p.Unit or nil
      end
      local function turn(v, from, to)
        local axis = from:Cross(to)
        local sin = axis.Magnitude
        if sin < 1e-5 then
          return v
        end
        return CFrame.fromAxisAngle(axis.Unit, math.atan2(sin, from:Dot(to))):VectorToWorldSpace(v)
      end
      local controls
      pcall(function()
        controls =
          require(_nvL.lp:WaitForChild("PlayerScripts", 2):WaitForChild("PlayerModule", 2)):GetControls()
      end)
      local function input()
        local mv = controls and controls:GetMoveVector()
        if mv and mv.Magnitude > 0.05 then
          return -mv.Z, mv.X
        end
        if typing() then
          return 0, 0
        end
        local k = function(code)
          return userInputService:IsKeyDown(code) and 1 or 0
        end
        return k(Enum.KeyCode.W) - k(Enum.KeyCode.S), k(Enum.KeyCode.D) - k(Enum.KeyCode.A)
      end
      local hover = hum.RigType == Enum.HumanoidRigType.R15 and (hum.HipHeight + root.Size.Y / 2)
        or 3
      local S = {
        on = false,
        up = Vector3.yAxis,
        goal = Vector3.yAxis,
        camUp = Vector3.yAxis,
        camLook = Vector3.zAxis,
        pitch = 0,
        zoom = 14,
        facing = Vector3.zAxis,
        lastMove = Vector3.zAxis,
        air = 0,
        lock = 0,
        flatFor = 0,
        drag = false,
      }
      local walkTrack, at, force
      local conns = {}
      local function engage(normal)
        S.on, S.up, S.goal, S.camUp = true, Vector3.yAxis, normal, Vector3.yAxis
        S.camLook = flat(cam.CFrame.LookVector, Vector3.yAxis) or Vector3.zAxis
        S.pitch = math.clamp(
          math.asin(math.clamp(cam.CFrame.LookVector.Y, -1, 1)),
          math.rad(-80),
          math.rad(70)
        )
        S.zoom = math.clamp((cam.CFrame.Position - cam.Focus.Position).Magnitude, 4, 40)
        S.facing = flat(root.CFrame.LookVector, Vector3.yAxis) or Vector3.zAxis
        S.air, S.lock, S.flatFor = 0, 0, 0
        at = createInstance("Attachment", { Name = "NvWallWalk", Parent = root })
        force = createInstance(
          "VectorForce",
          {
            Name = "NvWallGravity",
            Attachment0 = at,
            RelativeTo = Enum.ActuatorRelativeTo.World,
            ApplyAtCenterOfMass = true,
            Force = Vector3.zero,
            Parent = root,
          }
        )
        cam.CameraType = Enum.CameraType.Scriptable
        hum.PlatformStand = true
      end
      local function release()
        if not S.on then
          return
        end
        S.on = false
        if force then
          force:Destroy()
          force = nil
        end
        if at then
          at:Destroy()
          at = nil
        end
        if walkTrack and walkTrack.IsPlaying then
          walkTrack:Stop(0.2)
        end
        userInputService.MouseBehavior = Enum.MouseBehavior.Default
        S.drag = false
        cam.CameraType = Enum.CameraType.Custom
        cam.CameraSubject = hum
        if root.Parent then
          local look = flat(root.CFrame.LookVector, Vector3.yAxis)
            or flat(S.camLook, Vector3.yAxis)
            or Vector3.zAxis
          root.CFrame = CFrame.lookAt(root.Position, root.Position + look)
          root.AssemblyAngularVelocity = Vector3.zero
        end
        hum.PlatformStand = false
        hum:ChangeState(Enum.HumanoidStateType.Freefall)
      end
      conns[#conns + 1] = userInputService.InputBegan:Connect(function(i, gp)
        if S.on and i.UserInputType == Enum.UserInputType.MouseButton2 and not gp then
          S.drag = true
          userInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
        end
      end)
      conns[#conns + 1] = userInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton2 and S.drag then
          S.drag = false
          userInputService.MouseBehavior = Enum.MouseBehavior.Default
        end
      end)
      conns[#conns + 1] = userInputService.InputChanged:Connect(function(i, gp)
        if gp or not S.on then
          return
        end
        if i.UserInputType == Enum.UserInputType.MouseWheel then
          S.zoom = math.clamp(S.zoom - i.Position.Z * 2, 4, 40)
        elseif i.UserInputType == Enum.UserInputType.Touch then
          local d = i.Delta
          S.camLook = CFrame.fromAxisAngle(S.camUp, -d.X * 0.008):VectorToWorldSpace(S.camLook)
          S.pitch = math.clamp(S.pitch - d.Y * 0.008, math.rad(-80), math.rad(70))
        end
      end)
      conns[#conns + 1] = _nvL.lp.CharacterAdded:Connect(function()
        if live.walkonwalls then
          live.walkonwalls()
          live.walkonwalls = nil
        end
      end)
      conns[#conns + 1] = runService.Heartbeat:Connect(function(dt)
        if not root.Parent or hum.Health <= 0 then
          return
        end
        if not S.on then
          local md = hum.MoveDirection
          if md.Magnitude < 0.1 or hum.Sit then
            return
          end
          local wall = cast(root.Position - Vector3.yAxis * (hover * 0.4), md.Unit * 2.4)
          if wall and math.abs(wall.Normal.Y) < 0.55 then
            engage(wall.Normal)
          end
          return
        end
        hum.PlatformStand = true
        local up = S.up
        local f, sd = input()
        local fwd = flat(S.camLook, up) or S.facing
        local move = fwd * f + fwd:Cross(up) * sd
        if move.Magnitude > 1 then
          move = move.Unit
        end
        local ground = cast(root.Position, -up * (hover + 2.5))
        local grounded = ground ~= nil and ground.Distance <= hover + 0.8
        if ground then
          if ground.Normal:Dot(up) > 0.3 then
            S.goal = ground.Normal
          end
          S.air = 0
        else
          S.air += dt
          local wrap = S.air < 0.35 and cast(root.Position - up * (hover + 1.2), -S.lastMove * 3)
          if wrap then
            S.goal = wrap.Normal
          elseif S.air > 0.6 then
            S.goal = Vector3.yAxis
          end
        end
        if move.Magnitude > 0.05 then
          S.lastMove = move.Unit
          local wall = cast(root.Position - up * (hover * 0.4), S.lastMove * 3)
          if wall and wall.Normal:Dot(up) < 0.6 and (grounded or S.air < 0.3) then
            S.goal = wall.Normal
          end
        end
        up = up:Lerp(S.goal, math.min(1, dt * 12))
        up = up.Magnitude > 1e-3 and up.Unit or Vector3.yAxis
        S.up = up
        if up.Y > 0.97 and S.goal.Y > 0.97 then
          S.flatFor += dt
          if S.flatFor > 0.2 then
            release()
            return
          end
        else
          S.flatFor = 0
        end
        force.Force = (Vector3.yAxis - up) * root.AssemblyMass * workspace.Gravity
        local normal = root.AssemblyLinearVelocity:Dot(up)
        S.lock = math.max(0, S.lock - dt)
        if grounded and S.lock <= 0 then
          normal = math.clamp((hover - ground.Distance) * 15, -60, 60)
          if hum.Jump or (not typing() and userInputService:IsKeyDown(Enum.KeyCode.Space)) then
            normal = hum.UseJumpPower and hum.JumpPower
              or math.sqrt(2 * workspace.Gravity * hum.JumpHeight)
            S.lock = 0.3
          end
        end
        root.AssemblyLinearVelocity = move * hum.WalkSpeed + up * normal
        if move.Magnitude > 0.05 then
          S.facing = move.Unit
        end
        S.facing = flat(S.facing, up) or fwd
        root.AssemblyAngularVelocity = Vector3.zero
        root.CFrame = CFrame.fromMatrix(root.Position, S.facing:Cross(up), up)
        local animator = hum:FindFirstChildOfClass("Animator")
        if animator and not walkTrack then
          local animate = char:FindFirstChild("Animate")
          local folder = animate
            and (animate:FindFirstChild("walk") or animate:FindFirstChild("run"))
          local anim = folder and folder:FindFirstChildWhichIsA("Animation")
          if anim then
            walkTrack = animator:LoadAnimation(anim)
          end
        end
        if walkTrack then
          if move.Magnitude > 0.05 and grounded then
            if not walkTrack.IsPlaying then
              walkTrack:Play(0.15)
            end
            walkTrack:AdjustSpeed(hum.WalkSpeed / 16 * move.Magnitude)
          elseif walkTrack.IsPlaying then
            walkTrack:Stop(0.2)
          end
        end
      end)
      runService:BindToRenderStep("NvWallCam", Enum.RenderPriority.Camera.Value + 1, function(dt)
        if not (S.on and root.Parent) then
          return
        end
        local was = S.camUp
        local camUp = was:Lerp(S.up, math.min(1, dt * 8))
        camUp = camUp.Magnitude > 1e-3 and camUp.Unit or Vector3.yAxis
        S.camUp = camUp
        S.camLook = flat(turn(S.camLook, was, camUp), camUp) or flat(S.facing, camUp) or S.camLook
        if S.drag then
          local d = userInputService:GetMouseDelta()
          S.camLook = CFrame.fromAxisAngle(camUp, -d.X * 0.006):VectorToWorldSpace(S.camLook)
          S.pitch = math.clamp(S.pitch - d.Y * 0.006, math.rad(-80), math.rad(70))
        end
        local view = CFrame.fromAxisAngle(S.camLook:Cross(camUp), S.pitch)
          :VectorToWorldSpace(S.camLook)
        local focus = root.Position + camUp * 1.6
        local back = cast(focus, -view * S.zoom)
        local dist = back and math.max(1, back.Distance - 0.6) or S.zoom
        cam.CFrame = CFrame.lookAt(focus - view * dist, focus, camUp)
      end)
      return function()
        pcall(function()
          runService:UnbindFromRenderStep("NvWallCam")
        end)
        for _, c in conns do
          c:Disconnect()
        end
        release()
      end
    end
  )
  toggle(
    "movement",
    "wallrun",
    { "wr" },
    "Run along walls for a moment when you jump next to them",
    "",
    "Wall run",
    function()
      local params = RaycastParams.new()
      params.FilterType = Enum.RaycastFilterType.Exclude
      local used = 0
      local conn = runService.Heartbeat:Connect(function(dt)
        local char, hum, root = me()
        if not (hum and root) then
          return
        end
        if hum.FloorMaterial ~= Enum.Material.Air then
          used = 0
          return
        end
        if used > 1.6 or hum.MoveDirection.Magnitude < 0.1 then
          return
        end
        params.FilterDescendantsInstances = { char }
        local side = root.CFrame.RightVector * 2.6
        local hit = workspace:Raycast(root.Position, side, params)
          or workspace:Raycast(root.Position, -side, params)
        if hit and math.abs(hit.Normal.Y) < 0.3 then
          used += dt
          local run = hum.MoveDirection * hum.WalkSpeed * 1.35
          root.AssemblyLinearVelocity =
            Vector3.new(run.X, math.max(root.AssemblyLinearVelocity.Y, 1.5), run.Z)
        end
      end)
      return function()
        conn:Disconnect()
      end
    end
  )
end

]===] }
	NVSRC[#NVSRC + 1] = { "m104_aY", [===[
return function(env)
  local _nvL = env._nvL
  local _request = env._request
  local cmdReg = env.cmdReg
  local findPlayers = env.findPlayers
  local getRootPart = env.getRootPart
  local listPanel = env.listPanel
  local players = env.players
  local reg = env.reg
  local runService = env.runService
  local http = game:GetService("HttpService")
  local live = {}
  local function add(cat, name, desc, args, aliases, fn)
    reg(name, desc, args, aliases, fn)
    cmdReg[#cmdReg].cat = cat
    cmdReg[#cmdReg].exact = true
  end
  local function toggle(cat, name, aliases, desc, args, title, start)
    add(cat, name, desc, args, aliases, function(a)
      if live[name] then
        live[name]()
        live[name] = nil
      end
      local undo = start(a)
      if not undo then
        return false
      end
      live[name] = undo
      _nvL.notify(title, "On")
    end)
    add(cat, "un" .. name, "Turn off " .. title:lower(), "", {}, function()
      local undo = live[name]
      live[name] = nil
      if undo then
        undo()
      end
      _nvL.notify(title, "Off")
    end)
  end
  local function me()
    local char = _nvL.lp.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    return char, hum, char and getRootPart(char)
  end
  local function place(cf)
    local _, _, root = me()
    if not root then
      return false
    end
    root.AssemblyLinearVelocity = Vector3.zero
    root.CFrame = cf
    return true
  end
  local function copy(title, value)
    local cb = setclipboard or toclipboard
    if not cb then
      _nvL.notify(title, "Clipboard not supported on this executor")
      return false
    end
    pcall(cb, tostring(value))
    _nvL.notify(title, "Copied")
  end
  local function other(q, title)
    for _, p in findPlayers(q) do
      if p ~= _nvL.lp then
        return p
      end
    end
    _nvL.notify(title, "Player not found")
    return nil
  end
  local function inCharacter(inst)
    local model = inst:FindFirstAncestorOfClass("Model")
    while model do
      if model:FindFirstChildOfClass("Humanoid") then
        return true
      end
      model = model:FindFirstAncestorOfClass("Model")
    end
    return false
  end
  local function words(a, from)
    local q = table.concat(a, " ", from or 2):lower()
    return q ~= "" and q or nil
  end
  local function matching(q, limit)
    local exact, loose = {}, {}
    for _, d in workspace:GetDescendants() do
      if d:IsA("BasePart") and not inCharacter(d) then
        local n = d.Name:lower()
        if n == q then
          exact[#exact + 1] = d
        elseif n:find(q, 1, true) then
          loose[#loose + 1] = d
        end
      end
      if #exact >= (limit or 300) then
        break
      end
    end
    local list = #exact > 0 and exact or loose
    while #list > (limit or 300) do
      table.remove(list)
    end
    return list
  end
  local function above(part)
    return CFrame.new(part.Position + Vector3.new(0, part.Size.Y / 2 + 3, 0))
  end
  local cursor = {}
  add(
    "movement",
    "gotopartnext",
    [[Teleport to the next part with a name, one each time you run it]],
    "<name>",
    {
      "nextpart",
    },
    function(a)
      local q = words(a)
      if not q then
        _nvL.notify("Next part", "Give a part name")
        return false
      end
      local list = matching(q)
      if #list == 0 then
        _nvL.notify("Next part", "Nothing called " .. q)
        return false
      end
      cursor[q] = (cursor[q] or 0) % #list + 1
      place(above(list[cursor[q]]))
      _nvL.notify("Next part", cursor[q] .. " of " .. #list)
    end
  )
  local sizes = {}
  add(
    "misc",
    "partsize",
    "Scale parts with a name, 1 puts them back, only you see it",
    "<name> <scale>",
    {
      "scalepart",
    },
    function(a)
      local scale = tonumber(a[#a])
      local q = scale and words({
        table.unpack(a, 1, #a - 1),
      }) or nil
      if not (q and scale) then
        _nvL.notify("Part size", "Use partsize <name> <scale>")
        return false
      end
      scale = math.clamp(scale, 0.05, 50)
      local list = matching(q)
      for _, p in list do
        if not sizes[p] then
          sizes[p] = p.Size
        end
        p.Size = sizes[p] * scale
        if scale == 1 then
          sizes[p] = nil
        end
      end
      _nvL.notify("Part size", #list .. " parts at x" .. scale)
    end
  )
  local function owned(part)
    if typeof(isnetworkowner) == "function" then
      local ok, yes = pcall(isnetworkowner, part)
      return ok and yes
    end
    return not part.Anchored
  end
  add(
    "misc",
    "bringmodel",
    "Bring a model you control to you",
    "<name>",
    { "bringmdl" },
    function(a)
      local q = words(a)
      local _, _, root = me()
      if not (q and root) then
        _nvL.notify("Bring model", "Give a model name")
        return false
      end
      local found
      for _, d in workspace:GetDescendants() do
        if d:IsA("Model") and not inCharacter(d) and d.Name:lower():find(q, 1, true) then
          found = d
          break
        end
      end
      if not found then
        _nvL.notify("Bring model", "Nothing called " .. q)
        return false
      end
      local base = found.PrimaryPart or found:FindFirstChildWhichIsA("BasePart", true)
      if not (base and owned(base)) then
        _nvL.notify("Bring model", "The server controls " .. found.Name)
        return false
      end
      found:PivotTo(root.CFrame * CFrame.new(0, 0, -8))
      _nvL.notify("Bring model", found.Name)
    end
  )
  toggle(
    "movement",
    "gotofolder",
    { "tourfolder" },
    "Visit every part in a folder or model, one after another",
    "<name> <secs>",
    "Folder tour",
    function(a)
      local secs = tonumber(a[#a]) and #a > 2 and math.clamp(tonumber(a[#a]), 0.1, 10) or 0.6
      local q = words(tonumber(a[#a]) and #a > 2 and { table.unpack(a, 1, #a - 1) } or a)
      if not q then
        _nvL.notify("Folder tour", "Give a folder or model name")
        return nil
      end
      local box
      for _, d in workspace:GetDescendants() do
        if (d:IsA("Folder") or d:IsA("Model")) and not inCharacter(d) and d.Name:lower() == q then
          box = d
          break
        end
      end
      if not box then
        _nvL.notify("Folder tour", "Nothing called " .. q)
        return nil
      end
      local list = {}
      for _, d in box:GetDescendants() do
        if d:IsA("BasePart") then
          list[#list + 1] = d
        end
        if #list >= 200 then
          break
        end
      end
      if #list == 0 then
        _nvL.notify("Folder tour", box.Name .. " has no parts")
        return nil
      end
      local on = true
      task.spawn(function()
        for i, p in list do
          if not on then
            break
          end
          if p.Parent then
            place(above(p))
            _nvL.notify("Folder tour", i .. " of " .. #list, 1)
          end
          task.wait(secs)
        end
        if on and live.gotofolder then
          live.gotofolder = nil
        end
      end)
      return function()
        on = false
      end
    end
  )
  add(
    "misc",
    "viewpartfind",
    "Point your camera at the nearest part with a name in it",
    "<name>",
    { "viewfind" },
    function(a)
      local q = words(a)
      local _, _, root = me()
      if not (q and root) then
        _nvL.notify("View part", "Give a part name")
        return false
      end
      local best, bestD
      for _, p in matching(q) do
        local d = (p.Position - root.Position).Magnitude
        if not bestD or d < bestD then
          best, bestD = p, d
        end
      end
      if not best then
        _nvL.notify("View part", "Nothing called " .. q)
        return false
      end
      workspace.CurrentCamera.CameraSubject = best
      _nvL.notify("View part", best.Name .. ", unviewpart to go back")
    end
  )
  toggle(
    "misc",
    "spinpart",
    { "rotatepart" },
    "Spin parts with a name, only you see it",
    "<name>",
    "Spin part",
    function(a)
      local q = words(a)
      if not q then
        _nvL.notify("Spin part", "Give a part name")
        return nil
      end
      local list = matching(q, 100)
      if #list == 0 then
        _nvL.notify("Spin part", "Nothing called " .. q)
        return nil
      end
      local start, anchored = {}, {}
      for _, p in list do
        start[p] = p.CFrame
        anchored[p] = p.Anchored
        p.Anchored = true
      end
      local t = 0
      local conn = runService.Heartbeat:Connect(function(dt)
        t += dt
        for p, cf in start do
          if p.Parent then
            p.CFrame = cf * CFrame.Angles(0, t * 2, 0)
          end
        end
      end)
      return function()
        conn:Disconnect()
        for p, cf in start do
          if p.Parent then
            p.CFrame = cf
            p.Anchored = anchored[p]
          end
        end
      end
    end
  )
  local saved = { Material = {}, Color = {}, ghost = {} }
  local function restyle(title, prop, a, parse)
    local value = a[#a]
    local q = words({ table.unpack(a, 1, #a - 1) })
    if not (q and value) then
      _nvL.notify(title, "Use " .. a[1] .. " <name> <" .. prop:lower() .. ">")
      return false
    end
    local list = matching(q)
    if #list == 0 then
      _nvL.notify(title, "Nothing called " .. q)
      return false
    end
    local store = saved[prop]
    if value:lower() == "reset" then
      for _, p in list do
        if store[p] ~= nil then
          p[prop] = store[p]
          store[p] = nil
        end
      end
      _nvL.notify(title, "Reset " .. #list)
      return
    end
    local v = parse(value)
    if v == nil then
      _nvL.notify(title, "Unknown " .. prop:lower() .. " " .. value)
      return false
    end
    for _, p in list do
      if store[p] == nil then
        store[p] = p[prop]
      end
      p[prop] = v
    end
    _nvL.notify(title, #list .. " parts changed")
  end
  add(
    "misc",
    "materialswap",
    [[Change the material of parts with a name, reset puts it back]],
    "<name> <material>",
    {},
    function(a)
      return restyle("Material", "Material", a, function(s)
        for _, m in Enum.Material:GetEnumItems() do
          if m.Name:lower() == s:lower() then
            return m
          end
        end
        return nil
      end)
    end
  )
  add(
    "misc",
    "colorpart",
    "Recolour parts with a name, reset puts it back",
    "<name> <colour>",
    { "paintpart" },
    function(a)
      return restyle("Colour", "Color", a, function(s)
        return _G._nv_colour and _G._nv_colour(s)
      end)
    end
  )
  toggle(
    "misc",
    "ghostpart",
    { "walkthrough" },
    [[Make parts with a name see-through and walk-through, only for you]],
    "<name>",
    "Ghost part",
    function(a)
      local q = words(a)
      if not q then
        _nvL.notify("Ghost part", "Give a part name")
        return nil
      end
      local list = matching(q)
      if #list == 0 then
        _nvL.notify("Ghost part", "Nothing called " .. q)
        return nil
      end
      local was = {}
      for _, p in list do
        was[p] = { p.Transparency, p.CanCollide }
        p.Transparency = math.max(p.Transparency, 0.7)
        p.CanCollide = false
      end
      return function()
        for p, v in was do
          if p.Parent then
            p.Transparency, p.CanCollide = v[1], v[2]
          end
        end
      end
    end
  )
  add("misc", "countparts", "Count the parts with a name", "<name>", { "partcount" }, function(a)
    local q = words(a)
    if not q then
      _nvL.notify("Count", "Give a part name")
      return false
    end
    _nvL.notify("Count", #matching(q, 100000) .. " parts called " .. q)
  end)
  local OUTFITS = "Novoline/outfits.json"
  local function readOutfits()
    local ok, data = pcall(function()
      return isfile(OUTFITS) and http:JSONDecode(readfile(OUTFITS))
    end)
    return ok and type(data) == "table" and data or {}
  end
  local function writeOutfits(data)
    pcall(function()
      if not isfolder("Novoline") then
        makefolder("Novoline")
      end
      writefile(OUTFITS, http:JSONEncode(data))
    end)
  end
  local function idsOf(desc)
    local ids = {}
    for _, acc in desc:GetAccessories(true) do
      if acc.AssetId and acc.AssetId > 0 then
        ids[#ids + 1] = acc.AssetId
      end
    end
    return ids
  end
  local function storeOutfit(name, ids)
    local data = readOutfits()
    data[name] = ids
    writeOutfits(data)
    _nvL.notify("Outfit", name .. " saved, " .. #ids .. " items")
  end
  add(
    "character",
    "saveoutfit",
    "Save the accessories you are wearing as an outfit",
    "<name>",
    {},
    function(a)
      local name = words(a)
      local _, hum = me()
      if not (name and hum) then
        _nvL.notify("Outfit", "Give the outfit a name")
        return false
      end
      local ok, desc = pcall(function()
        return hum:GetAppliedDescription()
      end)
      if not ok then
        _nvL.notify("Outfit", "Could not read your outfit")
        return false
      end
      storeOutfit(name, idsOf(desc))
    end
  )
  add(
    "character",
    "copyoutfit",
    "Save another player's accessories as an outfit",
    "<p>",
    {},
    function(a)
      local p = other(a[2], "Outfit")
      if not p then
        return false
      end
      task.spawn(function()
        local ok, desc = pcall(function()
          return players:GetHumanoidDescriptionFromUserId(p.UserId)
        end)
        if not ok then
          _nvL.notify("Outfit", "Could not read " .. p.DisplayName .. "'s outfit")
          return
        end
        storeOutfit(p.Name:lower(), idsOf(desc))
      end)
    end
  )
  local function wearCmd()
    for _, c in cmdReg do
      if c.name == "wear" then
        return c
      end
    end
    return nil
  end
  local function wearAll(name)
    local ids = readOutfits()[name]
    local wear = wearCmd()
    if not ids then
      _nvL.notify("Outfit", "No outfit called " .. name)
      return false
    end
    if not wear then
      _nvL.notify("Outfit", "Wear is not loaded")
      return false
    end
    task.spawn(function()
      local real = _nvL.notify
      _nvL.notify = function() end
      for _, id in ids do
        pcall(wear.exec, {
          "wear",
          tostring(id),
        })
      end
      _nvL.notify = real
      _nvL.notify("Outfit", "Wearing " .. name .. ", only you see it")
    end)
  end
  add(
    "character",
    "loadoutfit",
    "Wear an outfit you saved, only you see it",
    "<name>",
    { "wearoutfit" },
    function(a)
      local name = words(a)
      if not name then
        _nvL.notify("Outfit", "Give the outfit name")
        return false
      end
      return wearAll(name)
    end
  )
  local outfitPanel
  local function showOutfits()
    outfitPanel = outfitPanel or listPanel("Outfits", { w = 300, maxH = 400, style = "inline" })
    local rows = {}
    local data = readOutfits()
    local names = {}
    for n in data do
      names[#names + 1] = n
    end
    table.sort(names)
    for _, n in names do
      rows[#rows + 1] = {
        title = n,
        sub = #data[n] .. " items",
        buttons = {
          {
            label = "Wear",
            icon = "hanger",
            run = function()
              wearAll(n)
            end,
          },
          {
            label = "Delete",
            icon = "delete",
            run = function()
              local d = readOutfits()
              d[n] = nil
              writeOutfits(d)
              showOutfits()
            end,
          },
        },
      }
    end
    outfitPanel.show(rows, "Save one with saveoutfit <name>")
  end
  add("character", "outfits", "Open your saved outfits", "", { "myoutfits" }, showOutfits)
  toggle(
    "misc",
    "toolspin",
    { "spintool" },
    "Spin the tool in your hand",
    "<speed>",
    "Tool spin",
    function(a)
      local speed = math.clamp(tonumber(a[2]) or 8, 1, 60)
      local grips = {}
      local t = 0
      local conn = runService.Heartbeat:Connect(function(dt)
        t += dt
        local char = _nvL.lp.Character
        local tool = char and char:FindFirstChildOfClass("Tool")
        if not tool then
          return
        end
        if not grips[tool] then
          grips[tool] = tool.Grip
        end
        tool.Grip = grips[tool] * CFrame.Angles(0, t * speed, 0)
      end)
      return function()
        conn:Disconnect()
        for tool, g in grips do
          if tool.Parent then
            tool.Grip = g
          end
        end
      end
    end
  )
  toggle(
    "misc",
    "autoequip",
    { "keeptool" },
    "Keep a tool in your hand, equip it again if it drops",
    "<name>",
    "Auto equip",
    function(a)
      local q = words(a)
      if not q then
        _nvL.notify("Auto equip", "Give a tool name")
        return nil
      end
      local acc = 0
      local conn = runService.Heartbeat:Connect(function(dt)
        acc += dt
        if acc < 0.4 then
          return
        end
        acc = 0
        local char, hum = me()
        local pack = _nvL.lp:FindFirstChildOfClass("Backpack")
        if not (char and hum and pack) or hum.Health <= 0 then
          return
        end
        local held = char:FindFirstChildOfClass("Tool")
        if held and held.Name:lower():find(q, 1, true) then
          return
        end
        for _, t in pack:GetChildren() do
          if t:IsA("Tool") and t.Name:lower():find(q, 1, true) then
            hum:EquipTool(t)
            break
          end
        end
      end)
      return function()
        conn:Disconnect()
      end
    end
  )
  add("misc", "toollist", "List the tools you have", "", {
    "mytools",
  }, function()
    local names = {}
    local char = _nvL.lp.Character
    local held = char and char:FindFirstChildOfClass("Tool")
    if held then
      names[#names + 1] = held.Name .. " (held)"
    end
    local pack = _nvL.lp:FindFirstChildOfClass("Backpack")
    for _, t in pack and pack:GetChildren() or {} do
      if t:IsA("Tool") then
        names[#names + 1] = t.Name
      end
    end
    _nvL.notify("Tools", #names == 0 and "You have no tools" or table.concat(names, ", "), 6)
  end)
  add("misc", "copyavatarlink", "Copy a link to a player's profile", "<p>", {
    "profilelink",
  }, function(a)
    local p = findPlayers(a[2] or "me")[1]
    if not p then
      _nvL.notify("Profile", "Player not found")
      return false
    end
    return copy("Profile", "https://www.roblox.com/users/" .. p.UserId .. "/profile")
  end)
  local function fetch(url)
    local req = _request or request or http_request
    if not req then
      return nil
    end
    local ok, res = pcall(req, { Url = url, Method = "GET" })
    return ok and type(res) == "table" and res.Body or nil
  end
  add(
    "misc",
    "lookup",
    "Look up any Roblox user by username",
    "<username>",
    { "finduser" },
    function(a)
      local name = a[2]
      if not name then
        _nvL.notify("Lookup", "Give a username")
        return false
      end
      task.spawn(function()
        local ok, id = pcall(function()
          return players:GetUserIdFromNameAsync(name)
        end)
        if not ok or not id then
          _nvL.notify("Lookup", "No user called " .. name)
          return
        end
        local real = name
        pcall(function()
          real = players:GetNameFromUserIdAsync(id)
        end)
        local joined = ""
        local body = fetch("https://users.roblox.com/v1/users/" .. id)
        local okJ, info = pcall(function()
          return http:JSONDecode(body)
        end)
        if okJ and type(info) == "table" and type(info.created) == "string" then
          joined = ", joined " .. info.created:sub(1, 10)
        end
        pcall(function()
          (setclipboard or toclipboard)(tostring(id))
        end)
        _nvL.notify("@" .. real, "Id " .. id .. joined .. ", id copied", 8)
      end)
    end
  )
  add("misc", "playercount", "Show how many people are in the server", "", {}, function()
    _nvL.notify("Players", #players:GetPlayers() .. " of " .. players.MaxPlayers)
  end)
  add("misc", "findplayer", "Say where a player is from you", "<p>", { "whereis" }, function(a)
    local p = other(a[2], "Find")
    local _, _, root = me()
    local troot = p and p.Character and getRootPart(p.Character)
    if not (p and root) then
      return false
    end
    if not troot then
      _nvL.notify("Find", p.DisplayName .. " has no character")
      return false
    end
    local gap = troot.Position - root.Position
    local cam = workspace.CurrentCamera.CFrame
    local flat = Vector3.new(gap.X, 0, gap.Z)
    local look = Vector3.new(cam.LookVector.X, 0, cam.LookVector.Z)
    local way = "right here"
    if flat.Magnitude > 3 and look.Magnitude > 0 then
      local d = flat.Unit:Dot(look.Unit)
      local side = flat.Unit:Dot(Vector3.new(cam.RightVector.X, 0, cam.RightVector.Z).Unit)
      way = d > 0.7 and "ahead"
        or d < -0.7 and "behind you"
        or side > 0 and "to your right"
        or "to your left"
    end
    local height = math.abs(gap.Y) > 8 and (gap.Y > 0 and ", above you" or ", below you") or ""
    _nvL.notify(p.DisplayName, math.floor(gap.Magnitude) .. " studs " .. way .. height, 6)
  end)
  add("misc", "whois", "Show who a player is", "<p>", { "playerinfo" }, function(a)
    local p = findPlayers(a[2] or "me")[1]
    if not p then
      _nvL.notify("Who is", "Player not found")
      return false
    end
    local bits = { "@" .. p.Name, "id " .. p.UserId, p.AccountAge .. " days old" }
    if p.Team then
      bits[#bits + 1] = "team " .. p.Team.Name
    end
    if p.MembershipType == Enum.MembershipType.Premium then
      bits[#bits + 1] = "Premium"
    end
    _nvL.notify(p.DisplayName, table.concat(bits, ", "), 8)
  end)
  add("misc", "premiumcheck", "List who has Roblox Premium", "", { "premiums" }, function()
    local list = {}
    for _, p in players:GetPlayers() do
      if p.MembershipType == Enum.MembershipType.Premium then
        list[#list + 1] = p.DisplayName
      end
    end
    _nvL.notify(
      "Premium",
      #list == 0 and "Nobody here has Premium" or (#list .. ": " .. table.concat(list, ", ")),
      8
    )
  end)
  local teamPanel
  add("misc", "teamlist", "Open the teams and who is on them", "", { "teams" }, function()
    local teams = game:GetService("Teams"):GetTeams()
    if #teams == 0 then
      _nvL.notify("Teams", "This game has no teams")
      return false
    end
    teamPanel = teamPanel or listPanel("Teams", { w = 340, maxH = 480 })
    local rows = {}
    for _, t in teams do
      local ids = {}
      for _, p in t:GetPlayers() do
        ids[#ids + 1] = p.UserId
      end
      rows[#rows + 1] = {
        title = t.Name,
        badge = #ids == 1 and "1 player" or (#ids .. " players"),
        sub = #ids == 0 and "Nobody on this team" or nil,
        flag = t.TeamColor.Color,
        faces = ids,
      }
    end
    teamPanel.show(rows)
  end)
  local function byDistance(far)
    local _, _, root = me()
    if not root then
      return false
    end
    local best, bestD
    for _, p in players:GetPlayers() do
      local r = p ~= _nvL.lp and p.Character and getRootPart(p.Character)
      if r then
        local d = (r.Position - root.Position).Magnitude
        if not bestD or (far and d > bestD) or (not far and d < bestD) then
          best, bestD = p, d
        end
      end
    end
    if not best then
      _nvL.notify(far and "Farthest" or "Nearest", "Nobody to go to")
      return false
    end
    place(getRootPart(best.Character).CFrame * CFrame.new(0, 0, 3))
    _nvL.notify(
      far and "Farthest" or "Nearest",
      best.DisplayName .. ", " .. math.floor(bestD) .. " studs"
    )
  end
  add("movement", "nearest", "Teleport to the closest player", "", { "closest" }, function()
    return byDistance(false)
  end)
  add("movement", "farthest", "Teleport to the farthest player", "", {
    "furthest",
  }, function()
    return byDistance(true)
  end)
end

]===] }

	local lp = Players.LocalPlayer
	local nvL = { lp = lp, notifEnabled = true, commandPrefix = ";", invisRunning = false, fakelagActive = false, swimming = false, walktoActive = false, TurnVisible = function() end, applyThemeTo = function() end, applyTheme = function() end }
	nvL.notify = function(t, m) say2(tostring(m or t)) end
	nvL.xnotify = function(t, m) say2(tostring(type(m) == "string" and m or t)) end
	nvL.progressNotify = nvL.xnotify
	nvL.execCmd = function(line) U.runCmd(line) end
	nvL.getClientPingMs = function() local v pcall(function() v = game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() end) return v or 0 end
	nvL._nvHttpGet = function(u) return game:HttpGet(u) end
	pcall(function() nvL.coreGui = game:GetService("CoreGui") end)
	local function nvN(n) if type(n) == "number" then return n end local v = tonumber(n) return type(v) == "number" and v or 0 end
	local screenParent
	pcall(function() screenParent = gethui and gethui() end)
	local screen = Instance.new("ScreenGui")
	screen.Name = "RVNovolineHost"
	screen.ResetOnSpawn = false
	screen.Enabled = false
	pcall(function() screen.Parent = screenParent or game:GetService("CoreGui") end)
	if not screen.Parent then screen.Parent = lp:WaitForChild("PlayerGui") end
	local function createInstance(class, props)
		local o = Instance.new(class)
		for k, v in pairs(props or {}) do pcall(function() o[k] = v end) end
		return o
	end
	local function getRootPart(char)
		local h = char and char:FindFirstChildOfClass("Humanoid")
		return h and h.RootPart or (char and char:FindFirstChild("HumanoidRootPart"))
	end
	local function findPlayers(q)
		if not q or q == "" then return {} end
		if q == "me" or q == "." then return { lp } end
		if q == "all" then return Players:GetPlayers() end
		if q == "others" then local o = {} for _, p in ipairs(Players:GetPlayers()) do if p ~= lp then o[#o + 1] = p end end return o end
		q = q:lower()
		for _, p in ipairs(Players:GetPlayers()) do if p.Name:lower() == q or p.DisplayName:lower() == q then return { p } end end
		local out = {}
		for _, p in ipairs(Players:GetPlayers()) do if p.Name:lower():sub(1, #q) == q or p.DisplayName:lower():sub(1, #q) == q then out[#out + 1] = p end end
		if #out == 0 then for _, p in ipairs(Players:GetPlayers()) do if p.Name:lower():find(q, 1, true) or p.DisplayName:lower():find(q, 1, true) then out[#out + 1] = p end end end
		return out
	end
	local function tweenFn(obj, info, goals) local t = game:GetService("TweenService"):Create(obj, info, goals) t:Play() return t end
	local cs = { flingActive = false, ftpOn = false, headstandParts = {}, antiAfkStored = {}, annoyActive = false, shaderBaseline = {}, shaderEnabled = false, makePanelDraggable = function() end }
	local mv = { noclipOn = false, noclipCache = {}, infJumpLandOnly = false, infJumpLastLand = 0, FLYING = false, QEfly = true, iyflyspeed = 1, vehicleflyspeed = 1, _flyMouseHeld = false }
	local spec = { target = nil }
	spec.stop = function() spec.target = nil pcall(function() workspace.CurrentCamera.CameraSubject = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid") end) end
	spec.lock = function() local t = spec.target if t and t.Character then workspace.CurrentCamera.CameraSubject = t.Character:FindFirstChildOfClass("Humanoid") or t.Character end end
	spec.retarget = function(p) pcall(spec.stop) spec.target = p pcall(spec.lock) end
	local function rq() return request or http_request or (syn and syn.request) or (http and http.request) end
	local env = {
		_nvL = nvL, _cs = cs, _mv = mv, _nvN = nvN, _isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled,
		createInstance = createInstance, findPlayers = findPlayers, getRootPart = getRootPart, players = Players,
		runService = game:GetService("RunService"), userInputService = UserInputService, tweenService = game:GetService("TweenService"),
		teleportService = game:GetService("TeleportService"), tween = tweenFn, screen = screen, spec = spec, mouse = (function() local ok, m = pcall(function() return lp:GetMouse() end) return ok and m or {} end)(),
		font = Enum.Font.GothamSemibold, C = { ACCENT = Color3.fromRGB(236, 236, 240), TEXT = Color3.fromRGB(240, 240, 244), PANEL = Color3.fromRGB(24, 24, 28) },
		cmdReg = {}, hiddenMap = {}, _orbs = {}, _nv_profileStore = { data = {}, defaults = {} }, _nv_env = {}, _nv_safety = {}, listPanel = {},
		_nvClear = function(t) if type(t) == "table" then table.clear(t) end end,
		_safeHttpGet = function(u) local ok, r = pcall(function() return game:HttpGet(u) end) if ok then return r end end,
		_safeLoadstring = function(src, name) local f, e = loadstring(src, name) return f, e end,
		_request = function(o) local f = rq() if f then return f(o) end error("no request") end,
		saveSettings = function() end, saveAutoExec = function() end, saveBinds = function() end,
		stopOrbit = function() end, startSpatialShield = function() end, stopSpatialShield = function() end,
		makeFloatingPanel = function() return nil end, makePanelTitleBar = function() return nil end,
	}
	local added = 0
	env.reg = function(name, desc, args, aliases, fn)
		if type(aliases) == "function" then fn, aliases = aliases, {} end
		name = tostring(name):lower()
		if U.deadCmds and U.deadCmds[name] then return end
		env.cmdReg[#env.cmdReg + 1] = { name = name, desc = desc, args = args, exec = fn, cat = "misc", aliases = aliases or {} }
		if CMDS[name] then return end
		local c = { name = name, usage = ";" .. name .. ((args and args ~= "") and (" " .. args) or ""), desc = tostring(desc or ""), nv = true,
			fn = function(parts) local a = { name } for _, v in ipairs(parts) do a[#a + 1] = v end return fn(a) end }
		CMDS[#CMDS + 1] = c
		CMDS[name] = c
		for _, al in ipairs(aliases or {}) do if not CMDS[al:lower()] and not (U.deadCmds and U.deadCmds[al:lower()]) then CMDS[al:lower()] = c end end
		added += 1
	end
	env.U = U
	do
		local G = _G
		local holds = setmetatable({}, { __index = function(_, k) if k == "user" then return state.noclip or nil end end })
		G._nvMove = setmetatable({ noclipHold = holds }, { __index = function(_, k)
			if k == "FLYING" then return mv.FLYING or state.fly end
			if k == "iyflyspeed" then return mv.iyflyspeed end
		end })
		G._nvMove.setNoclip = function(key, on)
			rawset(holds, key, on and true or nil)
			local any = on or next(holds) ~= nil
			U.setNoclip(any and true or false)
		end
		G._npcControl = G._npcControl or { enabled = false, moveCooldown = 0, jumpCooldown = 0, moveTimeout = 0 }
		G._nvHS2st = G._nvHS2st or { parts = {} }
		G._nv_setRepRoot = function(part, target) if type(sethiddenproperty) == "function" and part then pcall(sethiddenproperty, part, "PhysicsRepRootPart", target) end end
		G._nvMarkCmdToggle = function() end
		G._nv_execCmd = function(line) return U.runCmd(line) end
		G._nv_stealthParent = function(gui) pcall(function() gui.Parent = screen.Parent end) end
		G._nv_lazyFluent = function() end
		G._nv_setThumb = function(img, uid) pcall(function() img.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(uid) .. "&w=150&h=150" end) end
		env._nv_profileStore.save = env._nv_profileStore.save or function() end
		nvL.xnotify = function(t, m) nvL.notify(t, m) end
		nvL.execCmd = function(line) return U.runCmd(line) end
		nvL.getClientPingMs = function()
			local ok, v = pcall(function() return player:GetNetworkPing() end)
			return ok and math.floor(v * 1000) or 0
		end
		nvL._nv_autoexec = {}

		-- small black and white floating panels used by a few ported commands
		local host = Instance.new("ScreenGui")
		host.Name = "RVPanels"
		host.ResetOnSpawn = false
		host.DisplayOrder = 60
		pcall(function() host.Parent = screen.Parent end)
		env.panelHost = host
		local function box(class, props, parent)
			local o = Instance.new(class)
			for k, v in pairs(props) do o[k] = v end
			o.Parent = parent
			return o
		end
		local function round(o, r) box("UICorner", { CornerRadius = UDim.new(0, r) }, o) end
		env.makeFloatingPanel = function(w, h, sx, sy)
			local f = box("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(sx or 0.5, sy or 0.5), Size = UDim2.fromOffset(w or 300, h or 300), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Active = true, ClipsDescendants = true }, host)
			round(f, 12)
			box("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(34, 34, 38), Color3.fromRGB(8, 8, 10)) }, f)
			box("UIStroke", { Color = Color3.new(1, 1, 1), Transparency = 0.82, Thickness = 1 }, f)
			pcall(function()
				local cam = workspace.CurrentCamera
				local vp = cam and cam.ViewportSize
				if vp and vp.Y > 0 and (h or 300) > vp.Y - 60 then box("UIScale", { Scale = math.max(0.55, (vp.Y - 60) / h) }, f) end
			end)
			return f
		end
		env.makePanelTitleBar = function(pnl, title, onClose)
			local bar = box("Frame", { Name = "TitleBar", Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, Active = true }, pnl)
			box("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -46, 1, 0), Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Left, Text = tostring(title or "") }, bar)
			local x = box("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(22, 22), BackgroundColor3 = Color3.fromRGB(46, 46, 52), Text = "X", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = true }, bar)
			round(x, 11)
			x.MouseButton1Click:Connect(function() if onClose then pcall(onClose) else pnl.Visible = false end end)
			local drag, from, start
			bar.InputBegan:Connect(function(i)
				if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag, from, start = i, i.Position, pnl.Position end
			end)
			UserInputService.InputChanged:Connect(function(i)
				if drag and pnl.Parent and (i == drag or i.UserInputType == Enum.UserInputType.MouseMovement) then
					local d = i.Position - from
					pnl.Position = UDim2.new(start.X.Scale, start.X.Offset + d.X, start.Y.Scale, start.Y.Offset + d.Y)
				end
			end)
			UserInputService.InputEnded:Connect(function(i) if i == drag or i.UserInputType == Enum.UserInputType.MouseButton1 then drag = nil end end)
			return bar
		end
		env.listPanel = function(title, opt)
			opt = opt or {}
			local pnl = env.makeFloatingPanel(opt.w or 320, opt.maxH or 400, 0.5, 0.5)
			pnl.Visible = false
			env.makePanelTitleBar(pnl, string.upper(tostring(title)), function() pnl.Visible = false end)
			local sc = box("ScrollingFrame", { Position = UDim2.fromOffset(8, 34), Size = UDim2.new(1, -16, 1, -42), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, pnl)
			box("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, sc)
			local api = { frame = pnl }
			function api.hide() pnl.Visible = false end
			function api.show(rows, hint)
				for _, c in ipairs(sc:GetChildren()) do if not c:IsA("UIListLayout") then c:Destroy() end end
				for i, r in ipairs(rows or {}) do
					local row = box("Frame", { Size = UDim2.new(1, -4, 0, 44), BackgroundColor3 = Color3.fromRGB(28, 28, 32), BorderSizePixel = 0, LayoutOrder = i }, sc)
					round(row, 8)
					local btns = r.buttons or {}
					local bw = #btns * 60
					box("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -(bw + 20), 0, 17), Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = tostring(r.title or "") }, row)
					box("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 23), Size = UDim2.new(1, -(bw + 20), 0, 15), Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = Color3.fromRGB(170, 170, 178), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = tostring(r.sub or r.badge or "") }, row)
					for k, b in ipairs(btns) do
						local bt = box("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8 - (#btns - k) * 60, 0.5, 0), Size = UDim2.fromOffset(54, 26), BackgroundColor3 = Color3.fromRGB(236, 236, 240), Text = tostring(b.label or "Go"), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Color3.fromRGB(12, 12, 14) }, row)
						round(bt, 7)
						bt.MouseButton1Click:Connect(function() if b.run then pcall(b.run) end end)
					end
				end
				if #(rows or {}) == 0 then box("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, -4, 0, 40), Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Color3.fromRGB(170, 170, 178), TextWrapped = true, Text = hint or "Nothing here yet" }, sc) end
				pnl.Visible = true
			end
			return api
		end
	end
	U.nvEnv = env
	function U.nvCleanup()
		for _, nm in ipairs({ "unfly", "unnoclip", "unfling", "unesp", "unspectate", "unview", "unfreecam", "unorbit", "unfollow", "unannoy", "unlockws", "unfullbright", "unfakelag", "uninvisible", "unswim", "unwalkto", "unattach" }) do
			local c = CMDS[nm]
			if c then pcall(c.fn, { nm }) end
		end
		pcall(function() env.runService:UnbindFromRenderStep("rvFreecam") end)
		pcall(function() screen:Destroy() end)
		pcall(function() env.panelHost:Destroy() end)
	end
	task.spawn(function()
		task.wait(4)
		if not loadstring then return end
		for _, m in ipairs(NVSRC) do
			if not alive() then return end
			pcall(function()
				local f = loadstring(m[2], "=nv_" .. m[1])
				if f then f()(env) end
			end)
			task.wait(0.4)
		end
		U.nvCount = added
	end)
end

		-- ===================== COMMAND ENGINE+ : registry fitur, prefix custom, alias per akun, loop, jembatan Infinite Yield =====================
		do
			local function reg(name, c)
				name = tostring(name):lower()
				if CMDS[name] and CMDS[name] ~= c and not CMDS[name].auto then return false end
				if not CMDS[name] then CMDS[#CMDS + 1] = c end
				CMDS[name] = c
				return true
			end
			U.cmdReg = reg
			local function plain(t) return (tostring(t):gsub("<[^>]+>", ""):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")) end
			local function slug(t) return (tostring(t):lower():gsub("[^%w]+", "_"):gsub("^_+", ""):gsub("_+$", "")) end
			local function cmdBase(label)
				local b = tostring(label):match("^[^%(%[:%-]+") or tostring(label)
				b = b:lower():gsub("[^%w]+", "")
				if b == "" then b = slug(label):gsub("_", "") end
				return b:sub(1, 22)
			end
			local FEATS, FBY = {}, {}
			U.feats = FEATS
			local function labelOf(fr)
				for _, c in ipairs(fr:GetChildren()) do
					if c:IsA("TextLabel") and c.Text ~= "" and #c.Text < 90 and c.Text ~= "ON" and c.Text ~= "OFF" then return plain(c.Text) end
				end
			end
			local function press(b)
				local ok = pcall(function()
					if firesignal then firesignal(b.MouseButton1Click)
					else for _, c in ipairs(getconnections(b.MouseButton1Click)) do c:Fire() end end
				end)
				return ok
			end
			local skipPages = {}
			local function scan()
				for _, f in ipairs(FEATS) do f.seen = false end
				local roots = { { pageFx, "Effects" }, { pageSet, "Settings" }, { pageTools, "Tools" }, { pageCreator, "Creator" } }
				local n = 0
				for _, rt in ipairs(roots) do
					local root = rt[1]
					if root and root.Parent then
						for _, d in ipairs(root:GetDescendants()) do
							if d:IsA("TextButton") then
								local lb, getf
								if d.Text == "ON" or d.Text == "OFF" then
									local par = d.Parent
									lb = par and labelOf(par)
									getf = function() return d.Text == "ON" end
								elseif d.Text == "" then
									local track, knob
									for _, c in ipairs(d:GetChildren()) do
										if c:IsA("Frame") and c.AnchorPoint.X == 1 and c.Size.Y.Offset <= 24 and c.Size.X.Offset >= 28 and c.Size.X.Offset <= 52 then
											for _, k in ipairs(c:GetChildren()) do if k:IsA("Frame") then knob = k end end
											track = c
										end
									end
									if track and knob then
										lb = labelOf(d)
										getf = function() return knob.Position.X.Scale > 0 or knob.Position.X.Offset > 12 end
									end
								end
								if lb and #lb > 1 and not (skipPages[1] and d:IsDescendantOf(skipPages[1])) and not (skipPages[2] and d:IsDescendantOf(skipPages[2])) and not (skipPages[3] and d:IsDescendantOf(skipPages[3])) then
									local id = slug(lb)
									local f = FBY[id]
									if not f then
										f = { id = id, label = lb, tab = rt[2] }
										FBY[id] = f
										FEATS[#FEATS + 1] = f
									end
									f.btn, f.get, f.seen = d, getf, true
									n += 1
								end
							end
						end
					end
				end
				return n
			end
			U.featScan = scan
			local function setFeat(f, want)
				if not f.seen or not f.btn or not f.btn.Parent then return false, "not available right now (open its tab once)" end
				local cur = f.get()
				if want == nil then want = not cur end
				if cur ~= want then press(f.btn) end
				return true, want
			end
			U.featSet = setFeat
			local function featDefault(f)
				local b = cmdBase(f.label)
				return b
			end
			local function aliasOf(f) local a = state.cmdAlias and state.cmdAlias[f.id] return (type(a) == "string" and a ~= "") and a or nil end
			local function regFeat(f)
				local function fn(args)
					if not f.seen then scan() end
					local want = onoff(args[1])
					local ok, v = setFeat(f, want)
					if not ok then say2(f.label .. ": " .. tostring(v)) return end
					say2(f.label .. ": " .. (v and "ON" or "OFF"))
					pcall(syncAll)
				end
				local nm = featDefault(f)
				local ent = f.ent
				if not ent then
					ent = { name = nm, usage = ";" .. nm .. " [on/off]", desc = f.label, fn = fn, auto = true, feat = f }
					f.ent = ent
				end
				ent.fn = fn
				if reg(nm, ent) then f.cmd = nm end
				local al = aliasOf(f)
				if al then
					if f.aliasReg and f.aliasReg ~= al and CMDS[f.aliasReg] == ent then CMDS[f.aliasReg] = nil end
					f.aliasReg = al
					CMDS[al] = ent
					ent.usage = ";" .. al .. " [on/off]  (" .. nm .. ")"
				end
				-- hotkey / small UI use the existing ACTS system
				local aid = "F:" .. f.id
				if not ACT_BY[aid] then
					local a = { id = aid, label = f.label, get = function() return f.seen and f.btn and f.btn.Parent and f.get() or false end, set = function(v) setFeat(f, v) end }
					ACTS[#ACTS + 1] = a
					ACT_BY[aid] = a
				end
			end
			local function refreshFeats()
				scan()
				for _, f in ipairs(FEATS) do pcall(regFeat, f) end
			end
			U.featRefresh = refreshFeats
			function U.cmdAliasSet(id, name)
				local f = FBY[id]
				if not f then return false end
				name = tostring(name or ""):lower():gsub("[^%w_]", ""):sub(1, 24)
				if type(state.cmdAlias) ~= "table" then state.cmdAlias = {} end
				if name == "" then
					if f.aliasReg and CMDS[f.aliasReg] == f.ent then CMDS[f.aliasReg] = nil end
					state.cmdAlias[id], f.aliasReg = nil, nil
					if f.ent then f.ent.usage = ";" .. (f.cmd or "?") .. " [on/off]" end
				else
					if CMDS[name] and CMDS[name] ~= f.ent then return false, "already used by another command" end
					state.cmdAlias[id] = name
					regFeat(f)
				end
				saveSoon()
				return true
			end
			task.delay(2.5, function() if alive() then refreshFeats() end end)
			task.delay(9, function() if alive() then refreshFeats() end end)

			-- ---------- command tambahan: prefix, loop, preset, iy ----------
			local LOOPS = {}
			local function stopLoop(k)
				local l = LOOPS[k]
				if l then l.stop = true LOOPS[k] = nil end
			end
			addCmd("loop", ";loop [seconds] <command> [arg]", "ulangi command terus (stop: ;unloop)", function(args)
				local iv = tonumber(args[1])
				if iv then table.remove(args, 1) else iv = 1 end
				iv = math.clamp(iv, 0.05, 3600)
				local name = args[1]
				if not name then say2("Usage: ;loop 1 fly 80") return end
				local line = table.concat(args, " ")
				local key = line:lower()
				stopLoop(key)
				local l = { stop = false }
				LOOPS[key] = l
				task.spawn(function()
					while alive() and not l.stop do
						pcall(U.runCmd, line, true)
						task.wait(iv)
					end
				end)
				say2("Loop ON: " .. line .. " (" .. iv .. "s)")
			end)
			addCmd("unloop", ";unloop [command|all]", "stop loop", function(args)
				local q = table.concat(args, " "):lower()
				if q == "" or q == "all" then for k in pairs(LOOPS) do stopLoop(k) end say2("All loops stopped") return end
				local n = 0
				for k in pairs(LOOPS) do if k == q or k:find(q, 1, true) then stopLoop(k) n += 1 end end
				say2(n > 0 and ("Loop stopped: " .. q) or "No such loop")
			end)
			addCmd("loops", ";loops", "list active loops", function()
				local t = {}
				for k in pairs(LOOPS) do t[#t + 1] = k end
				say2(#t > 0 and ("Loops: " .. table.concat(t, ", ")) or "No active loops")
			end)
			addCmd("prefix", ";prefix <character>", "change command prefix (e.g. ; / ! . -)", function(args)
				local p = tostring(args[1] or "")
				p = p:gsub("[%w%s]", "")
				if p == "" then say2("Prefix now: " .. tostring(state.cmdPrefix) .. "  (usage: ;prefix !/;)") return end
				state.cmdPrefix = p:sub(1, 6)
				saveSoon()
				if U.cmdPrefixChanged then U.cmdPrefixChanged() end
				say2("Prefix: " .. state.cmdPrefix)
			end)
			addCmd("alias", ";alias <feature> <name>", "make a feature your own command", function(args)
				local q, nm = tostring(args[1] or ""):lower(), args[2]
				if q == "" or not nm then say2("Usage: ;alias invisible inv") return end
				scan()
				for _, f in ipairs(FEATS) do
					if f.id == q or f.cmd == q or f.id:find(q, 1, true) then
						local ok, e2 = U.cmdAliasSet(f.id, nm)
						say2(ok and (f.label .. " = ;" .. nm) or ("Failed: " .. tostring(e2)))
						return
					end
				end
				say2("Feature not found: " .. q)
			end)
			if U.cmdPackB then pcall(U.cmdPackB, addCmd, toggleCmd, say2) end
			if U.cmdPackC then pcall(U.cmdPackC, addCmd, toggleCmd, say2) end
			if U.cmdPackD then pcall(U.cmdPackD, addCmd, toggleCmd, say2) end
			addCmd("features", ";features [search]", "search for a feature that can become a command", function(args)
				scan()
				local q = table.concat(args, " "):lower()
				local t = {}
				for _, f in ipairs(FEATS) do
					if f.seen and (q == "" or f.label:lower():find(q, 1, true)) then t[#t + 1] = (f.cmd or f.id) end
					if #t >= 14 then break end
				end
				say2(#t > 0 and ("Fitur: " .. table.concat(t, ", ")) or "None")
			end, { "feat" })

			-- ---------- jembatan Infinite Yield ----------
			local IY = { reg = {} }
			local function iyG(k)
				local g = getgenv and getgenv() or {}
				return g[k] or rawget(_G, k)
			end
			local function iyReady() return iyG("IY_LOADED") and type(iyG("execCmd")) == "function" and type(iyG("addcmd")) == "function" end
			-- every IY command (names from IY 6.5, MIT, EdgeIY/infiniteyield); loaded only when first used
			local IY_SRC = "https://raw.githubusercontent.com/EdgeIY/infiniteyield/cfa1a893920f7d55b920a21c33a87a823de996f7/source"
			U.IYMAP, U.IYLIST = {}, {}
			for line in ([==[
addalias||[cmd] [alias]|Adds an alias to a command
removealias||[alias]|Removes a custom alias
clraliases|||Removes all custom aliases
discord|support,help||Invite to the Infinite Yield Discord server.
keepiy|||Auto execute IY when you teleport through servers
unkeepiy|||Disables keepiy
togglekeepiy|||Toggles keepiy
serverinfo|info,sinfo||Gives you info about the server
jobid|copyjobid||Copies the games JobId to your clipboard
notifyjobid|||Notifies you the games JobId
joinjobid|jjid,jid|[jobid]|Joins a server using its JobId
breakloops|break||Stops any cmd loops (;100^1^cmd)
gametp|gameteleport|[place ID]|Joins a game by ID
rejoin|rj||Makes you rejoin the game
inviteprompt||[player]|Prompts the user of your choice that they had invited you. Requires a rejoin to function.
autorejoin|autorj||Automatically rejoins the server if you get kicked/disconnected
serverhop|shop||Teleports you to a different server
exit|shutdown,leave||Exits the game
noclip|||Go through objects
unnoclip|clip||Disables noclip
togglenoclip|||Toggles noclip
fly||[speed]|Makes you fly
flyspeed|flysp|[num]|Set fly speed (default is 20)
unfly|nofly,novfly,unvehiclefly,novehiclefly,unvfly||Disables fly
vfly|vehiclefly|[speed]|Makes you fly in a vehicle
togglevfly|||Infinite Yield command
vflyspeed|vflysp,vehicleflyspeed,vehicleflysp|[num]|Set vehicle fly speed
qefly|flyqe|[true|Enables or disables the Q and E hotkeys for fly
togglefly|||Toggles fly
cframefly|cfly||Makes you fly, bypassing some anti cheats (works on mobile)
uncframefly|uncfly||Disables cfly
cframeflyspeed|cflyspeed||Sets cfly speed
float|platform||Spawns a platform beneath you causing you to float
unfloat|nofloat,unplatform,noplatform||Removes the platform
togglefloat|||Toggles float
swim|||Allows you to swim in the air
unswim|noswim||Stops you from swimming everywhere
toggleswim|||Toggles swimming
setwaypoint|swp,setwp,spos,saveposition,savepos||Sets a waypoint at your position
waypointpos|wpp,setwaypointposition,setpos,setwaypointpos||Sets a waypoint with specified coordinates
waypoints|positions||Shows a list of currently active waypoints
showwaypoints|showwp,showwps||Shows all currently set waypoints
hidewaypoints|hidewp,hidewps||Hides shown waypoints
waypoint|wp,lpos,loadposition,loadpos||Teleports player to a waypoint
tweenspeed|tspeed||Sets how fast all tween commands go (default is 1)
tweenwaypoint|twp||Tweens player to a waypoint
walktowaypoint|wtwp||Walks player to a waypoint
pathfindwalktowaypoint|pathfindwalktowp,pfwtwp||Walk to a waypoint using pathfinding
deletewaypoint|dwp,dpos,deleteposition,deletepos||Deletes a waypoint
clearwaypoints|cwp,clearpositions,cpos,clearpos||Clears all waypoints
cleargamewaypoints|cgamewp||Clears all waypoints for the game you are in
enable||[inventory|Toggles visibility of CoreGui items
disable||[inventory|Toggles visibility of CoreGui items
showguis|||Shows any invisible GUIs
unshowguis|||Undoes showguis
hideguis|||Hides any GUIs in PlayerGui
unhideguis|||Undoes hideguis
guidelete|||Enables backspace to delete GUI
unguidelete|noguidelete||Disables guidelete
hideiy|||Hides the main IY GUI
showiy|unhideiy||Shows IY again
rec|record||Starts Roblox recorder
screenshot|scrnshot||Takes a screenshot
togglefs|togglefullscreen||Toggles fullscreen
inspect|examine||Opens InspectMenu for a certain player
savegame|saveplace||Saves the game you are in to a file
savelogs|saveclogs,saveconsolelogs||Saves all logs/text in console
clearerror|clearerrors||Clears the annoying box and blur when a game kicks you
antigameplaypaused|||Clears the annoying box shown when a game is loading assets due to network lag
unantigameplaypaused|||Disables antigameplaypaused
clientantikick|antikick||Prevents LocalScripts from kicking you
clientantiteleport|antiteleport||Prevents LocalScripts from teleporting you
allowrejoin|allowrj||Toggles if antiteleport allows you to rejoin or not
cancelteleport|canceltp||Cancels teleports in progress
volume|vol||Adjusts your game volume on a scale of 0 to 10
antilag|boostfps,lowgraphics||Lowers game quality in an attempt to boost FPS
unantilag|unboostfps,unlowgraphics,highgraphics||(Partially) disables antilag
setfpscap|fpscap,maxfps||Sets FPS cap
removefpscap|unfpscap||Sets FPS cap to 1000
notify||[text]|Sends you a notification with the provided text
lastcommand|lastcmd||Executes the previous command used
esp|||View all players and their status
espteam|||ESP but teammates are green and enemies are red
noesp|unesp,unespteam||Removes ESP
esptransparency||[number]|Changes the transparency of ESP related commands
partesp||[part name]|Highlights a part
unpartesp|nopartesp||Removes partesp
chams|||ESP but without text in the way
nochams|unchams||Removes chams
locate||[player]|View a single player and their status
nolocate|unlocate|[player]|Removes locate
view|spectate||View a player
viewpart|viewp||View a part
unview|unspectate||Stops viewing player/part
freecam|fcam,fc||Allows you to freely move camera around the game
freecampos|fcpos,fcp,freecamposition,fcposition||Moves / opens freecam in a certain position
freecamwaypoint|fcwp||Moves / opens freecam to a waypoint
freecamgoto|fcgoto,freecamtp,fctp||Moves / opens freecam to a player
unfreecam|nofreecam,unfc,nofc||Disables freecam
freecamspeed|fcspeed||Adjusts freecam speed (default is 1)
notifyfreecamposition|notifyfcpos||Notifies you your freecam coordinates
copyfreecamposition|copyfcpos||Copies your freecam coordinates to your clipboard
gotocamera|gotocam,tocam||Teleports you to the location of your camera
tweengotocamera|tweengotocam,tgotocam,ttocam||Tweens you to the location of your camera
fov||[num]|Adjusts field of view (default is 70)
lookat||[player]|Moves your camera view to a player
fixcam|restorecam||Fixes camera
enableshiftlock|enablesl,shiftlock||Enables the shift lock option
firstp|||Forces camera to go into first person
thirdp|||Allows camera to go into third person
noclipcam|nccam||Allows camera to go through objects like walls
maxzoom||[num]|Sets maximum camera zoom
minzoom||[num]|Sets minimum camera zoom
camdistance||[num]|Changes camera distance from your player
unlockws|unlockworkspace||Unlocks the whole workspace
lockws|lockworkspace||Locks the whole workspace
delete|remove|[instance name] (CLIENT)|Removes any part with a certain name from the workspace (DOES NOT REPLICATE)
deleteclass|removeclass,deleteclassname,removeclassname,dc||Removes any part with a certain classname from the workspace (DOES NOT REPLICATE)
chardelete|charremove,cd||Removes any part with a certain name from your character
chardeleteclass|charremoveclass,chardeleteclassname,charremoveclassname,cdc||Removes any part with a certain classname from your character
deletevelocity|dv,removevelocity,removeforces||Removes any velocity / force instances in your character
deleteinvisparts|deleteinvisibleparts,dip||Deletes invisible parts
invisibleparts|invisparts||Shows invisible parts
uninvisibleparts|uninvisparts||Makes parts affected by invisparts return to normal
btools||(CLIENT)|Gives you building tools (DOES NOT REPLICATE)
f3x|fex|(CLIENT)|Gives you F3X building tools (DOES NOT REPLICATE)
partpath|partname||Allows you to click a part to see its path & name
antiafk|antiidle||Prevents the game from kicking you for being idle/AFK
datalimit||[num]|Sets outgoing KBPS limit
replicationlag|backtrack||Sets IncomingReplicationLag
noprompts|nopurchaseprompts||Prevents the game from showing you purchase/premium prompts
showprompts|showpurchaseprompts||Allows the game to show purchase/premium prompts again
promptr6|||Prompts the game to switch your rig type to R6
promptr15|||Prompts the game to switch your rig type to R15
wallwalk|walkonwalls||Walk on walls
age||[player]|Tells you the age of a player
chatage||[player]|Chats the age of a player
joindate|jd||Tells you the date the player joined Roblox
chatjoindate|cjd||Chats the date the player joined Roblox
copyname|copyuser||Copies a players full username to your clipboard
userid|id||Notifies a players user ID
copyplaceid|placeid||Copies the current place id to your clipboard
copygameid|gameid||Copies the current game id to your clipboard
copyid|copyuserid|[player]|Copies a players user ID to your clipboard
creatorid|creator||Notifies you the creators UserId
copycreatorid|copycreator||Copies the creators UserId to your clipboard
setcreatorid|setcreator||Sets your UserId to the creators UserId
appearanceid|aid||Notifies a players appearance ID
copyappearanceid|caid||Copies a players appearance ID to your clipboard
agecheck||[player]|Check if a player did age verification
norender|||Disables 3D Rendering to decrease the amount of CPU the client uses
render|||Enables 3D Rendering
2022materials|use2022materials||Enables 2022 material textures
un2022materials|unuse2022materials||Disables 2022 material textures
goto|to|[player] [request stream]|Go to a player
tweengoto|tgoto,tto,tweento||Tween to a player (bypasses some anti cheats)
vehiclegoto|vgoto,vtp,vehicletp||Go to a player while in a vehicle
pulsetp|ptp||Teleports you to a player for a specified amount of time
vehiclenoclip|vnoclip||Turns off vehicle collision
vehicleclip|vclip,unvnoclip,unvehiclenoclip||Enables vehicle collision
togglevnoclip|||Infinite Yield command
clientbring|cbring||Bring a player
loopbring||[player] [distance] [delay] (CLIENT)|Loop brings a player to you (useful for killing)
unloopbring|noloopbring|[player]|Undoes loopbring
walkto|follow||Follow a player
pathfindwalkto|pathfindfollow||Follow a player using pathfinding
unwalkto|nowalkto,unfollow,nofollow||Stops following a player
orbit||[player] [speed] [distance]|Makes your character orbit around a player with an optional speed and an optional distance
unorbit|||Disables orbit
freeze|fr||Freezes a player
thaw|unfreeze,unfr||Unfreezes a player
anchor|||Anchors your characters RootPart
unanchor|||Unanchors your characters RootPart
loopoof|||Loops everyones character sounds (everyone can hear)
unloopoof|||Stops the oof chaos
muteboombox|mutebb||Mutes someones boombox
unmuteboombox|unmutebb||Unmutes someones boombox
killsounds|destroysounds,nosounds||Destroys all sounds
loopkillsounds|lksounds||Destroys all sounds and future sounds
unloopkillsounds|unlksounds||Disables loopkillsounds
stopsounds|||Stops all sounds
pausesounds|||Pauses all sounds
playsounds|||Plays all sounds
reset|||Toggles visibility of CoreGui items
freezeanims|||Freezes your animations / pauses your animations - Does not work on default animations
unfreezeanims|||Unfreezes your animations / plays your animations
respawn|||Respawns you
refresh|re||Respawns and brings you back to the same position
god|||Makes your character difficult to kill in most games
invisible|invis||Makes you invisible to other players
visible|vis,uninvisible||Makes you visible to other players
toggleinvis|||Infinite Yield command
toolinvisible|toolinvis,tinvis||Makes you invisible to other players and able to use tools
strengthen||[num]|Makes your character more dense via CustomPhysicalProperties
weaken||[num]|Makes your character less dense via CustomPhysicalProperties
unweaken|unstrengthen||Sets your characters CustomPhysicalProperties to default
breakvelocity|||Sets your characters velocity to 0
jpower|jumppower,jp||Change a players jump height (default is 50)
maxslopeangle|msa||Adjusts MaxSlopeAngle
gravity|grav||Change your gravity
hipheight|hheight||Adjusts hip height
dance|||Makes you  d a n c e
undance|nodance||Stops dance animations
defemote||[emote]|Plays default emote
nolimbs|rlimbs||Removes your limbs
noarms|rarms||Removes your arms
nolegs|rlegs||Removes your legs
nohead|headless||Hides your head
rehead|unheadless||Shows your head
sit|||Makes your character sit
lay|laydown||Makes your character lay down
climb|clamber||Climb on nothing
unclimb|unclamber||Stop climbing
sitwalk|||Makes your character sit while still being able to walk
unsitwalk|||Disables sitwalk
nosit|||Prevents your character from sitting
unnosit|||Disables nosit
jump|||Makes your character jump
infjump|infinitejump||Allows you to climb into the air by repeatedly pressing jump
uninfjump|uninfinitejump,noinfjump,noinfinitejump||Disables infinitejump
flyjump|||Infinite jump that continuously flies upward just by holding the jump button
unflyjump|noflyjump||Disables flyjump
autojump|ajump||Automatically jumps when you run into an object
unautojump|noautojump,noajump,unajump||Disables autojump
edgejump|ejump||Automatically jumps when you get to the edge of an object
unedgejump|noedgejump,noejump,unejump||Disables edgejump
bunnyhop|bhop||Causes you to keep jumping even without holding jump
unbunnyhop|unbhop||Disables bunnyhop
team||[team name] (CLIENT)|Changes your team. Sometimes fools LocalScripts.
nobgui|unbgui,nobillboardgui,unbillboardgui,noname,rohg||Removes billboard and surface GUIs from your players (i.e. name GUIs at cafes)
loopnobgui|loopunbgui,loopnobillboardgui,loopunbillboardgui,loopnoname,looprohg||Loop removes billboard and surface GUIs from your players (i.e. name GUIs at cafes)
unloopnobgui|unloopunbgui,unloopnobillboardgui,unloopunbillboardgui,unloopnoname,unlooprohg||Disables loopnobgui
spasm|||Makes you  c r a z y
unspasm|nospasm||Stops spasm
headthrow|||Simply makes you throw your head
hug|||Makes you hug
unhug|||Stops hugging
animation|anim||Makes your character perform an animation (must be an animation on the marketplace or by R
emote|em||Makes your character perform an emote (must be on the marketplace or by Roblox/StickMaster
noanim|||Disables your animations
reanim|||Restores your animations
animspeed||[num]|Changes the speed of your current animation
copyanimation|copyanim,copyemote||Copies someone elses animation
copyanimationid|copyanimid,copyemoteid||Copies your AnimationId or someone elses to your clipboard
stopanimations|stopanims,stopanim||Stops running animations
refreshanimations|refreshanimation,refreshanims,refreshanim||Refreshes animations
allowcustomanim|allowcustomanimations||Lets you use custom animation packs instead
unallowcustomanim|unallowcustomanimations||Doesnt let you use custom animation packs instead
loopanimation|loopanim||Loops your current animation
tpposition|tppos||Teleports you to certain coordinates
tweentpposition|ttppos||Tween to coordinates (bypasses some anti cheats)
offset||[X Y Z]|Offsets you by certain coordinates
tweenoffset|toffset||Tween offset (bypasses some anti cheats)
clickteleport|||Go to Settings > Keybinds > Add for click teleport
mouseteleport|mousetp||Teleports your character to your mouse. This is recommended as a keybind
tptool|teleporttool||Gives you a teleport tool
tweentptool|tweenteleporttool,ttptool,twtptool||Gives you a tween teleport tool
thru||[num] [mode]|Teleports you [num] studs ahead of where your character is facing
clickdelete|||Go to Settings > Keybinds > Add for click delete
getposition|getpos,notifypos,notifyposition|[player]|Notifies you the coordinates of a character
copyposition|copypos||Copies the coordinates of a character to your clipboard
walktopos|walktoposition|[X Y Z]|Makes you walk to a coordinate
speed|ws,walkspeed||Change your walkspeed (default is 16)
spoofspeed|spoofws,spoofwalkspeed||Spoofs your WalkSpeed on the Client
loopspeed|loopws||Loops your walkspeed
unloopspeed|unloopws||Turns off loopspeed
spoofjumppower|spoofjp||Spoofs your JumpPower on the Client
loopjumppower|loopjp,loopjpower||Loops your jump height
unloopjumppower|unloopjp,unloopjpower||Turns off loopjumppower
tools|gears||Copies tools from ReplicatedStorage and Lighting
notools|rtools,clrtools,removetools,deletetools,dtools||Removes tools from character and backpack
deleteselectedtool|dst||Removes any currently selected tools
console|||Opens the Roblox console
oldconsole|||Loads an old-themed Roblox console
explorer|dex||Opens Dex++ by Chillz
moondex|mdex||Opens Dex by Moon
remotespy|rspy,cobalt,cspy||Opens Cobalt to intercept incoming and outgoing network traffic
simplespy|sspy||Opens Simple Spy V3 to intercept remote calls from the client to the server
audiologger|alogger||Opens Edges audio logger
animationlogger|animlogger||Opens luarsky animation logger
loopgoto||[player] [distance] [delay]|Loop teleport to a player
unloopgoto|noloopgoto||Stops teleporting you to a player
headsit||[player]|Sit on a players head
chat|say||Toggles visibility of CoreGui items
parrot|||Copy and chat what anyone says
unparrot|||Undoes parrot
vsay||[text] (CLIENT)|Say anything uncensored
spam||[text]|Makes you spam the chat
nospam|unspam||Turns off spam
whisper|pm||Makes you whisper a string to someone (possible mute bypass)
pmspam||[player] [text]|Makes you spam a players whispers
nopmspam|unpmspam|[player]|Turns off pm spam
spamspeed||[num]|How quickly you spam (default is 1)
bubblechat||(CLIENT)|Enables bubble chat for your client
unbubblechat|nobubblechat||Disables the bubblechat command
chatwindow|||Enables the chat window for your client
unchatwindow|nochatwindow||Disables the chat window for your client
darkchat|||Makes the chat window dark for your client
blockhead|||Turns your head into a block
blockhats|||Turns your hats into blocks
blocktool|||Turns the currently selected tool into a block
creeper|||Makes you look like a creeper
bang|rape|[player] [speed]|owo
unbang|unrape||uwu
carpet||[player]|Be someones carpet
uncarpet|nocarpet||Undoes carpet
friend||[player]|Sends a friend request to certain players
unfriend||[player]|Unfriends certain players
bringpart||[part name] (CLIENT)|Moves a part or multiple parts to your character
bringpartclass|bpc||Moves a part or multiple parts to your character based on classname
gotopart|topart|[part name]|Moves your character to a part or multiple parts
tweengotopart|tgotopart,ttopart||Tweens your character to a part or multiple parts
gotopartclass|gpc||Moves your character to a part or multiple parts based on classname
tweengotopartclass|tgpc||Tweens your character to a part or multiple parts based on classname
gotomodel|tomodel|[part name]|Moves your character to a model or multiple models
tweengotomodel|tgotomodel,ttomodel||Tweens your character to a model or multiple models
gotopartdelay|||Adjusts how quickly you teleport to each part (default is 0.1)
noclickdetectorlimits|nocdlimits,removecdlimits||Sets all click detectors MaxActivationDistance to math.huge
fireclickdetectors|firecd,firecds||Uses all click detectors in a game or uses the optional name
noproximitypromptlimits|nopplimits,removepplimits||Sets all proximity prompts MaxActivationDistance to math.huge
fireproximityprompts|firepp||Uses all proximity prompts in a game or uses the optional name
instantproximityprompts|instantpp||Disable the cooldown for proximity prompts
uninstantproximityprompts|uninstantpp||Undo the cooldown removal
disableproximityprompts|disablepp||Disables all proximity prompts
enableproximityprompts|enablepp||Undoes disableproximityprompts
notifyping|ping||Notify yourself your ping
grabtools|||Automatically get tools that are dropped
nograbtools|ungrabtools||Disables grabtools
removespecifictool||[name]|Automatically remove a specific tool from your inventory
unremovespecifictool||[name]|Stops removing a specific tool from your inventory
clearremovespecifictool|||Stop removing all specific tools from your inventory
viewbackpack|viewbp,checktools,viewtools,toolview,seetools||View the tools in a players backpack
light||[radius] [brightness] (CLIENT)|Gives your player dynamic light
unlight|nolight|[all] (CLIENT)|Removes dynamic lights from your character. If true, removes all PointLights
deletelighting|dlighting,removelighting||Deletes Lighting properties
copytools||[player] (CLIENT)|Copies a players tools
naked||(CLIENT)|Removes your clothing
noface|removeface||Removes your face
spawnpoint|spawn||Sets a position where you will spawn
nospawnpoint|nospawn,removespawnpoint||Removes your custom spawn point
flashback|diedtp||Teleports you to where you last died
hatspin|spinhats||Spins your characters accessories
unhatspin|unspinhats||Undoes spinhats
clearhats|cleanhats||Clears hats in the workspace
split|||Splits your character in half
nilchar|||Sets your characters parent to nil
unnilchar|nonilchar||Sets your characters parent to workspace
noroot|removeroot,rroot||Removes your characters HumanoidRootPart
replaceroot|replacerootpart||Replaces your characters HumanoidRootPart
clearcharappearance|clearchar,clrchar||Removes all accessory, shirt, pants, charactermesh, and bodycolors
equiptools|||Equips every tool in your inventory at once
unequiptools|||Unequips every tool you are currently holding at once
dupetools|clonetools||Duplicates your inventory tools a set amount of times
touchinterests|touchinterest,firetouchinterests,firetouchinterest|[name]|Uses all touchinterests in a game or uses the optional name
fullbright|fb,fullbrightness||Makes the map brighter / more visible
loopfullbright|loopfb||Makes the map brighter / more visible but looped
unloopfullbright|unloopfb,unfb,unfullbright,unfullbrightness||Unloops and undoes fullbright
ambient||[num] [num] [num] (CLIENT)|Changes ambient
unambient||(CLIENT)|Undoes ambient
day||(CLIENT)|Changes the time to day for the client
night||(CLIENT)|Changes the time to night for the client
time||[num] (CLIENT)|Sets the time of day to (num) for the client
nofog||(CLIENT)|Removes fog
brightness||[num] (CLIENT)|Changes the brightness lighting property
dncycle|daynightcycle|[step] [delay] (CLIENT)|Starts day and night cycle
undncycle|stopdncycle|(CLIENT)|Stops day and night cycle
globalshadows|gshadows||Enables global shadows
unglobalshadows|ungshadows||Disables global shadows
restorelighting|rlighting||Restores Lighting properties
stun|platformstand||Enables PlatformStand
unstun|nostun,unplatformstand,noplatformstand||Disables PlatformStand
norotate|noautorotate||Disables AutoRotate
unnorotate|autorotate||Enables AutoRotate
enablestate||[StateType]|Enables a humanoid state type
disablestate||[StateType]|Disables a humanoid state type
drophats|drophat||Drops your hats
deletehats|nohats,rhats||Deletes your hats
droptools|droptool||Drops your tools
droppabletools|||Makes your tools droppable
reach||[num]|Increases the hitbox of your held tool
boxreach||[num]|Increases the hitbox of your held tool in a box shape
unreach|noreach,unboxreach||Turns off reach
grippos||[X Y Z]|Changes your current tools grip position
usetools||[amount] [delay]|Activates all tools in your backpack at the same time
logs|||Opens the logs GUI
chatlogs|clogs||Log what people say or whisper
joinlogs|jlogs||Log when people join
chatlogswebhook|logswebhook||Set a Discord webhook for chatlogs to go to (provide no URL to disable this)
fling|||Flings anyone you touch
unfling|nofling||Disables the fling command
togglefling|||Infinite Yield command
flyfling||[speed]|Basically the invisfling command but not invisible
unflyfling|||Disables the flyfling command
toggleflyfling|||Infinite Yield command
walkfling|||Basically fling but no spinning
unwalkfling|nowalkfling||Disables walkfling
togglewalkfling|||Infinite Yield command
invisfling|||Enables invisible fling (the invis part is patched, try using the god command before using
clickfor|||Click a player to run (click type) (player)
unclickfor|||Disables clickfor
clicktype||[type]|Sets click type
antifling|||Disables player collisions to prevent you from being flung
unantifling|||Disables antifling
toggleantifling|||Infinite Yield command
handlekill|hkill||Kills a player using tool damage (YOU NEED A TOOL)
teleportwalk|tpwalk|[num]|Teleports you to your move direction
unteleportwalk|untpwalk||Undoes tpwalk / teleportwalk
infpathtools|||Makes your tools go in a infinity path
uninfpathtools|||Stops infpathtools command
spin||[speed]|Spins your character
unspin|||Disables spin
xray|||Makes all parts in workspace transparent
unxray|noxray||Restores transparency to all parts in workspace
togglexray|||Toggles xray
loopxray|||Makes all parts in workspace transparent but looped
unloopxray|||Unloops xray
walltp|||Teleports you above/over any wall you run into
unwalltp|nowalltp||Disables walltp
autoclick||[click delay] [release delay]|Automatically clicks your mouse with a set delay
unautoclick|noautoclick||Turns off autoclick
mousesensitivity|ms||Sets your mouse sensitivity (affects first person and right click drag) (default is 1)
hovername|||Shows a players username when your mouse is hovered over them
unhovername|nohovername||Turns off hovername
headsize||[player] [size]|Expands the head size for players Head (default is 1)
hitbox||[player] [size] [transparency]|Expands the hitbox for players HumanoidRootPart (default is 1)
hitboxes|||Shows all rendered bounding boxes
unhitboxes|||Stops showing all rendered bounding boxes
stareat|stare||Stare / look at a player
unstareat|unstare,nostare,nostareat||Disables stareat
rolewatch||[group id] [role name]|Notify if someone from a watched group joins the server
rolewatchstop|||Disable Rolewatch
rolewatchleave|unrolewatch||Toggle if you should leave the game if someone from a watched group joins the server
staffwatch|||Notify if a staff member of the game joins the server
unstaffwatch|||Disable Staffwatch
findfriendgroups|||Notifies you if any players are friends with each other
removeterrain|rterrain,noterrain||Removes all terrain
clearnilinstances|nonilinstances,cni||Removes nil instances
destroyheight|dh||Sets FallenPartsDestroyHeight
antivoid|||Prevents you from falling into the void by launching you upwards
unantivoid|noantivoid||Disables antivoid
fakeout|||Tp to the void and then back (useful to kill people attached to you)
trip||[num] [volatile]|Makes your character fall over (higher num = more velocity/force)
removeads|adblock||Automatically removes ad billboards
scare|spook||Teleports in front of a player for half a second
alignmentkeys|||Enables the left and right alignment keys (comma and period)
unalignmentkeys|noalignmentkeys||Disables the alignment keys
ctrllock|||Binds Shiftlock to LeftControl
unctrllock|||Re-binds Shiftlock to LeftShift
listento||[player]|Listens to the area around a player. Can also eavesdrop with voice chat
unlistento|||Disables listento
jerk|||Makes you jork it
guiscale||[number]|Changes the size of the GUI. [number] accepts decimals and whole numbers. Min is 0.4 and M
muteallvoices|muteallvcs||Mutes voice chat for all players
unmuteallvoices|unmuteallvcs||Unmutes voice chat for all players
mutevc||[player]|Mutes the voice chat of a player
unmutevc||[player]|Unmutes the voice chat of a player
phonebook|call||Prompts the Roblox phonebook UI to let you call your friends. Needs voice chat enabled
freezeunanchored|freezeua||Freezes unanchored parts
thawunanchored|thawua,unfreezeunanchored,unfreezeua||Unfreezes unanchored parts
tpunanchored|tpua||Teleports unanchored parts to a player
autokeypress|keypress|[key] [down delay] [up delay]|Automatically presses a key with a set delay
unautokeypress|noautokeypress,unkeypress,nokeypress||Stops autokeypress
addplugin|plugin||Add a plugin via command
removeplugin|deleteplugin||Remove a plugin via command
reloadplugin||[name]|Reloads a plugin
addallplugins|loadallplugins||Adds all available plugins from the workspace folder
removecmd|deletecmd||Removes a command until the script is reloaded
debug|||Infinite Yield command
]==]):gmatch("[^\n]+") do
				local n, al, args, desc = line:match("^([^|]*)|([^|]*)|([^|]*)|(.*)$")
				if n then
					local c = { name = n, usage = ";" .. n .. (args ~= "" and (" " .. args) or ""), desc = "IY: " .. desc, iy = true }
					U.IYLIST[#U.IYLIST + 1] = c
					U.IYMAP[n] = c
					for a in al:gmatch("[^,]+") do U.IYMAP[a] = U.IYMAP[a] or c end
				end
			end
			local iyQueue, iyLoading = {}, false
			function U.iyLoad(cb)
				if iyReady() then if cb then cb() end return end
				if cb then iyQueue[#iyQueue + 1] = cb end
				if iyLoading then return end
				iyLoading = true
				say2("Loading Infinite Yield...")
				task.spawn(function()
					local ok, err = pcall(function()
						local src = game:HttpGet(IY_SRC)
						local g = getgenv()
						g.__rvIYQuiet = true
						-- RV reads the chat itself: stop IY from running the same line a second time
						src = src:gsub("function do_exec%(str, plr%)", "%0\n\tif getgenv().__rvIYQuiet then return end", 1)
						src = src:gsub("IYMouse%.KeyDown:Connect%(function%(Key%)", "%0\n\tif getgenv().__rvIYQuiet then return end", 1)
						src = src .. "\npcall(function() local g = getgenv() g.execCmd, g.addcmd, g.addcmdtext = execCmd, addcmd, addcmdtext end)\n"
						local f, e = loadstring(src)
						if not f then error(e) end
						f()
					end)
					local t0 = os.clock()
					while ok and not iyReady() and os.clock() - t0 < 25 do task.wait(0.3) end
					iyLoading = false
					if iyReady() then
						pcall(iyG("execCmd"), "hideiy nonotify", player)
						pcall(U.iyExpose)
						say2("Infinite Yield ready")
						for _, fn in ipairs(iyQueue) do pcall(fn) task.wait(0.1) end
					else
						say2("Infinite Yield failed: " .. tostring(err or "timeout"):sub(1, 60))
					end
					table.clear(iyQueue)
				end)
			end
			function U.iyRun(name, parts)
				local known = U.IYMAP[name]
				if not (known or iyReady()) then return false end
				local line = name .. ((#parts > 0) and (" " .. table.concat(parts, " ")) or "")
				U.iyLoad(function() iyG("execCmd")(line, player) end)
				return true
			end
			local function iyExpose()
				if not iyReady() then return end
				local add, addtxt = iyG("addcmd"), iyG("addcmdtext")
				local n = 0
				for _, c in ipairs(CMDS) do
					local nm = "rv" .. c.name
					if not IY.reg[nm] and c.name ~= "help" then
						IY.reg[nm] = true
						pcall(add, nm, {}, function(args, speaker)
							task.spawn(function() U.runCmd(c.name .. " " .. table.concat(args or {}, " "), true) end)
						end, true)
						if addtxt then pcall(addtxt, nm .. " " .. (c.usage:match("^;%S+%s+(.*)$") or ""), nm, "[RenVersal] " .. tostring(c.desc)) end
						n += 1
					end
				end
				return n
			end
			U.iyExpose = iyExpose
			task.spawn(function()
				while alive() do
					if iyReady() then
						local c = 0
						for _ in ipairs(CMDS) do c += 1 end
						if (IY.count or 0) ~= c then IY.count = c pcall(iyExpose) end
					end
					task.wait(3)
				end
			end)
			addCmd("iy", ";iy <command...>", "run an Infinite Yield command (auto load)", function(args)
				local line = table.concat(args, " ")
				U.iyLoad(function()
					iyG("execCmd")(line ~= "" and line or "cmds", player)
				end)
			end)
			addCmd("iycmds", ";iycmds", "open the full Infinite Yield command list (searchable)", function()
				U.iyLoad(function() iyG("execCmd")("cmds", player) end)
			end)
			-- fallback: unknown command -> "unX" / "X off" / Infinite Yield
			function U.scanCmds()
				pcall(function()
					scan()
					for _, f in ipairs(FEATS) do regFeat(f) end
				end)
			end
			function U.cmdResolve(name)
				if name:sub(1, 2) == "un" and #name > 3 then
					local base = CMDS[name:sub(3)]
					if base then
						return { name = name, usage = ";" .. name, desc = "off: " .. base.name, fn = function() base.fn({ "off" }) end }
					end
				end
				if not CMDS[name] and #FEATS > 0 then
					scan()
					for _, f in ipairs(FEATS) do regFeat(f) end
					if CMDS[name] then return CMDS[name] end
				end
			end
		end

		-- ===================== halaman: COMMANDS / PRESETS / TARGETS =====================
		do
			local FEATS = U.feats
			local function listBox(p, order)
				local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = order }, p)
				mk("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, f)
				return f
			end
			local function bigBtn(p, order, text, fn)
				local b = mk("TextButton", { Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = SURF, Text = text, Font = FONTB, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = order }, p)
				corner(b, 10)
				b.MouseButton1Click:Connect(function() click() fn(b) end)
				return b
			end
			local function textRow(p, order, label, init, ph, onDone, w)
				local r = mk("Frame", { Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = SURF, LayoutOrder = order }, p)
				corner(r, 10)
				lab(r, label, 12, FONTB, TXT, UDim2.fromOffset(10, 0), UDim2.new(1, -(w or 110) - 20, 1, 0))
				local b = mk("TextBox", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(w or 100, 24), BackgroundColor3 = SURF2, Text = init or "", PlaceholderText = ph or "", PlaceholderColor3 = DIM, Font = FONTK, TextSize = 12, TextColor3 = TXT, ClearTextOnFocus = false }, r)
				corner(b, 8)
				b.FocusLost:Connect(function(enter) onDone(b, enter) end)
				return b
			end
			local function noteL(p, order, t, h)
				local l = lab(p, t, 10, FONT, DIM, nil, UDim2.new(1, 0, 0, h or 30))
				l.LayoutOrder = order
				l.TextWrapped = true
				l.TextYAlignment = Enum.TextYAlignment.Top
				return l
			end

			-- ----- COMMANDS -----
			local p = subs["Commands"]
			if p then
				lab(p, "COMMANDS", 10, FONTK, DIM, nil, UDim2.new(1, 0, 0, 16)).LayoutOrder = 1
				noteL(p, 2, "All " .. #(U.IYLIST or {}) .. " Infinite Yield commands work here too: type them like any command. ;iycmds shows the full list. If a name exists in both, RenVersal's runs (use ;iy name for IY's).", 40)
				textRow(p, 2, "Command prefix  (; / ! . - ?)", tostring(state.cmdPrefix), ";", function(b)
					local v = b.Text:gsub("[%w%s]", "")
					if v == "" then v = ";" end
					state.cmdPrefix = v:sub(1, 6)
					b.Text = state.cmdPrefix
					saveSoon()
					if U.cmdPrefixChanged then U.cmdPrefixChanged() end
					say2("Prefix: " .. state.cmdPrefix)
				end, 90)
				noteL(p, 3, "Several prefixes at once is fine: type  ;/!  and all three work. Every feature below can be a command: type its name, or give it your own name. Names are saved per account (config). Unknown commands are passed to Infinite Yield when it is loaded (;iy <cmd> loads it). ;loop 1 fly 80 repeats a command, ;unloop stops it.", 56)
				local q = textRow(p, 4, "Search features", "", "type to filter...", function() end, 150)
				local shown = 30
				local box = listBox(p, 7)
				local rows = {}
				local function render()
					for _, c in ipairs(box:GetChildren()) do if c:IsA("Frame") or c:IsA("TextButton") then c:Destroy() end end
					rows = {}
					local ql = q.Text:lower()
					local n, hidden = 0, 0
					for i, f in ipairs(FEATS) do
						if f.seen and (ql == "" or f.label:lower():find(ql, 1, true) or (f.cmd or ""):find(ql, 1, true)) then
							n += 1
							if n > shown then hidden += 1
							else
								local aid = "F:" .. f.id
								local a = U.ACT_BY[aid]
								local rf = mk("Frame", { Size = UDim2.new(1, 0, 0, 64), BackgroundColor3 = SURF, LayoutOrder = i }, box)
								corner(rf, 10)
								local nl = lab(rf, f.label, 12, FONTB, TXT, UDim2.fromOffset(10, 4), UDim2.new(1, -74, 0, 18))
								nl.TextTruncate = Enum.TextTruncate.AtEnd
								lab(rf, f.tab .. "  \u{2022}  ;" .. (f.cmd or "?"), 9, FONT, DIM, UDim2.fromOffset(10, 21), UDim2.new(1, -74, 0, 14))
								local st = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 6), Size = UDim2.fromOffset(52, 22), BackgroundColor3 = SURF2, Text = "OFF", Font = FONTK, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false }, rf)
								corner(st, 8)
								st.MouseButton1Click:Connect(function() click() U.featSet(f) end)
								local cb = mk("TextBox", { Position = UDim2.fromOffset(10, 38), Size = UDim2.fromOffset(150, 22), BackgroundColor3 = SURF2, Text = (state.cmdAlias and state.cmdAlias[f.id]) or "", PlaceholderText = "my command name", PlaceholderColor3 = DIM, Font = FONT, TextSize = 11, TextColor3 = TXT, ClearTextOnFocus = false }, rf)
								corner(cb, 8)
								cb.FocusLost:Connect(function()
									local ok, e = U.cmdAliasSet(f.id, cb.Text)
									if ok == false then say2("Command name: " .. tostring(e)) cb.Text = (state.cmdAlias and state.cmdAlias[f.id]) or "" else say2(cb.Text ~= "" and (f.label .. " = ;" .. cb.Text) or "Command name removed") end
								end)
								local kb = mk("TextButton", { Position = UDim2.fromOffset(168, 38), Size = UDim2.fromOffset(96, 22), BackgroundColor3 = SURF2, Text = "Key", Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false }, rf)
								corner(kb, 8)
								kb.MouseButton1Click:Connect(function() click() U.kbStart(aid) end)
								local mb = mk("TextButton", { Position = UDim2.fromOffset(272, 38), Size = UDim2.fromOffset(86, 22), BackgroundColor3 = SURF2, Text = "Small UI", Font = FONTB, TextSize = 11, TextColor3 = DIM, AutoButtonColor = false }, rf)
								corner(mb, 8)
								mb.MouseButton1Click:Connect(function()
									click()
									local h = U.hkOf(aid)
									h.mini = not h.mini
									saveSoon()
									U.refreshMinis()
									syncAll()
								end)
								rows[#rows + 1] = function()
									local on = a and a.get and a.get() or false
									st.Text = on and "ON" or "OFF"
									st.BackgroundColor3 = on and ACCG or SURF2
									st.TextColor3 = on and INK or TXT
									kb.Text = (a and U.keyShow(U.keyOf(a))) or "Key"
									local mini = U.hkOf(aid).mini == true
									mb.TextColor3 = mini and INK or DIM
									mb.BackgroundColor3 = mini and ACCG or SURF2
								end
							end
						end
					end
					if hidden > 0 then
						local mo = mk("TextButton", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = SURF, Text = "Show more (" .. hidden .. ")", Font = FONTB, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = 99999 }, box)
						corner(mo, 10)
						mo.MouseButton1Click:Connect(function() click() shown += 30 render() end)
					end
					if n == 0 then
						noteL(box, 1, "No features found yet. Open the other tabs once, then press Rescan.", 20)
					end
					for _, f in ipairs(rows) do pcall(f) end
				end
				bigBtn(p, 5, "Rescan features", function() U.featRefresh() shown = 30 render() say2("Features: " .. #FEATS) end)
				bigBtn(p, 6, "Command list (help)", function() if U.openCmd then U.openCmd("help") end end)
				local dq = 0
				q:GetPropertyChangedSignal("Text"):Connect(function() dq += 1 local my = dq task.delay(0.25, function() if my == dq then shown = 30 render() end end) end)
				syncs[#syncs + 1] = function() if p.Visible then for _, f in ipairs(rows) do pcall(f) end end end
				p:GetPropertyChangedSignal("Visible"):Connect(function() if p.Visible then U.featRefresh() render() end end)
			end

			-- ----- PRESETS -----
			local pp = subs["Presets"]
			if pp then
				lab(pp, "PRESETS (one tap = a whole set of features)", 10, FONTK, DIM, nil, UDim2.new(1, 0, 0, 16)).LayoutOrder = 1
				noteL(pp, 2, "Turn on the features you want, give the preset a name and press Save. Applying a preset switches those features ON and the others you had OFF when saving. Command: ;preset <name>", 40)
				local nb = textRow(pp, 3, "Preset name", "", "e.g. Fight", function() end, 150)
				local lst = listBox(pp, 5)
				local function renderP()
					for _, c in ipairs(lst:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
					for i, pr in ipairs(state.presets) do
						local rf = mk("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = SURF, LayoutOrder = i }, lst)
						corner(rf, 10)
						local n = 0
						for _, v in pairs(pr.map or {}) do if v then n += 1 end end
						lab(rf, tostring(pr.name) .. "  \u{2022}  " .. n .. " ON", 12, FONTB, TXT, UDim2.fromOffset(10, 0), UDim2.new(1, -150, 1, 0)).TextTruncate = Enum.TextTruncate.AtEnd
						local ap = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -44, 0.5, 0), Size = UDim2.fromOffset(66, 24), BackgroundColor3 = ACCG, Text = "Apply", Font = FONTB, TextSize = 11, TextColor3 = INK, AutoButtonColor = false }, rf)
						corner(ap, 8)
						ap.MouseButton1Click:Connect(function() click() U.presetApply(pr.name) end)
						local dl = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(30, 24), BackgroundColor3 = C3(150, 55, 62), Text = "X", Font = FONTB, TextSize = 11, TextColor3 = WHITE, AutoButtonColor = false }, rf)
						corner(dl, 8)
						dl.MouseButton1Click:Connect(function() click() table.remove(state.presets, i) saveSoon() renderP() end)
					end
				end
				function U.presetSave(name)
					name = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
					if name == "" then return false end
					U.featScan()
					local map = {}
					for _, f in ipairs(FEATS) do if f.seen and f.get then map[f.id] = f.get() and true or false end end
					for i, pr in ipairs(state.presets) do if tostring(pr.name):lower() == name:lower() then table.remove(state.presets, i) break end end
					state.presets[#state.presets + 1] = { name = name, map = map }
					saveSoon()
					pcall(renderP)
					return true
				end
				function U.presetApply(name)
					for _, pr in ipairs(state.presets) do
						if tostring(pr.name):lower() == tostring(name):lower() or tostring(pr.name):lower():find(tostring(name):lower(), 1, true) then
							U.featScan()
							task.spawn(function()
								local n = 0
								for id, v in pairs(pr.map or {}) do
									for _, f in ipairs(FEATS) do
										if f.id == id and f.seen then pcall(U.featSet, f, v) n += 1 task.wait(0.04) end
									end
								end
								say2("Preset " .. pr.name .. ": " .. n .. " features applied")
								pcall(syncAll)
							end)
							return true
						end
					end
					say2("Preset not found: " .. tostring(name))
					return false
				end
				bigBtn(pp, 4, "Save current ON/OFF as preset", function(b)
					local ok = U.presetSave(nb.Text)
					if ok then nb.Text = "" say2("Preset saved") else say2("Type a preset name first") end
				end)
				renderP()
				addCmd("preset", ";preset <name>", "apply preset", function(args) U.presetApply(table.concat(args, " ")) end)
				addCmd("savepreset", ";savepreset <name>", "save current feature state", function(args) say2(U.presetSave(table.concat(args, " ")) and "Preset saved" or "Usage: ;savepreset Fight") end)
				addCmd("presets", ";presets", "list presets", function()
					local t = {}
					for _, pr in ipairs(state.presets) do t[#t + 1] = pr.name end
					say2(#t > 0 and ("Presets: " .. table.concat(t, ", ")) or "No presets yet")
				end)
			end

			-- ----- TARGETS (whitelist / blacklist for all combat features) -----
			local tp = subs["Targets"]
			if tp then
				lab(tp, "TARGET LIST (applies to aimbot, silent aim, triggerbot, kill, fling ...)", 10, FONTK, DIM, nil, UDim2.new(1, 0, 0, 16)).LayoutOrder = 1
				local MODES2 = { off = "Off", wl = "Whitelist: never target listed players", bl = "Blacklist: ONLY target listed players" }
				local order = { "off", "wl", "bl" }
				local mb = bigBtn(tp, 2, "", function(b)
					local i = table.find(order, state.wlMode) or 1
					state.wlMode = order[i % 3 + 1]
					saveSoon()
					b.Text = "Mode: " .. MODES2[state.wlMode]
				end)
				mb.Text = "Mode: " .. MODES2[state.wlMode or "off"]
				noteL(tp, 3, "Whitelist = friends: combat features skip them. Blacklist = priority targets: when this mode is on, combat features ONLY hit listed players. Names are saved per account.", 40)
				local lst = listBox(tp, 6)
				local function lower(n) return tostring(n):lower() end
				local function renderT()
					for _, c in ipairs(lst:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
					local seenN, order2 = {}, 0
					local function row(name, disp)
						if seenN[lower(name)] then return end
						seenN[lower(name)] = true
						order2 += 1
						local rf = mk("Frame", { Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = SURF, LayoutOrder = order2 }, lst)
						corner(rf, 10)
						lab(rf, disp or name, 12, FONTB, TXT, UDim2.fromOffset(10, 0), UDim2.new(1, -150, 1, 0)).TextTruncate = Enum.TextTruncate.AtEnd
						local function tbtn(x, key, txt)
							local b = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, x, 0.5, 0), Size = UDim2.fromOffset(62, 24), BackgroundColor3 = SURF2, Text = txt, Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false }, rf)
							corner(b, 8)
							local function paint() local on = state[key][lower(name)] == true b.BackgroundColor3 = on and ACCG or SURF2 b.TextColor3 = on and INK or TXT end
							paint()
							b.MouseButton1Click:Connect(function() click() state[key][lower(name)] = (not state[key][lower(name)]) or nil saveSoon() paint() end)
						end
						tbtn(-76, "wl", "Friend")
						tbtn(-8, "bl", "Target")
					end
					for _, pl in ipairs(Players:GetPlayers()) do if pl ~= player then row(pl.Name, pl.DisplayName .. " (@" .. pl.Name .. ")") end end
					for k in pairs(state.wl) do row(k) end
					for k in pairs(state.bl) do row(k) end
				end
				bigBtn(tp, 4, "Refresh player list", renderT)
				textRow(tp, 5, "Add name (offline too)", "", "username", function(b, enter)
					if b.Text ~= "" then state.wl[lower(b.Text)] = true saveSoon() b.Text = "" renderT() end
				end, 150)
				tp:GetPropertyChangedSignal("Visible"):Connect(function() if tp.Visible then renderT() end end)
				renderT()
				-- Target list lives in Tools > Combat (next to the features it controls)
				if U.combatSc then
					for _, c in ipairs(tp:GetChildren()) do
						if c:IsA("GuiObject") then c.LayoutOrder = 1 + (c.LayoutOrder or 0) / 10 c.Parent = U.combatSc end
					end
					if navBtns["Targets"] then navBtns["Targets"].Visible = false end
					local dq = 0
					local function later() dq += 1 local my = dq task.delay(0.6, function() if my == dq and alive() then pcall(renderT) end end) end
					Players.PlayerAdded:Connect(later)
					Players.PlayerRemoving:Connect(later)
					if U.combatPg then U.combatPg:GetPropertyChangedSignal("Visible"):Connect(function() if U.combatPg.Visible then renderT() end end) end
				end
				local function find(n) n = lower(n or "") for _, pl in ipairs(Players:GetPlayers()) do if lower(pl.Name) == n or lower(pl.DisplayName) == n or lower(pl.Name):find(n, 1, true) then return pl.Name end end return n end
				addCmd("friend", ";friend <name>", "whitelist (not targeted)", function(args) local n = lower(find(args[1])) state.wl[n] = (not state.wl[n]) or nil saveSoon() say2(n .. (state.wl[n] and " = friend" or " removed from friends")) pcall(renderT) end, { "wl" })
				addCmd("target", ";target <name>", "blacklist (target prioritas)", function(args) local n = lower(find(args[1])) state.bl[n] = (not state.bl[n]) or nil saveSoon() say2(n .. (state.bl[n] and " = target" or " removed from targets")) pcall(renderT) end, { "bl" })
				addCmd("targetmode", ";targetmode off|friends|targets", "target list mode", function(args)
					local a = lower(args[1] or "")
					state.wlMode = (a == "friends" or a == "wl") and "wl" or ((a == "targets" or a == "bl") and "bl" or "off")
					saveSoon()
					say2("Target list mode: " .. MODES2[state.wlMode])
				end)
			end
		end

		local cmdBar = mk("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -96), Size = UDim2.fromOffset(380, 42), BackgroundColor3 = BG, Visible = false, ZIndex = 70 }, gui)
		corner(cmdBar, 21)
		local cbSt = mk("UIStroke", { Color = WHITE, Thickness = 2, Transparency = 0 }, cmdBar)
		__rvT1_1.spinStroke(cbSt)
		local cmdPre = lab(cmdBar, ";", 18, FONTK, ACCG, UDim2.fromOffset(16, 0), UDim2.fromOffset(14, 42))
		U.cmdPrefixChanged = function() cmdPre.Text = tostring(state.cmdPrefix or ";"):sub(1, 1) end
		pcall(U.cmdPrefixChanged)
		local cmdBox = mk("TextBox", { Position = UDim2.fromOffset(34, 0), Size = UDim2.new(1, -78, 1, 0), BackgroundTransparency = 1, Text = "", PlaceholderText = "type a command... (help)", PlaceholderColor3 = DIM, TextColor3 = TXT, Font = FONTB, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false }, cmdBar)
		local cmdX = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(26, 26), BackgroundColor3 = SURF2, Text = "X", Font = FONTK, TextSize = 11, TextColor3 = DIM, AutoButtonColor = false }, cmdBar)
		corner(cmdX, 13)
		local sugg = mk("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, -6), Size = UDim2.fromOffset(380, 0), BackgroundTransparency = 1 }, cmdBar)
		mk("UIListLayout", { VerticalAlignment = Enum.VerticalAlignment.Bottom, Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, sugg)
		-- every command once, best match first
		function U.cmdFind(q, all)
			q = tostring(q or ""):lower()
			local found, seen = {}, {}
			for _, c in ipairs(CMDS) do
				if not seen[c.name] then
					seen[c.name] = true
					local at = q == "" and 1 or c.name:find(q, 1, true)
					local rank = q == "" and 4 or (c.name == q and 1) or (at == 1 and 2) or (at and 3) or (tostring(c.desc):lower():find(q, 1, true) and 5)
					if rank then found[#found + 1] = { c = c, rank = rank } end
				end
			end
			table.sort(found, function(x, y) if x.rank ~= y.rank then return x.rank < y.rank end return x.c.name < y.c.name end)
			local out = {}
			for i, f in ipairs(found) do out[i] = f.c end
			if q ~= "" or all then
				for pass = 1, 2 do
					for _, c in ipairs(U.IYLIST or {}) do
						if not all and #out >= 12 then break end
						local at = q == "" and 1 or c.name:find(q, 1, true)
						if not CMDS[c.name] and ((pass == 1 and at == 1) or (pass == 2 and at and at > 1)) then out[#out + 1] = c end
					end
				end
			end
			return out
		end
		local sendCmd
		local TP = { tp = true, to = true, goto = true }
		local function takesPlayer(name)
			if TP[name] then return true end
			local c = CMDS[name]
			local u = c and tostring(c.usage) or ""
			if name == "aura" or name == "preset" or name == "savepreset" or name == "fflag" or name == "alias" then return false end
			return u:find("<p>", 1, true) ~= nil or u:find("<name", 1, true) ~= nil or u:find("<player", 1, true) ~= nil
		end
		-- headshot, display name and username of everyone who matches what is typed
		local function paintPlayers(cmd, q)
			local list = U.matchPlayers(q)
			local box = mk("ScrollingFrame", { Size = UDim2.new(1, 0, 0, math.min(math.max(#list, 1) * 40 + 6, 206)), BackgroundColor3 = BG, BackgroundTransparency = 0.04, BorderSizePixel = 0, ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new() }, sugg)
			corner(box, 14)
			mk("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, box)
			if #list == 0 then lab(box, "  No player matches", 12, FONT, DIM, nil, UDim2.new(1, 0, 0, 34)) end
			for i, p in ipairs(list) do
				local row = mk("TextButton", { LayoutOrder = i, Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = SURF2, BackgroundTransparency = 0.5, Text = "", AutoButtonColor = true }, box)
				corner(row, 10)
				local pic = mk("ImageLabel", { Position = UDim2.fromOffset(6, 3), Size = UDim2.fromOffset(32, 32), BackgroundColor3 = SURF2, Image = "rbxthumb://type=AvatarHeadShot&id=" .. p.UserId .. "&w=48&h=48" }, row)
				corner(pic, 16)
				lab(row, p.DisplayName, 13, FONTB, TXT, UDim2.fromOffset(46, 3), UDim2.new(1, -52, 0, 17))
				lab(row, "@" .. p.Name, 11, FONT, DIM, UDim2.fromOffset(46, 20), UDim2.new(1, -52, 0, 14))
				row.MouseButton1Click:Connect(function()
					click()
					cmdBar.Visible = true
					cmdBox.Text = cmd .. " " .. p.Name
					if TP[cmd] then sendCmd() end
				end)
			end
		end
		local function paintSugg()
			for _, c in ipairs(sugg:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
			local typed = cmdBox.Text:gsub("^%s*[^%w%s]?", "")
			local head, rest = typed:match("^(%S+)%s+(.*)$")
			if head and takesPlayer(head:lower()) and not rest:find("%s") then return paintPlayers(head:lower(), rest) end
			local q = (cmdBox.Text:lower():gsub("^%s*[^%w%s]?", "")):match("^(%S*)") or ""
			-- a full command followed by a space: the person is typing arguments now
			if cmdBox.Text:find("%S%s") then return end
			for n, c in ipairs(U.cmdFind(q)) do
				if n > 6 then break end
				local l = mk("TextButton", { LayoutOrder = 7 - n, Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = BG, BackgroundTransparency = 0.08, Text = "  " .. c.usage .. "   \u{2022}   " .. c.desc, Font = FONT, TextSize = 11, TextColor3 = TXT, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, AutoButtonColor = true, ZIndex = 71 }, sugg)
				corner(l, 12)
				l.MouseButton1Click:Connect(function()
					click()
					cmdBar.Visible = true
					cmdBox.Text = c.name .. " "
					task.defer(function() pcall(function() cmdBox:CaptureFocus() cmdBox.CursorPosition = #cmdBox.Text + 1 end) end)
				end)
			end
		end
		cmdBox:GetPropertyChangedSignal("Text"):Connect(paintSugg)
		local function closeCmd()
			cmdBar.Visible = false
			pcall(function() cmdBox:ReleaseFocus() end)
		end
		cmdX.MouseButton1Click:Connect(function() click() closeCmd() end)
		-- the bar stays open when focus leaves, so a suggestion or Run can be tapped; X closes it
		function sendCmd()
			local line = cmdBox.Text
			cmdBox.Text = ""
			closeCmd()
			U.runCmd(line)
		end
		cmdBox.FocusLost:Connect(function(enter) if enter then sendCmd() end end)
		cmdBox.Size = UDim2.new(1, -196, 1, 0)
		local cmdKeep = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -92, 0.5, 0), Size = UDim2.fromOffset(64, 26), BackgroundColor3 = SURF2, Text = "Forever", Font = FONTK, TextSize = 11, TextColor3 = TXT, AutoButtonColor = true, ZIndex = 71 }, cmdBar)
		corner(cmdKeep, 13)
		cmdKeep.MouseButton1Click:Connect(function() click() if U.foreverToggle(cmdBox.Text) then cmdBox.Text = "" end end)
		local cmdGo = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -40, 0.5, 0), Size = UDim2.fromOffset(48, 26), BackgroundColor3 = TXT, Text = "Run", Font = FONTK, TextSize = 12, TextColor3 = INK, AutoButtonColor = true, ZIndex = 71 }, cmdBar)
		corner(cmdGo, 13)
		cmdGo.MouseButton1Click:Connect(function() click() sendCmd() end)

		function U.openCmd(prefill)
			if cmdBar.Visible and not prefill then closeCmd() return end
			cmdBar.Visible = true
			cmdBox.Text = ""
			paintSugg()
			task.defer(function()
				pcall(function() cmdBox:CaptureFocus() end)
				cmdBox.Text = ""
				if prefill then cmdBox.Text = prefill end
			end)
		end
		-- ---------- forever: run again on every execute ----------
		-- these would loop rejoins or close the game on every start
		local NEVER = { rj = true, re = true, refresh = true, reset = true, respawn = true, leave = true, exit = true, kickme = true, join = true, iy = true, help = true,
			listcommand = true, search = true, ui = true, unexecute = true, forevers = true, unforever = true, shutdown = true }
		local function foreverIndex(name)
			for i, l in ipairs(type(state.foreverCmds) == "table" and state.foreverCmds or {}) do
				if l:match("^(%S+)") == name then return i end
			end
		end
		function U.isForever(name) return foreverIndex(name) ~= nil end
		function U.setForever(name, parts, on)
			local c = CMDS[name] or (U.cmdResolve and U.cmdResolve(name))
			if not c then say2("Unknown command: " .. tostring(name)) return false end
			local key = c.name
			if NEVER[key] or key:find("rejoin", 1, true) or key:find("hop", 1, true) then say2(key .. " cannot be used with forever") return false end
			if type(state.foreverCmds) ~= "table" then state.foreverCmds = {} end
			local i = foreverIndex(key)
			if i then table.remove(state.foreverCmds, i) end
			if on then
				local args = table.concat(parts or {}, " ")
				-- a plain toggle must be saved as "on", or the next start would flip it off
				if args == "" and c.usage:find("[on/off", 1, true) then args = "on" end
				table.insert(state.foreverCmds, args == "" and key or (key .. " " .. args))
			end
			saveSoon()
			say2("Forever " .. (on and "on: " or "off: ") .. key)
			return true
		end
		function U.foreverToggle(line)
			local words = {}
			for w in tostring(line or ""):gsub("^%s*[;]?", ""):gmatch("%S+") do words[#words + 1] = w end
			local name = table.remove(words, 1)
			if not name then say2("Type a command first") return false end
			name = name:lower()
			local c = CMDS[name] or (U.cmdResolve and U.cmdResolve(name))
			local on = not (c and U.isForever(c.name))
			if not U.setForever(name, words, on) then return false end
			if on then U.runCmd(U.foreverLine(c.name)) end
			return true
		end
		function U.foreverLine(name)
			local i = foreverIndex(name)
			return i and state.foreverCmds[i] or name
		end
		addCmd("forevers", ";forevers", "show the forever commands", function()
			local l = type(state.foreverCmds) == "table" and state.foreverCmds or {}
			say2(#l == 0 and "No forever commands" or ("Forever: " .. table.concat(l, ", ")))
		end)
		addCmd("unforever", ";unforever <command|all>", "stop running a command on start", function(args)
			local a = tostring(args[1] or ""):lower()
			if a == "all" then state.foreverCmds = {} saveSoon() say2("Forever cleared") return end
			if a == "" then say2("Usage: ;unforever antifling") return end
			U.setForever(a, {}, false)
		end)
		-- run the saved ones; a guard file skips them once if the last start closed within 30 seconds
		task.spawn(function()
			task.wait(3)
			local saved = state.foreverCmds
			if type(saved) ~= "table" or #saved == 0 then return end
			local GUARD = "RenVersal/forever_guard.txt"
			local died = false
			pcall(function() died = isfile(GUARD) and readfile(GUARD) == "1" end)
			pcall(writefile, GUARD, died and "0" or "1")
			if died then say2("Forever commands skipped once, the last start closed early") return end
			task.delay(30, function() pcall(writefile, GUARD, "0") end)
			local left = table.clone(saved)
			local t0, scanned = os.clock(), false
			while #left > 0 and alive() and os.clock() - t0 < 120 do
				for i = #left, 1, -1 do
					local nm = left[i]:match("^(%S+)")
					if nm and CMDS[nm] then
						U.runCmd(table.remove(left, i))
						task.wait(0.2)
					end
				end
				if not scanned and os.clock() - t0 > 20 and U.scanCmds then scanned = true U.scanCmds() end
				task.wait(1)
			end
		end)

		-- ---------- command list window (;listcommand) ----------
		local listWin
		function U.openCmdList()
			if listWin then listWin:Destroy() listWin = nil end
			if U.scanCmds then U.scanCmds() end
			local w = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0, 430, 0.82, 0), BackgroundColor3 = BG, Active = true, ZIndex = 80 }, gui)
			listWin = w
			corner(w, 16)
			mk("UIStroke", { Color = WHITE, Thickness = 1, Transparency = 0.78 }, w)
			mk("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(196, 196, 204)) }, w)
			local title = lab(w, "Commands", 15, FONTK, TXT, UDim2.fromOffset(14, 8), UDim2.new(1, -60, 0, 24))
			title.ZIndex = 81
			local x = mk("TextButton", { Position = UDim2.new(1, -38, 0, 8), Size = UDim2.fromOffset(28, 26), BackgroundColor3 = SURF2, Text = "X", Font = FONTK, TextSize = 12, TextColor3 = TXT, ZIndex = 81 }, w)
			corner(x, 9)
			x.MouseButton1Click:Connect(function() click() w:Destroy() listWin = nil end)
			local search = mk("TextBox", { Position = UDim2.fromOffset(10, 40), Size = UDim2.new(1, -20, 0, 30), BackgroundColor3 = SURF, Text = "", PlaceholderText = "Search commands (example: paused)", PlaceholderColor3 = DIM, TextColor3 = TXT, Font = FONT, TextSize = 12, ClearTextOnFocus = false, ZIndex = 81 }, w)
			corner(search, 9)
			local sc = mk("ScrollingFrame", { Position = UDim2.fromOffset(10, 76), Size = UDim2.new(1, -20, 1, -122), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 81 }, w)
			mk("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, sc)
			local line = mk("TextBox", { Position = UDim2.new(0, 10, 1, -40), Size = UDim2.new(1, -88, 0, 30), BackgroundColor3 = SURF, Text = "", PlaceholderText = "Tap a command, add values, then Run", PlaceholderColor3 = DIM, TextColor3 = TXT, Font = FONT, TextSize = 12, ClearTextOnFocus = false, ZIndex = 81 }, w)
			corner(line, 9)
			local go = mk("TextButton", { Position = UDim2.new(1, -72, 1, -40), Size = UDim2.fromOffset(62, 30), BackgroundColor3 = TXT, Text = "Run", Font = FONTK, TextSize = 12, TextColor3 = INK, ZIndex = 81 }, w)
			corner(go, 9)
			go.MouseButton1Click:Connect(function() click() U.runCmd(line.Text) end)
			line.FocusLost:Connect(function(enter) if enter then U.runCmd(line.Text) end end)
			local tok = 0
			local function fill()
				tok += 1
				local mine = tok
				for _, c in ipairs(sc:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
				local list = U.cmdFind((search.Text:gsub("^%s*;?", ""):gsub("%s+$", "")), true)
				title.Text = "Commands (" .. #list .. " of " .. #U.cmdFind("", true) .. ")"
				-- built in small batches so a long list never freezes a frame
				task.spawn(function()
					for i, c in ipairs(list) do
						if mine ~= tok or not w.Parent then return end
						local b = mk("TextButton", { LayoutOrder = i, Size = UDim2.new(1, -4, 0, 36), BackgroundColor3 = SURF, Text = "", AutoButtonColor = true, ZIndex = 82 }, sc)
						corner(b, 8)
						local keep = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(62, 24), Text = "Forever", Font = FONTB, TextSize = 10, AutoButtonColor = true, ZIndex = 84 }, b)
						corner(keep, 12)
						local function paintKeep()
							local on = U.isForever(c.name)
							keep.BackgroundColor3, keep.TextColor3 = on and Color3.fromRGB(96, 230, 190) or SURF2, on and Color3.fromRGB(8, 22, 18) or DIM
						end
						paintKeep()
						keep.MouseButton1Click:Connect(function()
							click()
							local typed = line.Text:match("^(%S+)") == c.name and line.Text or c.name
							if U.foreverToggle(typed) then paintKeep() end
						end)
						local n = lab(b, c.usage, 12, FONTB, TXT, UDim2.fromOffset(10, 3), UDim2.new(1, -82, 0, 16))
						n.ZIndex, n.TextTruncate = 83, Enum.TextTruncate.AtEnd
						local d = lab(b, c.desc, 10, FONT, DIM, UDim2.fromOffset(10, 19), UDim2.new(1, -82, 0, 14))
						d.ZIndex, d.TextTruncate = 83, Enum.TextTruncate.AtEnd
						b.MouseButton1Click:Connect(function() click() line.Text = c.name .. " " end)
						if i % 25 == 0 then task.wait() end
					end
				end)
			end
			search:GetPropertyChangedSignal("Text"):Connect(fill)
			fill()
		end
		addCmd("listcommand", ";listcommand", "show every command", function() U.openCmdList() end, { "commandlist", "commands" })
		refreshMinis()
	end
	U.stage(0.3)
	__rvT1_3.__buildHotkeys()

	-- ===== CROSSHAIR + CURSOR (picture gallery, not click-click; custom IDs saved) =====
	function __rvT1_3.__buildCrosshair()
		local Mouse = player:GetMouse()
		local CUR_IDS = {
			{ "Paw", "11767069582" }, { "Gengar", "11759293285" }, { "Bunny", "1912438810" },
			{ "Kitty", "11351620343" }, { "Heart", "11722368344" }, { "Star", "11716559277" },
			{ "Osu", "8390115370" }, { "Cross", "14034486267" }, { "Kuromi", "11893991373" },
			{ "Donut", "11717104785" }, { "Cat", "11722553511" }, { "Death", "12472046162" },
		}
		-- crosshair: only "+" and dot; the rest (images) come from the cursor list. Cursor: default + images.
		local CH_OPTS = { { "plus", "Plus" }, { "dot", "Dot" } }
		for _, c in ipairs(CUR_IDS) do CH_OPTS[#CH_OPTS + 1] = { c[2], c[1] } end
		local CUR_OPTS = { { "default", "Default" } }
		for _, c in ipairs(CUR_IDS) do CUR_OPTS[#CUR_OPTS + 1] = { c[2], c[1] } end
		local OPTS = { ch = CH_OPTS, cur = CUR_OPTS }

		-- migration from the old version (chStyle/chCustom/curStyle/curCustom)
		local function digits(s) return (tostring(s or ""):gsub("%D", "")) end
		if type(state.chSaved) ~= "table" then state.chSaved = {} end
		if type(state.curSaved) ~= "table" then state.curSaved = {} end
		if state.chKind == "plus" or state.chKind == nil then
			if digits(state.chCustom) ~= "" then state.chKind = digits(state.chCustom)
			elseif tonumber(state.chStyle) == 3 then state.chKind = "dot" end
		end
		if digits(state.chCustom) ~= "" then
			local d = digits(state.chCustom)
			local have = false
			for _, v in ipairs(state.chSaved) do if v == d then have = true end end
			if not have then table.insert(state.chSaved, 1, d) end
		end
		state.chCustom, state.chStyle = "", 1
		if state.curKind == "default" or state.curKind == nil then
			if digits(state.curCustom) ~= "" then state.curKind = digits(state.curCustom)
			elseif state.curOn then
				local s = math.clamp(math.floor(tonumber(state.curStyle) or 1), 1, #CUR_IDS)
				state.curKind = CUR_IDS[s][2]
			end
		end
		if digits(state.curCustom) ~= "" then
			local d = digits(state.curCustom)
			local have = false
			for _, v in ipairs(state.curSaved) do if v == d then have = true end end
			if not have then table.insert(state.curSaved, 1, d) end
		end
		state.curCustom, state.curStyle = "", 1
		if tostring(state.chKind or "") == "" then state.chKind = "plus" end
		if tostring(state.curKind or "") == "" then state.curKind = "default" end

		local function inew(class, props, parent)
			local o = Instance.new(class)
			for k, v in pairs(props) do o[k] = v end
			o.Parent = parent
			return o
		end
		local function colorOf(hex) return fromHex(tostring(hex or "FFFFFF")) or WHITE end

		U._texCache = U._texCache or {}
		-- draw the crosshair / cursor shape into a frame (used by the screen & gallery preview)
		local function drawGlyph(parent, kind, colorHex, px)
			for _, c in ipairs(parent:GetChildren()) do
				if c:GetAttribute("glyph") then c:Destroy() end
			end
			local col = colorOf(colorHex)
			local function G(class, props)
				props.AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5)
				props.Position = props.Position or UDim2.fromScale(0.5, 0.5)
				local o = inew(class, props, parent)
				o:SetAttribute("glyph", true)
				return o
			end
			local function outline(o) inew("UIStroke", { Thickness = 1, Color = BLACK, Transparency = 0.35 }, o) end
			kind = tostring(kind or "plus")
			if kind == "plus" then
				local th = math.max(2, math.floor(px / 10))
				local arm = math.max(6, math.floor(px * 0.92))
				outline(G("Frame", { Size = UDim2.fromOffset(arm, th), BackgroundColor3 = col, BorderSizePixel = 0, ZIndex = 2 }))
				outline(G("Frame", { Size = UDim2.fromOffset(th, arm), BackgroundColor3 = col, BorderSizePixel = 0, ZIndex = 2 }))
			elseif kind == "dot" then
				local d = math.max(4, math.floor(px * 0.3))
				local o = G("Frame", { Size = UDim2.fromOffset(d, d), BackgroundColor3 = col, BorderSizePixel = 0, ZIndex = 2 })
				inew("UICorner", { CornerRadius = UDim.new(1, 0) }, o)
				outline(o)
			elseif kind == "default" then
				G("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "\u{2196}", Font = Enum.Font.GothamBold, TextSize = math.max(10, math.floor(px * 0.9)), TextColor3 = col, TextStrokeTransparency = 0.4, ZIndex = 2 })
			else
				local il = G("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = "rbxthumb://type=Asset&id=" .. kind .. "&w=420&h=420", ImageColor3 = col, ScaleType = Enum.ScaleType.Fit, ZIndex = 2 })
				-- the id may be a decal: try its texture, then thumbnails, and check each one really loads
				task.spawn(function()
					local tex = U._texCache[kind]
					if tex == nil then
						tex = false
						local okg, objs = pcall(function() return game:GetObjects("rbxassetid://" .. kind) end)
						if okg and type(objs) == "table" then
							for _, x in ipairs(objs) do
								local t = (x:IsA("Decal") or x:IsA("Texture")) and x.Texture or (x:IsA("ImageLabel") and x.Image) or nil
								if t and t ~= "" then tex = t break end
							end
						end
						U._texCache[kind] = tex
					end
					local list = { "rbxthumb://type=Asset&id=" .. kind .. "&w=420&h=420", "rbxthumb://type=Asset&id=" .. kind .. "&w=150&h=150", "rbxassetid://" .. kind }
					if tex then table.insert(list, 1, tex) end
					for _, src in ipairs(list) do
						if not il.Parent then return end
						il.Image = src
						local good = false
						pcall(function()
							game:GetService("ContentProvider"):PreloadAsync({ il }, function(_, status) good = status == Enum.AssetFetchStatus.Success end)
						end)
						if good then return end
					end
					-- nothing loaded: show a dot so the aim point never vanishes
					if il.Parent then
						il.Image = list[1]
						local dot = inew("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(6, 6), BackgroundColor3 = col, BorderSizePixel = 0, ZIndex = 1 }, parent)
						dot:SetAttribute("glyph", true)
						inew("UICorner", { CornerRadius = UDim.new(1, 0) }, dot)
					end
				end)
			end
		end

		-- ---------- crosshair di layar ----------
		-- own layer above every menu, so neither one disappears behind a window
		local top = mk("ScreenGui", { Name = "UIcb20ce_top", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 2147483647 }, gui.Parent)
		gui.Destroying:Connect(function() top:Destroy() end)
		local chGui = mk("Frame", { Size = UDim2.fromOffset(40, 40), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, Visible = false, ZIndex = 100 }, top)
		-- ---------- cursor that follows the mouse ----------
		local curGui = mk("Frame", { Size = UDim2.fromOffset(32, 32), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(0, 0), BackgroundTransparency = 1, Visible = false, ZIndex = 120 }, top)
		local chScale, curScale = mk("UIScale", {}, chGui), mk("UIScale", {}, curGui)

		local sig = { ch = "", cur = "" }
		local function applyCrosshair()
			chGui.Visible = state.chOn == true
			local sz = math.clamp(tonumber(state.chSize) or 24, 8, 120)
			chGui.Size = UDim2.fromOffset(sz, sz)
			chGui.Position = UDim2.new(0.5, tonumber(state.chX) or 0, 0.5, tonumber(state.chY) or 0)
			local s = tostring(state.chKind) .. "|" .. tostring(state.chColor) .. "|" .. sz
			if s ~= sig.ch then
				sig.ch = s
				drawGlyph(chGui, state.chKind, state.chColor, sz)
			end
		end
		local function applyCursor()
			local sz = math.clamp(tonumber(state.curSize) or 32, 8, 96)
			curGui.Size = UDim2.fromOffset(sz, sz)
			local custom = state.curOn and tostring(state.curKind) ~= "default"
			if custom then
				local s = tostring(state.curKind) .. "|" .. tostring(state.curColor) .. "|" .. sz
				if s ~= sig.cur then
					sig.cur = s
					drawGlyph(curGui, state.curKind, state.curColor, sz)
				end
				curGui.Visible = true
				pcall(function() UserInputService.MouseIconEnabled = false end)
				pcall(function() Mouse.Icon = "rbxassetid://0" end)
			else
				curGui.Visible = false
				pcall(function() UserInputService.MouseIconEnabled = true end)
				pcall(function() Mouse.Icon = "" end)
			end
		end
		local function resetCrosshair()
			state.chOn, state.chKind, state.chSize, state.chX, state.chY, state.chColor = false, "plus", 24, 0, 0, "FFFFFF"
			applyCrosshair() saveSoon() syncAll()
		end
		local function resetCursor()
			state.curOn, state.curKind, state.curSize, state.curColor = false, "default", 32, "FFFFFF"
			applyCursor() saveSoon() syncAll()
		end
		U.applyCrosshair, U.applyCursor, U.resetCrosshair, U.resetCursor = applyCrosshair, applyCursor, resetCrosshair, resetCursor
		-- pulse, spin and rainbow for both
		local function paint(parent, col)
			for _, c in ipairs(parent:GetChildren()) do
				if c:GetAttribute("glyph") then
					if c:IsA("ImageLabel") then c.ImageColor3 = col elseif c:IsA("TextLabel") then c.TextColor3 = col else c.BackgroundColor3 = col end
				end
			end
		end
		local moving = {}
		bind(RunService.RenderStepped, function()
			local t = os.clock()
			for _, f in ipairs({ { "ch", chGui, chScale }, { "cur", curGui, curScale } }) do
				local key, frame, sc = f[1], f[2], f[3]
				local pulse, spin, rb = state[key .. "Pulse"], state[key .. "Spin"], state[key .. "Rainbow"]
				if frame.Visible and (pulse or spin or rb) then
					sc.Scale = pulse and (1 + 0.22 * math.sin(t * 6)) or 1
					frame.Rotation = spin and (t * 140) % 360 or 0
					if rb then paint(frame, Color3.fromHSV((t * 0.35) % 1, 0.9, 1)) end
					moving[key] = true
				elseif moving[key] then
					moving[key] = nil
					sc.Scale, frame.Rotation = 1, 0
					paint(frame, colorOf(state[key .. "Color"]))
				end
			end
		end)
		task.spawn(function()
			local function recolor(parent, hx)
				local col = colorOf(hx)
				for _, c in ipairs(parent:GetChildren()) do
					if c:GetAttribute("glyph") then
						if c:IsA("ImageLabel") then c.ImageColor3 = col elseif c:IsA("TextLabel") then c.TextColor3 = col else c.BackgroundColor3 = col end
					end
				end
			end
			while alive() do
				task.wait(0.1)
				if state.chOn and U.isDynColor(state.chColor) then recolor(chGui, state.chColor) end
				if state.curOn and U.isDynColor(state.curColor) then recolor(curGui, state.curColor) end
			end
		end)
		applyCrosshair()
		applyCursor()
		-- fast cursor: update directly from the mouse event (lowest latency) + last-priority RenderStep
		local function curMove(x, y)
			if curGui.Visible then curGui.Position = UDim2.fromOffset(x, y) end
		end
		bind(UserInputService.InputChanged, function(input)
			-- input.Position leaves out the top inset, GetMouseLocation includes it
			if input.UserInputType == Enum.UserInputType.MouseMovement then
				local p = UserInputService:GetMouseLocation()
				curMove(p.X, p.Y)
			end
		end)
		pcall(function() RunService:UnbindFromRenderStep("ukfx_curmove") end)
		RunService:BindToRenderStep("ukfx_curmove", Enum.RenderPriority.Last.Value, function()
			if curGui.Visible then
				local pos = UserInputService:GetMouseLocation()
				curGui.Position = UDim2.fromOffset(pos.X, pos.Y)
			end
		end)

		-- ---------- galeri pilihan (UI bergambar) ----------
		local KEYS = {
			ch = { kind = "chKind", saved = "chSaved", color = "chColor", title = "Choose crosshair" },
			cur = { kind = "curKind", saved = "curSaved", color = "curColor", title = "Choose cursor" },
		}
		local gal = {}
		local function applyWhich(w)
			if w == "ch" then applyCrosshair() else applyCursor() end
		end
		local function nameOf(w, kind)
			for _, o in ipairs(OPTS[w]) do if o[1] == kind then return o[2] end end
			return "ID " .. tostring(kind):sub(1, 8)
		end
		local function closeGallery()
			if gal.back then gal.back.Visible = false end
			if gal.card then gal.card.Visible = false end
			gal.which = nil
		end
		local refreshGallery
		local function choose(w, kind, addSave)
			local K = KEYS[w]
			state[K.kind] = kind
			if addSave then
				local list = state[K.saved]
				for i = #list, 1, -1 do if list[i] == kind then table.remove(list, i) end end
				table.insert(list, 1, kind)
				while #list > 30 do table.remove(list) end
			end
			if w == "ch" then state.chOn = true else state.curOn = (kind ~= "default") end
			applyWhich(w)
			saveSoon()
			syncAll()
			closeGallery()
		end
		U.setImgCursor = function(w, id) choose(w, tostring(id), true) end
		local function buildGallery()
			local back = mk("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK, BackgroundTransparency = 0.45, Text = "", AutoButtonColor = false, Visible = false, ZIndex = 300 }, gui)
			local card = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(348, 440), BackgroundColor3 = BG, ZIndex = 301 }, gui)
			card.Visible = false
			corner(card, 18)
			acc(mk("UIStroke", { Thickness = 1.8, Color = WHITE, Transparency = 0.2 }, card), "Color")
			local scale = mk("UIScale", {}, card)
			gal.title = lab(card, "", 15, FONTK, TXT, UDim2.fromOffset(16, 10), UDim2.new(1, -60, 0, 24))
			local x = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 10), Size = UDim2.fromOffset(26, 26), BackgroundColor3 = SURF2, Text = "X", Font = FONTK, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false }, card)
			corner(x, 13)
			gal.body = mk("ScrollingFrame", { Position = UDim2.fromOffset(12, 46), Size = UDim2.new(1, -24, 1, -58), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, card)
			mk("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, gal.body)
			gal.back, gal.card, gal.scale = back, card, scale
			back.MouseButton1Click:Connect(function() click() closeGallery() end)
			x.MouseButton1Click:Connect(function() click() closeGallery() end)
		end
		local function tile(parent, w, kind, name, order, deletable)
			local K = KEYS[w]
			local sel = tostring(state[K.kind]) == tostring(kind)
			local b = mk("TextButton", { Size = UDim2.fromOffset(76, 86), BackgroundColor3 = SURF2, Text = "", AutoButtonColor = false, LayoutOrder = order }, parent)
			corner(b, 12)
			local st = mk("UIStroke", { Thickness = 2.2, Color = WHITE, Transparency = sel and 0 or 1 }, b)
			acc(st, "Color")
			local pv = mk("Frame", { Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 0, 52), BackgroundColor3 = INK, BorderSizePixel = 0 }, b)
			corner(pv, 8)
			drawGlyph(pv, kind, K.color and state[K.color] or "FFFFFF", 36)
			lab(b, name, 10, FONTB, sel and TXT or DIM, UDim2.fromOffset(2, 62), UDim2.new(1, -4, 0, 18), Enum.TextXAlignment.Center).TextTruncate = Enum.TextTruncate.AtEnd
			b.MouseButton1Click:Connect(function() click() choose(w, kind, deletable) end)
			if deletable then
				local d = mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -2, 0, 2), Size = UDim2.fromOffset(20, 20), BackgroundColor3 = C3(200, 70, 70), Text = "\u{D7}", Font = FONTK, TextSize = 14, TextColor3 = WHITE, AutoButtonColor = false, ZIndex = 5 }, b)
				corner(d, 10)
				d.MouseButton1Click:Connect(function()
					click()
					local list = state[K.saved]
					for i = #list, 1, -1 do if list[i] == kind then table.remove(list, i) end end
					saveSoon()
					refreshGallery()
				end)
			end
		end
		refreshGallery = function()
			local w = gal.which
			if not w or not gal.body then return end
			local K = KEYS[w]
			gal.title.Text = K.title
			for _, c in ipairs(gal.body:GetChildren()) do
				if c:IsA("GuiObject") then c:Destroy() end
			end
			local function section(t, order)
				lab(gal.body, t, 10, FONTK, DIM, nil, UDim2.new(1, 0, 0, 16)).LayoutOrder = order
			end
			local function grid(order)
				local g = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = order }, gal.body)
				mk("UIGridLayout", { CellSize = UDim2.fromOffset(76, 86), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder }, g)
				return g
			end
			section("BUILT-IN", 1)
			local g1 = grid(2)
			for i, o in ipairs(OPTS[w]) do tile(g1, w, o[1], o[2], i, false) end
			section("SAVED (your custom IDs)", 3)
			local saved = state[K.saved]
			if #saved == 0 then
				local l = lab(gal.body, "Nothing saved yet. Any custom ID you apply below is kept here.", 11, FONT, DIM, nil, UDim2.new(1, 0, 0, 30))
				l.LayoutOrder = 4
				l.TextWrapped = true
			else
				local g2 = grid(4)
				for i, id in ipairs(saved) do tile(g2, w, id, "ID " .. id:sub(1, 8), i, true) end
			end
			section("CUSTOM ID", 5)
			local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = SURF, LayoutOrder = 6 }, gal.body)
			corner(f, 10)
			local box = mk("TextBox", { Position = UDim2.fromOffset(8, 7), Size = UDim2.new(1, -108, 0, 26), BackgroundColor3 = SURF2, Text = "", PlaceholderText = "Image asset ID", PlaceholderColor3 = DIM, ClearTextOnFocus = false, Font = Enum.Font.Code, TextSize = 12, TextColor3 = TXT, TextXAlignment = Enum.TextXAlignment.Left }, f)
			corner(box, 6)
			mk("UIPadding", { PaddingLeft = UDim.new(0, 8) }, box)
			box:GetPropertyChangedSignal("Text"):Connect(function()
				local t = digits(box.Text)
				if #t > 19 then t = t:sub(1, 19) end
				if t ~= box.Text then box.Text = t end
			end)
			local ap = acc(mk("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 7), Size = UDim2.fromOffset(86, 26), Text = "Use & save", Font = FONTB, TextSize = 11, TextColor3 = INK, AutoButtonColor = false }, f))
			corner(ap, 6)
			ap.MouseButton1Click:Connect(function()
				click()
				local id = digits(box.Text)
				if #id < 5 then return end
				choose(w, id, true)
			end)
		end
		local function openGallery(w)
			if not gal.back then buildGallery() end
			gal.which = w
			local c = cam()
			local vp = c and c.ViewportSize or Vector2.new(1280, 720)
			gal.scale.Scale = math.clamp(math.min(vp.X * 0.94 / 348, vp.Y * 0.92 / 440), 0.55, 1.1)
			refreshGallery()
			gal.back.Visible = true
			gal.card.Visible = true
		end
		U.openGallery = openGallery

		-- ---------- rows in Settings > Display ----------
		task.defer(function()
			local p = subs and subs["Appearance"]
			if not p then return end
			local RB = ColorSequence.new({
				ColorSequenceKeypoint.new(0, C3(255, 60, 60)), ColorSequenceKeypoint.new(0.17, C3(255, 220, 40)), ColorSequenceKeypoint.new(0.34, C3(60, 230, 80)),
				ColorSequenceKeypoint.new(0.5, C3(40, 230, 240)), ColorSequenceKeypoint.new(0.67, C3(70, 90, 255)), ColorSequenceKeypoint.new(0.84, C3(240, 60, 240)), ColorSequenceKeypoint.new(1, C3(255, 60, 60)),
			})
			local function pickRow(order, label, w)
				local K = KEYS[w]
				local f = mk("TextButton", { Size = UDim2.new(1, 0, 0, 54), BackgroundColor3 = SURF, Text = "", AutoButtonColor = false, LayoutOrder = order }, p)
				corner(f, 10)
				lab(f, label, 12, FONTB, TXT, UDim2.fromOffset(10, 0), UDim2.new(0.4, 0, 1, 0))
				lab(f, "\u{25B8}", 14, FONTK, DIM, UDim2.new(1, -24, 0, 0), UDim2.fromOffset(16, 54))
				local pv = mk("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -30, 0.5, 0), Size = UDim2.fromOffset(42, 42), BackgroundColor3 = INK, BorderSizePixel = 0 }, f)
				corner(pv, 9)
				local nm = acc(lab(f, "", 11, FONTK, TXT, UDim2.new(0.38, 0, 0, 0), UDim2.new(0.62, -82, 1, 0), Enum.TextXAlignment.Right), "TextColor3")
				nm.TextTruncate = Enum.TextTruncate.AtEnd
				local function show()
					nm.Text = nameOf(w, state[K.kind])
					drawGlyph(pv, state[K.kind], state[K.color], 28)
				end
				syncs[#syncs + 1] = show
				show()
				f.MouseButton1Click:Connect(function() click() openGallery(w) end)
			end
			local function colorPickRow(order, label, w, title)
				local K = KEYS[w]
				local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = SURF, LayoutOrder = order }, p)
				corner(f, 10)
				lab(f, label, 12, FONTB, TXT, UDim2.fromOffset(10, 0), UDim2.new(0.45, 0, 1, 0))
				local wb = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(28, 28), BackgroundColor3 = WHITE, Text = "", AutoButtonColor = false }, f)
				corner(wb, 14)
				mk("UIGradient", { Rotation = 35, Color = RB }, wb)
				local prev = mk("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -46, 0.5, 0), Size = UDim2.fromOffset(64, 28), BorderSizePixel = 0, Text = "", AutoButtonColor = false }, f)
				corner(prev, 8)
				mk("UIStroke", { Color = WHITE, Transparency = 0.6, Thickness = 1 }, prev)
				local function show() prev.BackgroundColor3 = colorOf(state[K.color]) end
				task.spawn(function() while alive() do task.wait(0.15) if U.isDynColor(state[K.color]) then show() end end end)
				local function openIt()
					click()
					if not U.openPicker then return end
					U.openPicker(title, state[K.color], function(h)
						state[K.color] = h
						show()
						applyWhich(w)
						saveSoon()
					end)
				end
				wb.MouseButton1Click:Connect(openIt)
				prev.MouseButton1Click:Connect(openIt)
				syncs[#syncs + 1] = show
				show()
			end
			local function btnRow(order, text, fn)
				local b = mk("TextButton", { Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = SURF, Text = text, Font = FONTB, TextSize = 12, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = order }, p)
				corner(b, 10)
				b.MouseButton1Click:Connect(function() click() fn() end)
			end
			local ord = 40
			for _, c in ipairs(p:GetChildren()) do
				if c:IsA("GuiObject") then c.Parent = nil end
			end
			lab(p, "CROSSHAIR", 10, FONTK, DIM, nil, UDim2.new(1, 0, 0, 16)).LayoutOrder = ord
			switchRow(p, ord + 1, "Enable crosshair", "chOn", function() applyCrosshair() end)
			pickRow(ord + 2, "Crosshair style", "ch")
			colorPickRow(ord + 3, "Crosshair color", "ch", "Crosshair color")
			sliderRow(p, ord + 4, "Crosshair size", 8, 80, function() return tonumber(state.chSize) or 24 end, function(v)
				state.chSize = math.floor(v) applyCrosshair() saveSoon()
			end, function(v) return math.floor(v) .. "px" end, p)
			sliderRow(p, ord + 5, "Crosshair X offset", -200, 200, function() return tonumber(state.chX) or 0 end, function(v)
				state.chX = math.floor(v) applyCrosshair() saveSoon()
			end, function(v) return math.floor(v) .. "px" end, p)
			sliderRow(p, ord + 6, "Crosshair Y offset", -200, 200, function() return tonumber(state.chY) or 0 end, function(v)
				state.chY = math.floor(v) applyCrosshair() saveSoon()
			end, function(v) return math.floor(v) .. "px" end, p)
			switchRow(p, ord + 6, "Pulse", "chPulse", function() end)
			switchRow(p, ord + 7, "Spin", "chSpin", function() end)
			switchRow(p, ord + 8, "Rainbow", "chRainbow", function() end)
			btnRow(ord + 9, "Reset crosshair", resetCrosshair)

			lab(p, "CURSOR (follows mouse)", 10, FONTK, DIM, nil, UDim2.new(1, 0, 0, 16)).LayoutOrder = ord + 10
			switchRow(p, ord + 11, "Enable custom cursor", "curOn", function() applyCursor() end)
			pickRow(ord + 12, "Cursor style", "cur")
			colorPickRow(ord + 13, "Cursor color", "cur", "Cursor color")
			sliderRow(p, ord + 14, "Cursor size", 8, 64, function() return tonumber(state.curSize) or 32 end, function(v)
				state.curSize = math.floor(v) applyCursor() saveSoon()
			end, function(v) return math.floor(v) .. "px" end, p)
			switchRow(p, ord + 15, "Pulse", "curPulse", function() end)
			switchRow(p, ord + 16, "Spin", "curSpin", function() end)
			switchRow(p, ord + 17, "Rainbow", "curRainbow", function() end)
			btnRow(ord + 18, "Reset cursor", resetCursor)

			lab(p, "SHIFTLOCK", 10, FONTK, DIM, nil, UDim2.new(1, 0, 0, 16)).LayoutOrder = ord + 19
			switchRow(p, ord + 20, "Shiftlock button", "slOn", function() if U.slApply then U.slApply() end end)
			local function artRow(order, label, key)
				local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 54), BackgroundColor3 = SURF, LayoutOrder = order }, p)
				corner(f, 10)
				lab(f, label, 12, FONTB, TXT, UDim2.fromOffset(10, 4), UDim2.new(1, -20, 0, 20))
				local tb = mk("TextBox", { Position = UDim2.fromOffset(10, 26), Size = UDim2.new(1, -20, 0, 22), BackgroundColor3 = SURF2, Text = "", PlaceholderText = "Image link or asset id (empty = default)", PlaceholderColor3 = DIM, Font = FONT, TextSize = 11, TextColor3 = TXT, ClearTextOnFocus = false, TextTruncate = Enum.TextTruncate.AtEnd }, f)
				corner(tb, 7)
				local function show() tb.Text = tostring(state[key] or "") end
				syncs[#syncs + 1] = show
				show()
				tb.FocusLost:Connect(function()
					state[key] = (tb.Text:gsub("%s", ""))
					if U.slApply then U.slApply() end
				end)
			end
			artRow(ord + 21, "Shiftlock button icon", "slBtnImg")
			artRow(ord + 22, "Shiftlock crosshair", "slCrossImg")
			sliderRow(p, ord + 23, "Shiftlock crosshair size", 4, 48, function() return tonumber(state.slCrossPx) or 16 end, function(v)
				state.slCrossPx = math.floor(v) if U.slApply then U.slApply() end
			end, function(v) return math.floor(v) .. "px" end, p)
		end)
	end
	U.stage(0.3)
	__rvT1_3.__buildCrosshair()

	-- ===== Region server (di dalam UI, bawah tengah) =====
	__rvT1_3.regionBtn = mk("TextButton", {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -24, 1, -4),
		Size = UDim2.fromOffset(300, 20),
		BackgroundTransparency = 1,
		Text = "Server: …",
		Font = FONT,
		TextSize = 11,
		TextColor3 = Color3.fromRGB(220, 225, 235),
		TextXAlignment = Enum.TextXAlignment.Right,
		AutoButtonColor = false,
		ZIndex = 30,
	}, panel)
	local regionPop = mk("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(310, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = BG,
		Visible = false,
		ZIndex = 210,
	}, gui)
	corner(regionPop, 10)
	mk("UIStroke", { Color = WHITE, Transparency = 0.55, Thickness = 1.2 }, regionPop)
	mk("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, regionPop)
	mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, regionPop)
	lab(regionPop, "SERVER INFO", 12, FONTK, TXT, nil, UDim2.new(1, 0, 0, 18)).LayoutOrder = 0
	local regionBody = lab(regionPop, "Loading server info…", 11, FONT, DIM, nil, UDim2.new(1, 0, 0, 120))
	regionBody.TextWrapped = true
	regionBody.TextYAlignment = Enum.TextYAlignment.Top
	regionBody.LayoutOrder = 1
	local regionCopy = mk("TextButton", {
		Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = SURF, Text = "Copy PlaceId + JobId",
		Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = 2,
	}, regionPop)
	corner(regionCopy, 8)
	__rvT1_3.regionClose = mk("TextButton", { Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = SURF2, Text = "Close", Font = FONTB, TextSize = 11, TextColor3 = TXT, AutoButtonColor = false, LayoutOrder = 3 }, regionPop)
	corner(__rvT1_3.regionClose, 8)
	__rvT1_3.regionClose.MouseButton1Click:Connect(function() click() regionPop.Visible = false end)
	regionCopy.MouseButton1Click:Connect(function()
		click()
		local t = "PlaceId: " .. tostring(game.PlaceId) .. "\nJobId: " .. tostring(game.JobId or "")
		local ok = false
		pcall(function()
			if setclipboard then setclipboard(t) ok = true
			elseif toclipboard then toclipboard(t) ok = true end
		end)
		regionCopy.Text = ok and "Copied!" or "Clipboard not supported"
		task.delay(1.5, function() if regionCopy.Parent then regionCopy.Text = "Copy PlaceId + JobId" end end)
	end)
	local regionInfo = { region = "…", label = nil, city = "?", state = "", country = "?", cc = "", ip = "?", ping = nil, loaded = false, src = "", note = "", est = nil }
	U.srvRegion = regionInfo
	function __rvT1_3.refreshPing()
		pcall(function()
			local ok, v = pcall(function() return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() end)
			if ok and type(v) == "number" then regionInfo.ping = v end
			if U.pingStat then
				local a = U.pingStat()
				if a then regionInfo.ping = a end
			end
		end)
	end
	-- estimate from ping + your location; override=true if that is the only source
	function __rvT1_3.applyEstimate(override)
		local est = U.serverEstimate and U.serverEstimate(regionInfo.ping)
		if not est or not est[1] then return false end
		regionInfo.est = est
		if override then
			local d = est[1].dc
			regionInfo.city, regionInfo.state, regionInfo.country, regionInfo.cc = d.c, d.r or "", d.n, d.cc
			regionInfo.region = d.c .. ", " .. d.n
			regionInfo.src = "est"
		end
		return true
	end
	local function paintRegion()
		local job = tostring(game.JobId or "")
		local shortJob = (#job > 18) and (job:sub(1, 14) .. "…") or (job ~= "" and job or "(empty)")
		if regionInfo.src == "est" then __rvT1_3.applyEstimate(true) end
		local where, labelTxt
		if regionInfo.src == "dc" or regionInfo.src == "geoip" then
			where = regionInfo.city .. (regionInfo.state ~= "" and (", " .. regionInfo.state) or "") .. ", " .. regionInfo.country
			labelTxt = regionInfo.city .. ", " .. regionInfo.country
		elseif regionInfo.src == "est" then
			where = "~ " .. regionInfo.city .. ", " .. regionInfo.country
			labelTxt = "~ " .. regionInfo.city .. ", " .. regionInfo.country
		else
			where = tostring(regionInfo.region or "…")
			labelTxt = where
		end
		regionInfo.label = labelTxt
		local pavg = U.pingStat and U.pingStat()
		__rvT1_3.regionBtn.Text = "Server: " .. labelTxt .. (pavg and ("  ·  " .. pavg .. " ms") or "")
		local srcTxt = ({ dc = "Roblox data center table (IP match) {i:check}", geoip = "geo-IP (may be off for Roblox IPs)", est = "estimate from ping + your location" })[regionInfo.src] or "…"
		local pingStr = "?"
		if U.pingStat then
			local a, mn, mx = U.pingStat()
			if a then pingStr = string.format("%d ms (min %d / maks %d)", a, mn, mx) end
		elseif regionInfo.ping then
			pingStr = math.floor(regionInfo.ping + 0.5) .. " ms"
		end
		local srvType = (game.PrivateServerId ~= "" and (game.PrivateServerOwnerId ~= 0 and "Private (VIP)" or "Reserved")) or "Public"
		local up = math.floor(workspace.DistributedGameTime)
		local upStr = string.format("%d:%02d:%02d", math.floor(up / 3600), math.floor(up % 3600 / 60), up % 60)
		local maxP = tostring(Players.MaxPlayers or "?")
		local lines = {
			"Server location: " .. where,
			"Country: " .. tostring(regionInfo.country) .. (regionInfo.cc ~= "" and (" (" .. regionInfo.cc .. ")") or ""),
			"Kota data center: " .. tostring(regionInfo.city),
			"Source: " .. srcTxt,
		}
		if regionInfo.ip and regionInfo.ip ~= "?" then lines[#lines + 1] = "IP server: " .. regionInfo.ip end
		if regionInfo.est and regionInfo.src ~= "dc" then
			local alt = {}
			for _, e in ipairs(regionInfo.est) do alt[#alt + 1] = string.format("%s (~%d ms)", e.dc.c, math.floor(e.est + 0.5)) end
			lines[#lines + 1] = "Candidates from ping: " .. table.concat(alt, " · ")
		end
		lines[#lines + 1] = "PlaceId: " .. tostring(game.PlaceId)
		lines[#lines + 1] = "JobId: " .. shortJob
		lines[#lines + 1] = "Players here: " .. tostring(#Players:GetPlayers()) .. " / " .. maxP
		lines[#lines + 1] = "Tipe server: " .. srvType .. "  ·  v" .. tostring(game.PlaceVersion)
		lines[#lines + 1] = "Umur server: " .. upStr
		lines[#lines + 1] = "Your ping: " .. pingStr
		if regionInfo.note and regionInfo.note ~= "" then
			lines[#lines + 1] = "Notes: " .. tostring(regionInfo.note)
		end
		regionBody.Text = table.concat(lines, "\n")
		regionBody.Size = UDim2.new(1, 0, 0, 16 * #lines + 8)
	end
	task.spawn(function()
		__rvT1_3.refreshPing()
		regionInfo.region = "Loading…"
		regionInfo.note = "Fetching server data center IP…"
		paintRegion()
		local geo, err
		local jid = tostring(game.JobId or "")
		if jid == "" then
			err = "JobId empty (Studio / local server)"
		elseif not U.serverGeoFn then
			err = "geo module not ready"
		else
			-- retry beberapa kali (join-game kadang butuh cookie/csrf)
			for try = 1, 3 do
				geo, err = U.serverGeoFn(jid, game.PlaceId)
				if type(geo) == "table" and geo.city and geo.city ~= "?" and geo.city ~= "" then break end
				task.wait(0.6)
			end
		end
		__rvT1_3.refreshPing()
		local conflict
		if type(geo) == "table" and tonumber(geo.lat) and U.serverValidate and not U.serverValidate(geo.lat, geo.lon) then
			-- IP points to a location impossible with your ping (Roblox geo-IP is often wrong = "America")
			conflict = tostring(geo.city) .. ", " .. tostring(geo.country)
			if geo._src == "geoip" then geo = nil end
		end
		if type(geo) == "table" and geo.city and geo.city ~= "?" and geo.city ~= "" then
			regionInfo.country = tostring(geo.country or "?")
			regionInfo.cc = tostring(geo.countryCode or "")
			regionInfo.city = tostring(geo.city)
			regionInfo.state = tostring(geo.regionName or "")
			if regionInfo.state:find("^IP ") then regionInfo.state = "" end
			regionInfo.ip = tostring(geo._ip or "?")
			regionInfo.src = geo._src or "geoip"
			regionInfo.loaded = true
			regionInfo.region = regionInfo.city .. ", " .. regionInfo.country
			if regionInfo.src == "dc" then
				regionInfo.note = "Game server data center location (not your phone/PC location)" .. (conflict and " · ping does not match, check candidates" or "")
			else
				regionInfo.note = "Server IP is not in the DC table; geo-IP sometimes points to another city"
				__rvT1_3.applyEstimate(false)
			end
		else
			if type(geo) == "table" and geo._ip then regionInfo.ip = tostring(geo._ip) end
			if __rvT1_3.applyEstimate(true) then
				regionInfo.note = (conflict and ("Geo-IP menunjuk " .. conflict .. " but your ping to there is impossible, so a ping-based estimate is used. ") or "") .. tostring(err or "DC IP not readable") .. " · pasang cookie di Creator → Find supaya akurat"
			else
				regionInfo.region = "Not readable yet"
				regionInfo.note = tostring(err or "DC IP not readable") .. " · your location is also not readable"
			end
		end
		paintRegion()
	end)
	paintRegion()
	-- periodically update players / ping while the popup is open
	task.spawn(function()
		while alive() and gui and gui.Parent do
			task.wait(2)
			__rvT1_3.refreshPing()
			paintRegion()
		end
	end)
	function __rvT1_3.toggleRegionPop()
		click()
		regionPop.Visible = not regionPop.Visible
		if regionPop.Visible then paintRegion() end
	end
	__rvT1_3.regionBtn.MouseButton1Click:Connect(__rvT1_3.toggleRegionPop)
	U.toggleRegionPop = __rvT1_3.toggleRegionPop

	setTab(1)
	applyFilter()
	refresh()
	__rvT1_3.holder, __rvT1_3.panel, __rvT1_3.header, __rvT1_3.body, __rvT1_3.openBtn = holder, panel, header, body, openBtn
	__rvT1_3.pageFx, __rvT1_3.pageSet, __rvT1_3.pageTools, __rvT1_3.destroyBtn, __rvT1_3.bgImg = pageFx, pageSet, pageTools, destroyBtn, bgImg
	__rvT1_3.subs, __rvT1_3.navBtns, __rvT1_3.hud, __rvT1_3.day = subs, navBtns, hud, day
	__rvT1_3.getCreator = function() return pageCreator end
	__rvT1_3.renderCreator = function() if renderCreator then renderCreator() end end
	__rvT1_1.guard("window shell", __rvT1_1.velaShell, __rvT1_3, U, state)
end
__rvT3_1.setLang()
__rvT1_1.guard("build UI", __rvT1_1.buildUI)
-- native Roblox "join this community" prompt (same popup games use). Falls back to copying the link.
function U.joinCommunity(manual)
	task.spawn(function()
		local member = false
		pcall(function() member = game:GetService("Players").LocalPlayer:IsInGroup(CONFIG.COMMUNITY_ID) end)
		if member then
			if manual then pcall(U.note, "Thanks for being part of the community!") end
			return
		end
		local ok, res = pcall(function() return game:GetService("GroupService"):PromptJoinAsync(CONFIG.COMMUNITY_ID) end)
		if ok then
			local s = tostring(res)
			if s:find("AlreadyMember") then
				if manual then pcall(U.note, "Thanks for being part of the community!") end
			elseif s:find("JoinRequestPending") then pcall(U.note, "Join request sent. Waiting for approval.")
			elseif s:find("Joined") then pcall(U.note, "Welcome to the community!")
			elseif manual then pcall(U.note, "Join prompt closed.") end
			return
		end
		if not manual then return end
		pcall(function() if setclipboard then setclipboard(CONFIG.COMMUNITY_URL) end end)
		pcall(function() game:GetService("GuiService"):OpenBrowserWindow(CONFIG.COMMUNITY_URL) end)
		pcall(U.note, "Could not open the join prompt here. Community link copied: " .. CONFIG.COMMUNITY_URL)
	end)
end

-- ask once per run, as soon as the loading screen is gone
task.spawn(function()
	local t0 = os.clock()
	while os.clock() - t0 < 60 do
		local found = false
		pcall(function()
			local host = (gethui and gethui()) or game:GetService("CoreGui")
			found = host:FindFirstChild("RVLoading") ~= nil
		end)
		if not found and os.clock() - t0 > 2 then break end
		task.wait(0.5)
	end
	U.joinCommunity(false)
	U.joinAsked = true
end)

------------------------------------------------------------------
-- PIPELINE
------------------------------------------------------------------
__rvT1_1.TIERS = { [2] = "DOUBLE KILL", [3] = "TRIPLE KILL", [4] = "QUADRA KILL", [5] = "RAMPAGE", [6] = "UNSTOPPABLE", [8] = "GODLIKE", [10] = "LEGENDARY" }
function __rvT1_1.tierName(n)
	local best
	for k in pairs(__rvT1_1.TIERS) do
		if k <= n and (not best or k > best) then best = k end
	end
	return best and __rvT1_1.TIERS[best]
end

local combo, lastKill, lastPick, active = 0, 0, nil, 0
local recent = setmetatable({}, { __mode = "k" })

function __rvT1_1.pickName()
	if not state.random then return state.selected end
	local pool = {}
	for _, e in ipairs(EFFECTS) do
		if state.cat == "ALL" or (state.cat == "FAV" and favs[e.name]) or e.cat == state.cat then pool[#pool + 1] = e.name end
	end
	if #pool == 0 then return state.selected end
	local n
	repeat n = pool[R(1, #pool)] until n ~= lastPick or #pool < 2
	lastPick = n
	return n
end

-- UNIVERSAL AURA: cinematic layer on top of ALL effects -------------------
function __rvT1_1.auraPass(color, pos, gp)
	local bright = color:Lerp(WHITE, 0.45)
	-- tint layar + saturasi
	local cc = tagged("ColorCorrectionEffect")
	cc.TintColor, cc.Saturation, cc.Contrast = WHITE:Lerp(color, 0.35), 0.35, 0.12
	cc.Parent = Lighting
	tween(cc, 1.7, { TintColor = WHITE, Saturation = 0, Contrast = 0 }, Enum.EasingStyle.Sine)
	Debris:AddItem(cc, 2)
	-- flash dasar
	local f = sphere(pos, WHITE, 11 * state.intensity, 0.35, 0.1)
	light(pos, color, 6, 30, 0.9)
	-- cakram cahaya di tanah
	local disc = fxPart(Enum.PartType.Cylinder, V3(0.2, 3, 3), color, CFrame.new(gp) * ANG(0, 0, PI / 2), 0.35, Enum.Material.Neon, 3)
	tween(disc, 1.2, { Size = V3(0.15, 16, 16), Transparency = 1 }, Enum.EasingStyle.Quint)
	ring(gp, bright, 26, 0.9, 0.2)
	ring(gp + UP * 0.1, color, 16, 1.2, 0.3)
	-- sinar tipis ke langit
	local beam = fxPart(Enum.PartType.Block, V3(1.2, 80, 1.2), bright, CFrame.new(gp + UP * 40), 0.3, Enum.Material.Neon, 2)
	tween(beam, 1.4, { Size = V3(0.1, 80, 0.1), Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	-- streak anamorphic horizontal menghadap kamera
	local c = cam()
	local look = c and c.CFrame or CFrame.new(pos + V3(0, 0, 20))
	local right = look.RightVector
	local streak = fxPart(Enum.PartType.Block, V3(3, 0.35, 0.2), WHITE, CFrame.lookAt(pos, pos + look.LookVector * -1, UP), 0.05, Enum.Material.Neon, 2)
	tween(streak, 0.6, { Size = V3(48, 0.05, 0.1), Transparency = 1 }, Enum.EasingStyle.Quint)
	-- orb jiwa spiral naik
	for i = 1, I(7) do
		task.spawn(function()
			local a0 = (i / 7) * PI * 2
			local o = fxPart(Enum.PartType.Ball, ONE * R(4, 7) / 10, i % 2 == 0 and color or bright, CFrame.new(gp), 0.1, Enum.Material.Neon, 3)
			local t0 = os.clock()
			while o.Parent do
				local t = os.clock() - t0
				if t > 1.8 then break end
				local a = a0 + t * 4
				local rad_ = 1.5 + t * 1.2
				o.CFrame = CFrame.new(pos + V3(math.cos(a) * rad_, -2 + t * 7, math.sin(a) * rad_))
				o.Transparency = math.clamp(t / 1.8, 0.1, 1)
				task.wait()
			end
			if o.Parent then o:Destroy() end
		end)
	end
	-- falling sparks
	burst(pos + UP * 4, { Color = ColorSequence.new(bright, color), Texture = TEX_SPARK, Size = NS(0.7, 0), Lifetime = NumberRange.new(0.8, 1.6), Speed = NumberRange.new(14, 34), Acceleration = V3(0, -22, 0), LightEmission = 1 }, 30)
end

local function fire(char, pos, name, useGhost)
	local e = byName[name]
	if not e then return end
	local gp = V3(pos.X, __rvT1_1.groundY(pos, char) + 0.12, pos.Z)
	local target = char
	if useGhost then target = __rvT1_1.makeGhost(char) or char end
	__rvT1_1.kick(e.color, pos, gp)
	if state.polish ~= false and active <= 4 then pcall(__rvT1_1.polishKill, e.color, pos, gp) end
	if state.aura then task.spawn(__rvT1_1.auraPass, e.color, pos, gp) end
	vignette(e.color)
	cinema(1.9)
	task.spawn(function()
		__rvT1_1.setCtx(name)
		active += 1
		playSlot("start", 1.4, 1, true)
		local fn = (active > 5) and __rvT1_1.quick or e.fn
		local ok, err = pcall(fn, target, pos, gp)
		if not ok then pcall(function() end) end
		playSlot("finish")
		active -= 1
	end)
end

local function play(char, pos)
	if recent[char] and os.clock() - recent[char] < 3 then return end
	recent[char] = os.clock()
	local name = __rvT1_1.pickName()
	local e = byName[name]
	if os.clock() - lastKill < 4 then combo += 1 else combo = 1 end
	lastKill = os.clock()
	state.kills += 1
	saveSoon()
	__rvT4_1.updateKills()
	local pl = Players:GetPlayerFromCharacter(char)
	local hum0 = char:FindFirstChildOfClass("Humanoid")
	local who = pl and pl.DisplayName or ((hum0 and hum0.DisplayName ~= "") and hum0.DisplayName or char.Name)
	announce(__rvT1_1.tierName(combo) or T("ELIMINATED"), string.upper(who) .. "  \u{2022}  " .. string.upper(name) .. (combo > 1 and ("   x" .. combo) or ""), e.color)
	if U.killLog then pcall(U.killLog, who, name, char) end
	addFeed(who, e)
	popup(pos, string.upper(who), e.color, 24, "skull")
	fire(char, pos, name, true)
	if U.kfxPublish then pcall(U.kfxPublish, name, char, pos) end
	if combo >= 3 then
		local c2 = e.color
		task.delay(0.35, function()
			rays(pos, { c2, WHITE }, 40, 52, 0.9)
			flash(c2, 0.4, 0.4)
			punch(10, 0.4)
		end)
	end
end

------------------------------------------------------------------
-- TEST DUMMY
------------------------------------------------------------------
function __rvT1_1.makeDummy(cf)
	local m = Instance.new("Model")
	m.Name = "FXDummy"
	local function part(name, size, offset, color)
		local p = Instance.new("Part")
		p.Name, p.Size, p.Anchored, p.CanCollide, p.Color = name, size, true, false, color
		p.Material = Enum.Material.SmoothPlastic
		p.CFrame = cf * CFrame.new(offset)
		p.Parent = m
	end
	local skin, shirt, pants = C3(245, 205, 48), C3(13, 105, 172), C3(80, 200, 90)
	part("Head", V3(2, 1, 1), V3(0, 1.5, 0), skin)
	part("Torso", V3(2, 2, 1), ZERO, shirt)
	part("Left Arm", V3(1, 2, 1), V3(-1.5, 0, 0), skin)
	part("Right Arm", V3(1, 2, 1), V3(1.5, 0, 0), skin)
	part("Left Leg", V3(1, 2, 1), V3(-0.5, -2, 0), pants)
	part("Right Leg", V3(1, 2, 1), V3(0.5, -2, 0), pants)
	m.Parent = fxFolder
	Debris:AddItem(m, 10)
	return m, m.Torso.Position
end

-- kill effects of other script users (broadcast via the database), only if near us
U.kfxRemote = function(name, victimName, pos)
	if state.peerFx == false or not byName[name] then return end
	local mine = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if mine and (mine.Position - pos).Magnitude > 250 then return end
	if os.clock() - (U.lastKfxIn or 0) < 1.5 then return end
	U.lastKfxIn = os.clock()
	local vic = (type(victimName) == "string" and victimName ~= "") and workspace:FindFirstChild(victimName) or nil
	if vic and vic:FindFirstChildOfClass("Humanoid") and vic ~= player.Character then
		fire(vic, pos, name, true)
	else
		local dummy, p2 = __rvT1_1.makeDummy(CFrame.new(pos))
		fire(dummy, pos, name, false)
	end
end

__rvT1_1.fxFolderRef = fxFolder
function __rvT1_1.previewFx()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local name = state.selected
	if not root or not byName[name] then return nil end
	local P = root.Position + V3(0, 1500, 0)
	local dummy, pos = __rvT1_1.makeDummy(CFrame.new(P))
	fire(dummy, pos, name, false)
	return P
end
testEffect = function()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local flat = V3(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
	if flat.Magnitude < 0.01 then flat = V3(0, 0, -1) end
	local dummy, pos = __rvT1_1.makeDummy(CFrame.new(root.Position + flat.Unit * 18))
	local name = __rvT1_1.pickName()
	local e = byName[name]
	announce(T("TEST"), string.upper(name), e.color)
	fire(dummy, pos, name, false)
end

------------------------------------------------------------------
-- KILL DETECTION (player + NPC)
------------------------------------------------------------------
__rvT1_1.lastAttack = 0
__rvT6_1.hitByMe = setmetatable({}, { __mode = "k" })
local function markAttack() __rvT1_1.lastAttack = os.clock() end
__rvT1_1.NOT_ATTACK = { W = true, A = true, S = true, D = true, Space = true, LeftShift = true, K = true, T = true, M = true, Up = true, Down = true, Left = true, Right = true, Tab = true, Escape = true, Slash = true, LeftBracket = true, RightBracket = true }
function __rvT1_1.hookTool(tool)
	if tool:IsA("Tool") then bind(tool.Activated, markAttack) end
end
local function hookChar(char)
	for _, c in ipairs(char:GetChildren()) do __rvT1_1.hookTool(c) end
	bind(char.ChildAdded, __rvT1_1.hookTool)
end
if player.Character then hookChar(player.Character) end
bind(player.CharacterAdded, hookChar)
bind(UserInputService.InputBegan, function(input, processed)
	local t = input.UserInputType
	if overUI and overUI(input.Position) then return end
	if t == Enum.UserInputType.Touch then
		markAttack()
	elseif t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.MouseButton2 then
		if not processed then markAttack() end
	elseif t == Enum.UserInputType.Keyboard and not processed and not __rvT1_1.NOT_ATTACK[input.KeyCode.Name] then
		markAttack()
	end
end)

-- is this target really the one I'm attacking (near / aimed by mouse / exactly at the crosshair)
function __rvT1_1.aimingAt(char)
	local myChar = player.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char.PrimaryPart
	if not myRoot or not root then return false end
	local d = (root.Position - myRoot.Position).Magnitude
	if d <= 14 then return true end
	if d > 450 then return false end
	local ok, tgt = pcall(function() return player:GetMouse().Target end)
	if ok and tgt and tgt:IsDescendantOf(char) then return true end
	local c = cam()
	if c then
		local dir = root.Position - c.CFrame.Position
		if dir.Magnitude > 0.1 then
			local ang = math.deg(math.acos(math.clamp(c.CFrame.LookVector:Dot(dir.Unit), -1, 1)))
			if ang < 7 then return true end
		end
	end
	return false
end

function __rvT1_1.trigger(char, hum)
	if state.mode == 4 then return end -- Target "NONE": efek kill dimatikan
	if char == player.Character then return end
	local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char.PrimaryPart
	local pos = root and root.Position
	if not pos then
		local ok, pv = pcall(function() return char:GetPivot().Position end)
		if ok then pos = pv end
	end
	if not pos then return end

	local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local dist = myRoot and (pos - myRoot.Position).Magnitude or math.huge

	local yes
	local tag = hum:FindFirstChild("creator")
	local credit = tag and tag.Value
	if credit == player then
		yes = true
	elseif state.mode == 1 then
		-- "My kills": it must be me who just hit them, and no other player is recorded as the killer
		local other = credit ~= nil and credit ~= player
		yes = (not other) and (__rvT6_1.hitByMe[hum] ~= nil) and (os.clock() - __rvT6_1.hitByMe[hum] < 3.5)
	elseif state.mode == 2 then
		yes = dist <= state.range
	else
		yes = true
	end
	if yes then play(char, pos) end
end

local watched = {}
local function watch(hum)
	if watched[hum] then return end
	local char = hum.Parent
	if not char or not char:IsA("Model") then return end
	watched[hum] = true
	local done = hum.Health <= 0
	bind(hum.Died, function()
		if done then return end
		done = true
		__rvT1_1.trigger(char, hum)
	end)
	local lastH = hum.Health
	bind(hum.HealthChanged, function(h)
		if h < lastH and h >= 0 and char ~= player.Character and os.clock() - __rvT1_1.lastAttack < 1.2 then
			local tg = hum:FindFirstChild("creator")
			local cr = tg and tg.Value
			if (cr == nil or cr == player) and __rvT1_1.aimingAt(char) then __rvT6_1.hitByMe[hum] = os.clock() end
		end
		lastH = h
		if h > 0 then
			done = false
		elseif not done then
			done = true
			__rvT1_1.trigger(char, hum)
		end
	end)
end

for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("Humanoid") then watch(d) end
end
bind(workspace.DescendantAdded, function(d)
	if d:IsA("Humanoid") then task.defer(watch, d) end
end)

task.spawn(function()
	local idx = 0
	while alive() and gui and gui.Parent do
		if state.showcase then
			idx = idx % #EFFECTS + 1
			state.selected = EFFECTS[idx].name
			refresh()
			testEffect()
			task.wait(7)
		else
			task.wait(0.5)
		end
	end
end)



do
	function __rvT1_1.execCheck()
		local nm = "Unknown"
		pcall(function()
			if identifyexecutor then
				local a, b = identifyexecutor()
				nm = tostring(a or "Unknown")
				if b and tostring(b) ~= "" then nm = nm .. " " .. tostring(b) end
			elseif getexecutorname then nm = tostring(getexecutorname()) end
		end)
		local low = nm:lower()
		local weak = false
		for _, w in ipairs({ "xeno", "solara", "jjsploit", "temple", "krnl", "fluxus", "electron", "oxygen", "evon", "unknown" }) do
			if low:find(w, 1, true) then weak = true break end
		end
		local miss = {}
		local caps = { { "hookmetamethod", hookmetamethod }, { "request", request or http_request or (syn and syn.request)}, { "writefile", writefile }, { "getcustomasset", getcustomasset or getsynasset }, { "Drawing", Drawing }, { "getconnections", getconnections }, { "firetouchinterest", firetouchinterest } }
		for _, c in ipairs(caps) do if c[2] == nil then miss[#miss + 1] = c[1] end end
		U.executor = nm
		local LINK = "https://projectreal.gg"
		local function copyLink()
			local ok = false
			pcall(function() if setclipboard then setclipboard(LINK) ok = true elseif toclipboard then toclipboard(LINK) ok = true end end)
			if ok then U.toast("Link copied", "projectreal.gg copied. Paste in a browser to download Real Executor.") else U.toast("Link Real Executor", LINK) end
		end
		task.wait(3)
		if not alive() then return end
		if weak or #miss >= 3 then
			local why = weak and "This executor has poor support" or ("Missing executor features: " .. table.concat(miss, ", "))
			U.toast("Executor: " .. nm, why .. ". The script may not run or may be unstable. Real Executor (projectreal.gg) is recommended.", "warn", {
				{ label = "Copy Real link", primary = true, fn = copyLink },
				{ label = "Close", fn = function() end },
			})
		else
			U.toast("Executor: " .. nm, "Executor supported. All main features are safe to use.", "info")
		end
	end
	task.spawn(function() pcall(__rvT1_1.execCheck) end)
end

_G.__rvReady = true
pcall(function() if getgenv then getgenv().__rvReady = true end end)
pcall(function() local L = _G.__rvLoad or (getgenv and getgenv().__rvLoad) if L then L.finish() end end)

end,function(e) return tostring(e).."\n"..tostring(debug.traceback()) end,...)
if not __rvOk then
	local mine = false
	pcall(function() mine = __rvCrash.creators[game:GetService("Players").LocalPlayer.UserId] == true end)
	if not mine and __rvCrash.send then
		pcall(__rvCrash.send, "start failed: " .. tostring(__rvErr))
		pcall(function() local L=_G.__rvLoad or (getgenv and getgenv().__rvLoad) if L then L.finish() end end)
		pcall(function()
			game:GetService("StarterGui"):SetCore("SendNotification", { Title = "RenVersal", Text = "Could not start. The developer has been told, please try again later.", Duration = 8 })
		end)
		return
	end
	pcall(function() warn("[RenVersal] ERROR: "..tostring(__rvErr)) end)
	pcall(function() print("[RenVersal] ERROR: "..tostring(__rvErr)) end)
	pcall(function() if setclipboard then setclipboard(tostring(__rvErr)) elseif toclipboard then toclipboard(tostring(__rvErr)) end end)
	pcall(function() local L=_G.__rvLoad or (getgenv and getgenv().__rvLoad) if L then L.finish() end end)
	pcall(function()
		local sg=Instance.new("ScreenGui")
		sg.Name="RenVersalError" sg.ResetOnSpawn=false sg.DisplayOrder=2147483000
		local ok=pcall(function() sg.Parent=(gethui and gethui()) or game:GetService("CoreGui") end)
		if not ok or not sg.Parent then sg.Parent=game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui") end
		local f=Instance.new("Frame") f.AnchorPoint=Vector2.new(0.5,0.5) f.Position=UDim2.fromScale(0.5,0.5) f.Size=UDim2.new(0.9,0,0,230) f.BackgroundColor3=Color3.fromRGB(24,10,14) f.Parent=sg
		Instance.new("UICorner",f).CornerRadius=UDim.new(0,12)
		local t=Instance.new("TextLabel") t.BackgroundTransparency=1 t.Position=UDim2.fromOffset(12,8) t.Size=UDim2.new(1,-24,0,20) t.Font=Enum.Font.GothamBold t.TextSize=14 t.TextColor3=Color3.fromRGB(255,120,120) t.TextXAlignment=Enum.TextXAlignment.Left t.Text="RenVersal failed to start - send this text (already copied)" t.Parent=f
		local b=Instance.new("TextBox") b.Position=UDim2.fromOffset(12,34) b.Size=UDim2.new(1,-24,1,-80) b.BackgroundColor3=Color3.fromRGB(14,8,10) b.TextColor3=Color3.fromRGB(255,225,225) b.Font=Enum.Font.Code b.TextSize=11 b.TextWrapped=true b.MultiLine=true b.ClearTextOnFocus=false b.TextXAlignment=Enum.TextXAlignment.Left b.TextYAlignment=Enum.TextYAlignment.Top b.Text=tostring(__rvErr):sub(1,1800) b.Parent=f
		local x=Instance.new("TextButton") x.AnchorPoint=Vector2.new(1,1) x.Position=UDim2.new(1,-12,1,-10) x.Size=UDim2.fromOffset(80,28) x.Text="Close" x.Font=Enum.Font.GothamBold x.TextSize=12 x.BackgroundColor3=Color3.fromRGB(60,30,36) x.TextColor3=Color3.new(1,1,1) x.Parent=f
		x.MouseButton1Click:Connect(function() sg:Destroy() end)
	end)
end