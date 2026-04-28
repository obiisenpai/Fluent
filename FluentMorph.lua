--[[
============================================================
    FluentMorph (Mutation Edition) v1.0
    Universal Roblox UI Library
    -----------------------------------------------------
    + Advanced Typography (Dynamic Font Engine, Weight,
      Italic, Letter Spacing, Rich Text)
    + Visual Mutation (Glassmorphism 2.0, Neon Border,
      Soft Drop Shadows, Darker+ Theme)
    + Fluent API Legacy (CreateWindow / AddTab / AddToggle /
      AddButton / AddSlider / AddDropdown / AddInput /
      AddKeybind / AddParagraph / AddColorpicker)
    + Auto-Scaling for Mobile / Tablet / PC
    -----------------------------------------------------
    Cách dùng nhanh (Executor):
        local Fluent = loadstring(game:HttpGet("RAW_URL_FILE_NAY"))()
        local Window = Fluent:CreateWindow({
            Title = "Royx Hub | Premium",
            SubTitle = "by FluentMorph",
            TitleFont = Enum.Font.GothamBold,
            TitleSize = 18,
            AcrylicIntensity = 0.5,
            Theme = "DeepDark",
        })
        local Tab = Window:AddTab({ Title = "Main", Icon = "" })
        Tab:AddToggle("AutoFarm", { Title = "Auto Farm", Default = false,
            Callback = function(v) print("Toggle:", v) end })
============================================================
]]

local FluentMorph = {}
FluentMorph.__index = FluentMorph
FluentMorph.Version = "1.0.0-Mutation"
FluentMorph.Flags   = {}
FluentMorph.Windows = {}
FluentMorph.Unloaded = false

-- ============================================================
-- SERVICES
-- ============================================================
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local CoreGui          = game:GetService("CoreGui")
local Players          = game:GetService("Players")
local HttpService      = game:GetService("HttpService")
local Lighting         = game:GetService("Lighting")
local LocalPlayer      = Players.LocalPlayer
local Mouse            = LocalPlayer:GetMouse()

-- ============================================================
-- UTILS
-- ============================================================
local function newGuid()
    return HttpService:GenerateGUID(false)
end

local function tween(obj, t, props, style, dir)
    style = style or Enum.EasingStyle.Quart
    dir   = dir   or Enum.EasingDirection.Out
    local info = TweenInfo.new(t or 0.25, style, dir)
    local tw = TweenService:Create(obj, info, props)
    tw:Play()
    return tw
end

local function safeParent(gui)
    local ok = pcall(function()
        if gethui then
            gui.Parent = gethui()
        elseif syn and syn.protect_gui then
            syn.protect_gui(gui)
            gui.Parent = CoreGui
        else
            gui.Parent = CoreGui
        end
    end)
    if not ok then
        gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end
end

local function create(class, props, children)
    local obj = Instance.new(class)
    if props then
        for k, v in pairs(props) do
            if k ~= "Parent" then obj[k] = v end
        end
        if props.Parent then obj.Parent = props.Parent end
    end
    if children then
        for _, c in ipairs(children) do c.Parent = obj end
    end
    return obj
end

local function corner(parent, radius)
    return create("UICorner", { CornerRadius = UDim.new(0, radius or 8), Parent = parent })
end

local function stroke(parent, color, thickness, transparency)
    return create("UIStroke", {
        Color = color or Color3.fromRGB(60, 60, 70),
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent,
    })
end

local function padding(parent, all)
    return create("UIPadding", {
        PaddingTop = UDim.new(0, all),
        PaddingBottom = UDim.new(0, all),
        PaddingLeft = UDim.new(0, all),
        PaddingRight = UDim.new(0, all),
        Parent = parent,
    })
end

