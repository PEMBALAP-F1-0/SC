--[[ NekoPixel UI  |  library UI pixel bertema kucing
     local Neko = loadstring(game:HttpGet("URL_RAW_KAMU/Load.lua"))() ]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LP = Players.LocalPlayer
local FONT = Enum.Font.Arcade

local Neko = { Themes = {}, Theme = nil, _painted = {} }

local function hex(h) return Color3.fromHex(h) end

local BASE = {
    Name = "Neko Night",
    Background = hex("#1b1730"), Accent = hex("#2a2448"), Outline = hex("#f4e9ff"),
    Text = hex("#fff8ef"), Placeholder = hex("#9c93c4"), Button = hex("#574b90"),
    Icon = hex("#ffd166"), Toggle = hex("#3fbf8f"), ToggleBar = hex("#fff8ef"),
    Slider = hex("#ff7aa2"), SliderThumb = hex("#fff8ef"), Cat = hex("#ffb454"),
    BackgroundTransparency = 0,
}

function Neko:AddTheme(t)
    local full = {}
    for k, v in pairs(BASE) do full[k] = v end
    for k, v in pairs(t) do full[k] = v end
    self.Themes[full.Name] = full
    return full
end

function Neko:GetThemes()
    local list = {}
    for name in pairs(self.Themes) do table.insert(list, name) end
    table.sort(list)
    return list
end

function Neko:SetTheme(name)
    if not self.Themes[name] then return warn("[NekoPixel] Tema tidak ada: " .. tostring(name)) end
    self.Theme = self.Themes[name]
    local alive = {}
    for _, p in ipairs(self._painted) do -- urutan harus sama seperti saat dibuat
        if p.obj.Parent then p.fn(self.Theme); table.insert(alive, p) end
    end
    self._painted = alive
end

Neko.Theme = Neko:AddTheme(BASE)
Neko:AddTheme({ Name = "Sakura", Background = hex("#4a2138"), Accent = hex("#6b2f4f"),
    Button = hex("#a8487a"), Slider = hex("#ffb3c9"), Cat = hex("#fff1f5"), Placeholder = hex("#d9a5bd") })
Neko:AddTheme({ Name = "Matcha", Background = hex("#1e3329"), Accent = hex("#2c4a3b"),
    Button = hex("#4c7a5c"), Toggle = hex("#a7d948"), Slider = hex("#e8c468"), Placeholder = hex("#94b8a2") })

-- ===== helper =====
local function paint(obj, fn)
    table.insert(Neko._painted, { obj = obj, fn = fn })
    fn(Neko.Theme)
end

local function new(class, props, parent)
    local o = Instance.new(class)
    if o:IsA("GuiObject") then o.BorderSizePixel = 0 end
    for k, v in pairs(props or {}) do o[k] = v end
    o.Parent = parent
    return o
end

local function color(obj, prop, key)
    paint(obj, function(t) obj[prop] = t[key] end)
end

local function outline(obj)
    local s = new("UIStroke", { Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        LineJoinMode = Enum.LineJoinMode.Miter }, obj)
    color(s, "Color", "Outline")
    return s
end

local function box(parent, key, props, class)
    local f = new(class or "Frame", props, parent)
    if f:IsA("TextButton") then f.Text = ""; f.AutoButtonColor = false end
    color(f, "BackgroundColor3", key)
    return f
end

local function label(parent, text, props, key)
    local l = new("TextLabel", { BackgroundTransparency = 1, Font = FONT, Text = text, TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        Size = UDim2.new(1, 0, 1, 0) }, parent)
    for k, v in pairs(props or {}) do l[k] = v end
    color(l, "TextColor3", key or "Text")
    return l
end

local function list(parent, gap)
    return new("UIListLayout", { Padding = UDim.new(0, gap), SortOrder = Enum.SortOrder.LayoutOrder }, parent)
end

local function pad(parent, n)
    new("UIPadding", { PaddingTop = UDim.new(0, n), PaddingBottom = UDim.new(0, n),
        PaddingLeft = UDim.new(0, n), PaddingRight = UDim.new(0, n) }, parent)
end

local function scroll(parent, props)
    local s = new("ScrollingFrame", { BackgroundTransparency = 1, ScrollBarThickness = 3,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y }, parent)
    for k, v in pairs(props) do s[k] = v end
    pad(s, 6); list(s, 8)
    return s
end

local function safe(fn, ...)
    if not fn then return end
    task.spawn(function(...)
        local ok, err = pcall(fn, ...)
        if not ok then warn("[NekoPixel] " .. tostring(err)) end
    end, ...)
end

-- ===== kucing pixel (tanpa asset) =====
local CAT = {
    "O.........O", "OO.......OO", "OPOOOOOOOPO", "OOOOOOOOOOO", "OOEOOOOOEOO",
    "OOEOOOOOEOO", "OOOOOPOOOOO", "OOOWWWWWOOO", ".OOOOOOOOO.",
}

local function cat(parent, props)
    local holder = new("Frame", props, parent)
    holder.BackgroundTransparency = 1
    local eyes = {}
    for y, row in ipairs(CAT) do
        for x = 1, #row do
            local c = row:sub(x, x)
            if c ~= "." then
                local px = new("Frame", { Position = UDim2.fromScale((x - 1) / 11, (y - 1) / 9),
                    Size = UDim2.new(1 / 11, 1, 1 / 9, 1) }, holder)
                if c == "O" then color(px, "BackgroundColor3", "Cat")
                elseif c == "E" then px.BackgroundColor3 = hex("#221a2e"); table.insert(eyes, px)
                elseif c == "P" then px.BackgroundColor3 = hex("#ff7aa2")
                else px.BackgroundColor3 = hex("#fff8ef") end
            end
        end
    end
    task.spawn(function()
        task.wait(1)
        while holder.Parent do
            for _, e in ipairs(eyes) do e.BackgroundTransparency = 1 end
            task.wait(0.15)
            for _, e in ipairs(eyes) do e.BackgroundTransparency = 0 end
            task.wait(3)
        end
    end)
    return holder
end

-- ===== elemen =====
local function makeSection(page, window)
    local S, order = {}, 0

    local function card(height, class)
        order = order + 1
        local c = box(page, "Accent", { Size = UDim2.new(1, 0, 0, height), LayoutOrder = order }, class)
        outline(c)
        return c
    end

    local function title(c, text, rightSpace, height)
        return label(c, text, { Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -16 - rightSpace, 0, height) })
    end

    function S:Section(o)
        order = order + 1
        local l = label(page, "> " .. o.Title, { Size = UDim2.new(1, 0, 0, 18), LayoutOrder = order }, "Icon")
        return { Set = function(_, v) l.Text = "> " .. v end }
    end

    function S:Paragraph(o)
        local c = card(0)
        c.AutomaticSize = Enum.AutomaticSize.Y
        pad(c, 8); list(c, 4)
        label(c, o.Title, { Size = UDim2.new(1, 0, 0, 16) })
        local d = label(c, o.Desc or "", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            TextWrapped = true, TextSize = 12, TextTruncate = Enum.TextTruncate.None }, "Placeholder")
        return { Set = function(_, v) d.Text = v end }
    end

    function S:Button(o)
        local c = card(32, "TextButton")
        color(c, "BackgroundColor3", "Button")
        label(c, o.Title, { TextXAlignment = Enum.TextXAlignment.Center })
        c.Activated:Connect(function()
            c.BackgroundTransparency = 0.4
            task.delay(0.1, function() c.BackgroundTransparency = 0 end)
            safe(o.Callback)
        end)
        return c
    end

    function S:Toggle(o)
        local c = card(34, "TextButton")
        title(c, o.Title, 44, 34)
        local bar = new("Frame", { Position = UDim2.new(1, -44, 0.5, -9), Size = UDim2.fromOffset(36, 18) }, c)
        outline(bar)
        local knob = box(bar, "ToggleBar", { Size = UDim2.fromOffset(14, 14) })
        local E = { Value = o.Value == true }
        local function draw(t)
            bar.BackgroundColor3 = E.Value and t.Toggle or t.Button
            knob.Position = UDim2.fromOffset(E.Value and 20 or 2, 2)
        end
        paint(bar, draw)
        function E:Set(v) self.Value = v == true; draw(Neko.Theme); safe(o.Callback, self.Value) end
        c.Activated:Connect(function() E:Set(not E.Value) end)
        if E.Value then safe(o.Callback, true) end
        return E
    end

    function S:Slider(o)
        local min, max, step = o.Min or 0, o.Max or 100, o.Step or 1
        local c = card(48)
        title(c, o.Title, 60, 24)
        local num = label(c, "", { Position = UDim2.new(1, -68, 0, 0), Size = UDim2.fromOffset(60, 24),
            TextXAlignment = Enum.TextXAlignment.Right }, "Icon")
        local hit = new("TextButton", { Text = "", BackgroundTransparency = 1,
            Position = UDim2.fromOffset(10, 24), Size = UDim2.new(1, -20, 0, 20) }, c)
        local rail = box(hit, "Button", { Position = UDim2.new(0, 0, 0.5, -4), Size = UDim2.new(1, 0, 0, 8) })
        local fill = box(rail, "Slider", {})
        local thumb = box(rail, "SliderThumb", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(10, 16) })
        local E = {}
        function E:Set(v, silent)
            v = math.clamp(min + math.floor((v - min) / step + 0.5) * step, min, max)
            v = tonumber(string.format("%.4f", v))
            local changed = v ~= self.Value
            self.Value = v
            local a = (v - min) / math.max(max - min, 1e-9)
            fill.Size = UDim2.fromScale(a, 1)
            thumb.Position = UDim2.fromScale(a, 0.5)
            num.Text = tostring(v)
            if changed and not silent then safe(o.Callback, v) end
        end
        E:Set(o.Value or min, true)
        local dragging = false
        local function move(input)
            E:Set(min + (max - min) * math.clamp((input.Position.X - rail.AbsolutePosition.X) / rail.AbsoluteSize.X, 0, 1))
        end
        local function isPress(i)
            return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
        end
        hit.InputBegan:Connect(function(i)
            if isPress(i) then dragging = true; page.ScrollingEnabled = false; move(i) end
        end)
        window:Connect(UIS.InputChanged, function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement
                or i.UserInputType == Enum.UserInputType.Touch) then move(i) end
        end)
        window:Connect(UIS.InputEnded, function(i)
            if dragging and isPress(i) then dragging = false; page.ScrollingEnabled = true end
        end)
        return E
    end

    function S:Dropdown(o)
        local c = card(0)
        c.AutomaticSize = Enum.AutomaticSize.Y
        list(c, 0)
        local head = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 44) }, c)
        title(head, o.Title, 20, 22)
        local shown = label(head, "", { Position = UDim2.fromOffset(8, 22), Size = UDim2.new(1, -16, 0, 18),
            TextSize = 12 }, "Icon")
        local drop = new("Frame", { BackgroundTransparency = 1, Visible = false, LayoutOrder = 1,
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, c)
        pad(drop, 6); list(drop, 4)
        local values, picked, buttons = o.Values or {}, {}, {}
        local E = {}
        local function current()
            local r = {}
            for _, v in ipairs(values) do if picked[v] then table.insert(r, v) end end
            if o.Multi then return r end
            return r[1]
        end
        local function refreshText()
            local r = current()
            local s = o.Multi and table.concat(r, ", ") or tostring(r or "")
            shown.Text = s ~= "" and s or "Pilih..."
            for v, b in pairs(buttons) do b.Text = (picked[v] and "> " or "  ") .. tostring(v) end
        end
        function E:Set(v)
            picked = {}
            if type(v) == "table" then for _, x in ipairs(v) do picked[x] = true end
            elseif v ~= nil then picked[v] = true end
            self.Value = current(); refreshText(); safe(o.Callback, self.Value)
        end
        function E:Refresh(newValues)
            for _, b in pairs(buttons) do b:Destroy() end
            values, buttons, picked = newValues, {}, {}
            for i, v in ipairs(values) do
                local b = box(drop, "Button", { Size = UDim2.new(1, 0, 0, 26), LayoutOrder = i }, "TextButton")
                b.Font, b.TextSize = FONT, 12
                color(b, "TextColor3", "Text")
                buttons[v] = b
                b.Activated:Connect(function()
                    if o.Multi then
                        if not picked[v] and o.Max and #current() >= o.Max then return end
                        picked[v] = (not picked[v]) or nil
                    else
                        picked = { [v] = true }; drop.Visible = false
                    end
                    E.Value = current(); refreshText(); safe(o.Callback, E.Value)
                end)
            end
            self.Value = current(); refreshText()
        end
        E:Refresh(values)
        if o.Value ~= nil then E:Set(o.Value) end
        head.Activated:Connect(function() drop.Visible = not drop.Visible end)
        return E
    end

    function S:Input(o)
        local c = card(52)
        title(c, o.Title, 0, 22)
        local tb = box(c, "Background", { Position = UDim2.fromOffset(8, 24), Size = UDim2.new(1, -16, 0, 22),
            Font = FONT, TextSize = 12, ClearTextOnFocus = false, Text = o.Value or "",
            PlaceholderText = o.Placeholder or "Ketik..." }, "TextBox")
        color(tb, "TextColor3", "Text"); color(tb, "PlaceholderColor3", "Placeholder")
        tb.FocusLost:Connect(function() safe(o.Callback, tb.Text) end)
        return { Set = function(_, v) tb.Text = v; safe(o.Callback, v) end }
    end

    function S:Keybind(o)
        local c = card(34, "TextButton")
        title(c, o.Title, 90, 34)
        local key, waiting = o.Value or Enum.KeyCode.F, false
        local k = label(c, key.Name, { Position = UDim2.new(1, -98, 0, 0), Size = UDim2.fromOffset(90, 34),
            TextXAlignment = Enum.TextXAlignment.Right }, "Icon")
        c.Activated:Connect(function() waiting = true; k.Text = "..." end)
        window:Connect(UIS.InputBegan, function(i, busy)
            if waiting and i.UserInputType == Enum.UserInputType.Keyboard then
                key, waiting, k.Text = i.KeyCode, false, i.KeyCode.Name
            elseif not busy and i.KeyCode == key then safe(o.Callback) end
        end)
        return c
    end

    return S
end

-- ===== window =====
function Neko:CreateWindow(o)
    o = o or {}
    if o.Theme then self:SetTheme(o.Theme) end
    local env = getgenv and getgenv() or _G
    if env.NekoPixelWindow then env.NekoPixelWindow:Destroy() end

    local W = { _conns = {}, _tabs = {} }
    env.NekoPixelWindow = W
    function W:Connect(signal, fn) table.insert(self._conns, signal:Connect(fn)) end

    local gui = new("ScreenGui", { Name = "NekoPixel", ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999 })
    local ok = pcall(function() gui.Parent = gethui and gethui() or game:GetService("CoreGui") end)
    if not ok then gui.Parent = LP:WaitForChild("PlayerGui") end

    local main = box(gui, "Background", { AnchorPoint = Vector2.new(0.5, 0.5), Visible = false,
        Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(560, 360), Active = true })
    paint(main, function(t) main.BackgroundTransparency = t.BackgroundTransparency end)
    outline(main).Thickness = 3
    local screen = workspace.CurrentCamera.ViewportSize
    new("UIScale", { Scale = math.min(1, (screen.X - 20) / 560, (screen.Y - 40) / 360) }, main)

    local top = box(main, "Accent", { Size = UDim2.new(1, 0, 0, 36), Active = true })
    cat(top, { Position = UDim2.fromOffset(8, 6), Size = UDim2.fromOffset(29, 24) })
    label(top, o.Title or "NekoPixel", { Position = UDim2.fromOffset(46, 0), Size = UDim2.new(0, 220, 1, 0), TextSize = 16 })
    label(top, o.Author or "", { Position = UDim2.new(1, -280, 0, 0), Size = UDim2.fromOffset(200, 36),
        TextXAlignment = Enum.TextXAlignment.Right, TextSize = 12 }, "Placeholder")

    local function topButton(text, x, fn)
        local b = box(top, "Button", { Position = UDim2.new(1, x, 0, 6), Size = UDim2.fromOffset(24, 24) }, "TextButton")
        outline(b)
        label(b, text, { TextXAlignment = Enum.TextXAlignment.Center })
        b.Activated:Connect(fn)
    end

    local mini = box(gui, "Accent", { Position = UDim2.new(0, 12, 0.4, 0), Size = UDim2.fromOffset(46, 42),
        Visible = false }, "TextButton")
    outline(mini)
    cat(mini, { Position = UDim2.fromOffset(6, 6), Size = UDim2.fromOffset(34, 29) })
    function W:Toggle() main.Visible = not main.Visible; mini.Visible = not main.Visible end
    function W:Destroy()
        for _, c in ipairs(self._conns) do c:Disconnect() end
        gui:Destroy()
    end
    mini.Activated:Connect(function() W:Toggle() end)
    topButton("-", -62, function() W:Toggle() end)
    topButton("X", -32, function() W:Destroy() end)
    W:Connect(UIS.InputBegan, function(i, busy)
        if not busy and i.KeyCode == (o.ToggleKey or Enum.KeyCode.RightShift) then W:Toggle() end
    end)

    -- geser window
    local dragInput, dragStart, startPos
    top.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragInput, dragStart, startPos = i, i.Position, main.Position
        end
    end)
    W:Connect(UIS.InputChanged, function(i)
        if dragInput and (i == dragInput or i.UserInputType == Enum.UserInputType.MouseMovement) then
            local d = i.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    W:Connect(UIS.InputEnded, function(i)
        if i == dragInput or i.UserInputType == Enum.UserInputType.MouseButton1 then dragInput = nil end
    end)

    -- sidebar + profil
    local side = box(main, "Accent", { Position = UDim2.fromOffset(0, 39), Size = UDim2.new(0, 132, 1, -39) })
    local tabList = scroll(side, { Size = UDim2.new(1, 0, 1, -58) })
    local prof = box(side, "Background", { Position = UDim2.new(0, 6, 1, -54), Size = UDim2.new(1, -12, 0, 48) })
    outline(prof)
    local avatar = box(prof, "Button", { Position = UDim2.fromOffset(5, 6), Size = UDim2.fromOffset(36, 36) }, "ImageLabel")
    label(prof, LP.DisplayName, { Position = UDim2.fromOffset(46, 8), Size = UDim2.new(1, -50, 0, 16), TextSize = 12 })
    label(prof, "@" .. LP.Name, { Position = UDim2.fromOffset(46, 25), Size = UDim2.new(1, -50, 0, 14),
        TextSize = 10 }, "Placeholder")
    task.spawn(function()
        local good, img = pcall(Players.GetUserThumbnailAsync, Players, LP.UserId,
            Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
        if good then avatar.Image = img end
    end)

    local content = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(134, 41),
        Size = UDim2.new(1, -136, 1, -43) }, main)

    function W:Tab(opt)
        local index = #self._tabs + 1
        local T = {}
        local page = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
            Visible = index == 1 }, content)
        local left = scroll(page, { Size = UDim2.fromScale(0.5, 1) })
        local right = scroll(page, { Size = UDim2.fromScale(0.5, 1), Position = UDim2.fromScale(0.5, 0) })
        T.Left, T.Right = makeSection(left, W), makeSection(right, W)
        local b = new("TextButton", { Text = "", AutoButtonColor = false, BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 30), LayoutOrder = index }, tabList)
        outline(b)
        label(b, opt.Title, { Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -12, 1, 0) })
        paint(b, function(t) b.BackgroundColor3 = page.Visible and t.Button or t.Background end)
        function T:Select()
            for _, other in ipairs(W._tabs) do
                other.page.Visible = other.page == page
                other.button.BackgroundColor3 = other.page == page and Neko.Theme.Button or Neko.Theme.Background
            end
        end
        b.Activated:Connect(function() T:Select() end)
        table.insert(self._tabs, { page = page, button = b })
        return T
    end

    -- layar loading
    local load = box(gui, "Background", { AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(240, 160) })
    outline(load).Thickness = 3
    cat(load, { Position = UDim2.new(0.5, -44, 0, 16), Size = UDim2.fromOffset(88, 72) })
    label(load, "Membangunkan kucing...", { Position = UDim2.fromOffset(0, 96), Size = UDim2.new(1, 0, 0, 20),
        TextXAlignment = Enum.TextXAlignment.Center })
    local rail = box(load, "Accent", { Position = UDim2.fromOffset(20, 128), Size = UDim2.new(1, -40, 0, 14) })
    outline(rail)
    local fill = box(rail, "Toggle", { Size = UDim2.fromScale(0, 1) })
    TweenService:Create(fill, TweenInfo.new(1.4, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(1, 1) }):Play()
    task.delay(1.5, function()
        if gui.Parent then load:Destroy(); main.Visible = true end
    end)

    local toasts = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -12, 1, -12), Size = UDim2.new(0, 240, 1, -24) }, gui)
    list(toasts, 8).VerticalAlignment = Enum.VerticalAlignment.Bottom

    function W:Notify(n)
        local c = box(toasts, "Accent", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
        outline(c); pad(c, 8); list(c, 4)
        label(c, "=^.^= " .. (n.Title or ""), { Size = UDim2.new(1, 0, 0, 16) }, "Icon")
        label(c, n.Content or "", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            TextWrapped = true, TextSize = 12, TextTruncate = Enum.TextTruncate.None })
        task.delay(n.Duration or 3, function() c:Destroy() end)
    end

    return W
end

return Neko
