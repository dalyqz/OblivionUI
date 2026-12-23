# Where each block goes

Paste each block on a new line directly under the quoted line. These replace the earlier blocks, so paste into a clean original or just use the finished files.

## Library.lua: Core settings

Put this just under the line `Library.Overlay = Overlay`

```lua
do
    local Lighting = cloneref(game:GetService("Lighting"))
    local Http = cloneref(game:GetService("HttpService"))

    Library.Fx = {
        TabMode = "Left",
        Sound = "Click",
        CustomSound = "",
        Volume = 1,
        Glass = false,
        Blur = false,
        Background = "None",
        GradientText = false,
        GradientOutline = false,
        GlassLevel = 8,
        GradientA = Color3.fromRGB(80, 160, 255),
        GradientB = Color3.fromRGB(170, 80, 255),
        Outline = "None",
        OutlineColor = Color3.fromRGB(190, 130, 255),
        OutlineSpeed = 220,
        OutlineLength = 110,
    }
    Library.FxServices = { Lighting = Lighting, Http = Http }

    function Library:FxSequence()
        return ColorSequence.new(Library.Fx.GradientA, Library.Fx.GradientB)
    end
end
```

## Library.lua: Gradient text and gradient outlines

Put this just under the line `local ActiveTabTweens = setmetatable({}, { __mode = "k" })`

```lua
do
    local Strokes = setmetatable({}, { __mode = "k" })
    local Texts = setmetatable({}, { __mode = "k" })

    local function Sample(Object)
        local Main = Library.Window and Library.Window.MainFrame
        if not Main then return Library.Fx.GradientA end

        local Alpha = (Object.AbsolutePosition.X - Main.AbsolutePosition.X) / math.max(Main.AbsoluteSize.X, 1)
        return Library.Fx.GradientA:Lerp(Library.Fx.GradientB, math.clamp(Alpha, 0, 1))
    end

    local function Paint(Object, Data)
        local Property = Data.Property
        local Base = Property == "Color" and Library.Scheme.OutlineColor or Library.Scheme.FontColor
        local Current = Object[Property]
        local White = Color3.new(1, 1, 1)

        --// Buttons and boxes with a fill would have it tinted by a gradient, so only their text is coloured
        if Property == "TextColor3" and Object.BackgroundTransparency < 0.99 then
            if Data.Gradient then Data.Gradient.Enabled = false end
            if Current == Base or Current == White or Current == Data.Painted then
                Data.Painted = Sample(Object)
                Object[Property] = Data.Painted
            end
            return
        end

        local Owned = Current == Base or Current == White or Current == Data.Painted
        if not Data.Gradient then
            Data.Gradient = New("UIGradient", { Name = "FxGradient", Parent = Object })
        end
        Data.Gradient.Color = Library:FxSequence()
        Data.Gradient.Enabled = Owned
        if Owned and Current ~= White then
            Object[Property] = White
        end
    end

    local function Track(Store, Object, Property)
        local Data = Store[Object]
        if not Data then
            Data = { Property = Property }
            Store[Object] = Data
            Data.Connection = Object:GetPropertyChangedSignal(Property):Connect(function()
                if Store[Object] == Data and Object[Property] ~= Color3.new(1, 1, 1) and Object[Property] ~= Data.Painted then
                    Paint(Object, Data)
                end
            end)
        end
        Paint(Object, Data)
    end

    local function Release(Store)
        for Object, Data in Store do
            Data.Connection:Disconnect()
            if Data.Gradient then Data.Gradient:Destroy() end
            Store[Object] = nil

            local Theme = Library.Registry[Object]
            local Index = Theme and Theme[Data.Property]
            if typeof(Index) == "string" and Library.Scheme[Index] then
                Object[Data.Property] = Library.Scheme[Index]
            end
        end
    end

    local function Consider(Object)
        local Theme = Library.Registry[Object]
        if not Theme then return end

        if Object:IsA("UIStroke") then
            if Library.Fx.GradientOutline and Theme.Color == "OutlineColor" and Object.ApplyStrokeMode == Enum.ApplyStrokeMode.Border then
                Track(Strokes, Object, "Color")
            end
        elseif Object:IsA("TextLabel") or Object:IsA("TextButton") or Object:IsA("TextBox") then
            if Library.Fx.GradientText and Theme.TextColor3 == "FontColor" and not Object:FindFirstChild("IconPadding") then
                Track(Texts, Object, "TextColor3")
            end
        end
    end

    function Library:RefreshGradients()
        if not Library.Fx.GradientOutline then Release(Strokes) end
        if not Library.Fx.GradientText then Release(Texts) end

        for _, Object in Library.ScreenGui:GetDescendants() do
            Consider(Object)
        end
    end

    function Library:SetupGradients()
        Library:GiveSignal(Library.ScreenGui.DescendantAdded:Connect(function(Object)
            task.defer(Consider, Object)
        end))
    end
end
```