-- Soft drop shadow using ImageLabel (uses Roblox's built-in shadow asset)
local function dropShadow(parent, intensity)
    local shadow = create("ImageLabel", {
        Name = "DropShadow",
        BackgroundTransparency = 1,
        Image = "rbxassetid://6014261993",
        ImageColor3 = Color3.fromRGB(0, 0, 0),
        ImageTransparency = 1 - (intensity or 0.5),
        ScaleType = Enum.ScaleType.Slice,
        SliceCenter = Rect.new(49, 49, 450, 450),
        Size = UDim2.new(1, 30, 1, 30),
        Position = UDim2.new(0, -15, 0, -15),
        ZIndex = 0,
        Parent = parent,
    })
    return shadow
end

-- Neon glow border using UIStroke + glow image
local function neonBorder(parent, color, thickness)
    local s = stroke(parent, color or Color3.fromRGB(120, 170, 255), thickness or 1.5, 0)
    s.Name = "NeonBorder"
    return s
end

-- ============================================================
-- THEMES
-- ============================================================
local Themes = {
    DeepDark = {
        Background     = Color3.fromRGB(10, 10, 14),
        Surface        = Color3.fromRGB(16, 16, 22),
        SurfaceAlt     = Color3.fromRGB(22, 22, 30),
        Border         = Color3.fromRGB(35, 35, 45),
        Text           = Color3.fromRGB(235, 235, 245),
        SubText        = Color3.fromRGB(160, 160, 180),
        Accent         = Color3.fromRGB(120, 170, 255),
        AccentDim      = Color3.fromRGB(70, 110, 200),
        Success        = Color3.fromRGB(80, 220, 130),
        Danger         = Color3.fromRGB(255, 90, 90),
        Glass          = Color3.fromRGB(20, 20, 28),
    },
    Dark = {
        Background     = Color3.fromRGB(24, 24, 30),
        Surface        = Color3.fromRGB(32, 32, 40),
        SurfaceAlt     = Color3.fromRGB(40, 40, 50),
        Border         = Color3.fromRGB(55, 55, 70),
        Text           = Color3.fromRGB(240, 240, 245),
        SubText        = Color3.fromRGB(170, 170, 185),
        Accent         = Color3.fromRGB(140, 180, 255),
        AccentDim      = Color3.fromRGB(90, 130, 220),
        Success        = Color3.fromRGB(90, 220, 140),
        Danger         = Color3.fromRGB(255, 100, 100),
        Glass          = Color3.fromRGB(35, 35, 45),
    },
    Light = {
        Background     = Color3.fromRGB(245, 245, 250),
        Surface        = Color3.fromRGB(255, 255, 255),
        SurfaceAlt     = Color3.fromRGB(238, 238, 245),
        Border         = Color3.fromRGB(210, 210, 220),
        Text           = Color3.fromRGB(20, 20, 30),
        SubText        = Color3.fromRGB(100, 100, 115),
        Accent         = Color3.fromRGB(60, 120, 220),
        AccentDim      = Color3.fromRGB(30, 90, 180),
        Success        = Color3.fromRGB(40, 170, 90),
        Danger         = Color3.fromRGB(220, 60, 60),
        Glass          = Color3.fromRGB(255, 255, 255),
    },
}

-- ============================================================
-- DYNAMIC FONT ENGINE
-- ============================================================
local FontEngine = {}
FontEngine.Presets = {
    Sans  = Enum.Font.GothamSemibold,
    Serif = Enum.Font.Merriweather,
    Mono  = Enum.Font.Code,
    Bold  = Enum.Font.GothamBold,
    Light = Enum.Font.Gotham,
}

function FontEngine.resolve(input, fallback)
    if input == nil then return fallback or Enum.Font.Gotham end
    -- Enum.Font value
    if typeof(input) == "EnumItem" and input.EnumType == Enum.Font then
        return input
    end
    -- Preset name string
    if type(input) == "string" then
        if FontEngine.Presets[input] then return FontEngine.Presets[input] end
        -- Try Enum.Font[name]
        local ok, val = pcall(function() return Enum.Font[input] end)
        if ok and val then return val end
        -- Treat as Roblox asset id (rbxasset font is not user-loadable, fallback)
    end
    return fallback or Enum.Font.Gotham
end

-- Apply rich-text aware text properties
local function applyText(label, opts, theme)
    label.Font            = FontEngine.resolve(opts.Font, label.Font)
    label.TextSize        = opts.TextSize or label.TextSize
    label.TextColor3      = opts.TextColor or theme.Text
    label.RichText        = opts.RichText ~= false   -- default true
    label.TextXAlignment  = opts.TextXAlignment or Enum.TextXAlignment.Left
    label.TextYAlignment  = opts.TextYAlignment or Enum.TextYAlignment.Center
    if opts.Italic then
        -- swap to italic variant if available
        if label.Font == Enum.Font.Gotham then label.Font = Enum.Font.GothamSemibold end
    end
    if opts.LetterSpacing then
        local spacing = create("UITextSizeConstraint", { Parent = label })
        -- Roblox doesn't have native letter spacing; emulate via small UIPadding-per-char isn't viable.
        -- Use built-in "TextScaled" workaround off; expose attribute for user info.
        label:SetAttribute("LetterSpacing", opts.LetterSpacing)
    end
end

-- ============================================================
-- ACRYLIC / GLASSMORPHISM 2.0
-- ============================================================
local function makeAcrylic(parent, theme, intensity)
    intensity = math.clamp(intensity or 0.5, 0, 1)
    -- Background tinted layer
    local glass = create("Frame", {
        Name = "AcrylicGlass",
        BackgroundColor3 = theme.Glass,
        BackgroundTransparency = 0.25 + (1 - intensity) * 0.25,
        Size = UDim2.fromScale(1, 1),
        BorderSizePixel = 0,
        ZIndex = 0,
        Parent = parent,
    })
    corner(glass, 12)
    -- Faux-blur using gradient noise overlay
    local noise = create("ImageLabel", {
        Name = "AcrylicNoise",
        BackgroundTransparency = 1,
        Image = "rbxassetid://9968344105", -- soft noise
        ImageTransparency = 0.85 + (1 - intensity) * 0.1,
        ScaleType = Enum.ScaleType.Tile,
        TileSize = UDim2.fromOffset(128, 128),
        Size = UDim2.fromScale(1, 1),
        ZIndex = 0,
        Parent = glass,
    })
    corner(noise, 12)
    local grad = create("UIGradient", {
        Color = ColorSequence.new{
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255,255,255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(180,180,200)),
        },
        Transparency = NumberSequence.new{
            NumberSequenceKeypoint.new(0, 0.4),
            NumberSequenceKeypoint.new(1, 0.85),
        },
        Rotation = 90,
        Parent = glass,
    })
    return glass
