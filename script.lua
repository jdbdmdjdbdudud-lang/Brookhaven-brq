--==================================================
-- ⚡ BARQ DELTA V8.1 — KAKASHI CYBER NEON EDITION ⚡
-- FIXED & STABILIZED EDITION + COMPACT SIZE
--==================================================

local PS  = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TS  = game:GetService("TweenService")
local RS  = game:GetService("RunService")
local CG  = game:GetService("CoreGui")
local SS  = game:GetService("SoundService")
local HS  = game:GetService("HttpService")
local TPS = game:GetService("TeleportService")
local LG  = game:GetService("Lighting")
local ST  = game:GetService("Stats")

local LP = PS.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

-- ============ THEME ============
local T = {
    Purple      = Color3.fromRGB(155, 65, 255),
    CyberBlue   = Color3.fromRGB(50, 180, 255),
    Lightning   = Color3.fromRGB(230, 240, 255),
    Light       = Color3.fromRGB(210, 170, 255),
    Dark        = Color3.fromRGB(10, 6, 20),
    Panel       = Color3.fromRGB(20, 12, 35),
    PanelLight  = Color3.fromRGB(28, 18, 48),
    Button      = Color3.fromRGB(45, 28, 75),
    ButtonHover = Color3.fromRGB(65, 40, 105),
    White       = Color3.fromRGB(255, 255, 255),
    Red         = Color3.fromRGB(230, 55, 75),
    Green       = Color3.fromRGB(50, 175, 115),
    Yellow      = Color3.fromRGB(255, 200, 60),
    Track       = Color3.fromRGB(35, 22, 55),
}

local GuiParent = PG
if gethui then
    local ok, r = pcall(gethui)
    if ok and r then GuiParent = r end
end

for _, g in ipairs({PG, CG, GuiParent}) do
    for _, n in ipairs({"BARQ_DELTA_V6","BARQ_DELTA_V7","BARQ_DELTA_V8"}) do
        local old = g:FindFirstChild(n)
        if old then pcall(function() old:Destroy() end) end
    end
end

-- ============ UTILITIES ============
local function getChar() return LP.Character end
local function getHum()
    local c = getChar()
    return c and c:FindFirstChildOfClass("Humanoid")
end
local function getRoot()
    local c = getChar()
    return c and c:FindFirstChild("HumanoidRootPart")
end
local function tween(o, t, p, s)
    local tw = TS:Create(o, TweenInfo.new(t or 0.2, s or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), p)
    tw:Play(); return tw
end
local function fmtTime(sec)
    return string.format("%02d:%02d", math.floor(sec/60), math.floor(sec%60))
end
local function getPlayerNames()
    local l = {}
    for _, p in ipairs(PS:GetPlayers()) do
        if p ~= LP then table.insert(l, p.Name) end
    end
    return l
end

local Connections = {}
local function track(c) table.insert(Connections, c); return c end
local function cleanup()
    for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
    Connections = {}
end

-- ============ SOUND ============
local Sound = {
    Click     = "rbxassetid://7697404645",
    ToggleOn  = "rbxassetid://9114660046",
    ToggleOff = "rbxassetid://9118823034",
    Notify    = "rbxassetid://6042053626",
    Success   = "rbxassetid://6026984224",
    Whoosh    = "rbxassetid://9125402735",
    Electric  = "rbxassetid://9125638093",
}
local function playSound(id, vol)
    pcall(function()
        local s = Instance.new("Sound", SS)
        s.SoundId = id; s.Volume = vol or 0.35; s:Play()
        task.delay(3, function() if s then s:Destroy() end end)
    end)
end

-- ============ NEON GRADIENT ============
local neonGradients = {}
local function applyNeon(parent, thickness)
    local s = Instance.new("UIStroke", parent)
    s.Thickness = thickness or 2
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Color = Color3.new(1, 1, 1)
    local g = Instance.new("UIGradient", s)
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, T.Purple),
        ColorSequenceKeypoint.new(0.33, T.CyberBlue),
        ColorSequenceKeypoint.new(0.66, T.Lightning),
        ColorSequenceKeypoint.new(1, T.Purple),
    })
    table.insert(neonGradients, g)
    return s, g
end
track(RS.RenderStepped:Connect(function(dt)
    for _, g in ipairs(neonGradients) do
        if g.Parent and g.Parent.Parent then
            g.Rotation = (g.Rotation + dt * 45) % 360
        end
    end
end))