## Library.lua: Animated outline (zap / sweep)

Put this just under the line `local CurrentMenu`

```lua
do
    local Segments = 18

    --// Point on a rounded rectangle, walking clockwise from the top left
    local function PerimeterPoint(Distance, W, H, R)
        local Flat, Tall, Arc = W - 2 * R, H - 2 * R, R * math.pi / 2
        Distance %= 2 * Flat + 2 * Tall + 4 * Arc

        local Sides = {
            { Flat, Vector2.new(R, 0), Vector2.xAxis },
            { Arc, Vector2.new(W - R, R), -90 },
            { Tall, Vector2.new(W, R), Vector2.yAxis },
            { Arc, Vector2.new(W - R, H - R), 0 },
            { Flat, Vector2.new(W - R, H), -Vector2.xAxis },
            { Arc, Vector2.new(R, H - R), 90 },
            { Tall, Vector2.new(0, H - R), -Vector2.yAxis },
            { Arc, Vector2.new(R, R), 180 },
        }

        for Index, Side in Sides do
            local Length = Side[1]
            if Distance <= Length then
                if Index % 2 == 1 then
                    return Side[2] + Side[3] * Distance
                end

                local Angle = math.rad(Side[3] + (Length > 0 and Distance / Length or 0) * 90)
                return Side[2] + Vector2.new(math.cos(Angle), math.sin(Angle)) * R
            end
            Distance -= Length
        end

        return Vector2.new(R, 0)
    end

    function Library:SetupOutlineAnimation(MainFrame)
        local Layer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            ZIndex = 8000,
            Parent = MainFrame,
        })

        local Lines = {}
        for Index = 1, Segments do
            Lines[Index] = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Parent = Layer })
            New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Lines[Index] })
        end

        local Sweep = New("UIStroke", { Color = "WhiteColor", Thickness = 2, Enabled = false, Parent = MainFrame })
        Library.Registry[Sweep] = nil
        local Band = New("UIGradient", {
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.34, 1),
                NumberSequenceKeypoint.new(0.5, 0),
                NumberSequenceKeypoint.new(0.66, 1),
                NumberSequenceKeypoint.new(1, 1),
            }),
            Parent = Sweep,
        })

        local Head = 0
        Library:GiveSignal(RunService.RenderStepped:Connect(function(Delta)
            local Fx = Library.Fx
            Layer.Visible = Fx.Outline == "Zap" and MainFrame.Visible
            Sweep.Enabled = Fx.Outline == "Sweep"
            if Sweep.Enabled then
                Sweep.Color = Fx.OutlineColor
                Band.Rotation = (os.clock() * Fx.OutlineSpeed * 0.6) % 360
            end
            if not Layer.Visible then return end

            local Size = MainFrame.AbsoluteSize / Library.DPIScale
            local Radius = math.min(Library.CornerRadius, Size.Y / 2)
            Head += Fx.OutlineSpeed * Delta

            local Step = Fx.OutlineLength / Segments
            local Previous = PerimeterPoint(Head, Size.X, Size.Y, Radius)
            for Index, Line in Lines do
                local Point = PerimeterPoint(Head - Index * Step, Size.X, Size.Y, Radius)
                if Index < Segments then
                    Point += Vector2.new(math.random(-4, 4), math.random(-4, 4))
                end

                local Difference = Previous - Point
                local Middle = (Previous + Point) / 2
                Line.Position = UDim2.fromOffset(Middle.X, Middle.Y)
                Line.Size = UDim2.fromOffset(Difference.Magnitude + 1, 2)
                Line.Rotation = math.deg(math.atan2(Difference.Y, Difference.X))
                Line.BackgroundColor3 = Fx.OutlineColor
                Line.BackgroundTransparency = (Index - 1) / Segments
                Previous = Point
            end

        end))
    end
end
```

## Library.lua: Liquid glass

Put this just under the line `local TooltipMeasureId = 0`