end

-- ============================================================
-- AUTO-SCALING
-- ============================================================
local function applyAutoScale(root)
    local scale = create("UIScale", { Scale = 1, Parent = root })
    local function update()
        local cam = workspace.CurrentCamera
        if not cam then return end
        local h = cam.ViewportSize.Y
        -- Reference height = 900px desktop. Clamp 0.65 .. 1.15
        local s = math.clamp(h / 900, 0.65, 1.15)
        if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
            s = math.max(s, 0.85) -- mobile minimum readable
        end
        scale.Scale = s
    end
    update()
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(update)
    return scale
end

-- ============================================================
-- DRAGGABLE WINDOW
-- ============================================================
local function makeDraggable(handle, target)
    local dragging, dragStart, startPos
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging  = true
            dragStart = input.Position
            startPos  = target.Position
        end
    end)
    handle.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - dragStart
            target.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y
            )
        end
    end)
end

-- ============================================================
-- NOTIFICATION SYSTEM
-- ============================================================
local NotifyHolder
local function ensureNotifyHolder(theme)
    if NotifyHolder and NotifyHolder.Parent then return NotifyHolder end
    local gui = create("ScreenGui", {
        Name = "FluentMorph_Notify_" .. newGuid(),
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 1000,
    })
    safeParent(gui)
    NotifyHolder = create("Frame", {
        Name = "Holder",
        BackgroundTransparency = 1,
        Size = UDim2.new(0, 320, 1, -40),
        Position = UDim2.new(1, -340, 0, 20),
        Parent = gui,
    })
    create("UIListLayout", {
        Padding = UDim.new(0, 8),
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = NotifyHolder,
    })
    return NotifyHolder
end

function FluentMorph:Notify(opts)
    opts = opts or {}
    local theme = Themes[opts.Theme or "DeepDark"] or Themes.DeepDark
    ensureNotifyHolder(theme)
    local n = create("Frame", {
        BackgroundColor3 = theme.Surface,
        Size = UDim2.new(1, 0, 0, 70),
        BackgroundTransparency = 0.05,
        Parent = NotifyHolder,
    })
    corner(n, 10)
    stroke(n, theme.Border, 1, 0.4)
    dropShadow(n, 0.4)
    local title = create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 14, 0, 8),
        Size = UDim2.new(1, -24, 0, 22),
        Text = opts.Title or "Notification",
        Parent = n,
    })
    applyText(title, {
        Font = opts.TitleFont or Enum.Font.GothamBold,
        TextSize = opts.TitleSize or 15,
    }, theme)
    local body = create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 14, 0, 30),
        Size = UDim2.new(1, -24, 0, 32),
        Text = opts.Content or "",
        TextWrapped = true,
        Parent = n,
    })
    applyText(body, {
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextColor = theme.SubText,
    }, theme)

    n.Position = UDim2.new(1, 50, 0, 0)
    tween(n, 0.3, { Position = UDim2.new(0, 0, 0, 0) })
    task.delay(opts.Duration or 4, function()
        tween(n, 0.3, { BackgroundTransparency = 1, Position = UDim2.new(1, 50, 0, 0) })
        for _, c in ipairs(n:GetDescendants()) do
            if c:IsA("TextLabel") then tween(c, 0.3, { TextTransparency = 1 })
            elseif c:IsA("UIStroke") then tween(c, 0.3, { Transparency = 1 })
            elseif c:IsA("ImageLabel") then tween(c, 0.3, { ImageTransparency = 1 })
            end
        end
        task.wait(0.35); n:Destroy()
    end)
