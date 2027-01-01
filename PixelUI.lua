--[[
	PixelUI - pixel-art UI library for Roblox (no asset uploads, every sprite is drawn with Frames)
	Load: local PixelUI = loadstring(game:HttpGet(RAW_URL))()
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer

local rgb = Color3.fromRGB

local PixelUI = {}

PixelUI.Theme = {
	Window = rgb(34, 22, 66),
	Panel = rgb(30, 19, 58),
	Row = rgb(44, 28, 84),
	Border = rgb(94, 62, 172),
	BorderDim = rgb(70, 47, 128),
	Accent = rgb(130, 70, 232),
	AccentLight = rgb(166, 112, 255),
	Selected = rgb(228, 214, 255),
	SelectedText = rgb(88, 40, 190),
	Text = rgb(244, 238, 255),
	SubText = rgb(190, 160, 250),
	Good = rgb(70, 235, 100),
	Bad = rgb(255, 92, 120),
	Off = rgb(52, 36, 98),
	Outline = rgb(16, 9, 34),
}

PixelUI.TitleFont = Enum.Font.Arcade
PixelUI.Font = Enum.Font.GothamBold

local T = PixelUI.Theme

---------------------------------------------------------------- sprites

local PALETTE = {
	k = rgb(36, 22, 60), w = rgb(250, 246, 255), s = rgb(208, 196, 240),
	p = rgb(255, 140, 190), y = rgb(255, 208, 72), o = rgb(214, 140, 40),
	r = rgb(255, 82, 100), b = rgb(90, 180, 255), c = rgb(178, 232, 255),
	g = rgb(70, 235, 100), v = rgb(166, 112, 255), d = rgb(105, 66, 190),
}

-- '#' takes the tint passed to sprite(), letters come from PALETTE, '.' is empty
local SPRITES = {
	cat = {
		"..kk........kk..",
		".kwwk......kwwk.",
		".kwpwk....kwpwk.",
		".kwppwkkkkwppwk.",
		".kwwwwwwwwwwwwk.",
		"kwwwwwwwwwwwwwwk",
		"kwwwkwwwwwwkwwwk",
		"kwwwkwwwwwwkwwwk",
		"kwppwwkwkwwwppwk",
		"kwwwwwwkwwwwwwwk",
		".kwwwwwwwwwwwwk.",
		"kwwwkkkkkkkkwwwk",
		"kwswk......kwswk",
		".kkk........kkk.",
	},
	sleepcat = {
		"....kk........kk......",
		"...kwwk......kwwk.....",
		"...kwpwk....kwpwk.....",
		"...kwppwkkkkwppwk.....",
		"...kwwwwwwwwwwwwk.....",
		"..kwwwwwwwwwwwwwwk....",
		"..kwwkkkwwwwkkkwwk....",
		"..kwppwwwkkwwwppwkkk..",
		"..kwwwwwwwwwwwwwwkwwk.",
		".kkkwwwkwwwwkwwwkwwwk.",
		"kwwwkwwkwwwwkwwkwwwsk.",
		"kwswkwwkkkkkkwwkwssk..",
		".kkkkkkk....kkkkkkk...",
	},
	home = { "....##....", "...####...", "..######..", ".########.", "##########", ".########.", ".###..###.", ".###..###.", ".###..###." },
	sword = { "ss......ss", "sss....sss", ".sss..sss.", "..sssss.s.", "...ssss...", "...ssss...", ".d.sssss.d", "..dd..dd..", ".ddd..ddd.", "dd......dd" },
	person = { "...####...", "..######..", "..######..", "...####...", "..........", "..######..", ".########.", "##########", "##########" },
	gear = { "....##....", ".##.##.##.", ".########.", "..##..##..", "###....###", "###....###", "..##..##..", ".########.", ".##.##.##.", "....##...." },
	info = { "..######..", ".########.", "####..####", "##########", "###...####", "####..####", "####..####", "###....###", ".########.", "..######.." },
	star = { "....yy....", "....yy....", "...yyyy...", "yyyyyyyyyy", ".yyyyyyyy.", "..yyyyyy..", "..yyyyyy..", ".yyy..yyy.", ".yy....yy." },
	bolt = { ".....yyy.", "....yyy..", "...yyy...", "..yyyyyy.", ".yyyyyy..", "....yy...", "...yy....", "..yy.....", "..y......" },
	magnet = { "..rrrrrr..", ".rrrrrrrr.", "rrr....rrr", "rr......rr", "rr......rr", "rr......rr", "ww......ww", "ww......ww" },
	paw = { "..##..##..", "..##..##..", "##......##", "##..##..##", "...####...", "..######..", ".########.", ".###..###." },
	crown = { "y...yy...y", "yy..yy..yy", "yyy.yy.yyy", "yyyyyyyyyy", "yyyrrrryyy", "yyyyyyyyyy", "oooooooooo" },
	clock = { "...####...", ".##wwww##.", ".#www#ww#.", "#wwww#wwww", "#wwww####w", "#wwwwwwww#", ".#wwwwww#.", ".##wwww##.", "...####..." },
	heart = { ".##...##.", "####.####", "#########", "#########", ".#######.", "..#####..", "...###...", "....#...." },
	play = { "##......", "####....", "######..", "########", "########", "######..", "####....", "##......" },
	stop = { "########", "########", "########", "########", "########", "########", "########", "########" },
	skull = { "..wwwwww..", ".wwwwwwww.", "wwwwwwwwww", "wkkwwwwkkw", "wkkwwwwkkw", "wwwwkkwwww", ".wwwwwwww.", "..wkwkww..", "..wwwwww.." },
	chest = { ".oooooooo.", "oyyyyyyyyo", "oyooooooyo", "kkkkyykkkk", "ooooyyoooo", "oyyyyyyyyo", "oyooooooyo", "oooooooooo" },
	pin = { "..rrrr..", ".rrrrrr.", "rrrwwrrr", "rrwwwwrr", "rrrwwrrr", ".rrrrrr.", "..rrrr..", "...rr...", "...rr..." },
	cube = { "....cc....", "..cccccc..", "cccccccccc", "bbccccccdd", "bbbbccdddd", "bbbbbddddd", "bbbbbddddd", "..bbbddd..", "....bd...." },
	gem = { "..cccccc..", ".ccwcccbc.", "ccwcccbbbb", "bbbbbbbbbb", ".bbbbbbbb.", "..bbbbbb..", "...bbbb...", "....bb...." },
	gift = { "..rr..rr..", "...rrrr...", "yyyyrryyyy", "yyyyrryyyy", ".oorrrroo.", ".oooorooo.", ".oooorooo.", ".oooorooo." },
	cloud = {
		".......wwwwww...........",
		".....wwwwwwwwww.........",
		".....wwwwwwwwwwwwwwww...",
		"..wwwwwwwwwwwwwwwwwwww..",
		"..wwwwwwwwwwwwwwwwwwwwss",
		"wwwwwwwwwwwwwwwwwwwwwwss",
		"sswwwwwwwwwwwwwwwwwwssss",
		"ssssssssssssssssssssssss",
	},
	sparkle = { "..#..", "..#..", "##w##", "..#..", "..#.." },
}

---------------------------------------------------------------- primitives

local function new(class, props, children)
	local inst = Instance.new(class)
	local parent
	for key, value in pairs(props or {}) do
		if key == "Parent" then parent = value else inst[key] = value end
	end
	for _, child in ipairs(children or {}) do child.Parent = inst end
	if parent then inst.Parent = parent end
	return inst
end

local function frame(props)
	props.BorderSizePixel = 0
	if props.BackgroundColor3 == nil then props.BackgroundTransparency = 1 end
	return new("Frame", props)
end

local function label(props)
	props.BackgroundTransparency = 1
	props.BorderSizePixel = 0
	props.Font = props.Font or PixelUI.Font
	props.TextColor3 = props.TextColor3 or T.Text
	props.TextSize = props.TextSize or 13
	props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
	props.Text = props.Text or ""
	return new("TextLabel", props)
end

local function hitbox(parent, zindex)
	return new("TextButton", {
		Parent = parent, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
		Text = "", AutoButtonColor = false, ZIndex = zindex or 10,
	})
end

local function tween(inst, props, duration)
	TweenService:Create(inst, TweenInfo.new(duration or 0.12, Enum.EasingStyle.Quad), props):Play()
end

-- draws a sprite, merging horizontal runs so the instance count stays low
local function sprite(parent, name, px, tint, props)
	local rows = SPRITES[name] or SPRITES.star
	local width = 0
	for _, row in ipairs(rows) do width = math.max(width, #row) end
	-- offsets are integers, so round both edges to avoid gaps at fractional pixel sizes
	local function snap(n) return math.floor(n * px + 0.5) end
	local holder = frame({ Parent = parent, Size = UDim2.fromOffset(snap(width), snap(#rows)) })
	for key, value in pairs(props or {}) do holder[key] = value end
	for y, row in ipairs(rows) do
		local x = 1
		while x <= #row do
			local ch = row:sub(x, x)
			local stop = x
			while stop < #row and row:sub(stop + 1, stop + 1) == ch do stop = stop + 1 end
			local color = ch == "#" and (tint or T.Text) or PALETTE[ch]
			if color then
				frame({
					Parent = holder, BackgroundColor3 = color, ZIndex = holder.ZIndex,
					Position = UDim2.fromOffset(snap(x - 1), snap(y - 1)),
					Size = UDim2.fromOffset(snap(stop) - snap(x - 1), snap(y) - snap(y - 1)),
				})
			end
			x = stop + 1
		end
	end
	return holder
end

-- box with notched pixel corners. returns holder, content, recolor(fill, border)
local function pixelBox(parent, props, fill, border, notch)
	notch = notch or 3
	local holder = frame({ Parent = parent })
	for key, value in pairs(props) do holder[key] = value end
	local z = holder.ZIndex
	local function cross(inset, color)
		local a = frame({
			Parent = holder, BackgroundColor3 = color, ZIndex = z,
			Position = UDim2.fromOffset(inset + notch, inset), Size = UDim2.new(1, -2 * (inset + notch), 1, -2 * inset),
		})
		local b = frame({
			Parent = holder, BackgroundColor3 = color, ZIndex = z,
			Position = UDim2.fromOffset(inset, inset + notch), Size = UDim2.new(1, -2 * inset, 1, -2 * (inset + notch)),
		})
		return a, b
	end
	local o1, o2 = cross(0, border or T.Border)
	local i1, i2 = cross(2, fill or T.Panel)
	local content = frame({ Parent = holder, Size = UDim2.fromScale(1, 1), ZIndex = z + 1 })
	local function recolor(newFill, newBorder, duration)
		if newBorder then
			tween(o1, { BackgroundColor3 = newBorder }, duration)
			tween(o2, { BackgroundColor3 = newBorder }, duration)
		end
		if newFill then
			tween(i1, { BackgroundColor3 = newFill }, duration)
			tween(i2, { BackgroundColor3 = newFill }, duration)
		end
	end
	return holder, content, recolor
end

local function vlist(parent, padding)
	return new("UIListLayout", {
		Parent = parent, Padding = UDim.new(0, padding or 5), SortOrder = Enum.SortOrder.LayoutOrder,
	})
end

local function pad(parent, l, r, t, b)
	return new("UIPadding", {
		Parent = parent,
		PaddingLeft = UDim.new(0, l), PaddingRight = UDim.new(0, r or l),
		PaddingTop = UDim.new(0, t or l), PaddingBottom = UDim.new(0, b or t or l),
	})
end

local function safeCall(fn, ...)
	if fn then
		local args = { ... }
		task.spawn(function()
			local ok, err = pcall(fn, table.unpack(args))
			if not ok then warn("[PixelUI] callback error: " .. tostring(err)) end
		end)
	end
end

local function isPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

---------------------------------------------------------------- window

local Window = {}
Window.__index = Window
local Tab = {}
Tab.__index = Tab
local Section = {}
Section.__index = Section

local function makeDraggable(window, handle, target)
	local dragging, startInput, startPos, moved
	window:_connect(handle.InputBegan, function(input)
		if isPress(input) then
			dragging, moved = true, false
			startInput, startPos = input.Position, target.Position
		end
	end)
	window:_connect(UserInputService.InputChanged, function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - startInput
			if math.abs(delta.X) + math.abs(delta.Y) > 6 then moved = true end
			target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
	window:_connect(UserInputService.InputEnded, function(input)
		if isPress(input) then dragging = false end
	end)
	return function() return moved end
end

local function guiParent()
	if typeof(gethui) == "function" then return gethui() end
	local ok, core = pcall(function()
		local c = game:GetService("CoreGui")
		local probe = Instance.new("Folder")
		probe.Parent = c
		probe:Destroy()
		return c
	end)
	if ok then return core end
	return LocalPlayer:WaitForChild("PlayerGui")
end

function Window:_connect(signal, fn)
	local connection = signal:Connect(fn)
	table.insert(self._connections, connection)
	return connection
end

--[[ options: Title, Subtitle, Name, Rank, Avatar ("cat"|"player"), ToggleKey, ConfigFolder ]]
function PixelUI:CreateWindow(options)
	options = options or {}
	local self = setmetatable({
		Flags = {},
		ToggleKey = options.ToggleKey or Enum.KeyCode.RightShift,
		ConfigFolder = options.ConfigFolder or "PixelUI",
		_connections = {},
		_tabs = {},
		_toggles = {},
		_destroyed = false,
	}, Window)

	local parent = guiParent()
	local guiName = "PixelUI_" .. (options.Title or "Window")
	local old = parent:FindFirstChild(guiName)
	if old then old:Destroy() end

	local gui = new("ScreenGui", {
		Name = guiName, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 999, IgnoreGuiInset = true, Parent = parent,
	})
	self.Gui = gui

	local root = frame({
		Parent = gui, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.53), Size = UDim2.fromOffset(720, 400),
	})
	local scale = new("UIScale", { Parent = root })
	self.Root = root

	local function fit()
		local camera = workspace.CurrentCamera
		if not camera then return end
		local view = camera.ViewportSize
		scale.Scale = math.min(1, (view.X - 20) / 720, (view.Y - 20) / 490)
	end
	fit()
	if workspace.CurrentCamera then
		self:_connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), fit)
	end

	local _, body = pixelBox(root, { Size = UDim2.fromScale(1, 1) }, T.Window, T.Border, 8)

	-- dithered corner pixels
	local rng = Random.new(7)
	for _ = 1, 70 do
		local left = rng:NextNumber() < 0.55
		local col, row = rng:NextInteger(0, 9), rng:NextInteger(0, 4)
		if col + row < 10 then
			frame({
				Parent = body, BackgroundColor3 = T.Accent, BackgroundTransparency = 0.45 + (col + row) * 0.05,
				Size = UDim2.fromOffset(10, 10),
				Position = left and UDim2.new(0, 4 + col * 10, 1, -14 - row * 10) or UDim2.new(1, -14 - row * 10, 1, -14 - col * 10),
			})
		end
	end

	-- header
	local header = frame({ Parent = body, Size = UDim2.new(1, 0, 0, 64), ZIndex = 3 })
	local drag = frame({ Parent = header, Size = UDim2.fromScale(1, 1), Active = true })
	makeDraggable(self, drag, root)

	sprite(body, "cat", 7, nil, { Position = UDim2.fromOffset(46, -74), ZIndex = 8 })
	local function headerText(text, y, size, height, color)
		label({
			Parent = header, Text = text, Font = PixelUI.TitleFont, TextSize = size, TextColor3 = color,
			Position = UDim2.fromOffset(188, y), Size = UDim2.fromOffset(330, height), ZIndex = 4,
			TextStrokeColor3 = T.Accent, TextStrokeTransparency = 0, TextTruncate = Enum.TextTruncate.AtEnd,
		})
	end
	headerText(options.Title or "My Script", 6, 36, 36, T.Text)
	headerText(options.Subtitle or "Have Fun with Our Script!", 42, 15, 18, T.Selected)

	sprite(header, "cloud", 4, nil, { Position = UDim2.fromOffset(510, 20), ZIndex = 2 })
	local twinkles = {}
	for i, data in ipairs({ { 160, 40, "y" }, { 488, 24, "p" }, { 614, 14, "y" }, { 622, 44, "p" } }) do
		twinkles[i] = sprite(header, "sparkle", 3, PALETTE[data[3]], { Position = UDim2.fromOffset(data[1], data[2]), ZIndex = 3 })
	end
	task.spawn(function()
		local i = 1
		while not self._destroyed do
			local t = twinkles[i]
			t.Visible = false
			task.wait(0.35)
			t.Visible = true
			task.wait(0.55)
			i = i % #twinkles + 1
		end
	end)

	local function headerButton(x, glyph, onClick)
		local holder, content, recolor = pixelBox(header, { Position = UDim2.new(1, x, 0, 12), Size = UDim2.fromOffset(34, 34), ZIndex = 5 }, T.Accent, T.AccentLight)
		label({
			Parent = content, Text = glyph, Font = PixelUI.TitleFont, TextSize = 24,
			Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center,
		})
		local button = hitbox(holder)
		self:_connect(button.MouseEnter, function() recolor(T.AccentLight) end)
		self:_connect(button.MouseLeave, function() recolor(T.Accent) end)
		self:_connect(button.Activated, onClick)
	end
	headerButton(-86, "-", function() self:SetVisible(false) end)
	headerButton(-46, "X", function() self:_confirmClose() end)

	-- sidebar
	local _, side = pixelBox(body, { Position = UDim2.fromOffset(10, 66), Size = UDim2.fromOffset(170, 324), ZIndex = 2 }, T.Panel, T.BorderDim, 6)

	local avatarBox, avatar = pixelBox(side, { Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(52, 52) }, T.Row, T.Border, 8)
	if options.Avatar == "player" then
		new("ImageLabel", {
			Parent = avatar, BackgroundTransparency = 1, Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 1, -8),
			Image = ("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150"):format(LocalPlayer.UserId),
		})
	else
		sprite(avatar, "cat", 3, nil, { Position = UDim2.fromOffset(2, 5) })
	end
	frame({ Parent = avatarBox, BackgroundColor3 = T.Good, Size = UDim2.fromOffset(10, 10), Position = UDim2.fromOffset(42, 40), ZIndex = 4 })

	label({
		Parent = side, Text = options.Name or LocalPlayer.DisplayName, TextSize = 14,
		Position = UDim2.fromOffset(68, 16), Size = UDim2.fromOffset(96, 18), TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local _, rank = pixelBox(side, { Position = UDim2.fromOffset(68, 38), Size = UDim2.fromOffset(88, 22) }, T.Accent, T.AccentLight)
	sprite(rank, "crown", 1.6, nil, { Position = UDim2.fromOffset(7, 5) })
	label({ Parent = rank, Text = options.Rank or "Premium", TextSize = 11, Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -30, 1, 0) })

	self._tabList = new("ScrollingFrame", {
		Parent = side, BackgroundTransparency = 1, BorderSizePixel = 0,
		Position = UDim2.fromOffset(8, 72), Size = UDim2.new(1, -16, 1, -80),
		ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	})
	vlist(self._tabList, 5)

	self._pages = frame({ Parent = body, Position = UDim2.fromOffset(186, 66), Size = UDim2.fromOffset(524, 324), ZIndex = 2 })
	self._body = body

	-- notifications
	self._toasts = frame({ Parent = gui, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -12, 1, -12), Size = UDim2.fromOffset(250, 400) })
	local toastLayout = vlist(self._toasts, 6)
	toastLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom

	-- floating cat that restores a minimized window
	local bubble, bubbleContent = pixelBox(gui, { Position = UDim2.new(0, 16, 0.3, 0), Size = UDim2.fromOffset(58, 52), Visible = false }, T.Window, T.AccentLight, 8)
	sprite(bubbleContent, "cat", 3, nil, { Position = UDim2.fromOffset(5, 5) })
	local bubbleButton = hitbox(bubble)
	local wasDragged = makeDraggable(self, bubbleButton, bubble)
	self:_connect(bubbleButton.Activated, function()
		if not wasDragged() then self:SetVisible(true) end
	end)
	self._bubble = bubble

	self:_connect(UserInputService.InputBegan, function(input, processed)
		if not processed and input.KeyCode == self.ToggleKey then
			self:SetVisible(not self.Root.Visible)
		end
	end)

	return self
end

function Window:SetVisible(visible)
	self.Root.Visible = visible
	self._bubble.Visible = not visible
end

function Window:Destroy()
	if self._destroyed then return end
	self._destroyed = true
	-- switch every toggle off first so loops started by callbacks can exit
	for _, toggle in ipairs(self._toggles) do
		if toggle.Value then toggle:Set(false) end
	end
	for _, connection in ipairs(self._connections) do connection:Disconnect() end
	self.Gui:Destroy()
end

function Window:_confirmClose()
	if self._dialog then return end
	local shade = new("TextButton", {
		Parent = self._body, Text = "", AutoButtonColor = false, BorderSizePixel = 0,
		BackgroundColor3 = T.Outline, BackgroundTransparency = 0.35, Size = UDim2.fromScale(1, 1), ZIndex = 20,
	})
	self._dialog = shade
	local _, box = pixelBox(shade, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(270, 130) }, T.Window, T.AccentLight, 6)
	sprite(box, "sleepcat", 2.5, nil, { Position = UDim2.fromOffset(14, 16) })
	label({ Parent = box, Text = "Close the script?", Position = UDim2.fromOffset(84, 20), Size = UDim2.fromOffset(170, 30), TextSize = 15 })
	local function choice(x, text, color, fn)
		local holder, content = pixelBox(box, { Position = UDim2.fromOffset(x, 78), Size = UDim2.fromOffset(112, 34) }, color, T.AccentLight)
		label({ Parent = content, Text = text, Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center })
		hitbox(holder).Activated:Connect(fn)
	end
	choice(16, "Cancel", T.Row, function()
		shade:Destroy()
		self._dialog = nil
	end)
	choice(142, "Close", T.Accent, function() self:Destroy() end)
end

function Window:Notify(title, text, duration)
	if self._destroyed then return end
	local holder, content = pixelBox(self._toasts, { Size = UDim2.new(1, 0, 0, 56) }, T.Window, T.AccentLight, 5)
	sprite(content, "cat", 2, nil, { Position = UDim2.fromOffset(10, 14) })
	label({ Parent = content, Text = title or "Notice", Position = UDim2.fromOffset(52, 8), Size = UDim2.new(1, -60, 0, 18) })
	label({
		Parent = content, Text = text or "", TextSize = 11, TextColor3 = T.SubText,
		Position = UDim2.fromOffset(52, 28), Size = UDim2.new(1, -60, 0, 20), TextTruncate = Enum.TextTruncate.AtEnd,
	})
	task.delay(duration or 3, function() holder:Destroy() end)
end

function Window:SaveConfig(name)
	if typeof(writefile) ~= "function" then return false, "writefile unavailable" end
	local data = {}
	for flag, element in pairs(self.Flags) do data[flag] = element.Value end
	local ok, err = pcall(function()
		if typeof(isfolder) == "function" and not isfolder(self.ConfigFolder) then makefolder(self.ConfigFolder) end
		writefile(self.ConfigFolder .. "/" .. (name or "default") .. ".json", HttpService:JSONEncode(data))
	end)
	return ok, err
end

function Window:LoadConfig(name)
	if typeof(readfile) ~= "function" then return false, "readfile unavailable" end
	local ok, data = pcall(function()
		return HttpService:JSONDecode(readfile(self.ConfigFolder .. "/" .. (name or "default") .. ".json"))
	end)
	if not ok then return false, data end
	for flag, value in pairs(data) do
		local element = self.Flags[flag]
		if element then element:Set(value) end
	end
	return true
end

---------------------------------------------------------------- tabs, sub tabs, sections

local function scroller(parent, x, width)
	local s = new("ScrollingFrame", {
		Parent = parent, BackgroundTransparency = 1, BorderSizePixel = 0,
		Position = UDim2.fromOffset(x, 0), Size = UDim2.new(0, width, 1, 0),
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 3, ScrollBarImageColor3 = T.AccentLight,
		ScrollingDirection = Enum.ScrollingDirection.Y,
	})
	vlist(s, 6)
	pad(s, 0, 4, 0, 0)
	return s
end

function Window:CreateTab(name, icon)
	local tab = setmetatable({ Window = self, Name = name }, Tab)

	local holder, content, recolor = pixelBox(self._tabList, {
		Size = UDim2.new(1, 0, 0, 40), LayoutOrder = #self._tabs + 1,
	}, T.Row, T.BorderDim, 5)
	local iconHolder = sprite(content, icon or "star", 2, T.Text, { Position = UDim2.fromOffset(14, 10) })
	local text = label({ Parent = content, Text = name, TextSize = 14, Position = UDim2.fromOffset(52, 0), Size = UDim2.new(1, -60, 1, 0) })
	local spark = sprite(content, "sparkle", 2, T.AccentLight, { Position = UDim2.new(1, -18, 0, 6), Visible = false })

	tab._page = frame({ Parent = self._pages, Size = UDim2.fromScale(1, 1), Visible = false })
	tab._left = scroller(tab._page, 0, 262)
	tab._right = scroller(tab._page, 266, 258)

	function tab._setActive(active)
		tab._page.Visible = active
		recolor(active and T.Selected or T.Row, active and T.AccentLight or T.BorderDim)
		text.TextColor3 = active and T.SelectedText or T.Text
		spark.Visible = active
		for _, pixel in ipairs(iconHolder:GetChildren()) do
			if pixel.BackgroundColor3 == T.Text or pixel.BackgroundColor3 == T.SelectedText then
				pixel.BackgroundColor3 = active and T.SelectedText or T.Text
			end
		end
	end

	self:_connect(hitbox(holder).Activated, function() self:SelectTab(tab) end)
	table.insert(self._tabs, tab)
	if #self._tabs == 1 then self:SelectTab(tab) end
	return tab
end

function Window:SelectTab(tab)
	for _, other in ipairs(self._tabs) do other._setActive(other == tab) end
end

local function sectionBody(window, parent, title, icon, order, nested)
	local holder, content = pixelBox(parent, {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = order,
	}, nested and T.Window or T.Panel, T.BorderDim, 5)
	content.Size = UDim2.new(1, 0, 0, 0)
	content.AutomaticSize = Enum.AutomaticSize.Y
	vlist(content, 4)
	pad(content, 6, 6, 6, 8)

	if title then
		local titleRow = frame({ Parent = content, Size = UDim2.new(1, 0, 0, 30), LayoutOrder = 0 })
		local width = math.min(226, 52 + #title * 9)
		local _, chip = pixelBox(titleRow, { Size = UDim2.new(0, nested and 226 or width, 1, 0) },
			nested and T.Window or T.Accent, nested and T.Window or T.AccentLight, 4)
		sprite(chip, icon or "star", 2, T.Text, { Position = UDim2.fromOffset(9, 6) })
		label({ Parent = chip, Text = title, TextSize = 14, Position = UDim2.fromOffset(38, 0), Size = UDim2.new(1, -42, 1, 0) })
	end

	return setmetatable({ Window = window, _content = content, _order = 0 }, Section), holder
end

--[[ side: "Left" | "Right" ]]
function Tab:CreateSection(title, icon, side)
	local column = side == "Right" and self._right or self._left
	self._count = (self._count or 0) + 1
	return (sectionBody(self.Window, column, title, icon, self._count, false))
end

function Section:_next()
	self._order = self._order + 1
	return self._order
end

function Section:AddSubSection(title, icon)
	return (sectionBody(self.Window, self._content, title, icon or "gear", self:_next(), true))
end

-- switchable pages inside a section: local t = section:AddSubTabs({"A", "B"}); t.A:AddToggle(...)
function Section:AddSubTabs(names)
	local bar = frame({ Parent = self._content, Size = UDim2.new(1, 0, 0, 28), LayoutOrder = self:_next() })
	new("UIListLayout", { Parent = bar, FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder })
	local result, entries = {}, {}
	local function select(index)
		for i, entry in ipairs(entries) do
			entry.holder.Visible = i == index
			entry.recolor(i == index and T.Accent or T.Row, i == index and T.AccentLight or T.BorderDim)
		end
	end
	for i, name in ipairs(names) do
		local button, content, recolor = pixelBox(bar, {
			Size = UDim2.new(1 / #names, -4 + math.floor(4 / #names), 1, 0), LayoutOrder = i,
		}, T.Row, T.BorderDim)
		label({ Parent = content, Text = name, TextSize = 12, Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center })
		local holder = frame({ Parent = self._content, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = self:_next(), Visible = false })
		vlist(holder, 4)
		entries[i] = { holder = holder, recolor = recolor }
		result[name] = setmetatable({ Window = self.Window, _content = holder, _order = 0 }, Section)
		self.Window:_connect(hitbox(button).Activated, function() select(i) end)
	end
	select(1)
	return result
end

---------------------------------------------------------------- elements

-- shared row: icon + name, returns holder, content, recolor
local function row(section, text, icon, height)
	local holder, content, recolor = pixelBox(section._content, {
		Size = UDim2.new(1, 0, 0, height or 32), LayoutOrder = section:_next(),
	}, T.Row, T.BorderDim)
	local x = 10
	if icon then
		sprite(content, icon, 1.8, T.Text, { Position = UDim2.fromOffset(8, 7) })
		x = 34
	end
	local name = label({
		Parent = content, Text = text, TextSize = 12, Position = UDim2.fromOffset(x, 0),
		Size = UDim2.new(1, -x - 60, 0, 32), TextTruncate = Enum.TextTruncate.AtEnd,
	})
	return holder, content, recolor, name
end

local function register(section, flag, element)
	if flag then section.Window.Flags[flag] = element end
	return element
end

--[[ options: Name, Icon, Default, Flag, Callback(bool) ]]
function Section:AddToggle(o)
	local holder, content = row(self, o.Name, o.Icon)
	local _, track, recolor = pixelBox(content, { Position = UDim2.new(1, -52, 0, 6), Size = UDim2.fromOffset(44, 20) }, T.Off, T.BorderDim, 5)
	local knob = pixelBox(track, { Position = UDim2.fromOffset(3, 3), Size = UDim2.fromOffset(14, 14) }, T.Text, T.Text, 3)

	local element = { Value = false }
	function element:Set(value, silent)
		value = value and true or false
		if value == self.Value then return end
		self.Value = value
		tween(knob, { Position = UDim2.fromOffset(value and 27 or 3, 3) })
		recolor(value and T.Accent or T.Off, value and T.AccentLight or T.BorderDim)
		if not silent then safeCall(o.Callback, value) end
	end
	self.Window:_connect(hitbox(holder).Activated, function() element:Set(not element.Value) end)
	table.insert(self.Window._toggles, element)
	if o.Default then element:Set(true) end
	return register(self, o.Flag, element)
end

--[[ options: Name, ActiveName, Icon, Style ("Row"|"Filled"), Stateful, Flag, Callback(bool|nil) ]]
function Section:AddButton(o)
	local element = { Value = false }
	local filled = o.Style == "Filled"
	local holder, content, recolor, name, glyph

	local function drawGlyph(parent, position)
		if glyph then glyph:Destroy() end
		glyph = sprite(parent, element.Value and "stop" or "play", 1.5, T.Text, { Position = position })
	end

	local glyphParent, glyphPosition
	if filled then
		local wrap = frame({ Parent = self._content, Size = UDim2.new(1, 0, 0, 34), LayoutOrder = self:_next() })
		holder, content, recolor = pixelBox(wrap, {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0.76, 0, 0, 30),
		}, T.Accent, T.AccentLight, 5)
		name = label({ Parent = content, Text = o.Name, TextSize = 12, Position = UDim2.fromOffset(20, 0), Size = UDim2.new(1, -28, 1, 0), TextXAlignment = Enum.TextXAlignment.Center })
		glyphParent, glyphPosition = content, UDim2.fromOffset(14, 9)
		sprite(wrap, "sparkle", 2, PALETTE.y, { Position = UDim2.new(0, 8, 0, 12) })
		sprite(wrap, "sparkle", 2, PALETTE.y, { Position = UDim2.new(1, -18, 0, 12) })
	else
		holder, content, recolor, name = row(self, o.Name, o.Icon)
		local _, pill = pixelBox(content, { Position = UDim2.new(1, -52, 0, 6), Size = UDim2.fromOffset(44, 20) }, T.Accent, T.AccentLight, 4)
		glyphParent, glyphPosition = pill, UDim2.fromOffset(16, 4)
	end
	drawGlyph(glyphParent, glyphPosition)

	function element:Set(value, silent)
		value = value and true or false
		if not o.Stateful or value == self.Value then return end
		self.Value = value
		name.Text = value and (o.ActiveName or o.Name) or o.Name
		drawGlyph(glyphParent, glyphPosition)
		if not silent then safeCall(o.Callback, value) end
	end

	local button = hitbox(holder)
	self.Window:_connect(button.MouseEnter, function() recolor(filled and T.AccentLight or T.Off) end)
	self.Window:_connect(button.MouseLeave, function() recolor(filled and T.Accent or T.Row) end)
	self.Window:_connect(button.Activated, function()
		if o.Stateful then element:Set(not element.Value) else safeCall(o.Callback) end
	end)
	if o.Stateful then table.insert(self.Window._toggles, element) end
	return register(self, o.Stateful and o.Flag or nil, element)
end

--[[ number input with - and +. hold to repeat, type in the middle box.
     options: Name, Icon, Default, Min, Max, Step, Suffix, Flag, Callback(number) ]]
function Section:AddStepper(o)
	local _, content, _, name = row(self, o.Name, o.Icon)
	name.Size = name.Size - UDim2.fromOffset(46, 0)
	local min, max, step = o.Min or 0, o.Max or 100, o.Step or 1
	local suffix = o.Suffix or ""
	local element = { Value = min }

	local box = new("TextBox", {
		Parent = content, BackgroundTransparency = 1, Position = UDim2.new(1, -72, 0, 0), Size = UDim2.fromOffset(40, 32),
		Font = PixelUI.Font, TextSize = 12, TextColor3 = T.Text, ClearTextOnFocus = false, ZIndex = 11,
	})

	function element:Set(value, silent)
		value = tonumber(value)
		if not value then value = self.Value end
		value = math.clamp(min + math.floor((value - min) / step + 0.5) * step, min, max)
		value = math.floor(value * 10000 + 0.5) / 10000
		local changed = value ~= self.Value
		self.Value = value
		box.Text = tostring(value) .. suffix
		if changed and not silent then safeCall(o.Callback, value) end
	end

	local window = self.Window
	local function arrow(x, text, direction)
		local holder, c = pixelBox(content, { Position = UDim2.new(1, x, 0, 5), Size = UDim2.fromOffset(24, 22) }, T.Off, T.Border)
		label({ Parent = c, Text = text, Font = PixelUI.TitleFont, TextSize = 18, Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center })
		local button = hitbox(holder)
		local holding = 0
		window:_connect(button.InputBegan, function(input)
			if not isPress(input) then return end
			holding = holding + 1
			local token = holding
			element:Set(element.Value + step * direction)
			task.spawn(function()
				task.wait(0.4)
				while holding == token and not window._destroyed do
					element:Set(element.Value + step * direction)
					task.wait(0.07)
				end
			end)
		end)
		local function release(input)
			if isPress(input) then holding = holding + 1 end
		end
		window:_connect(button.InputEnded, release)
		window:_connect(UserInputService.InputEnded, release)
	end
	arrow(-100, "-", -1)
	arrow(-30, "+", 1)

	window:_connect(box.FocusLost, function()
		element:Set(box.Text:match("%-?%d*%.?%d+"))
		box.Text = tostring(element.Value) .. suffix
	end)

	element:Set(o.Default or min, true)
	box.Text = tostring(element.Value) .. suffix
	return register(self, o.Flag, element)
end

--[[ options: Name, Icon, Options, Default, Multi, Flag, Callback(string | {string}) ]]
function Section:AddDropdown(o)
	local holder, content, _, name = row(self, o.Name, o.Icon)
	name.Size = name.Size - UDim2.fromOffset(46, 0)
	local choices = o.Options or {}
	local element = { Value = o.Multi and {} or nil }

	local field, fieldContent = pixelBox(content, { Position = UDim2.new(1, -104, 0, 5), Size = UDim2.fromOffset(96, 22) }, T.Off, T.Border)
	local current = label({ Parent = fieldContent, TextSize = 11, Position = UDim2.fromOffset(6, 0), Size = UDim2.new(1, -22, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd })
	local arrow = label({ Parent = fieldContent, Text = "v", TextSize = 11, Position = UDim2.new(1, -16, 0, 0), Size = UDim2.new(0, 12, 1, 0) })

	local list = frame({ Parent = content, Position = UDim2.fromOffset(8, 32), Size = UDim2.new(1, -16, 0, 0), Visible = false })
	vlist(list, 2)

	local open, entries = false, {}
	local function setOpen(value)
		open = value
		list.Visible = value
		arrow.Text = value and "^" or "v"
		holder.Size = UDim2.new(1, 0, 0, value and (38 + #choices * 24) or 32)
	end

	local function selected(option)
		if o.Multi then return table.find(element.Value, option) ~= nil end
		return element.Value == option
	end

	local function refresh()
		if o.Multi then
			current.Text = #element.Value == 0 and "None" or table.concat(element.Value, ", ")
		else
			current.Text = element.Value or "None"
		end
		for option, entry in pairs(entries) do
			entry.BackgroundColor3 = selected(option) and T.Accent or T.Off
		end
	end

	function element:Set(value, silent)
		if o.Multi then
			local nextValue = {}
			for _, option in ipairs(type(value) == "table" and value or { value }) do
				if table.find(choices, option) then table.insert(nextValue, option) end
			end
			self.Value = nextValue
		elseif table.find(choices, value) then
			self.Value = value
		else
			return
		end
		refresh()
		if not silent then safeCall(o.Callback, self.Value) end
	end

	local window = self.Window
	local function build()
		for _, child in ipairs(list:GetChildren()) do
			if child:IsA("TextButton") then child:Destroy() end
		end
		entries = {}
		for i, option in ipairs(choices) do
			local entry = new("TextButton", {
				Parent = list, LayoutOrder = i, Size = UDim2.new(1, 0, 0, 22), BorderSizePixel = 0,
				BackgroundColor3 = T.Off, AutoButtonColor = false, Font = PixelUI.Font, TextSize = 11,
				TextColor3 = T.Text, Text = option, ZIndex = 12,
			})
			entries[option] = entry
			entry.Activated:Connect(function()
				if o.Multi then
					local nextValue = table.clone(element.Value)
					local at = table.find(nextValue, option)
					if at then table.remove(nextValue, at) else table.insert(nextValue, option) end
					element:Set(nextValue)
				else
					element:Set(option)
					setOpen(false)
				end
			end)
		end
		list.Size = UDim2.new(1, -16, 0, #choices * 24)
		refresh()
	end

	-- replace the option list at runtime (player list, mob list, etc.)
	function element:Refresh(newChoices)
		choices = newChoices
		if o.Multi then
			element:Set(element.Value, true)
		elseif not table.find(choices, element.Value) then
			element.Value = nil
		end
		build()
		setOpen(open)
	end

	-- only the top row toggles the list, so option clicks are not swallowed
	local button = hitbox(holder)
	button.Size = UDim2.new(1, 0, 0, 32)
	window:_connect(button.Activated, function() setOpen(not open) end)

	build()
	if o.Default ~= nil then element:Set(o.Default, true) end
	return register(self, o.Flag, element)
end

--[[ options: Name, Icon, Default, Placeholder, Flag, Callback(string) ]]
function Section:AddTextbox(o)
	local _, content, _, name = row(self, o.Name, o.Icon)
	name.Size = name.Size - UDim2.fromOffset(46, 0)
	local _, field = pixelBox(content, { Position = UDim2.new(1, -104, 0, 5), Size = UDim2.fromOffset(96, 22) }, T.Off, T.Border)
	local box = new("TextBox", {
		Parent = field, BackgroundTransparency = 1, Position = UDim2.fromOffset(5, 0), Size = UDim2.new(1, -10, 1, 0),
		Font = PixelUI.Font, TextSize = 11, TextColor3 = T.Text, PlaceholderText = o.Placeholder or "...",
		PlaceholderColor3 = T.SubText, ClearTextOnFocus = false, ClipsDescendants = true, Text = "", ZIndex = 11,
	})
	local element = { Value = "" }
	function element:Set(value, silent)
		self.Value = tostring(value)
		box.Text = self.Value
		if not silent then safeCall(o.Callback, self.Value) end
	end
	self.Window:_connect(box.FocusLost, function() element:Set(box.Text) end)
	if o.Default then element:Set(o.Default, true) end
	return register(self, o.Flag, element)
end

--[[ options: Name, Icon, Default (KeyCode), Flag, Callback(), Changed(KeyCode) ]]
function Section:AddKeybind(o)
	local holder, content, _, name = row(self, o.Name, o.Icon)
	name.Size = name.Size - UDim2.fromOffset(46, 0)
	local _, field = pixelBox(content, { Position = UDim2.new(1, -104, 0, 5), Size = UDim2.fromOffset(96, 22) }, T.Off, T.Border)
	local text = label({ Parent = field, TextSize = 11, Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center })
	local element = { Value = "None" }
	local listening = false
	function element:Set(value, silent)
		if typeof(value) == "EnumItem" then value = value.Name end
		self.Value = value
		text.Text = value
		if not silent and value ~= "None" then safeCall(o.Changed, Enum.KeyCode[value]) end
	end
	self.Window:_connect(hitbox(holder).Activated, function()
		listening = true
		text.Text = "press key"
	end)
	self.Window:_connect(UserInputService.InputBegan, function(input, processed)
		if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
		if listening then
			listening = false
			element:Set(input.KeyCode == Enum.KeyCode.Escape and "None" or input.KeyCode)
		elseif not processed and input.KeyCode.Name == element.Value then
			safeCall(o.Callback)
		end
	end)
	element:Set(o.Default or "None", true)
	return register(self, o.Flag, element)
end

--[[ speech-bubble note with a heart ]]
function Section:AddNote(text)
	local _, content = pixelBox(self._content, { Size = UDim2.new(1, 0, 0, 34), LayoutOrder = self:_next() }, T.Row, T.Border, 5)
	sprite(content, "heart", 2, T.SubText, { Position = UDim2.fromOffset(10, 9) })
	local l = label({
		Parent = content, Text = text, TextSize = 11, TextColor3 = T.SubText, TextWrapped = true,
		Position = UDim2.fromOffset(36, 0), Size = UDim2.new(1, -42, 1, 0),
	})
	return { Set = function(_, value) l.Text = value end }
end

--[[ sleeping cat banner with a speech bubble ]]
function Section:AddMascot(text)
	local holder = frame({ Parent = self._content, Size = UDim2.new(1, 0, 0, 68), LayoutOrder = self:_next() })
	local cat = sprite(holder, "sleepcat", 4, nil, { Position = UDim2.fromOffset(6, 14) })
	local z = label({ Parent = holder, Text = "z Z", Font = PixelUI.TitleFont, TextSize = 16, TextColor3 = T.AccentLight, Position = UDim2.fromOffset(82, 6), Size = UDim2.fromOffset(40, 16) })
	local _, bubble = pixelBox(holder, { Position = UDim2.new(1, -124, 0, 10), Size = UDim2.fromOffset(118, 48) }, T.Row, T.Border, 5)
	label({ Parent = bubble, Text = text, TextSize = 11, TextWrapped = true, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -14, 1, 0) })
	local window = self.Window
	task.spawn(function()
		local up = false
		while not window._destroyed do
			up = not up
			tween(cat, { Position = UDim2.fromOffset(6, up and 12 or 15) }, 0.9)
			tween(z, { Position = UDim2.fromOffset(86, up and 2 or 8) }, 0.9)
			task.wait(1)
		end
	end)
end

--[[ status list: section:AddStatus({ {"Status", "crown", "Ready"}, ... }):Set("Status", "Running", color) ]]
function Section:AddStatus(items)
	local values = {}
	for _, item in ipairs(items) do
		local line = frame({ Parent = self._content, Size = UDim2.new(1, 0, 0, 22), LayoutOrder = self:_next() })
		sprite(line, item[2], 1.6, T.Text, { Position = UDim2.fromOffset(10, 4) })
		label({ Parent = line, Text = item[1], TextSize = 12, Position = UDim2.fromOffset(36, 0), Size = UDim2.fromOffset(76, 22) })
		values[item[1]] = label({ Parent = line, Text = ": " .. item[3], TextSize = 12, Position = UDim2.fromOffset(114, 0), Size = UDim2.new(1, -118, 1, 0) })
	end
	return {
		Set = function(_, key, value, color)
			local target = values[key]
			if target then
				target.Text = ": " .. tostring(value)
				target.TextColor3 = color or T.Text
			end
		end,
	}
end

return PixelUI