-- ============ MAIN GUI ============
local Gui = Instance.new("ScreenGui")
Gui.Name           = "BARQ_DELTA_V8"
Gui.ResetOnSpawn   = false
Gui.IgnoreGuiInset = true
Gui.DisplayOrder   = 999
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.Parent         = GuiParent

-- ============ NOTIFICATIONS ============
local notifQ, notifBusy = {}, false
local notifColors = {info=T.Purple, success=T.Green, error=T.Red, warning=T.Yellow}

local function notify(msg, kind)
    if not Gui or not Gui.Parent then return end
    kind = kind or "info"
    table.insert(notifQ, {msg=msg, kind=kind})
    playSound(Sound.Notify, 0.3)
    if notifBusy then return end
    notifBusy = true
    task.spawn(function()
        while #notifQ > 0 do
            local it = table.remove(notifQ, 1)
            if not Gui.Parent then break end
            local f = Instance.new("Frame")
            f.Size = UDim2.fromOffset(320, 46)
            f.Position = UDim2.new(1, 20, 0, 80)
            f.BackgroundColor3 = T.Panel
            f.BorderSizePixel = 0
            f.Parent = Gui
            Instance.new("UICorner", f).CornerRadius = UDim.new(0, 10)
            local st = Instance.new("UIStroke", f)
            st.Color = notifColors[it.kind]; st.Thickness = 2
            local acc = Instance.new("Frame", f)
            acc.Size = UDim2.fromOffset(4, 30); acc.Position = UDim2.fromOffset(0, 8)
            acc.BackgroundColor3 = notifColors[it.kind]; acc.BorderSizePixel = 0
            Instance.new("UICorner", acc).CornerRadius = UDim.new(1, 0)
            local l = Instance.new("TextLabel", f)
            l.Size = UDim2.new(1, -20, 1, 0); l.Position = UDim2.fromOffset(14, 0)
            l.BackgroundTransparency = 1; l.Text = it.msg; l.TextColor3 = T.White
            l.TextSize = 14; l.Font = Enum.Font.GothamBold
            l.TextXAlignment = Enum.TextXAlignment.Left
            tween(f, 0.3, {Position=UDim2.new(1,-340,0,80)}, Enum.EasingStyle.Back)
            task.wait(2.5)
            tween(f, 0.25, {Position=UDim2.new(1,20,0,80)})
            task.wait(0.3)
            if f.Parent then f:Destroy() end
        end
        notifBusy = false
    end)
end

-- ============ MAIN WINDOW (SIZE: 720x430) ============
local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(720, 430)
Main.Position = UDim2.new(0.5, -360, 0.5, -215)
Main.BackgroundColor3 = T.Dark
Main.BorderSizePixel = 0
Main.Parent = Gui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 16)
local MainStroke = applyNeon(Main, 2.5)
local MainScale = Instance.new("UIScale", Main)

local function updateScale()
    local cam = workspace.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    MainScale.Scale = math.clamp(math.min(vp.X/740, vp.Y/450), 0.45, 1)
end
updateScale()

-- ============ TITLE BAR (50px) ============
local TitleBar = Instance.new("Frame", Main)
TitleBar.Size = UDim2.new(1, 0, 0, 50)
TitleBar.BackgroundTransparency = 1

local KakashiIcon = Instance.new("ImageLabel", TitleBar)
KakashiIcon.Image = "rbxthumb://type=Asset&id=6675147480&w=420&h=420"
KakashiIcon.Size = UDim2.fromOffset(38, 38)
KakashiIcon.Position = UDim2.fromOffset(10, 6)
KakashiIcon.BackgroundColor3 = T.Panel
Instance.new("UICorner", KakashiIcon).CornerRadius = UDim.new(1, 0)
applyNeon(KakashiIcon, 2)

local TitleLabel = Instance.new("TextLabel", TitleBar)
TitleLabel.Size = UDim2.new(1, -260, 0, 22)
TitleLabel.Position = UDim2.fromOffset(56, 4)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "⚡ BARQ DELTA | KAKASHI EDITION"
TitleLabel.TextColor3 = T.White
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 14
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left

local SubTitle = Instance.new("TextLabel", TitleBar)
SubTitle.Size = UDim2.new(1, -260, 0, 18)
SubTitle.Position = UDim2.fromOffset(56, 27)
SubTitle.BackgroundTransparency = 1
SubTitle.Text = "V8.1 • FIXED & STABILIZED"
SubTitle.TextColor3 = T.Light
SubTitle.Font = Enum.Font.Gotham
SubTitle.TextSize = 10
SubTitle.TextXAlignment = Enum.TextXAlignment.Left