end

-- ============================================================
-- WINDOW
-- ============================================================
function FluentMorph:CreateWindow(cfg)
    cfg = cfg or {}
    local theme = Themes[cfg.Theme or "DeepDark"] or Themes.DeepDark
    local accent = cfg.Accent or theme.Accent
    theme = setmetatable({ Accent = accent }, { __index = theme })
    local acrylicIntensity = cfg.AcrylicIntensity or 0.5
    local enableNeon = cfg.NeonBorder ~= false
    local enableShadow = cfg.SoftShadow ~= false

    -- Root GUI
    local gui = create("ScreenGui", {
        Name = "FluentMorph_" .. newGuid(),
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
        DisplayOrder = 999,
    })
    safeParent(gui)

    -- Auto scale wrapper
    local scaler = applyAutoScale(gui)

    local main = create("Frame", {
        Name = "Window",
        BackgroundColor3 = theme.Background,
        BackgroundTransparency = 0.05,
        Size = cfg.Size or UDim2.fromOffset(620, 420),
        Position = UDim2.new(0.5, -310, 0.5, -210),
        Parent = gui,
    })
    corner(main, 14)
    if enableNeon then neonBorder(main, theme.Accent, 1.2) end
    if enableShadow then dropShadow(main, 0.55) end
    makeAcrylic(main, theme, acrylicIntensity)

    -- Title bar
    local topbar = create("Frame", {
        Name = "TopBar",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 42),
        Parent = main,
    })
    makeDraggable(topbar, main)

    local title = create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 16, 0, 0),
        Size = UDim2.new(1, -120, 1, 0),
        Text = cfg.Title or "FluentMorph",
        Parent = topbar,
    })
    applyText(title, {
        Font = cfg.TitleFont or Enum.Font.GothamBold,
        TextSize = cfg.TitleSize or 17,
        TextColor = theme.Text,
        RichText = cfg.TitleRichText ~= false,
        Italic = cfg.TitleItalic,
        LetterSpacing = cfg.TitleLetterSpacing,
    }, theme)

    if cfg.SubTitle then
        local sub = create("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 16, 0, 22),
            Size = UDim2.new(1, -120, 0, 14),
            Text = cfg.SubTitle,
            Parent = topbar,
        })
        applyText(sub, {
            Font = cfg.SubTitleFont or Enum.Font.Gotham,
            TextSize = cfg.SubTitleSize or 12,
            TextColor = theme.SubText,
        }, theme)
        title.Size = UDim2.new(1, -120, 0, 22)
    end

    -- Close & Minimize buttons
    local function topBtn(text, xOff, color)
        local b = create("TextButton", {
            BackgroundColor3 = theme.SurfaceAlt,
            BackgroundTransparency = 0.3,
            Size = UDim2.new(0, 28, 0, 28),
            Position = UDim2.new(1, xOff, 0, 7),
            Text = text,
            TextColor3 = color or theme.Text,
            Font = Enum.Font.GothamBold,
            TextSize = 14,
            AutoButtonColor = false,
            Parent = topbar,
        })
        corner(b, 8)
        b.MouseEnter:Connect(function() tween(b, 0.15, { BackgroundTransparency = 0.0 }) end)
        b.MouseLeave:Connect(function() tween(b, 0.15, { BackgroundTransparency = 0.3 }) end)
        return b
    end

    local minimized = false
    local origSize = main.Size
    local minBtn = topBtn("–", -68, theme.SubText)
    local closeBtn = topBtn("✕", -36, theme.Danger)

    minBtn.MouseButton1Click:Connect(function()
        minimized = not minimized
        if minimized then
            tween(main, 0.25, { Size = UDim2.new(origSize.X.Scale, origSize.X.Offset, 0, 42) })
        else
            tween(main, 0.25, { Size = origSize })
        end
    end)

    closeBtn.MouseButton1Click:Connect(function()
        tween(main, 0.2, { BackgroundTransparency = 1, Size = UDim2.new(0, 0, 0, 0) })
        task.wait(0.22); gui:Destroy()
    end)

    -- Tab strip (left)
    local tabStrip = create("Frame", {
        Name = "TabStrip",
        BackgroundColor3 = theme.Surface,
        BackgroundTransparency = 0.4,
        Position = UDim2.new(0, 8, 0, 48),
        Size = UDim2.new(0, 140, 1, -56),
        Parent = main,
    })
    corner(tabStrip, 10)
    stroke(tabStrip, theme.Border, 1, 0.6)
    create("UIListLayout", {
        Padding = UDim.new(0, 4),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = tabStrip,
    })
    padding(tabStrip, 6)

    -- Content area (right)
    local content = create("Frame", {
        Name = "Content",
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 156, 0, 48),
        Size = UDim2.new(1, -164, 1, -56),
        Parent = main,
    })

    local Window = {}
    Window.Tabs = {}
    Window.ActiveTab = nil
    Window._gui = gui
    Window._main = main
    Window._theme = theme

    -- Toggle UI keybind (default RightShift)
    local toggleKey = cfg.ToggleKey or Enum.KeyCode.RightShift
    UserInputService.InputBegan:Connect(function(input, processed)
        if processed then return end
        if input.KeyCode == toggleKey then
            gui.Enabled = not gui.Enabled
        end
    end)

    -- ========================================================
    -- TAB
    -- ========================================================
    function Window:AddTab(opts)
        opts = opts or {}
        local tabBtn = create("TextButton", {
            BackgroundColor3 = theme.SurfaceAlt,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 32),
            Text = "  " .. (opts.Title or "Tab"),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = theme.SubText,
            Font = opts.Font or Enum.Font.GothamSemibold,
            TextSize = opts.TextSize or 13,
            AutoButtonColor = false,
            Parent = tabStrip,
        })
        corner(tabBtn, 8)

        local page = create("ScrollingFrame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = theme.Accent,
            Visible = false,
            Parent = content,
        })
        create("UIListLayout", {
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = page,
        })
        padding(page, 4)

        local Tab = { _btn = tabBtn, _page = page, _opts = opts }
        Window.Tabs[#Window.Tabs+1] = Tab

        local function setActive()
            for _, t in ipairs(Window.Tabs) do
                t._page.Visible = false
                tween(t._btn, 0.15, { BackgroundTransparency = 1, TextColor3 = theme.SubText })
            end
            page.Visible = true
            tween(tabBtn, 0.2, { BackgroundTransparency = 0.15, TextColor3 = theme.Text })
            Window.ActiveTab = Tab
        end
        tabBtn.MouseButton1Click:Connect(setActive)
        if not Window.ActiveTab then setActive() end

        -- ====================================================
        -- HELPERS to add components
        -- ====================================================
        local function makeRow(height)
            local row = create("Frame", {
                BackgroundColor3 = theme.Surface,
                BackgroundTransparency = 0.2,
                Size = UDim2.new(1, -8, 0, height or 38),
                Parent = page,
            })
            corner(row, 8)
            stroke(row, theme.Border, 1, 0.5)
            return row
        end

        local function flagSet(flag, value)
            if flag then FluentMorph.Flags[flag] = value end
        end

        -- SECTION (header)
        function Tab:AddSection(text)
            local sec = create("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -8, 0, 22),
                Text = text or "Section",
                Parent = page,
            })
            applyText(sec, {
                Font = Enum.Font.GothamBold,
                TextSize = 13,
                TextColor = theme.Accent,
            }, theme)
            return sec
        end

        -- PARAGRAPH
        function Tab:AddParagraph(opts)
            opts = opts or {}
            local row = makeRow(60)
            row.Size = UDim2.new(1, -8, 0, 0)
            row.AutomaticSize = Enum.AutomaticSize.Y
            local pad = padding(row, 12)
            local layout = create("UIListLayout", { Padding = UDim.new(0, 4), Parent = row })

            local title = create("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 18),
                Text = opts.Title or "Paragraph",
                Parent = row,
            })
            applyText(title, {
                Font = opts.TitleFont or Enum.Font.GothamBold,
                TextSize = opts.TitleSize or 14,
            }, theme)

            local body = create("TextLabel", {
                BackgroundTransparency = 1,
                AutomaticSize = Enum.AutomaticSize.Y,
                Size = UDim2.new(1, 0, 0, 0),
                Text = opts.Content or "",
                TextWrapped = true,
                Parent = row,
            })
            applyText(body, {
                Font = opts.Font or Enum.Font.Gotham,
                TextSize = opts.TextSize or 12,
                TextColor = theme.SubText,
                RichText = opts.RichText ~= false,
            }, theme)
            return row
        end

        -- BUTTON
        function Tab:AddButton(opts)
            opts = opts or {}
            local row = makeRow(38)
            local btn = create("TextButton", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = opts.Title or "Button",
                TextColor3 = theme.Text,
                Font = opts.Font or Enum.Font.GothamSemibold,
                TextSize = opts.TextSize or 13,
                AutoButtonColor = false,
                Parent = row,
            })
            row.MouseEnter:Connect(function() tween(row, 0.15, { BackgroundTransparency = 0.05 }) end)
            row.MouseLeave:Connect(function() tween(row, 0.15, { BackgroundTransparency = 0.2 }) end)
            btn.MouseButton1Click:Connect(function()
                tween(row, 0.08, { BackgroundColor3 = theme.Accent })
                task.delay(0.12, function() tween(row, 0.2, { BackgroundColor3 = theme.Surface }) end)
                if opts.Callback then pcall(opts.Callback) end
            end)
            return { Row = row, Set = function(_, t) btn.Text = t end }
        end

        -- TOGGLE
        function Tab:AddToggle(flag, opts)
            opts = opts or {}
            local state = opts.Default or false
            local row = makeRow(38)
            local label = create("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 12, 0, 0),
                Size = UDim2.new(1, -70, 1, 0),
                Text = opts.Title or "Toggle",
                Parent = row,
            })
            applyText(label, {
                Font = opts.Font or Enum.Font.GothamSemibold,
                TextSize = opts.TextSize or 13,
            }, theme)

            local sw = create("Frame", {
                BackgroundColor3 = state and theme.Accent or theme.SurfaceAlt,
                Position = UDim2.new(1, -50, 0.5, -10),
                Size = UDim2.new(0, 38, 0, 20),
                Parent = row,
            })
            corner(sw, 10)
            stroke(sw, theme.Border, 1, 0.5)
            local knob = create("Frame", {
                BackgroundColor3 = Color3.fromRGB(245,245,250),
                Position = state and UDim2.new(0, 20, 0.5, -7) or UDim2.new(0, 2, 0.5, -7),
                Size = UDim2.new(0, 16, 0, 14),
                Parent = sw,
            })
            corner(knob, 7)

            local function set(v)
                state = v
                flagSet(flag, state)
                tween(sw, 0.2, { BackgroundColor3 = state and theme.Accent or theme.SurfaceAlt })
                tween(knob, 0.2, { Position = state and UDim2.new(0, 20, 0.5, -7) or UDim2.new(0, 2, 0.5, -7) })
                if opts.Callback then pcall(opts.Callback, state) end
            end
            local btn = create("TextButton", { BackgroundTransparency = 1, Text = "", Size = UDim2.fromScale(1,1), Parent = row })
            btn.MouseButton1Click:Connect(function() set(not state) end)
            flagSet(flag, state)
            return { Set = function(_, v) set(v) end, Get = function() return state end }
        end

        -- SLIDER
        function Tab:AddSlider(flag, opts)
            opts = opts or {}
            local min, max = opts.Min or 0, opts.Max or 100
            local rounding = opts.Rounding or 0
            local val = math.clamp(opts.Default or min, min, max)
            local row = makeRow(54)
            local label = create("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 12, 0, 6),
                Size = UDim2.new(1, -24, 0, 18),
                Text = opts.Title or "Slider",
                Parent = row,
            })
            applyText(label, {
                Font = opts.Font or Enum.Font.GothamSemibold,
                TextSize = opts.TextSize or 13,
            }, theme)
            local valLabel = create("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -60, 0, 6),
                Size = UDim2.new(0, 50, 0, 18),
                Text = tostring(val),
                TextXAlignment = Enum.TextXAlignment.Right,
                Parent = row,
            })
            applyText(valLabel, {
                Font = Enum.Font.GothamBold,
                TextSize = 12,
                TextColor = theme.Accent,
            }, theme)

            local bar = create("Frame", {
                BackgroundColor3 = theme.SurfaceAlt,
                Position = UDim2.new(0, 12, 1, -16),
                Size = UDim2.new(1, -24, 0, 6),
                Parent = row,
            })
            corner(bar, 3)
            local fill = create("Frame", {
                BackgroundColor3 = theme.Accent,
                Size = UDim2.new((val-min)/(max-min), 0, 1, 0),
                Parent = bar,
            })
            corner(fill, 3)

            local dragging = false
            local function update(x)
                local rel = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
                local raw = min + (max - min) * rel
                if rounding == 0 then val = math.floor(raw + 0.5)
                else val = math.floor(raw * (10^rounding) + 0.5) / (10^rounding) end
                fill.Size = UDim2.new(rel, 0, 1, 0)
                valLabel.Text = tostring(val)
                flagSet(flag, val)
                if opts.Callback then pcall(opts.Callback, val) end
            end
            bar.InputBegan:Connect(function(i)
                if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                    dragging = true; update(i.Position.X)
                end
            end)
            UserInputService.InputEnded:Connect(function(i)
                if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                    dragging = false
                end
            end)
            UserInputService.InputChanged:Connect(function(i)
                if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                    update(i.Position.X)
                end
            end)
            flagSet(flag, val)
            return {
                Set = function(_, v) val = math.clamp(v, min, max); update(bar.AbsolutePosition.X + bar.AbsoluteSize.X * ((val-min)/(max-min))) end,
                Get = function() return val end,
            }
        end

        -- DROPDOWN
        function Tab:AddDropdown(flag, opts)
            opts = opts or {}
            local list = opts.Values or {}
            local current = opts.Default or list[1]
            local open = false
            local row = makeRow(38)
            local label = create("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 12, 0, 0),
                Size = UDim2.new(1, -120, 1, 0),
                Text = opts.Title or "Dropdown",
                Parent = row,
            })
            applyText(label, { Font = Enum.Font.GothamSemibold, TextSize = 13 }, theme)

            local pick = create("TextButton", {
                BackgroundColor3 = theme.SurfaceAlt,
                Position = UDim2.new(1, -110, 0.5, -12),
                Size = UDim2.new(0, 100, 0, 24),
                Text = "  " .. tostring(current or "Select"),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextColor3 = theme.Text,
                Font = Enum.Font.Gotham,
                TextSize = 12,
                AutoButtonColor = false,
                Parent = row,
            })
            corner(pick, 6)
            stroke(pick, theme.Border, 1, 0.5)

            local arrow = create("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -18, 0, 0),
                Size = UDim2.new(0, 14, 1, 0),
                Text = "▼",
                TextColor3 = theme.SubText,
                Font = Enum.Font.GothamBold,
                TextSize = 10,
                Parent = pick,
            })

            local menu = create("Frame", {
                BackgroundColor3 = theme.Surface,
                Position = UDim2.new(1, -110, 1, 4),
                Size = UDim2.new(0, 100, 0, 0),
                ClipsDescendants = true,
                Visible = false,
                ZIndex = 5,
                Parent = row,
            })
            corner(menu, 6)
            stroke(menu, theme.Border, 1, 0.4)
            local layout = create("UIListLayout", { Padding = UDim.new(0, 2), Parent = menu })
            padding(menu, 4)

            local function rebuild()
                for _, c in ipairs(menu:GetChildren()) do
                    if c:IsA("TextButton") then c:Destroy() end
                end
                for _, v in ipairs(list) do
                    local b = create("TextButton", {
                        BackgroundColor3 = theme.SurfaceAlt,
                        BackgroundTransparency = 0.3,
                        Size = UDim2.new(1, 0, 0, 22),
                        Text = "  " .. tostring(v),
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextColor3 = theme.Text,
                        Font = Enum.Font.Gotham,
                        TextSize = 12,
                        AutoButtonColor = false,
                        ZIndex = 6,
                        Parent = menu,
                    })
                    corner(b, 4)
                    b.MouseButton1Click:Connect(function()
                        current = v
                        pick.Text = "  " .. tostring(v)
                        flagSet(flag, v)
                        if opts.Callback then pcall(opts.Callback, v) end
                        open = false; menu.Visible = false
                    end)
                end
            end
            rebuild()

            pick.MouseButton1Click:Connect(function()
                open = not open
                menu.Visible = open
                if open then
                    menu.Size = UDim2.new(0, 100, 0, 0)
                    tween(menu, 0.18, { Size = UDim2.new(0, 100, 0, math.min(#list, 6) * 24 + 8) })
                end
            end)

            flagSet(flag, current)
            return {
                Set = function(_, v) current = v; pick.Text = "  " .. tostring(v); flagSet(flag, v) end,
                Get = function() return current end,
                Refresh = function(_, newList) list = newList; rebuild() end,
            }
        end

        -- INPUT
        function Tab:AddInput(flag, opts)
            opts = opts or {}
            local row = makeRow(38)
            local label = create("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 12, 0, 0),
                Size = UDim2.new(0.4, -12, 1, 0),
                Text = opts.Title or "Input",
                Parent = row,
            })
            applyText(label, { Font = Enum.Font.GothamSemibold, TextSize = 13 }, theme)

            local box = create("TextBox", {
                BackgroundColor3 = theme.SurfaceAlt,
                Position = UDim2.new(0.4, 0, 0.5, -12),
                Size = UDim2.new(0.6, -12, 0, 24),
                PlaceholderText = opts.Placeholder or "Type...",
                PlaceholderColor3 = theme.SubText,
                Text = opts.Default or "",
                TextColor3 = theme.Text,
                Font = Enum.Font.Gotham,
                TextSize = 12,
                ClearTextOnFocus = false,
                Parent = row,
            })
            corner(box, 6)
            stroke(box, theme.Border, 1, 0.5)
            padding(box, 6)

            box.FocusLost:Connect(function(enter)
                flagSet(flag, box.Text)
                if opts.Callback then pcall(opts.Callback, box.Text, enter) end
            end)
            flagSet(flag, box.Text)
            return {
                Set = function(_, v) box.Text = tostring(v); flagSet(flag, box.Text) end,
                Get = function() return box.Text end,
            }
        end

        -- KEYBIND
        function Tab:AddKeybind(flag, opts)
            opts = opts or {}
            local current = opts.Default or Enum.KeyCode.E
            local listening = false
            local row = makeRow(38)
            local label = create("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 12, 0, 0),
                Size = UDim2.new(1, -100, 1, 0),
                Text = opts.Title or "Keybind",
                Parent = row,
            })
            applyText(label, { Font = Enum.Font.GothamSemibold, TextSize = 13 }, theme)

            local btn = create("TextButton", {
                BackgroundColor3 = theme.SurfaceAlt,
                Position = UDim2.new(1, -90, 0.5, -12),
                Size = UDim2.new(0, 80, 0, 24),
                Text = current.Name,
                TextColor3 = theme.Text,
                Font = Enum.Font.GothamBold,
                TextSize = 12,
                AutoButtonColor = false,
                Parent = row,
            })
            corner(btn, 6)
            stroke(btn, theme.Border, 1, 0.5)

            btn.MouseButton1Click:Connect(function()
                listening = true
                btn.Text = "..."
            end)
            UserInputService.InputBegan:Connect(function(input, processed)
                if processed then return end
                if listening and input.UserInputType == Enum.UserInputType.Keyboard then
                    current = input.KeyCode
                    btn.Text = current.Name
                    listening = false
                    flagSet(flag, current)
                    if opts.Callback then pcall(opts.Callback, current) end
                elseif not listening and input.KeyCode == current then
                    if opts.OnPress then pcall(opts.OnPress) end
                end
            end)
            flagSet(flag, current)
            return {
                Set = function(_, k) current = k; btn.Text = k.Name; flagSet(flag, k) end,
                Get = function() return current end,
            }
        end

        -- COLORPICKER (simple)
        function Tab:AddColorpicker(flag, opts)
            opts = opts or {}
            local color = opts.Default or Color3.fromRGB(255, 120, 120)
            local row = makeRow(38)
            local label = create("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 12, 0, 0),
                Size = UDim2.new(1, -50, 1, 0),
                Text = opts.Title or "Color",
                Parent = row,
            })
            applyText(label, { Font = Enum.Font.GothamSemibold, TextSize = 13 }, theme)

            local swatch = create("TextButton", {
                BackgroundColor3 = color,
                Position = UDim2.new(1, -38, 0.5, -10),
                Size = UDim2.new(0, 28, 0, 20),
                Text = "",
                AutoButtonColor = false,
                Parent = row,
            })
            corner(swatch, 6)
            stroke(swatch, theme.Border, 1, 0.4)

            local function rand()
                color = Color3.fromHSV(math.random(), 0.6 + math.random()*0.4, 0.7 + math.random()*0.3)
                swatch.BackgroundColor3 = color
                flagSet(flag, color)
                if opts.Callback then pcall(opts.Callback, color) end
            end
            swatch.MouseButton1Click:Connect(rand)
            flagSet(flag, color)
            return {
                Set = function(_, c) color = c; swatch.BackgroundColor3 = c; flagSet(flag, c) end,
                Get = function() return color end,
            }
        end

        return Tab
    end

    -- Convenience: notify from window
    function Window:Notify(opts)
        opts = opts or {}; opts.Theme = opts.Theme or cfg.Theme
        FluentMorph:Notify(opts)
    end

    function Window:Destroy()
        gui:Destroy()
    end

    function Window:SetAcrylicIntensity(v)
        local g = main:FindFirstChild("AcrylicGlass")
        if g then
            v = math.clamp(v, 0, 1)
            tween(g, 0.25, { BackgroundTransparency = 0.25 + (1 - v) * 0.25 })
        end
    end

    function Window:SetTheme(name)
        if Themes[name] then
            theme = Themes[name]
            main.BackgroundColor3 = theme.Background
            -- not exhaustive runtime restyling — recommend setting at creation
        end
    end

    FluentMorph.Windows[#FluentMorph.Windows+1] = Window
    return Window
end

-- ============================================================
-- UNLOAD
-- ============================================================
function FluentMorph:Unload()
    for _, w in ipairs(self.Windows) do
        pcall(function() w:Destroy() end)
    end
    if NotifyHolder and NotifyHolder.Parent then NotifyHolder.Parent:Destroy() end
    self.Unloaded = true
    self.Flags = {}
end

return FluentMorph