```lua
do
    local Tracked = setmetatable({}, { __mode = "k" })

    local function Level()
        local Fx = Library.Fx
        if Fx.Glass then return Fx.GlassLevel / 15 end
        return Fx.Background ~= "None" and 0.35 or 0
    end

    local function Apply(Object, Data)
        --// Controls fade less than panels so they stay readable
        local Amount = Level() * (Data.Control and 0.7 or 1)
        Data.Applied = Data.Original + (1 - Data.Original) * Amount
        Object.BackgroundTransparency = Data.Applied
    end

    local function Consider(Object)
        if Tracked[Object] or not Object:IsA("GuiObject") or Object.Name:sub(1, 2) == "Fx" then return end

        local Parts = Library.FxParts
        if Object.Parent == Parts.Tabs then return end

        local Theme = Library.Registry[Object]
        local Index = Theme and Theme.BackgroundColor3
        if not (Index == "MainColor" or Index == "BackgroundColor" or typeof(Index) == "function") then return end

        local Data = { Control = Index == "MainColor", Original = Object.BackgroundTransparency }
        Tracked[Object] = Data
        Apply(Object, Data)

        Library:GiveSignal(Object:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function()
            if math.abs(Object.BackgroundTransparency - Data.Applied) > 0.001 then
                Data.Original = Object.BackgroundTransparency
                Apply(Object, Data)
            end
        end))
    end

    function Library:RefreshSurfaces()
        for Object, Data in Tracked do
            Apply(Object, Data)
        end

        local Sheen = Library.FxParts and Library.FxParts.MainFrame:FindFirstChild("FxSheen")
        if Sheen then Sheen.Visible = Library.Fx.Glass end
    end

    --// Roblox cannot blur behind a single frame, so the glass is transparency, a sheen and optional world blur
    function Library:SetupGlass(MainFrame)
        local Sheen = New("Frame", {
            Name = "FxSheen",
            BackgroundColor3 = "WhiteColor",
            Size = UDim2.fromScale(1, 1),
            Visible = false,
            ZIndex = 0,
            Parent = MainFrame,
        })
        table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius), Parent = Sheen }))
        New("UIGradient", {
            Rotation = 65,
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.86),
                NumberSequenceKeypoint.new(0.35, 0.98),
                NumberSequenceKeypoint.new(0.55, 0.93),
                NumberSequenceKeypoint.new(1, 0.97),
            }),
            Parent = Sheen,
        })

        for _, Root in { MainFrame, Library.Floats } do
            Library:GiveSignal(Root.DescendantAdded:Connect(function(Object)
                task.defer(Consider, Object)
            end))
            for _, Object in Root:GetDescendants() do
                Consider(Object)
            end
        end
        Consider(MainFrame)

        local Blur = Instance.new("BlurEffect")
        Blur.Size = 14
        Blur.Enabled = false
        Blur.Parent = Library.FxServices.Lighting

        Library:GiveSignal(RunService.RenderStepped:Connect(function()
            Blur.Enabled = Library.Fx.Blur and MainFrame.Visible
        end))
        Library:OnUnload(function()
            Blur:Destroy()
        end)
    end
end
```

## Library.lua: Animated backgrounds

Put this just under the line `local LastTooltipText = ""`

```lua
do
    function Library:SetupBackground(MainFrame)
        local Layer = New("Frame", {
            Name = "FxBackground",
            BackgroundColor3 = "WhiteColor",
            ClipsDescendants = true,
            Size = UDim2.fromScale(1, 1),
            Visible = false,
            ZIndex = 0,
            Parent = MainFrame,
        })
        table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius), Parent = Layer }))
        local Gradient = New("UIGradient", { Parent = Layer })

        local Dots = {}
        local Random = Random.new()
        for Index = 1, 30 do
            local Size = Random:NextInteger(2, 5)
            local Dot = New("Frame", {
                Name = "FxDot",
                BackgroundColor3 = "WhiteColor",
                BackgroundTransparency = Random:NextNumber(0.3, 0.7),
                Size = UDim2.fromOffset(Size, Size),
                ZIndex = 0,
                Parent = Layer,
            })
            New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Dot })
            Dots[Index] = { Dot = Dot, X = Random:NextNumber(), Y = Random:NextNumber(), Speed = Random:NextNumber(0.02, 0.09) }
        end

        local Clock = 0
        Library:GiveSignal(RunService.RenderStepped:Connect(function(Delta)
            local Fx = Library.Fx
            Layer.Visible = Fx.Background ~= "None" and MainFrame.Visible
            if not Layer.Visible then return end

            Clock += Delta
            local Base = Library.Scheme.BackgroundColor
            local A, B = Base:Lerp(Fx.GradientA, 0.5), Base:Lerp(Fx.GradientB, 0.5)
            Gradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, A),
                ColorSequenceKeypoint.new(0.5, B),
                ColorSequenceKeypoint.new(1, A),
            })
            Gradient.Rotation = Fx.Background == "Aurora" and (Clock * 25) % 360 or 20
            Gradient.Offset = Fx.Background == "Waves" and Vector2.new(math.sin(Clock * 0.8) * 0.5, 0) or Vector2.zero

            for _, Info in Dots do
                Info.Dot.Visible = Fx.Background == "Particles"
                if Info.Dot.Visible then
                    Info.Y = (Info.Y - Info.Speed * Delta) % 1
                    Info.Dot.Position = UDim2.fromScale(0.03 + Info.X * 0.94, 0.03 + Info.Y * 0.94)
                end
            end
        end))
    end
end
```