local VersionTag = Instance.new("TextLabel", TitleBar)
VersionTag.Size = UDim2.fromOffset(52, 18)
VersionTag.Position = UDim2.new(1, -128, 0, 16)
VersionTag.BackgroundColor3 = T.Purple
VersionTag.Text = "V8.1"
VersionTag.TextColor3 = T.White
VersionTag.TextSize = 9
VersionTag.Font = Enum.Font.GothamBold
Instance.new("UICorner", VersionTag).CornerRadius = UDim.new(0, 5)

local function makeTopBtn(txt, off, col)
    local b = Instance.new("TextButton", TitleBar)
    b.Size = UDim2.fromOffset(32, 30)
    b.Position = UDim2.new(1, off, 0, 10)
    b.AnchorPoint = Vector2.new(1, 0)
    b.BackgroundColor3 = col
    b.Text = txt; b.TextColor3 = T.White
    b.TextSize = 18; b.Font = Enum.Font.GothamBold
    b.AutoButtonColor = false
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
    b.MouseEnter:Connect(function() tween(b, 0.15, {BackgroundColor3 = col:Lerp(Color3.new(1,1,1), 0.25)}) end)
    b.MouseLeave:Connect(function() tween(b, 0.15, {BackgroundColor3 = col}) end)
    b.MouseButton1Click:Connect(function() playSound(Sound.Click, 0.3) end)
    return b
end

local MinimizeBtn = makeTopBtn("—", -48, T.Button)
local CloseBtn    = makeTopBtn("×", -10, T.Red)

-- ============ NAV SIDEBAR (148px) ============
local Nav = Instance.new("Frame", Main)
Nav.Size = UDim2.new(0, 148, 1, -64)
Nav.Position = UDim2.fromOffset(8, 56)
Nav.BackgroundColor3 = T.Panel
Nav.BorderSizePixel = 0
Instance.new("UICorner", Nav).CornerRadius = UDim.new(0, 10)

local NavScroll = Instance.new("ScrollingFrame", Nav)
NavScroll.Size = UDim2.new(1, -8, 1, -8)
NavScroll.Position = UDim2.fromOffset(4, 4)
NavScroll.BackgroundTransparency = 1
NavScroll.BorderSizePixel = 0
NavScroll.ScrollBarThickness = 3
NavScroll.ScrollBarImageColor3 = T.Purple
NavScroll.ScrollBarImageTransparency = 0.4
NavScroll.CanvasSize = UDim2.new(0, 0, 0, 0)

local NavLayout = Instance.new("UIListLayout", NavScroll)
NavLayout.Padding = UDim.new(0, 4)
NavLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
NavLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    NavScroll.CanvasSize = UDim2.new(0, 0, 0, NavLayout.AbsoluteContentSize.Y + 10)
end)

-- ============ CONTENT (556px wide) ============
local Content = Instance.new("Frame", Main)
Content.Size = UDim2.new(1, -166, 1, -64)
Content.Position = UDim2.fromOffset(164, 56)
Content.BackgroundColor3 = T.Panel
Content.BorderSizePixel = 0
Content.ClipsDescendants = true
Instance.new("UICorner", Content).CornerRadius = UDim.new(0, 10)

local Watermark = Instance.new("ImageLabel", Content)
Watermark.Image = "rbxthumb://type=Asset&id=6675147480&w=420&h=420"
Watermark.Size = UDim2.fromScale(1, 1)
Watermark.BackgroundTransparency = 1
Watermark.ImageTransparency = 0.92
Watermark.ScaleType = Enum.ScaleType.Fit
Watermark.ZIndex = 0

-- ============ PAGES ============
local Pages = {}
local function makePage(name)
    local p = Instance.new("ScrollingFrame", Content)
    p.Name = name
    p.Size = UDim2.new(1, -14, 1, -14)
    p.Position = UDim2.fromOffset(7, 7)
    p.BackgroundTransparency = 1
    p.BorderSizePixel = 0
    p.ScrollBarThickness = 5
    p.ScrollBarImageColor3 = T.Purple
    p.ScrollBarImageTransparency = 0.5
    p.Visible = false
    p.ZIndex = 2
    local l = Instance.new("UIListLayout", p)
    l.Padding = UDim.new(0, 7)
    l:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        p.CanvasSize = UDim2.new(0, 0, 0, l.AbsoluteContentSize.Y + 20)
    end)
    local pd = Instance.new("UIPadding", p)
    pd.PaddingTop = UDim.new(0, 6)
    pd.PaddingBottom = UDim.new(0, 10)
    Pages[name] = p
    return p