## Library.lua: Tab switch sounds and MP3 player

Put this just under the line `local LastTooltipMaxWidth = 0`

```lua
do
    local SoundService = cloneref(game:GetService("SoundService"))

    Library.TabSounds = {
        None = "",
        Click = "rbxasset://sounds/clickfast.wav",
        Switch = "rbxasset://sounds/switch.wav",
        Ping = "rbxasset://sounds/electronicpingshort.wav",
    }

    function Library:PlayTabSound()
        local Fx = Library.Fx
        local Id = Library.TabSounds[Fx.Sound]

        if Fx.Sound == "Custom" then
            Id = Fx.CustomSound
            if tonumber(Id) then
                Id = "rbxassetid://" .. Id
            elseif getcustomasset and isfile and Id ~= "" and isfile(Id) then
                Id = getcustomasset(Id)
            end
        end

        if not Id or Id == "" then return end

        local Sound = Instance.new("Sound")
        Sound.SoundId = Id
        Sound.Volume = Fx.Volume
        Sound.PlayOnRemove = true
        Sound.Parent = SoundService
        Sound:Destroy()
    end
end

do
    local SoundService = cloneref(game:GetService("SoundService"))
    local Folder = "Obsidian/audio"
    local Current

    local function EnsureFolder()
        if not (makefolder and isfolder) then return end
        if not isfolder("Obsidian") then makefolder("Obsidian") end
        if not isfolder(Folder) then makefolder(Folder) end
    end

    --// Accepts an asset id, a workspace file or a direct link
    function Library:ResolveAudio(Source)
        Source = tostring(Source or ""):match("^%s*(.-)%s*$")
        if Source == "" then return nil end
        if tonumber(Source) then return "rbxassetid://" .. Source end
        if Source:match("^rbxasset") then return Source end
        if not getcustomasset then return nil end

        if Source:match("^https?://") then
            local Name = (Source:gsub("[%?#].*$", ""):match("([^/]+)$") or "track"):gsub("[^%w%._%-]", "_")
            local Sum = 0
            for Index = 1, #Source do
                Sum = (Sum * 31 + Source:byte(Index)) % 1000000
            end

            EnsureFolder()
            local Path = string.format("%s/%d_%s", Folder, Sum, Name:match("%.%w+$") and Name or Name .. ".mp3")
            if not isfile(Path) then
                local Response = request({ Url = Source, Method = "GET" })
                if not Response.Success then return nil end
                writefile(Path, Response.Body)
            end
            return getcustomasset(Path)
        end

        return isfile(Source) and getcustomasset(Source) or nil
    end

    function Library:StopAudio()
        if Current then
            Current:Destroy()
            Current = nil
        end
    end

    --// Library:PlayAudio("song.mp3", { Volume = 1, Loop = false }) works without any UI
    function Library:PlayAudio(Source, Options)
        Options = Options or {}
        local Id = Library:ResolveAudio(Source)
        if not Id then return nil end

        Library:StopAudio()
        Current = Instance.new("Sound")
        Current.SoundId = Id
        Current.Volume = Options.Volume or 1
        Current.Looped = Options.Loop == true
        Current.Parent = SoundService
        Current:Play()
        return Current
    end

    function Library:SetAudioVolume(Volume)
        if Current then Current.Volume = Volume end
    end

    function Library:ListAudio()
        local List = {}
        if listfiles and isfolder and isfolder(Folder) then
            for _, Path in listfiles(Folder) do
                table.insert(List, (Path:gsub("\\", "/")))
            end
        end
        return List
    end

    function Library:AddAudioControls(Groupbox, Prefix)
        local Tracks = Library:ListAudio()
        local Input = Groupbox:AddInput(Prefix .. "AudioSource", {
            Text = "MP3 (link, file or asset id)",
            ClearTextOnFocus = false,
        })

        local List
        Groupbox:AddButton("Apply", function()
            local Source = (Library.Options[Prefix .. "AudioSource"].Value or ""):match("^%s*(.-)%s*$")
            if Source == "" then return end

            if not table.find(Tracks, Source) then
                table.insert(Tracks, Source)
                List:SetValues(Tracks)
            end
            List:SetValue(Source)
        end)

        List = Groupbox:AddDropdown(Prefix .. "AudioList", { Text = "Tracks", Values = Tracks, AllowNull = true })

        Groupbox:AddButton("Play", function()
            if not List.Value then return end
            task.spawn(function()
                if not Library:PlayAudio(List.Value, { Volume = Library.Fx.Volume }) then
                    Library:Notify("Could not load that audio")
                end
            end)
        end):AddButton("Stop", function()
            Library:StopAudio()
        end)

        Library:OnUnload(function()
            Library:StopAudio()
        end)
    end
end
```

## Library.lua: Movable tab bar and tab reordering

Put this just under the line `local CurrentHoverInstance`

```lua
do
    local function IsPress(Input)
        return Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch
    end

    local function IsMove(Input)
        return Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch
    end

    function Library:SetupExtras(Parts)
        Library.FxParts = Parts

        local Window, MainFrame, Tabs, Container = Parts.Window, Parts.MainFrame, Parts.Tabs, Parts.Container
        local Layout = Tabs:FindFirstChildOfClass("UIListLayout")
        local Http = Library.FxServices.Http
        local OrderFile = "Obsidian/taborder_" .. tostring(game.PlaceId) .. ".json"
        local Saved = {}

        if isfile and readfile and isfile(OrderFile) then
            local Success, Data = pcall(function()
                return Http:JSONDecode(readfile(OrderFile))
            end)
            if Success and typeof(Data) == "table" then Saved = Data end
        end

        local Float = New("Frame", {
            BackgroundColor3 = "BackgroundColor",
            Size = UDim2.fromOffset(170, 300),
            Visible = false,
            Parent = Library.Floats,
        })
        New("UICorner", { CornerRadius = UDim.new(0, 10), Parent = Float })
        table.insert(Library.Scales, New("UIScale", { Scale = Library.DPIScale, Parent = Float }))
        Library:AddOutline(Float)

        local Handle = New("TextButton", {
            BackgroundColor3 = "MainColor",
            Text = "",
            ZIndex = 5,
            Parent = MainFrame,
        })
        local BarLine = New("Frame", { Name = "FxBarLine", BackgroundColor3 = "OutlineColor", Visible = false, ZIndex = 5, Parent = MainFrame })
        local Arrow = Library:CreateIcon(Library:GetIcon("chevron-up"), {
            AnchorPoint = Vector2.new(0.5, 0.5),
            ImageColor3 = "FontColor",
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(16, 16),
            ZIndex = 6,
            Parent = Handle,
        })

        local function Buttons()
            local List = {}
            for _, Child in Tabs:GetChildren() do
                if Child:IsA("TextButton") then table.insert(List, Child) end
            end
            table.sort(List, function(A, B)
                return A.LayoutOrder < B.LayoutOrder
            end)
            return List
        end

        local function LabelOf(Button)
            for _, Child in Button:GetDescendants() do
                if Child:IsA("TextLabel") and not Child:FindFirstChild("IconPadding") then
                    return Child
                end
            end
            return nil
        end

        local function HolderOf(Button)
            for _, Child in Button:GetChildren() do
                if Child:IsA("Frame") and Child.Name ~= "FxSelect" and Child:FindFirstChildOfClass("UIPadding") then
                    return Child
                end
            end
            return nil
        end

        local function NameOf(Button)
            local Label = LabelOf(Button)
            return Label and Label.Text or Button.Name
        end

        local OldGetWidth = Window.GetSidebarWidth
        local StoredWidth = OldGetWidth(Window)
        local Resizing = false
        function Window:GetSidebarWidth()
            return Resizing and OldGetWidth(self) or StoredWidth
        end

        local function Arrange()
            local Mode = Library.Fx.TabMode
            local Top = Mode == "Top"
            local Width = Window:GetSidebarWidth()

            Float.Visible = Mode == "Floating" and MainFrame.Visible
            Handle.Parent = Mode == "Floating" and Float or MainFrame
            Tabs.Parent = Mode == "Floating" and Float or MainFrame
            Parts.DividerLine.Visible = Mode == "Left"

            Layout.FillDirection = Top and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical
            Layout.VerticalAlignment = Top and Enum.VerticalAlignment.Center or Enum.VerticalAlignment.Top
            Layout.Padding = UDim.new(0, 0)
            Tabs.ScrollingDirection = Top and Enum.ScrollingDirection.X or Enum.ScrollingDirection.Y
            Tabs.AutomaticCanvasSize = Top and Enum.AutomaticSize.X or Enum.AutomaticSize.Y
            Tabs.CanvasSize = UDim2.fromOffset(0, 0)

            if Top then
                Handle.Position, Handle.Size = UDim2.fromOffset(0, 49), UDim2.fromOffset(30, 44)
                Tabs.Position, Tabs.Size = UDim2.fromOffset(30, 49), UDim2.new(1, -30, 0, 44)
                Container.Position, Container.Size = UDim2.new(1, 0, 0, 94), UDim2.new(1, 0, 1, -115)
            elseif Mode == "Floating" then
                Handle.Position, Handle.Size = UDim2.fromOffset(6, 6), UDim2.new(1, -12, 0, 18)
                Tabs.Position, Tabs.Size = UDim2.fromOffset(0, 28), UDim2.new(1, 0, 1, -32)
                Container.Position, Container.Size = UDim2.new(1, 0, 0, 49), UDim2.new(1, 0, 1, -70)
            else
                Handle.Position, Handle.Size = UDim2.fromOffset(0, 49), UDim2.fromOffset(Width, 18)
                Tabs.Position, Tabs.Size = UDim2.fromOffset(0, 67), UDim2.new(0, Width, 1, -88)
                Container.Position, Container.Size = UDim2.new(1, 0, 0, 49), UDim2.new(1, -Width - 1, 1, -70)
            end
            Arrow.Rotation = Top and 180 or 0
            BarLine.Visible = Top
            BarLine.Position, BarLine.Size = UDim2.fromOffset(0, 93), UDim2.new(1, 0, 0, 1)

            local List = Buttons()
            local Available = MainFrame.AbsoluteSize.X / Library.DPIScale - 30
            local TabWidth = math.max(120, math.floor(Available / math.max(#List, 1)))
            Layout.HorizontalAlignment = (Top and TabWidth * #List <= Available) and Enum.HorizontalAlignment.Center or Enum.HorizontalAlignment.Left

            local Compact = Mode == "Left" and Window:IsSidebarCompacted()
            for _, Button in List do
                Button.Size = Top and UDim2.fromOffset(TabWidth, 44) or UDim2.new(1, 0, 0, 40)
                local Label, Holder = LabelOf(Button), HolderOf(Button)
                if Label and not Compact then Label.Visible = true end

                if Label and Holder then
                    local Fitted = math.min(TabWidth, Label.TextBounds.X / Library.DPIScale + 56)
                    Holder.AnchorPoint = Vector2.new(0.5, 0)
                    Holder.Position = UDim2.fromScale(0.5, 0)
                    Holder.Size = Top and UDim2.new(0, Fitted, 1, 0) or UDim2.fromScale(1, 1)
                end
            end
        end

        function Library:SetTabMode(Mode)
            if Mode ~= "Left" and Window:IsSidebarCompacted() then
                Window:SetCompact(false)
            end
            Library.Fx.TabMode = Mode
            Arrange()
            if Library.SyncFxControls then Library:SyncFxControls("TabMode") end
        end

        local OldSetWidth = Window.SetSidebarWidth
        function Window:SetSidebarWidth(Width)
            Resizing = true
            OldSetWidth(self, Width)
            StoredWidth = OldGetWidth(self)
            Resizing = false
            Arrange()
        end

        local Drag
        Library:GiveSignal(Handle.InputBegan:Connect(function(Input)
            if IsPress(Input) then
                Drag = { Start = Input.Position, Origin = Handle.AbsolutePosition, Moved = false }
                Library.CantDragForced = true
            end
        end))

        local function Reorder(Button, Point)
            local List = Buttons()
            for Index, Other in List do
                if Other ~= Button and Library:MouseIsOverFrame(Other, Point) then
                    table.remove(List, table.find(List, Button))
                    table.insert(List, Index, Button)
                    for Order, Item in List do
                        Item.LayoutOrder = Order
                        Saved[NameOf(Item)] = Order
                    end
                    return
                end
            end
        end

        local function Wire(Button)
            if not Button:IsA("TextButton") then return end

            task.defer(function()
                local Order = Saved[NameOf(Button)]
                if Order then Button.LayoutOrder = Order end
                Arrange()
            end)

            local Layers = {}
            local Holder = HolderOf(Button)
            if Holder then Holder.ZIndex = Button.ZIndex + 1 end

            for Index = 1, 6 do
                local Layer = New("Frame", {
                    Name = "FxSelect",
                    BackgroundColor3 = function()
                        return Library.Scheme.MainColor:Lerp(Library.Scheme.AccentColor, 0.35)
                    end,
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset((Index - 1) * 3, (Index - 1) * 2),
                    Size = UDim2.new(1, -(Index - 1) * 6, 1, -(Index - 1) * 4),
                    ZIndex = Button.ZIndex,
                    Parent = Button,
                })
                New("UICorner", { CornerRadius = UDim.new(0, 12 - Index), Parent = Layer })
                Layers[Index] = Layer
            end

            --// The library tweens a solid fill in, keep it hidden so only the soft layers show
            Button.BackgroundTransparency = 1
            Library:GiveSignal(Button:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function()
                if Button.BackgroundTransparency < 1 then Button.BackgroundTransparency = 1 end
            end))

            local Selected = false
            Library:GiveSignal(RunService.RenderStepped:Connect(function()
                local Active = Library.ActiveTab ~= nil and Library.ActiveTab.Button == Button
                if Active == Selected then return end

                Selected = Active
                for _, Layer in Layers do
                    TweenService:Create(Layer, TweenInfo.new(0.25), { BackgroundTransparency = Active and 0.8 or 1 }):Play()
                end
            end))

            Library:GiveSignal(Button.InputBegan:Connect(function(Input)
                if IsPress(Input) then
                    Drag = { Start = Input.Position, Button = Button, Moved = false }
                end
            end))
            Library:GiveSignal(Button.MouseButton1Click:Connect(function()
                Library:PlayTabSound()
            end))
        end

        Library:GiveSignal(UserInputService.InputChanged:Connect(function(Input)
            if not Drag or not IsMove(Input) then return end

            local Delta = Input.Position - Drag.Start
            if not Drag.Moved and Delta.Magnitude < 8 then return end
            Drag.Moved = true

            if Drag.Button then
                Tabs.ScrollingEnabled = false
                Reorder(Drag.Button, Input.Position)
                return
            end

            if Library.Fx.TabMode ~= "Floating" then
                Library:SetTabMode("Floating")
                Drag.Origin = Vector2.new(Input.Position.X - 85, Input.Position.Y - 15)
                Drag.Start = Input.Position
                Delta = Vector3.zero
            end

            local Position = Drag.Origin + Vector2.new(Delta.X, Delta.Y) - Library.Floats.AbsolutePosition
            Float.Position = UDim2.fromOffset(Position.X, Position.Y)
        end))

        Library:GiveSignal(UserInputService.InputEnded:Connect(function(Input)
            if not Drag or not IsPress(Input) then return end

            local Current = Drag
            Drag = nil
            Tabs.ScrollingEnabled = true

            if Current.Button then
                if Current.Moved and writefile then
                    if makefolder and isfolder and not isfolder("Obsidian") then makefolder("Obsidian") end
                    pcall(writefile, OrderFile, Http:JSONEncode(Saved))
                end
                return
            end

            Library.CantDragForced = false
            if not Current.Moved then
                Library:SetTabMode(Library.Fx.TabMode == "Left" and "Top" or "Left")
                return
            end

            --// Dropping the bar on the left edge of the window docks it again
            local Offset = Vector2.new(Input.Position.X, Input.Position.Y) - MainFrame.AbsolutePosition
            if Offset.X >= -20 and Offset.X <= 80 and Offset.Y >= 0 and Offset.Y <= MainFrame.AbsoluteSize.Y then
                Library:SetTabMode("Left")
            end
        end))

        Library:GiveSignal(MainFrame:GetPropertyChangedSignal("Visible"):Connect(function()
            Arrange()
        end))
        Library:GiveSignal(MainFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(Arrange))
        Library:GiveSignal(Tabs.ChildAdded:Connect(Wire))
        for _, Child in Tabs:GetChildren() do
            Wire(Child)
        end

        Library:SetupGlass(MainFrame)
        Library:SetupBackground(MainFrame)
        Library:SetupOutlineAnimation(MainFrame)
        Arrange()
        Library:SetupGradients()
        Library:RefreshGradients()
    end
end
```