end

-- ============ COMPONENTS ============
local function makeSection(parent, text)
    local f = Instance.new("Frame", parent)
    f.Size = UDim2.new(1, -10, 0, 30)
    f.BackgroundTransparency = 1
    local l1 = Instance.new("Frame", f)
    l1.Size = UDim2.new(0, 26, 0, 2)
    l1.Position = UDim2.new(0, 6, 0.5, -1)
    l1.BackgroundColor3 = T.Purple; l1.BorderSizePixel = 0
    local l = Instance.new("TextLabel", f)
    l.Size = UDim2.new(1, -70, 1, 0); l.Position = UDim2.fromOffset(40, 0)
    l.BackgroundTransparency = 1; l.Text = text
    l.TextColor3 = T.Light; l.TextSize = 12; l.Font = Enum.Font.GothamBold
    l.TextXAlignment = Enum.TextXAlignment.Left
    local l2 = Instance.new("Frame", f)
    l2.Size = UDim2.new(1, -150, 0, 2)
    l2.Position = UDim2.new(0, 140, 0.5, -1)
    l2.BackgroundColor3 = T.Purple; l2.BackgroundTransparency = 0.7; l2.BorderSizePixel = 0
    return f
end

local function makeLabel(parent, text, height, color, size)
    local l = Instance.new("TextLabel", parent)
    l.Size = UDim2.new(1, -10, 0, height or 36)
    l.BackgroundTransparency = 1
    l.Text = text; l.TextColor3 = color or T.Light
    l.TextSize = size or 14; l.Font = Enum.Font.GothamBold
    return l
end

local function makeButton(parent, text, callback, height, skipHover)
    local b = Instance.new("TextButton", parent)
    b.Size = UDim2.new(1, -10, 0, height or 38)
    b.BackgroundColor3 = T.Button
    b.Text = text; b.TextColor3 = T.White
    b.TextSize = 13; b.Font = Enum.Font.GothamBold
    b.AutoButtonColor = false
    b:SetAttribute("Active", false)
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 9)

    if not skipHover then
        b.MouseEnter:Connect(function()
            if not b:GetAttribute("Active") then
                tween(b, 0.15, {BackgroundColor3 = T.ButtonHover})
            end
        end)
        b.MouseLeave:Connect(function()
            if not b:GetAttribute("Active") then
                tween(b, 0.15, {BackgroundColor3 = T.Button})
            end
        end)
    end

    b.MouseButton1Click:Connect(function()
        playSound(Sound.Click, 0.3)
        tween(b, 0.08, {BackgroundColor3 = T.Purple})
        task.delay(0.15, function()
            if b.Parent then
                if b:GetAttribute("Active") then
                    tween(b, 0.15, {BackgroundColor3 = T.Purple})
                else
                    tween(b, 0.15, {BackgroundColor3 = T.ButtonHover})
                end
            end
        end)
        local ok, err = pcall(callback)
        if not ok then
            warn("[BARQ] " .. tostring(err))
            notify("خطأ: " .. tostring(err), "error")
        end
    end)
    return b
end

local function makeToggle(parent, text, default, callback)
    local c = Instance.new("Frame", parent)
    c.Size = UDim2.new(1, -10, 0, 40)
    c.BackgroundColor3 = T.Button
    c.BorderSizePixel = 0
    Instance.new("UICorner", c).CornerRadius = UDim.new(0, 9)

    local l = Instance.new("TextLabel", c)
    l.Size = UDim2.new(1, -70, 1, 0); l.Position = UDim2.fromOffset(12, 0)
    l.BackgroundTransparency = 1; l.Text = text
    l.TextColor3 = T.White; l.TextSize = 13; l.Font = Enum.Font.GothamBold
    l.TextXAlignment = Enum.TextXAlignment.Left

    local sw = Instance.new("Frame", c)
    sw.Size = UDim2.fromOffset(42, 22)
    sw.Position = UDim2.new(1, -52, 0.5, -11)
    sw.BackgroundColor3 = T.Track; sw.BorderSizePixel = 0
    Instance.new("UICorner", sw).CornerRadius = UDim.new(1, 0)

    local kn = Instance.new("Frame", sw)
    kn.Size = UDim2.fromOffset(18, 18)
    kn.Position = UDim2.fromOffset(2, 2)
    kn.BackgroundColor3 = T.White; kn.BorderSizePixel = 0
    Instance.new("UICorner", kn).CornerRadius = UDim.new(1, 0)

    local state_ = default or false
    local function render()
        if state_ then
            tween(sw, 0.2, {BackgroundColor3 = T.Green})
            tween(kn, 0.2, {Position = UDim2.fromOffset(22, 2)})
        else
            tween(sw, 0.2, {BackgroundColor3 = T.Track})
            tween(kn, 0.2, {Position = UDim2.fromOffset(2, 2)})
        end
    end
    render()

    local btn = Instance.new("TextButton", c)
    btn.Size = UDim2.fromScale(1, 1)
    btn.BackgroundTransparency = 1; btn.Text = ""
    btn.MouseButton1Click:Connect(function()
        state_ = not state_; render()
        playSound(state_ and Sound.ToggleOn or Sound.ToggleOff, 0.35)
        if callback then
            local ok, err = pcall(callback, state_)
            if not ok then
                warn("[BARQ] " .. tostring(err))
                notify("خطأ في التبديل", "error")
            end
        end
    end)
    return c, function() return state_ end