## Library.lua: Settings controls

Put this just under the line `local BaseAddons, BaseGroupbox = {}, {}`

```lua
do
    local Controls = {}
    local Syncing = false
    local Count = 0

    function Library:SyncFxControls(Key)
        if Syncing then return end
        Syncing = true

        local Value = Library.Fx[Key]
        for _, Control in Controls[Key] or {} do
            if Control.Type == "ColorPicker" then
                Control:SetValueRGB(Value)
            elseif Control.Value ~= Value then
                Control:SetValue(Value)
            end
        end

        Syncing = false
    end

    local function Changed(Key, Value)
        if Syncing or Library.Fx[Key] == Value then return end

        if Key == "TabMode" then
            Library:SetTabMode(Value)
            return
        end

        Library.Fx[Key] = Value
        if Key:sub(1, 8) == "Gradient" then
            Library:RefreshGradients()
        elseif Key == "Glass" or Key == "GlassLevel" or Key == "Background" then
            Library:RefreshSurfaces()
        end
        Library:SyncFxControls(Key)
    end

    function Library:AddExtrasSettings(Groupbox)
        Count += 1
        local Prefix = "Fx" .. Count .. "_"

        local function Add(Method, Key, Info)
            Info.Default = Library.Fx[Key]
            Info.Callback = function(Value)
                Changed(Key, Value)
            end
            Groupbox[Method](Groupbox, Prefix .. Key, Info)

            Controls[Key] = Controls[Key] or {}
            table.insert(Controls[Key], Library.Options[Prefix .. Key] or Library.Toggles[Prefix .. Key])
        end

        local function Color(Key, Text)
            Groupbox:AddLabel(Text):AddColorPicker(Prefix .. Key, {
                Default = Library.Fx[Key],
                Callback = function(Value)
                    Changed(Key, Value)
                end,
            })
            Controls[Key] = Controls[Key] or {}
            table.insert(Controls[Key], Library.Options[Prefix .. Key])
        end

        Add("AddDropdown", "TabMode", { Text = "Tab bar position", Values = { "Left", "Top", "Floating" } })
        Add("AddDropdown", "Sound", { Text = "Tab switch sound", Values = { "None", "Click", "Switch", "Ping", "Custom" } })
        Add("AddInput", "CustomSound", { Text = "Custom sound (id or file)", Finished = true, ClearTextOnFocus = false })
        Add("AddSlider", "Volume", { Text = "Sound volume", Min = 0, Max = 3, Rounding = 1 })
        Groupbox:AddDivider()
        Add("AddToggle", "Glass", { Text = "Liquid glass" })
        Add("AddSlider", "GlassLevel", { Text = "Glass level", Min = 0, Max = 15, Rounding = 0 })
        Add("AddToggle", "Blur", { Text = "Blur behind menu" })
        Add("AddDropdown", "Background", { Text = "Animated background", Values = { "None", "Aurora", "Waves", "Particles" } })
        Add("AddToggle", "GradientText", { Text = "Gradient text" })
        Add("AddToggle", "GradientOutline", { Text = "Gradient outlines" })
        Color("GradientA", "Gradient start")
        Color("GradientB", "Gradient end")
        Groupbox:AddDivider()
        Add("AddDropdown", "Outline", { Text = "Animated outline", Values = { "None", "Zap", "Sweep" } })
        Color("OutlineColor", "Animation color")
        Add("AddSlider", "OutlineSpeed", { Text = "Speed", Min = 50, Max = 800, Rounding = 0 })
        Add("AddSlider", "OutlineLength", { Text = "Zap length", Min = 30, Max = 300, Rounding = 0 })
        Groupbox:AddDivider()
        Library:AddAudioControls(Groupbox, Prefix)
    end
end
```

## Library.lua: Start everything (inside CreateWindow)

Put this just under the line `Library.Window = Window`

```lua
    Library:SetupExtras({
        Window = Window,
        MainFrame = MainFrame,
        Tabs = Tabs,
        Container = Container,
        DividerLine = DividerLine,
        TitleHolder = TitleHolder,
    })
```

## ThemeManager.lua: Amethyst theme (the purple look)

Put this just under the line `BuiltInThemes = {`

```lua
        ["Amethyst"] = {
            0,
            { FontColor = "f1e9ff", MainColor = "46306a", AccentColor = "a066ff", BackgroundColor = "2b2046", OutlineColor = "8d6cc0", FontFace = "Gotham", BackgroundImage = "" },
        },
```

## ThemeManager.lua: Controls in ThemeManager

Put this just under the line `ThemeManager.AppliedToTab = true`

```lua
    if ThemeManager.Library.AddExtrasSettings then
        ThemeManager.Library:AddExtrasSettings(Themesbox)
    end
```

## Your script: window setup

```lua
local Window = Library:CreateWindow({
    Title = "Potent",
    Footer = "Potent v1.0",
    CornerRadius = 10,
    Font = Enum.Font.Gotham,
})

local Tab = Window:AddTab("UI Settings", "settings")
Library:AddExtrasSettings(Tab:AddGroupbox({ Side = 1, Name = "Effects" }))
```

## Playing audio without any UI

```lua
Library:PlayAudio("myfolder/song.mp3", { Volume = 1, Loop = false })
Library:PlayAudio("https://example.com/song.mp3")
Library:StopAudio()
```