end

local function makeSlider(parent, text, min, max, default, callback)
    local c = Instance.new("Frame", parent)
    c.Size = UDim2.new(1, -10, 0, 60)
    c.BackgroundColor3 = T.Button; c.BorderSizePixel = 0
    Instance.new("UICorner", c).CornerRadius = UDim.new(0, 9)

    local l = Instance.new("TextLabel", c)
    l.Size = UDim2.new(1, -70, 0, 26); l.Position = UDim2.fromOffset(12, 3)
    l.BackgroundTransparency = 1; l.Text = text
    l.TextColor3 = T.White; l.TextSize = 13; l.Font = Enum.Font.GothamBold
    l.TextXAlignment = Enum.TextXAlignment.Left

    local vl = Instance.new("TextLabel", c)
    vl.Size = UDim2.fromOffset(55, 26); vl.Position = UDim2.new(1, -62, 0, 3)
    vl.BackgroundTransparency = 1
    vl.Text = string.format("%.0f", default)
    vl.TextColor3 = T.Light; vl.TextSize = 13; vl.Font = Enum.Font.GothamBold
    vl.TextXAlignment = Enum.TextXAlignment.Right

    local tr = Instance.new("Frame", c)
    tr.Size = UDim2.new(1, -24, 0, 6)
    tr.Position = UDim2.new(0, 12, 0, 40)
    tr.BackgroundColor3 = T.Track; tr.BorderSizePixel = 0
    Instance.new("UICorner", tr).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame", tr)
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = T.Purple; fill.BorderSizePixel = 0
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local kn = Instance.new("Frame", tr)
    kn.Size = UDim2.fromOffset(14, 14)
    kn.AnchorPoint = Vector2.new(0.5, 0.5)
    kn.Position = UDim2.new(0, 0, 0.5, 0)
    kn.BackgroundColor3 = T.Light; kn.BorderSizePixel = 0
    Instance.new("UICorner", kn).CornerRadius = UDim.new(1, 0)

    local value = default
    local dragging = false

    local function setValue(v, fire)
        value = math.clamp(v, min, max)
        local r = (value - min) / (max - min)
        fill.Size = UDim2.new(r, 0, 1, 0)
        kn.Position = UDim2.new(r, 0, 0.5, 0)
        vl.Text = string.format("%.0f", value)
        if fire and callback then
            local ok, err = pcall(callback, value)
            if not ok then warn("[BARQ] " .. tostring(err)) end
        end
    end
    setValue(default, false)

    local function updateFromPos(pos)
        local x = tr.AbsolutePosition.X
        local w = tr.AbsoluteSize.X
        local r = math.clamp((pos.X - x) / w, 0, 1)
        setValue(min + r * (max - min), true)
    end

    local inp = Instance.new("TextButton", c)
    inp.Size = UDim2.fromScale(1, 1); inp.BackgroundTransparency = 1; inp.Text = ""
    inp.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true; updateFromPos(i.Position)
        end
    end)
    track(UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement
        or i.UserInputType == Enum.UserInputType.Touch) then
            updateFromPos(i.Position)
        end
    end))
    track(UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))

    return c, function() return value end, setValue
end

local function makeTextbox(parent, placeholder, callback)
    local c = Instance.new("Frame", parent)
    c.Size = UDim2.new(1, -10, 0, 38)
    c.BackgroundColor3 = T.Button; c.BorderSizePixel = 0
    Instance.new("UICorner", c).CornerRadius
