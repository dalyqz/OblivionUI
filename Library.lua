local cloneref = (cloneref or clonereference or function(instance: any)
    return instance
end)
local CoreGui: CoreGui = cloneref(game:GetService("CoreGui"))
local GuiService: GuiService = cloneref(game:GetService("GuiService"))
local Players: Players = cloneref(game:GetService("Players"))
local RunService: RunService = cloneref(game:GetService("RunService"))
local SoundService: SoundService = cloneref(game:GetService("SoundService"))
local UserInputService: UserInputService = cloneref(game:GetService("UserInputService"))
local TextService: TextService = cloneref(game:GetService("TextService"))
local Teams: Teams = cloneref(game:GetService("Teams"))
local TweenService: TweenService = cloneref(game:GetService("TweenService"))

local getgenv = getgenv or function()
    return shared
end
local setclipboard = setclipboard or nil
local protectgui = protectgui or (syn and syn.protect_gui) or function() end
local gethui = gethui or function()
    return CoreGui
end

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()
local Mouse = cloneref(LocalPlayer:GetMouse())

local Labels = {}
local Buttons = {}
local Toggles = {}
local Options = {}
local Tooltips = {}

local BaseURL = "https://raw.githubusercontent.com/deividcomsono/Obsidian/refs/heads/main/"
local CustomImageManager = {}
local CustomImageManagerAssets = {
    TransparencyTexture = {
        RobloxId = 139785960036434,
        Path = "Obsidian/assets/TransparencyTexture.png",
        URL = BaseURL .. "assets/TransparencyTexture.png",

        Id = nil,
    },

    SaturationMap = {
        RobloxId = 4155801252,
        Path = "Obsidian/assets/SaturationMap.png",
        URL = BaseURL .. "assets/SaturationMap.png",

        Id = nil,
    },

    LoadingIcon = {
        RobloxId = 97544096941083,
        Path = "Obsidian/assets/LoadingIcon.png",
        URL = BaseURL .. "assets/LoadingIcon.png",

        Id = nil,
    },

    CheckIcon = {
        RobloxId = 97682394690683,
        Path = "Obsidian/assets/CheckIcon.png",
        URL = BaseURL .. "assets/CheckIcon.png",

        Id = nil,
    },
}
do
    local function RecursiveCreatePath(Path: string, IsFile: boolean?)
        if not isfolder or not makefolder then
            return
        end

        local Segments = Path:split("/")
        local TraversedPath = ""

        if IsFile then
            table.remove(Segments, #Segments)
        end

        for _, Segment in ipairs(Segments) do
            if not isfolder(TraversedPath .. Segment) then
                makefolder(TraversedPath .. Segment)
            end

            TraversedPath = TraversedPath .. Segment .. "/"
        end

        return TraversedPath
    end

    function CustomImageManager.AddAsset(
        AssetName: string,
        RobloxAssetId: number,
        URL: string,
        ForceRedownload: boolean?
    )
        if CustomImageManagerAssets[AssetName] ~= nil then
            error(string.format("Asset %q already exists", AssetName))
        end

        assert(typeof(RobloxAssetId) == "number", "RobloxAssetId must be a number")

        CustomImageManagerAssets[AssetName] = {
            RobloxId = RobloxAssetId,
            Path = string.format("Obsidian/custom_assets/%s", AssetName),
            URL = URL,

            Id = nil,
        }

        CustomImageManager.DownloadAsset(AssetName, ForceRedownload)
    end

    function CustomImageManager.GetAsset(AssetName: string)
        if not CustomImageManagerAssets[AssetName] then
            return nil
        end

        local AssetData = CustomImageManagerAssets[AssetName]
        if AssetData.Id then
            return AssetData.Id
        end

        local AssetID = string.format("rbxassetid://%s", AssetData.RobloxId)

        if getcustomasset then
            local Success, NewID = pcall(getcustomasset, AssetData.Path)

            if Success and NewID then
                AssetID = NewID
            end
        end

        AssetData.Id = AssetID
        return AssetID
    end

    function CustomImageManager.DownloadAsset(AssetName: string, ForceRedownload: boolean?)
        if not getcustomasset or not writefile or not isfile then
            return false, "missing functions"
        end

        local AssetData = CustomImageManagerAssets[AssetName]

        RecursiveCreatePath(AssetData.Path, true)

        if ForceRedownload ~= true and isfile(AssetData.Path) then
            return true, nil
        end

        local success, errorMessage = pcall(function()
            writefile(AssetData.Path, game:HttpGet(AssetData.URL))
        end)

        return success, errorMessage
    end

    for AssetName, _ in CustomImageManagerAssets do
        CustomImageManager.DownloadAsset(AssetName)
    end
end

local Library = {
    LocalPlayer = LocalPlayer,
    IsRobloxFocused = true,

    --// Device \\--
    DevicePlatform = nil,
    IsMobile = false,

    --// Obsidian Windows \\--
    ScreenGui = nil,
    Floats = nil,
    Overlay = nil,

    Window = nil,
    WindowContainer = nil,

    --// Search \\--
    SearchText = "",
    Searching = false,
    GlobalSearch = false,
    LastSearchTab = nil,

    --// Tabs \\--
    ActiveTab = nil,
    PreviousTab = nil,
    Tabs = {},
    TabButtons = {},

    --// Dependency Boxes \\--
    DependencyBoxes = {},

    --// Keybinds Frame \\--
    KeybindFrame = nil,
    KeybindContainer = nil,
    KeybindToggles = {},
    KeybindMenu = nil,

    --// Notifications \\--
    Notifications = {},
    NotifySide = "Right",
    NotifyTweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),

    --// Dialogues \\--
    Dialogues = {},
    ActiveDialog = nil,

    --// Loading Window \\--
    ActiveLoading = nil,

    --// Context Menu \\--
    ContextMenus = {},

    --// Corners \\--
    Corners = {},
    SpecificCorners = {},

    --// Animations \\--
    TweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),

    TabTransitionInfo = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    TabSwipeOffset = 26,
    TabSwipeFrom = "bottom",

    WindowAnimationInfo = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    DropdownTransitionInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    KeyPickerTransitionInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    ColorPickerTransitionInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),

    GroupboxTweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    RotatingChevronTweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out),

    Animations = {
        ToggleWindow = false,
        TabSwitch = false,
        Groupbox = false,
        Dropdown = false,
        KeyPicker = false,
        ColorPicker = false,
    },

    --// States \\--
    Toggled = false,
    Unloaded = false,

    --// Elements \\--
    Labels = Labels,
    Buttons = Buttons,
    Toggles = Toggles,
    Options = Options,

    --// Options \\--
    ToggleKeybind = Enum.KeyCode.RightControl,
    ShowToggleFrameInKeybinds = true,

    NotifyOnError = false,
    ShowCustomCursor = true,
    ForceCheckbox = false,

    CantDragForced = false,
    DraggableElements = {},

    --// Pop Out \\--
    PopOutSnapDistance = 80,
    PopOutDragThreshold = 8,
    PopOutHoldTime = 0.15,

    --// Signals \\--
    Signals = {},
    UnloadSignals = {},

    OriginalMinSize = Vector2.new(480, 360),
    MinSize = Vector2.new(480, 360),
    DPIScale = 1,
    CornerRadius = 4,

    --// Scheme \\--
    IsLightTheme = false,
    Scheme = {
        BackgroundColor = Color3.fromRGB(15, 15, 15),
        MainColor = Color3.fromRGB(25, 25, 25),
        AccentColor = Color3.fromRGB(125, 85, 255),
        OutlineColor = Color3.fromRGB(40, 40, 40),
        FontColor = Color3.new(1, 1, 1),
        Font = Font.fromEnum(Enum.Font.Code),

        RedColor = Color3.fromRGB(255, 50, 50),
        DestructiveColor = Color3.fromRGB(220, 38, 38),
        DarkColor = Color3.new(0, 0, 0),
        WhiteColor = Color3.new(1, 1, 1),

        BackgroundImage = ""
    },

    --// Registry \\--
    Registry = {},
    Scales = {},
    ScalesOffset = {},

    --// Mouse \\--
    OriginalMouseIconEnabled = UserInputService.MouseIconEnabled,
    ShowCursorBinding = string.sub(tostring({}), 10),

    --// Image Manager \\--
    ImageManager = CustomImageManager,

    --// Misc \\--
    Notify = nil, Toggle = nil -- we love luau lsp
}

if RunService:IsStudio() then
    if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
        Library.IsMobile = true
        Library.OriginalMinSize = Vector2.new(480, 240)
    else
        Library.IsMobile = false
        Library.OriginalMinSize = Vector2.new(480, 360)
    end
else
    pcall(function()
        Library.DevicePlatform = UserInputService:GetPlatform()
    end)

    Library.IsMobile = (Library.DevicePlatform == Enum.Platform.Android or Library.DevicePlatform == Enum.Platform.IOS)
    Library.OriginalMinSize = Library.IsMobile and Vector2.new(480, 240) or Vector2.new(480, 360)
end

local Templates = {
    --// UI \\--
    Frame = {
        BorderSizePixel = 0,
    },
    ImageLabel = {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    },
    ImageButton = {
        AutoButtonColor = false,
        BorderSizePixel = 0,
    },
    ScrollingFrame = {
        BorderSizePixel = 0,
    },
    TextLabel = {
        BorderSizePixel = 0,
        FontFace = "Font",
        RichText = true,
        TextColor3 = "FontColor",
    },
    TextButton = {
        AutoButtonColor = false,
        BorderSizePixel = 0,
        FontFace = "Font",
        RichText = true,
        TextColor3 = "FontColor",
    },
    TextBox = {
        BorderSizePixel = 0,
        FontFace = "Font",
        PlaceholderColor3 = function()
            local H, S, V = Library.Scheme.FontColor:ToHSV()
            return Color3.fromHSV(H, S, V / 2)
        end,
        Text = "",
        TextColor3 = "FontColor",
    },
    UIListLayout = {
        SortOrder = Enum.SortOrder.LayoutOrder,
    },
    UIStroke = {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    },

    --// Library \\--
    Window = {
        Title = "No Title",
        Footer = "No Footer",

        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.fromOffset(720, 600),
        IconSize = UDim2.fromOffset(30, 30),

        AutoShow = true,
        Center = true,
        Resizable = true,
        AlwaysOnTop = false,

        --// Mascot (local-only 3D avatar pet) \\--
        Mascot = false,
        MascotGroupbox = "Overview",
        MascotScream = "", -- asset id or {id, id, ...}; one is picked at random
        MascotHit = "",
        MascotSlipSound = "",
        MascotTalkSound = "", -- conversations
        MascotFightSound = "", -- hits inside the fight cloud
        MascotBallAngrySound = "", -- somebody stole his ball
        MascotFightAngrySound = "", -- still red after a fight
        MascotInteract = false, -- true lets him steal the cursor (needs mousemoverel)
        Seasonal = true,

        --// Window Snapping \\--
        Snapping = false,
        SnapDistance = 28,
        SnapMargin = 8,
        SnapAvoidCoreGui = true,

        SearchbarSize = UDim2.fromScale(1, 1),
        GlobalSearch = false,

        CornerRadius = 4,
        NotifySide = "Right",
        ShowCustomCursor = true,

        Font = Enum.Font.Code,
        ToggleKeybind = Enum.KeyCode.RightControl,

        ShowMobileButtons = true,
        MobileButtonsSide = "Left",

        UnlockMouseWhileOpen = true,

        EnableSidebarResize = false,
        EnableCompacting = true,
        DisableCompactingSnap = false,
        SidebarCompacted = false,
        MinContainerWidth = 256,

        --// Snapping \\--
        MinSidebarWidth = 128,
        SidebarCompactWidth = 48,
        SidebarCollapseThreshold = 0.5,

        --// Dragging \\--
        CompactWidthActivation = 128,

        --// Background \\--
        BackgroundImage = "",

        --// Animations \\--
        Animations = {
            ToggleWindow = false,
            TabSwitch = false,
            Groupbox = false,
            Dropdown = false,
            KeyPicker = false,
            ColorPicker = false,
        },

        TabTransitionTime = 0.22,
        TabSwipeOffset = 26,
        TabSwipeFrom = "bottom",
        TabButtonsStyle = {
            Gap = 0,
            Padding = 0,
            CornerRadius = 0,
            Indicator = false,
            IndicatorWidth = 2,
            IndicatorHeight = 20,
        },
    },
    Groupbox = {
        Side = 1,
        Name = "Groupbox",
        IconName = nil,
        Description = nil,
        Visible = true,
        Collapsed = false,
        DisableCollapsing = false,
        MaxHeight = nil,
        PopOut = true,
        MaxPopOutHeight = nil,
        PopOutWidth = nil,
    },
    Tabbox = {
        Side = 1,
        Name = nil,
        MaxHeight = nil,
        PopOut = true,
        MaxPopOutHeight = nil,
        PopOutWidth = nil,
    },
    Settings = {
        Width = nil,
    },
    Dialog = {
        Title = "Dialog",
        Description = "Description",
        AutoDismiss = true,
        OutsideClickDismiss = true,
        FooterButtons = {}
    },
    Loading = {
        Title = "mspaint",
        Icon = 95816097006870,
        IconSize = UDim2.fromOffset(30, 30),

        LoadingIcon = CustomImageManager.GetAsset("LoadingIcon"),
        LoadingIconColor = nil,
        LoadingIconTweenTime = 1,

        CurrentStep = 0,
        TotalSteps = 10,

        ShowSidebar = false,
        AutoResizeHeight = false,
        AlwaysOnTop = true,

        WindowWidth = 450,
        WindowHeight = 275,

        ContentWidth = 450,
        SidebarWidth = 250,
    },
    Toggle = {
        Text = "Toggle",
        Default = false,

        Callback = function() end,
        Changed = function() end,

        Risky = false,
        Disabled = false,
        Visible = true,
    },
    Input = {
        Text = "Input",
        Default = "",
        Finished = false,
        Numeric = false,
        ClearTextOnFocus = true,
        ClearTextOnBlur = false,
        Placeholder = "",
        AllowEmpty = true,
        EmptyReset = "---",

        Callback = function() end,
        Changed = function() end,
        VerifyValue = nil,

        Disabled = false,
        Visible = true,
    },
    Slider = {
        Text = "Slider",
        Default = 0,
        Min = 0,
        Max = 100,
        Rounding = 0,

        Prefix = "",
        Suffix = "",

        Callback = function() end,
        Changed = function() end,

        Disabled = false,
        Visible = true,

        AllowRightClickInput = true
    },
    Dropdown = {
        Values = {},
        DisabledValues = {},
        ValueImages = {},

        Multi = false,
        DragSelect = false,
        MaxVisibleDropdownItems = 8,
        KeepDisabledValuePosition = false,
        AutoWidth = false,

        Callback = function() end,
        Changed = function() end,

        Disabled = false,
        Visible = true,
    },
    Viewport = {
        Object = nil,
        Camera = nil,
        Clone = true,
        AutoFocus = true,
        Interactive = false,
        Height = 200,
        Visible = true,
    },
    Image = {
        Image = "",
        Transparency = 0,
        BackgroundTransparency = 0,
        Color = Color3.new(1, 1, 1),
        RectOffset = Vector2.zero,
        RectSize = Vector2.zero,
        ScaleType = Enum.ScaleType.Fit,
        Height = 200,
        Visible = true,
    },
    Video = {
        Video = "",
        Looped = false,
        Playing = false,
        Volume = 1,
        Height = 200,
        Visible = true,
    },
    UIPassthrough = {
        Instance = nil,
        Height = 24,
        Visible = true,
    },

    --// Addons \\-
    KeyPicker = {
        Text = "KeyPicker",

        Default = "None",
        DefaultModifiers = {},

        Blacklisted = {},
        BlacklistedModifiers = {},
        Whitelisted = {},
        WhitelistedModifiers = {},

        Mode = "Toggle",
        Modes = { "Always", "Toggle", "Hold" },
        SyncToggleState = false,

        Callback = function() end,
        ChangedCallback = function() end,
        Changed = function() end,
        Clicked = function() end,
    },
    ColorPicker = {
        Default = Color3.new(1, 1, 1),

        Resizable = true,

        Callback = function() end,
        Changed = function() end,
    },
}

local Places = {
    Bottom = { 0, 1 },
    Right = { 1, 0 },
}
local Sizes = {
    Left = { 0.5, 1 },
    Right = { 0.5, 1 },
}
local SideIndex = {
    left = 1,
    right = 2,
}

--// Scheme Functions \\--
local SchemeReplaceAlias = {
    RedColor = "Red",
    WhiteColor = "White",
    DarkColor = "Dark"
}

local SchemeAlias = {
    Red = "RedColor",
    White = "WhiteColor",
    Dark = "DarkColor"
}

local function GetSchemeValue(Index)
    if not Index then
        return nil
    end

    local ReplaceAliasIndex = SchemeReplaceAlias[Index]
    if ReplaceAliasIndex and Library.Scheme[ReplaceAliasIndex] ~= nil then
        Library.Scheme[Index] = Library.Scheme[ReplaceAliasIndex]
        Library.Scheme[ReplaceAliasIndex] = nil

        return Library.Scheme[Index]
    end

    local AliasIndex = SchemeAlias[Index]
    if AliasIndex and Library.Scheme[AliasIndex] ~= nil then
        warn(string.format("Scheme Value %q is deprecated, please use %q instead.", Index, AliasIndex))
        return Library.Scheme[AliasIndex]
    end

    return Library.Scheme[Index]
end

local function GetTextStrokeColor(): Color3
    local Color = Library.Scheme.FontColor
    return (Color.R * 0.299 + Color.G * 0.587 + Color.B * 0.114) > 0.5 and Library.Scheme.DarkColor or Library.Scheme.WhiteColor
end

--// Basic Functions \\--
local function WaitForEvent(Event, Timeout, Condition)
    local Bindable = Instance.new("BindableEvent")
    local Connection = Event:Once(function(...)
        if not Condition or typeof(Condition) == "function" and Condition(...) then
            Bindable:Fire(true)
        else
            Bindable:Fire(false)
        end
    end)
    task.delay(Timeout, function()
        Connection:Disconnect()
        Bindable:Fire(false)
    end)

    local Result = Bindable.Event:Wait()
    Bindable:Destroy()

    return Result
end

local function IsMouseInput(Input: InputObject, IncludeM2: boolean?)
    return Input.UserInputType == Enum.UserInputType.MouseButton1
        or (IncludeM2 == true and Input.UserInputType == Enum.UserInputType.MouseButton2)
        or Input.UserInputType == Enum.UserInputType.Touch
end
local function IsClickInput(Input: InputObject, IncludeM2: boolean?)
    return IsMouseInput(Input, IncludeM2)
        and Input.UserInputState == Enum.UserInputState.Begin
        and Library.IsRobloxFocused
end
local function IsHoverInput(Input: InputObject)
    return (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch)
        and Input.UserInputState == Enum.UserInputState.Change
end
local function IsDragInput(Input: InputObject, IncludeM2: boolean?)
    return IsMouseInput(Input, IncludeM2)
        and (Input.UserInputState == Enum.UserInputState.Begin or Input.UserInputState == Enum.UserInputState.Change)
        and Library.IsRobloxFocused
end
local function IsMouseClickInput(Input: InputObject)
    return Input.UserInputType == Enum.UserInputType.MouseButton1 or
        Input.UserInputType == Enum.UserInputType.MouseButton2 or
        Input.UserInputType == Enum.UserInputType.MouseButton3
end
local function IsMovementInput(Input: InputObject)
    return (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch)
        and Library.IsRobloxFocused
end

local function GetTableSize(Table: { [any]: any })
    local Size = 0

    for _, _ in Table do
        Size += 1
    end

    return Size
end
local function IsSequentialArray(Table: { [any]: any })
    for Key in Table do
        if typeof(Key) ~= "number" or Key < 1 or Key % 1 ~= 0 then
            return false
        end
    end

    return true
end

local function IsDropdownDivider(Value: any): boolean
    return typeof(Value) == "table" and Value.DropdownDivider == true
end

function Library:DropdownDivider(Title: string?)
    return { DropdownDivider = true, Title = Title }
end

local function StopTween(Tween: TweenBase, Destroy: boolean?)
    if not Tween then
        return
    end

    if Tween.PlaybackState == Enum.PlaybackState.Playing then
        Tween:Cancel()
    end

    if Destroy == true then
        pcall(Tween.Destroy, Tween)
    end
end

local function Trim(Text: string)
    return Text:match("^%s*(.-)%s*$")
end
local function IsNumberPrefix(Text: string)
    return Text ~= "" and tonumber(Text .. "0") ~= nil
end
local function Round(Value, Rounding)
    assert(Rounding >= 0, "Invalid rounding number.")

    if Rounding == 0 then
        return math.floor(Value)
    end

    return tonumber(string.format("%." .. Rounding .. "f", Value))
end
local function ToUDim(Offset: number, ParentLength: number)
    local Whole = math.floor(Offset)
    if Offset == Whole or ParentLength <= 0 then
        return UDim.new(0, Whole)
    end

    return UDim.new((Offset - Whole) / ParentLength, Whole)
end

--// Fuzzy Search \\--
local function LowerText(Text: string): string
    return (Text:lower():gsub("[\195\206\208][\128-\191]", function(Char)
        local Code = utf8.codepoint(Char)
        if (Code >= 0xC0 and Code <= 0xDE and Code ~= 0xD7) or (Code >= 0x391 and Code <= 0x3AB) or (Code >= 0x410 and Code <= 0x42F) then
            return utf8.char(Code + 32)
        elseif Code >= 0x400 and Code <= 0x40F then
            return utf8.char(Code + 80)
        end

        return Char
    end))
end

local function FuzzyScore(Text: string, Search: string): (boolean, number)
    if Search == "" then
        return true, 0
    end
    if Text == "" then
        return false, 0
    end

    --// Fast path: literal substring match (also the best possible score) \\--
    local ExactIdx = Text:find(Search, 1, true)
    if ExactIdx then
        local PrevChar = ExactIdx > 1 and Text:sub(ExactIdx - 1, ExactIdx - 1) or ""
        local AtBoundary = ExactIdx == 1 or PrevChar:match("[%s%p_]") ~= nil

        return true, 1e5 - ExactIdx + (AtBoundary and 500 or 0) + (Search:len() * 5)
    end

    --// Fallback: fuzzy, in-order, non-consecutive character matching \\--
    local TextChars, SearchChars = {}, {}
    for Char in Text:gmatch(utf8.charpattern) do table.insert(TextChars, Char) end
    for Char in Search:gmatch(utf8.charpattern) do table.insert(SearchChars, Char) end

    local TextLen, SearchLen = #TextChars, #SearchChars
    if SearchLen > TextLen then
        return false, 0
    end

    local SearchIdx = 1
    local Score = 0
    local RunLength = 0
    local LastMatchIdx = 0

    for TextIdx = 1, TextLen do
        if SearchIdx > SearchLen then
            break
        end

        if TextChars[TextIdx] == SearchChars[SearchIdx] then
            local PrevChar = TextIdx > 1 and TextChars[TextIdx - 1] or ""
            local AtBoundary = TextIdx == 1 or PrevChar:match("[%s%p_]") ~= nil

            RunLength = (LastMatchIdx == TextIdx - 1) and (RunLength + 1) or 1
            Score += 1 + (AtBoundary and 6 or 0) + math.min(RunLength - 1, 5) * 3

            LastMatchIdx = TextIdx
            SearchIdx += 1
        end
    end

    if SearchIdx <= SearchLen then
        return false, 0 --// Not every Search character was found, in order
    end

    Score -= (LastMatchIdx - SearchLen) * 0.05 --// Slightly favour tighter matches
    return true, Score
end

local function NormalizeSearch(Search: string): string
    return (Search:gsub("%s+", ""))
end

local function TryFuzzyMatch(Text: any, Search: string): (boolean, number)
    if typeof(Text) ~= "string" or Text == "" then
        return false, 0
    end

    return FuzzyScore(LowerText(Text), Search)
end

local function FuzzyMatchScore(Text: any, Search: string): number
    if typeof(Text) ~= "string" or Text == "" then
        return 0
    end

    local Normalized = NormalizeSearch(LowerText(Text))
    local Matched, Score = FuzzyScore(Normalized, Search)
    if not Matched then
        return 0
    end

    if Normalized == Search then
        Score += 1000
    end

    return Score
end

local function MatchesSearch(ElementInfo, Search: string, ForceMatch: boolean?): boolean
    if not ElementInfo then
        return false
    end
    if ForceMatch then
        return true
    end

    if TryFuzzyMatch(ElementInfo.Text, Search) then
        return true
    end
    if TryFuzzyMatch(ElementInfo.Tooltip, Search) then
        return true
    end
    if TryFuzzyMatch(ElementInfo.DisabledTooltip, Search) then
        return true
    end

    --// Optional: search inside Dropdown value lists, so e.g. searching a specific option name reveals the Dropdown that contains it \\--
    if typeof(ElementInfo.Values) == "table" then
        local Checked = 0
        for Key, Value in ElementInfo.Values do
            Checked += 1
            if Checked > 200 then
                break
            end

            if IsDropdownDivider(Value) then
                continue
            end

            if TryFuzzyMatch(Value, Search) or (typeof(Value) ~= "string" and TryFuzzyMatch(tostring(Value), Search)) then
                return true
            end
            if typeof(Key) == "string" and TryFuzzyMatch(Key, Search) then
                return true
            end
        end
    end

    return false
end

local function GetPlayers(ExcludeLocalPlayer: boolean?)
    local PlayerList = Players:GetPlayers()

    if ExcludeLocalPlayer then
        local Idx = table.find(PlayerList, LocalPlayer)
        if Idx then
            table.remove(PlayerList, Idx)
        end
    end

    table.sort(PlayerList, function(Player1, Player2)
        return Player1.Name:lower() < Player2.Name:lower()
    end)

    return PlayerList
end
local function GetTeams()
    local TeamList = Teams:GetTeams()

    table.sort(TeamList, function(Team1, Team2)
        return Team1.Name:lower() < Team2.Name:lower()
    end)

    return TeamList
end

--// Deferred Layout \\--
local QueuedResizes = {}
local ResizeFlushQueued = false
local SearchUpdateQueued = false
local DependencyUpdateQueued = false

local function IsTabShown(Tab): boolean
    if Tab.ParentTab then
        return Tab.ParentTab.ActiveSubTab == Tab and Library.ActiveTab == Tab.ParentTab
    end

    return Library.ActiveTab == Tab
end

local function FlushResizes()
    ResizeFlushQueued = false

    local Boxes = QueuedResizes
    QueuedResizes = {}

    if Library.Unloaded then
        return
    end

    for Box in Boxes do
        if not Box.Destroyed then
            Box:Resize()
        end
    end
end

local function QueueResize(Box)
    if not Box or Box.Destroyed or not Box.Resize then
        return
    end

    local Tab = Box.Tab
    if not Box.PoppedOut and typeof(Tab) == "table" and Tab.Groupboxes and not IsTabShown(Tab) then
        Tab.DirtyBoxes = Tab.DirtyBoxes or {}
        Tab.DirtyBoxes[Box] = true
        return
    end

    QueuedResizes[Box] = true
    if ResizeFlushQueued then
        return
    end

    ResizeFlushQueued = true
    task.defer(FlushResizes)
end

local function FlushTabLayout(Tab)
    if not Tab then
        return
    end

    local Boxes = Tab.DirtyBoxes
    if Boxes then
        Tab.DirtyBoxes = nil

        for Box in Boxes do
            if not Box.Destroyed then
                Box:Resize(true)
            end
        end
    end

    if Tab.ActiveSubTab then
        FlushTabLayout(Tab.ActiveSubTab)
    end
end

local function QueueSearchUpdate()
    if SearchUpdateQueued then
        return
    end

    SearchUpdateQueued = true
    task.defer(function()
        SearchUpdateQueued = false

        if Library.Searching and not Library.Unloaded then
            Library:UpdateSearch(Library.SearchText)
        end
    end)
end

function Library:UpdateDependencyBoxes(Immediate: boolean?)
    if not Immediate then
        if DependencyUpdateQueued then
            return
        end

        DependencyUpdateQueued = true
        task.defer(Library.UpdateDependencyBoxes, Library, true)
        return
    end

    DependencyUpdateQueued = false
    if Library.Unloaded then
        return
    end

    for _, Depbox in Library.DependencyBoxes do
        Depbox:Update(true)
    end

    if Library.Searching then
        Library:UpdateSearch(Library.SearchText)
    end
end

function Library:UpdateAddons(Parent)
    if not Parent or not Parent.Addons then
        return
    end

    for _, Addon in Parent.Addons do
        Addon:Update()
    end
end

local function CheckDepbox(Box, Search, ForceVisible: boolean?)
    local VisibleElements = 0
    local BestScore = 0

    for _, ElementInfo in Box.Elements do
        if ElementInfo.Type == "Divider" then
            ElementInfo.Holder.Visible = false
            continue
        elseif ElementInfo.SubButton then
            --// Check if any of the Buttons Name matches with Search
            local Visible = false

            --// Check if Search matches Element's Name and if Element is Visible
            if MatchesSearch(ElementInfo, Search, ForceVisible) and ElementInfo.Visible then
                Visible = true
                BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.Text, Search))
            else
                ElementInfo.Base.Visible = false
            end
            if MatchesSearch(ElementInfo.SubButton, Search, ForceVisible) and ElementInfo.SubButton.Visible then
                Visible = true
                BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.SubButton.Text, Search))
            else
                ElementInfo.SubButton.Base.Visible = false
            end
            ElementInfo.Holder.Visible = Visible
            if Visible then
                VisibleElements += 1
            end

            continue
        end

        --// Check if Search matches Element's Name and if Element is Visible
        if ElementInfo.Text and MatchesSearch(ElementInfo, Search, ForceVisible) and ElementInfo.Visible then
            ElementInfo.Holder.Visible = true
            VisibleElements += 1
            BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.Text, Search))
        else
            ElementInfo.Holder.Visible = false
        end
    end

    for _, Depbox in Box.DependencyBoxes do
        if not Depbox.Visible then
            continue
        end

        local DepVisible, DepScore = CheckDepbox(Depbox, Search, ForceVisible)
        VisibleElements += DepVisible
        if DepScore > BestScore then
            BestScore = DepScore
        end
    end

    Box.Holder.Visible = VisibleElements > 0
    return VisibleElements, BestScore
end
local function RestoreDepbox(Box)
    for _, ElementInfo in Box.Elements do
        ElementInfo.Holder.Visible = ElementInfo.Visible ~= false

        if ElementInfo.SubButton then
            ElementInfo.Base.Visible = ElementInfo.Visible
            ElementInfo.SubButton.Base.Visible = ElementInfo.SubButton.Visible
        end
    end

    for _, Depbox in Box.DependencyBoxes do
        RestoreDepbox(Depbox)
    end

    Box.Holder.Visible = Box.Visible
    if Box.Visible then
        Box:Resize()
    end
end

--// Pop Out
function SyncPopOutVisibility(Box: any)
    if not Box.PopOutFloat then
        return
    end

    Box.PopOutFloat.Visible = Box.BoxHolder.Visible ~= false and Box.Visible ~= false
end

local function RegisterPopOutClone(Source: Instance, Clone: Instance)
    local SourceProps = Library.Registry[Source]
    if SourceProps then
        local CloneProps = {}
        for Property, Index in SourceProps do
            if Property ~= "FontFace" then
                CloneProps[Property] = Index
            end
        end
        if next(CloneProps) then
            Library.Registry[Clone] = CloneProps
        end
    end

    local SourceChildren = Source:GetChildren()
    local CloneChildren = Clone:GetChildren()
    for Index = 1, math.min(#SourceChildren, #CloneChildren) do
        RegisterPopOutClone(SourceChildren[Index], CloneChildren[Index])
    end
end

local function DimPopOutClone(Root: GuiObject)
    for _, Descendant in Root:QueryDescendants("TextLabel, TextButton, TextBox") do
        Descendant.TextTransparency = math.max(Descendant.TextTransparency, 0.45)
    end

    for _, Descendant in Root:QueryDescendants("ImageLabel, ImageButton") do
        Descendant.ImageTransparency = math.max(Descendant.ImageTransparency, 0.45)
    end

    for _, Descendant in Root:QueryDescendants("GuiButton") do
        Descendant.Active = false
        Descendant.AutoButtonColor = false
    end
end

local function IsScreenPointOutsideMain(Point: Vector2): boolean
    local MainFrame = Library.Window and Library.Window.MainFrame
    if not MainFrame or not Library.Toggled or not MainFrame.Visible then
        return true
    end

    return not Library:MouseIsOverFrame(MainFrame, Point)
end

local function GetTopFloatAt(Point: Vector2): GuiObject?
    local Best: GuiObject? = nil
    local BestOrder = -math.huge
    local Floats = Library.Floats

    for _, Surface in Library.DraggableElements do
        if not Surface or not Surface.Parent or not Surface.Visible then
            continue
        end
        if Floats and Surface.Parent ~= Floats then
            continue
        end
        if not Library:MouseIsOverFrame(Surface, Point) then
            continue
        end

        local SiblingIndex = tonumber(select(2, pcall(function() return Surface:GetSiblingIndex() end))) or 0
        local Order = Surface.ZIndex * 100000 + SiblingIndex
        if Order >= BestOrder then
            BestOrder = Order
            Best = Surface
        end
    end

    return Best
end

local function GetPopOutBodyMaxHeight(Box: any, Reserved: number): number
    local Float = Box.PopOutFloat
    local ScreenGui = Library.ScreenGui
    if not Float or not ScreenGui then
        return math.huge
    end

    local Gap = 12 * Library.DPIScale
    local MaxBottom = ScreenGui.AbsolutePosition.Y + ScreenGui.AbsoluteSize.Y - Gap
    local Available = math.min(MaxBottom - Float.AbsolutePosition.Y, ScreenGui.AbsoluteSize.Y * 0.9)
    local ScreenMax = math.max(0, Available / Library.DPIScale - Reserved)

    local CustomMax = Box.PopOutMaxHeight
    if typeof(CustomMax) == "number" then
        return math.min(ScreenMax, math.max(0, CustomMax))
    end

    return ScreenMax
end

--// Search
local function ApplySearchToTab(Tab, Search)
    if not Tab then
        return false, 0
    end

    local HasVisible = false
    local BestScore = 0

    --// If the Tab itself matches Search (by name/description), don't filter out its contents -- pull everything in the Tab along with it \\--
    local TabMatches = TryFuzzyMatch(Tab.Name, Search) or TryFuzzyMatch(Tab.Description, Search)
    BestScore = math.max(BestScore, FuzzyMatchScore(Tab.Name, Search), FuzzyMatchScore(Tab.Description, Search))

    for _, Groupbox in Tab.Groupboxes do
        if Groupbox.Visible == false then
            continue
        end

        --// Optional: matching the Groupbox's own name/description reveals every element inside it, without needing each one to match too
        local GroupboxMatches = TabMatches or (TryFuzzyMatch(Groupbox.Name, Search) or TryFuzzyMatch(Groupbox.Description, Search))
        BestScore = math.max(BestScore, FuzzyMatchScore(Groupbox.Name, Search), FuzzyMatchScore(Groupbox.Description, Search))

        local VisibleElements = 0
        for _, ElementInfo in Groupbox.Elements do
            if ElementInfo.Type == "Divider" then
                ElementInfo.Holder.Visible = false
                continue
            elseif ElementInfo.SubButton then
                --// Check if any of the Buttons Name matches with Search
                local Visible = false
                if MatchesSearch(ElementInfo, Search, GroupboxMatches) and ElementInfo.Visible then
                    Visible = true
                    BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.Text, Search))
                else
                    ElementInfo.Base.Visible = false
                end

                if MatchesSearch(ElementInfo.SubButton, Search, GroupboxMatches) and ElementInfo.SubButton.Visible then
                    Visible = true
                    BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.SubButton.Text, Search))
                else
                    ElementInfo.SubButton.Base.Visible = false
                end

                ElementInfo.Holder.Visible = Visible
                if Visible then
                    VisibleElements += 1
                end

                continue
            end

            --// Check if Search matches Element's Name and if Element is Visible
            if ElementInfo.Text and MatchesSearch(ElementInfo, Search, GroupboxMatches) and ElementInfo.Visible then
                ElementInfo.Holder.Visible = true
                VisibleElements += 1
                BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.Text, Search))
            else
                ElementInfo.Holder.Visible = false
            end
        end

        for _, Depbox in Groupbox.DependencyBoxes do
            if not Depbox.Visible then
                continue
            end

            local DepVisible, DepScore = CheckDepbox(Depbox, Search, GroupboxMatches)
            VisibleElements += DepVisible
            if DepScore > BestScore then
                BestScore = DepScore
            end
        end

        --// Update Groupbox Size and Visibility if found any element
        if VisibleElements > 0 then
            QueueResize(Groupbox)
            HasVisible = true
        end
        Groupbox.BoxHolder.Visible = VisibleElements > 0
        SyncPopOutVisibility(Groupbox)
    end

    for _, Tabbox in Tab.Tabboxes do
        local VisibleTabs = 0
        local VisibleElements = {}
        local SubTabScores = {}

        for _, SubTab in Tabbox.Tabs do
            VisibleElements[SubTab] = 0

            --// Optional: matching a Tabbox sub-tab's own name reveals every element inside it, without needing each one to match too
            local SubTabMatches = TabMatches or TryFuzzyMatch(SubTab.Name, Search)
            local SubScore = FuzzyMatchScore(SubTab.Name, Search)
            BestScore = math.max(BestScore, SubScore)

            for _, ElementInfo in SubTab.Elements do
                if ElementInfo.Type == "Divider" then
                    ElementInfo.Holder.Visible = false
                    continue
                elseif ElementInfo.SubButton then
                    --// Check if any of the Buttons Name matches with Search
                    local Visible = false
                    if MatchesSearch(ElementInfo, Search, SubTabMatches) and ElementInfo.Visible then
                        Visible = true
                        local ElementScore = FuzzyMatchScore(ElementInfo.Text, Search)
                        SubScore = math.max(SubScore, ElementScore)
                        BestScore = math.max(BestScore, ElementScore)
                    else
                        ElementInfo.Base.Visible = false
                    end

                    if MatchesSearch(ElementInfo.SubButton, Search, SubTabMatches) and ElementInfo.SubButton.Visible then
                        Visible = true
                        local ElementScore = FuzzyMatchScore(ElementInfo.SubButton.Text, Search)
                        SubScore = math.max(SubScore, ElementScore)
                        BestScore = math.max(BestScore, ElementScore)
                    else
                        ElementInfo.SubButton.Base.Visible = false
                    end

                    ElementInfo.Holder.Visible = Visible
                    if Visible then
                        VisibleElements[SubTab] += 1
                    end

                    continue
                end

                --// Check if Search matches Element's Name and if Element is Visible
                if ElementInfo.Text and MatchesSearch(ElementInfo, Search, SubTabMatches) and ElementInfo.Visible then
                    ElementInfo.Holder.Visible = true
                    VisibleElements[SubTab] += 1
                    local ElementScore = FuzzyMatchScore(ElementInfo.Text, Search)
                    SubScore = math.max(SubScore, ElementScore)
                    BestScore = math.max(BestScore, ElementScore)
                else
                    ElementInfo.Holder.Visible = false
                end
            end

            for _, Depbox in SubTab.DependencyBoxes do
                if not Depbox.Visible then
                    continue
                end

                local DepVisible, DepScore = CheckDepbox(Depbox, Search, SubTabMatches)
                VisibleElements[SubTab] += DepVisible
                SubScore = math.max(SubScore, DepScore)
                BestScore = math.max(BestScore, DepScore)
            end

            SubTabScores[SubTab] = SubScore
        end

        local BestSubTab = nil
        local BestSubScore = -1

        for SubTab, Visible in VisibleElements do
            SubTab.ButtonHolder.Visible = Visible > 0
            if Visible > 0 then
                VisibleTabs += 1
                HasVisible = true

                local SubScore = SubTabScores[SubTab] or 0
                if SubScore > BestSubScore then
                    BestSubScore = SubScore
                    BestSubTab = SubTab
                end
            end
        end

        local ActiveSubTab = Tabbox.ActiveTab
        local ActiveSubVisible = ActiveSubTab and (VisibleElements[ActiveSubTab] or 0) > 0
        local ActiveSubScore = ActiveSubTab and (SubTabScores[ActiveSubTab] or -1) or -1

        if ActiveSubVisible and ActiveSubScore >= BestSubScore then
            ActiveSubTab:Resize()
        elseif BestSubTab then
            BestSubTab:Show()
        end

        --// Update Tabbox Visibility if any visible
        Tabbox.BoxHolder.Visible = VisibleTabs > 0
        SyncPopOutVisibility(Tabbox)
    end

    return HasVisible, BestScore
end

local function ResetTab(Tab)
    if not Tab then
        return
    end

    for _, Groupbox in Tab.Groupboxes do
        for _, ElementInfo in Groupbox.Elements do
            ElementInfo.Holder.Visible = ElementInfo.Visible ~= false

            if ElementInfo.SubButton then
                ElementInfo.Base.Visible = ElementInfo.Visible
                ElementInfo.SubButton.Base.Visible = ElementInfo.SubButton.Visible
            end
        end

        for _, Depbox in Groupbox.DependencyBoxes do
            RestoreDepbox(Depbox)
        end

        QueueResize(Groupbox)
        Groupbox.BoxHolder.Visible = Groupbox.Visible ~= false
        SyncPopOutVisibility(Groupbox)
    end

    for _, Tabbox in Tab.Tabboxes do
        for _, SubTab in Tabbox.Tabs do
            for _, ElementInfo in SubTab.Elements do
                ElementInfo.Holder.Visible = ElementInfo.Visible ~= false

                if ElementInfo.SubButton then
                    ElementInfo.Base.Visible = ElementInfo.Visible
                    ElementInfo.SubButton.Base.Visible = ElementInfo.SubButton.Visible
                end
            end

            for _, Depbox in SubTab.DependencyBoxes do
                RestoreDepbox(Depbox)
            end

            SubTab.ButtonHolder.Visible = true
        end

        if Tabbox.ActiveTab then
            Tabbox.ActiveTab:Resize()
        end
        Tabbox.BoxHolder.Visible = true
        SyncPopOutVisibility(Tabbox)
    end
end

function Library:UpdateSearch(SearchText)
    Library.SearchText = SearchText

    local TabsToSearch = {}
    for _, Tab in Library.Tabs do
        if typeof(Tab) == "table" and not Tab.IsKeyTab and not Tab.IsCustomTab and not Tab.HasSubTabs then
            table.insert(TabsToSearch, Tab)
        end
    end

    for _, Tab in TabsToSearch do
        ResetTab(Tab)
    end

    local Search = NormalizeSearch(LowerText(SearchText))
    if Trim(Search) == "" then
        Library.Searching = false
        Library.LastSearchTab = nil
        return
    end
    if not Library.GlobalSearch and Library.ActiveTab and Library.ActiveTab.IsKeyTab then
        Library.Searching = false
        Library.LastSearchTab = nil
        return
    end

    Library.Searching = true

    local BestTab = nil
    local BestScore = -1
    local ActiveScore = -1
    local ActiveHasVisible = false
    local CurrentTab = Library.ActiveTab and (Library.ActiveTab.ActiveSubTab or Library.ActiveTab)

    for _, Tab in TabsToSearch do
        local HasVisible, Score = ApplySearchToTab(Tab, Search)
        if not HasVisible then
            continue
        end

        if Tab == CurrentTab then
            ActiveHasVisible = true
            ActiveScore = Score
        end
        if Score > BestScore then
            BestScore = Score
            BestTab = Tab
        end
    end

    if not Library.GlobalSearch then
        for _, Tab in TabsToSearch do
            if Tab ~= BestTab then
                ResetTab(Tab)
            end
        end
    end

    local StayOnActive = ActiveHasVisible and ActiveScore >= BestScore
    if StayOnActive and Library.ActiveTab then
        Library.ActiveTab:RefreshSides()
    elseif BestTab then
        local SearchMarker = SearchText
        task.defer(function()
            if Library.SearchText ~= SearchMarker then
                return
            end

            local Current = Library.ActiveTab and (Library.ActiveTab.ActiveSubTab or Library.ActiveTab)
            if Current ~= BestTab then
                BestTab:Show()
            elseif Library.ActiveTab then
                Library.ActiveTab:RefreshSides()
            end
        end)
    end

    Library.LastSearchTab = nil
end

function Library:AddToRegistry(Instance, Properties)
    Library.Registry[Instance] = Properties
end

function Library:RemoveFromRegistry(Instance)
    Library.Registry[Instance] = nil
end

function Library:UpdateColorsUsingRegistry()
    for Instance, Properties in Library.Registry do
        for Property, Index in Properties do
            local SchemeValue = GetSchemeValue(Index)

            if SchemeValue or typeof(Index) == "function" then
                Instance[Property] = SchemeValue or Index()
            end
        end
    end
end

function Library:SetDPIScale(DPIScale: number)
    Library.DPIScale = DPIScale / 100
    Library.MinSize = Library.OriginalMinSize * Library.DPIScale

    for _, UIScale in Library.Scales do
        UIScale.Scale = Library.DPIScale - (tonumber(Library.ScalesOffset[UIScale]) or 0)
    end

    for _, Option in Options do
        if Option.Type == "Dropdown" then
            Option:RecalculateListSize()
            Option:RefreshPool()
        end
    end

    for _, Notification in Library.Notifications do
        Notification:Resize()
    end
end

function Library:GiveSignal(Connection: RBXScriptConnection | RBXScriptSignal)
    local ConnectionType = typeof(Connection)
    if Connection and (ConnectionType == "RBXScriptConnection" or ConnectionType == "RBXScriptSignal") then
        table.insert(Library.Signals, Connection)
    end

    return Connection
end

function IsValidCustomIcon(Icon: string)
    return typeof(Icon) == "string" and (Icon:match("^rbxasset://textures/") or Icon:match("roblox%.com/asset/%?id=") or Icon:match("rbxthumb://type="))
end

local function IsCustomAssetIcon(Icon: string, IncludeAssetId: boolean)
    return typeof(Icon) == "string" and (Icon:match("^content://") or (Icon:match("^rbxasset://%x+/") or Icon:match("^rbxasset://[^/]+/")) or (IncludeAssetId == true and Icon:match("^rbxassetid://")))
end

type Icon = {
    Url: string,
    Id: number,
    IconName: string,
    ImageRectOffset: Vector2,
    ImageRectSize: Vector2,
    FontFace: Font?,
    Text: string?,
    Custom: boolean?,
}

type IconModule = {
    Icons: { string },
    GetAsset: (Name: string) -> Icon?,
}

local FetchIcons = false
local Icons: IconModule | nil = nil

function Library:GetIcon(IconName: string): Icon?
    if not FetchIcons or not Icons then
        return nil
    end

    local Success, Icon = pcall(Icons.GetAsset, IconName)
    return if Success then Icon else nil
end

function Library:GetCustomIcon(IconName: string): any
    if not IconName then
        return nil
    end

    if tonumber(IconName) then
        IconName = string.format("rbxassetid://%s", tostring(IconName))
    end

    if IsCustomAssetIcon(IconName, true) then
        return {
            Url = IconName,
            ImageRectOffset = Vector2.zero,
            ImageRectSize = Vector2.zero,
        }
    elseif IsValidCustomIcon(IconName) then
        return {
            Url = IconName,
            ImageRectOffset = Vector2.zero,
            ImageRectSize = Vector2.zero,
            Custom = true,
        }
    end

    local LucideIcon = Library:GetIcon(IconName)
    if LucideIcon then
        return LucideIcon
    end

    return nil
end

function Library:Validate(Table: { [string]: any }, Template: { [string]: any }): { [string]: any }
    if typeof(Table) ~= "table" then
        return Template
    end

    for k, v in Template do
        if typeof(k) == "number" then
            continue
        end

        if typeof(v) == "table" then
            Table[k] = Library:Validate(Table[k], v)
        elseif Table[k] == nil then
            Table[k] = v
        end
    end

    return Table
end

--// Creator Functions \\--
local function FillInstance(Table: { [string]: any }, Instance: GuiObject)
    local ThemeProperties = Library.Registry[Instance] or {}

    for key, value in Table do
        if key == "Parent" then
            continue
        end

        if key ~= "Text" then
            local SchemeValue = GetSchemeValue(value)

            if SchemeValue or typeof(value) == "function" then
                ThemeProperties[key] = value
                value = SchemeValue or value()
            else
                ThemeProperties[key] = nil
            end
        end

        Instance[key] = value
    end

    if next(ThemeProperties) ~= nil then
        Library.Registry[Instance] = ThemeProperties
    end

    if Table.Parent ~= nil then
        Instance.Parent = Table.Parent
    end
end

local function New(ClassName: string, Properties: { [string]: any }): any
    local Instance = Instance.new(ClassName)

    if Templates[ClassName] then
        FillInstance(Templates[ClassName], Instance)
    end

    if Properties["Parent"] and not Properties["ZIndex"] then
        pcall(function()
            Instance.ZIndex = Properties.Parent.ZIndex
        end)
    end

    FillInstance(Properties, Instance)
    return Instance
end

--// Icon Instances \\--
local IconTextProperties = { ImageColor3 = "TextColor3", ImageTransparency = "TextTransparency" }
local IconSharedProperties = { "Name", "AnchorPoint", "Position", "Size", "SizeConstraint", "LayoutOrder", "ZIndex", "Visible", "Rotation", "ImageColor3", "ImageTransparency" }

local function IconProperties(ClassName: string, Properties: { [string]: any }): { [string]: any }
    if ClassName ~= "TextLabel" and ClassName ~= "TextButton" then
        return Properties
    end

    local Mapped: { [string]: any } = {}
    for Property, Value in Properties do
        Mapped[IconTextProperties[Property] or Property] = Value
    end

    return Mapped
end

local function IsFontIcon(Icon: Icon?): boolean
    return Icon ~= nil and Icon.FontFace ~= nil
end

local function ImageContent(Icon: Icon?): { [string]: any }
    return {
        Image = Icon and Icon.Url or "",
        ImageRectOffset = Icon and Icon.ImageRectOffset or Vector2.zero,
        ImageRectSize = Icon and Icon.ImageRectSize or Vector2.zero,
    }
end

local function SetIconProperties(Target: GuiObject, Properties: { [string]: any })
    FillInstance(IconProperties(Target.ClassName, Properties), Target)
end

local function TweenIcon(Target: GuiObject, Properties: { [string]: any }): Tween
    local Tween = TweenService:Create(Target, Library.TweenInfo, IconProperties(Target.ClassName, Properties))
    Tween:Play()

    return Tween
end

function Library:CreateIcon(Icon: Icon?, Properties: { [string]: any }?, IsButton: boolean?): GuiObject
    local IsFont = IsFontIcon(Icon)
    local ClassName = (if IsFont then "Text" else "Image") .. (if IsButton then "Button" else "Label")

    local Merged: { [string]: any } = {
        BackgroundTransparency = 1,
        ImageColor3 = Color3.new(1, 1, 1),
    }

    if not IsFont then
        Merged.ScaleType = Enum.ScaleType.Fit
    end

    if Properties then
        for Property, Value in Properties do
            Merged[Property] = Value
        end
    end

    return Library:ApplyIcon(New(ClassName, IconProperties(ClassName, Merged)), Icon)
end

function Library:ApplyIcon(Target: GuiObject, Icon: Icon?): GuiObject
    local IsFont = IsFontIcon(Icon)
    local IsText = Target:IsA("TextLabel") or Target:IsA("TextButton")

    if IsFont ~= IsText then
        local Theme = Library.Registry[Target] or {}
        local Properties: { [string]: any } = { Parent = Target.Parent }

        for _, Property in IconSharedProperties do
            local Source = if IsText then IconTextProperties[Property] or Property else Property
            Properties[Property] = if Theme[Source] ~= nil then Theme[Source] else (Target :: any)[Source]
        end

        local Replacement = Library:CreateIcon(Icon, Properties, Target:IsA("GuiButton"))
        Library:RemoveFromRegistry(Target)
        Target:Destroy()

        return Replacement
    end

    if IsFont and Icon then
        FillInstance({
            FontFace = Icon.FontFace,
            RichText = false,
            Text = Icon.Text,
            TextScaled = true,
        }, Target)

        if not Target:FindFirstChild("IconPadding") then
            New("UIPadding", {
                Name = "IconPadding",
                PaddingLeft = UDim.new(-0.5, -0.5),
                PaddingRight = UDim.new(-0.5, 0),
                Parent = Target,
            })
        end
    else
        FillInstance(ImageContent(Icon), Target)
    end

    return Target
end

--// DEPRECATED
function Library:ApplyLucideIcon(ImageGui: ImageLabel | ImageButton, Icon: Icon, Rotation: number?)
    warn("Obsidian:ApplyLucideIcon is deprecated, please use Obsidian:CreateIcon or Obsidian:ApplyIcon instead.")

    ImageGui.Rotation = Rotation or ImageGui.Rotation
    FillInstance(ImageContent(Icon), ImageGui)
end

--// Main Instances \\-
local function SafeParentUI(Instance: Instance, Parent: Instance | () -> Instance)
    local success, _error = pcall(function()
        if not Parent then
            Parent = CoreGui
        end

        local DestinationParent
        if typeof(Parent) == "function" then
            DestinationParent = Parent()
        else
            DestinationParent = Parent
        end

        Instance.Parent = DestinationParent
    end)

    if not (success and Instance.Parent) then
        Instance.Parent = Library.LocalPlayer:WaitForChild("PlayerGui", math.huge)
    end
end

local function ParentUI(UI: Instance, SkipHiddenUI: boolean?)
    if SkipHiddenUI then
        SafeParentUI(UI, CoreGui)
        return
    end

    pcall(protectgui, UI)
    SafeParentUI(UI, gethui)
end

local function SetAlwaysOnTop(Gui: ScreenGui, Enabled: boolean)
    if not Gui then
        return
    end

    pcall(function()
        if sethiddenproperty then
            sethiddenproperty(Gui, "OnTopOfCoreBlur", Enabled)
        elseif setscriptable then
            setscriptable(Gui, "OnTopOfCoreBlur", true)
            Gui.OnTopOfCoreBlur = Enabled
            setscriptable(Gui, "OnTopOfCoreBlur", false)
        end
    end)
end

local ScreenGui = New("ScreenGui", {
    Name = "Obsidian",
    DisplayOrder = 998,
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
ParentUI(ScreenGui)
Library.ScreenGui = ScreenGui

ScreenGui.DescendantRemoving:Connect(function(Instance)
    task.defer(function()
        if Instance.Parent and Instance:IsDescendantOf(ScreenGui) then
            return
        end

        Library:RemoveFromRegistry(Instance)
    end)
end)

local ModalElement = New("TextButton", {
    BackgroundTransparency = 1,
    Modal = false,
    Size = UDim2.fromScale(0, 0),
    AnchorPoint = Vector2.zero,
    Text = "",
    ZIndex = -999,
    Parent = ScreenGui,
})

--// Floats and Overlays
local Floats = New("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    ZIndex = 10,
    Active = false,
    Parent = ScreenGui,
})

local Overlay = New("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    ZIndex = 20,
    Active = false,
    Parent = ScreenGui,
})

Library.Floats = Floats
Library.Overlay = Overlay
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
        TextA = Color3.fromRGB(80, 160, 255),
        TextB = Color3.fromRGB(170, 80, 255),
        OutlineA = Color3.fromRGB(80, 160, 255),
        OutlineB = Color3.fromRGB(170, 80, 255),
        BackgroundA = Color3.fromRGB(40, 90, 220),
        BackgroundB = Color3.fromRGB(150, 50, 220),
        TabAnimation = true,
        Outline = "None",
        OutlineColor = Color3.fromRGB(190, 130, 255),
        OutlineSpeed = 220,
        OutlineLength = 110,
    }
    Library.FxServices = { Lighting = Lighting, Http = Http }
end

--// Cursor
local Cursor
local CursorCross
local InnerCross = {}
local CursorCustomImage
do
    Cursor = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(1, 1),
        Visible = false,
        ZIndex = 11000,
        Parent = ScreenGui,
    })

    CursorCross = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(11, 11),
        Parent = Cursor,
    })

    New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = "DarkColor",
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, 0, 0, 3),
        ZIndex = 1,
        Parent = CursorCross,
    })
    table.insert(InnerCross, New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = "WhiteColor",
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, -2, 0, 1),
        ZIndex = 2,
        Parent = CursorCross,
    }))

    New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = "DarkColor",
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(0, 3, 1, 0),
        ZIndex = 1,
        Parent = CursorCross,
    })
    table.insert(InnerCross, New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = "WhiteColor",
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(0, 1, 1, -2),
        ZIndex = 2,
        Parent = CursorCross,
    }))

    CursorCustomImage = Library:CreateIcon(nil, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(20, 20),
        ZIndex = 3,
        Visible = false,
        Parent = Cursor,
    })
end

local function RestoreMouseIcon()
    pcall(function()
        RunService:UnbindFromRenderStep(Library.ShowCursorBinding)
        RunService.RenderStepped:Wait()
    end)

    UserInputService.MouseIconEnabled = Library.OriginalMouseIconEnabled
    if Cursor then Cursor.Visible = false end
end

--// Notification \\--
local NotificationArea
local NotifyOrder = {}
do
    NotificationArea = New("Frame", {
        AnchorPoint = Vector2.new(1, 0),
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -6, 0, 6),
        Size = UDim2.new(0, 300, 1, -6),
        ZIndex = 200,
        Parent = ScreenGui,
    })
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = NotificationArea,
        })
    )
end

--// Icons \\--
local CheckIcon, ArrowIcon, ResizeIcon, KeyIcon, MoveIcon, PopOutIcon, CloseIcon, SettingsIcon
function Library:SetIconModule(module: IconModule)
    FetchIcons = true
    Icons = module

    CheckIcon = Library:GetIcon("check")
    ArrowIcon = Library:GetIcon("chevron-up")
    ResizeIcon = Library:GetIcon("move-diagonal-2")
    KeyIcon = Library:GetIcon("key")
    MoveIcon = Library:GetIcon("move")
    PopOutIcon = Library:GetIcon("square-arrow-down-left")
    CloseIcon = Library:GetIcon("x")
    SettingsIcon = Library:GetIcon("settings")
end

local OnlineFetchIcons, OnlineIcons = pcall(function()
    return (loadstring(
        game:HttpGet("https://raw.githubusercontent.com/notpoiu/Molto/refs/heads/main/source.lua")
    ) :: () -> IconModule)()
end)
do
    if OnlineFetchIcons and OnlineIcons then
        OnlineIcons.SetProvider("lucide")
        Library:SetIconModule(OnlineIcons)
    else
        OnlineFetchIcons, OnlineIcons = pcall(function()
            return (loadstring(
                game:HttpGet("https://raw.githubusercontent.com/notpoiu/lucide-roblox-direct/refs/heads/main/source.lua")
            ) :: () -> IconModule)()
        end)

        if OnlineFetchIcons and OnlineIcons then
            Library:SetIconModule(OnlineIcons)
        end
    end
end

--// Lib Functions \\--
Library.Cursor = {}

function Library.Cursor:ResetCross()
    for _, Inner in InnerCross do
        Library.Registry[Inner].BackgroundColor3 = "WhiteColor"
        Inner.BackgroundColor3 = Library.Scheme.WhiteColor
    end
end

function Library.Cursor:ResetIcon()
    CursorCross.Visible = true
    CursorCustomImage.Visible = false
    CursorCustomImage.Size = UDim2.fromOffset(20, 20)
    SetIconProperties(CursorCustomImage, { ImageColor3 = Color3.new(1, 1, 1) })
end

function Library.Cursor:ResetCursor()
    Library.Cursor:ResetCross()
    Library.Cursor:ResetIcon()
end

function Library.Cursor:ChangeCrossColor(Color: Color3)
    assert(typeof(Color) == "Color3", "Color3 expected.")
    for _, Inner in InnerCross do
        Inner.BackgroundColor3 = Color
        Library.Registry[Inner].BackgroundColor3 = nil
    end
end

function Library.Cursor:ChangeIcon(ImageId: string)
    if not ImageId or ImageId == "" then
        Library.Cursor:ResetIcon()
        return
    end

    local Icon = Library:GetCustomIcon(ImageId)
    assert(Icon, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

    CursorCross.Visible = false
    CursorCustomImage = Library:ApplyIcon(CursorCustomImage, Icon)
    CursorCustomImage.Visible = true
end

function Library.Cursor:ChangeIconColor(Color: Color3)
    assert(typeof(Color) == "Color3", "Color3 expected.")
    SetIconProperties(CursorCustomImage, { ImageColor3 = Color })
end

function Library.Cursor:ChangeIconSize(Size: UDim2)
    assert(typeof(Size) == "UDim2", "UDim2 expected.")
    CursorCustomImage.Size = Size
end

--// DEPRECATED
function Library:ChangeCursorCrossColor(Color: Color3)
    warn("Obsidian:ChangeCursorCrossColor is deprecated, please use Obsidian.Cursor:ChangeCrossColor instead.")
    Library.Cursor:ChangeCrossColor(Color)
end

--// DEPRECATED
function Library:ResetCursorCross()
    warn("Obsidian:ResetCursorCross is deprecated, please use Obsidian.Cursor:ResetCross instead.")
    Library.Cursor:ResetCross()
end

--// DEPRECATED
function Library:ChangeCursorIcon(ImageId: string)
    warn("Obsidian:ChangeCursorIcon is deprecated, please use Obsidian.Cursor:ChangeIcon instead.")
    Library.Cursor:ChangeIcon(ImageId)
end

--// DEPRECATED
function Library:ChangeCursorIconColor(Color: Color3)
    warn("Obsidian:ChangeCursorIconColor is deprecated, please use Obsidian.Cursor:ChangeIconColor instead.")
    Library.Cursor:ChangeIconColor(Color)
end

--// DEPRECATED
function Library:ChangeCursorIconSize(Size: UDim2)
    warn("Obsidian:ChangeCursorIconSize is deprecated, please use Obsidian.Cursor:ChangeIconSize instead.")
    Library.Cursor:ChangeIconSize(Size)
end

--// DEPRECATED
function Library:ResetCursorIcon()
    warn("Obsidian:ResetCursorIcon is deprecated, please use Obsidian.Cursor:ResetIcon instead.")
    Library.Cursor:ResetIcon()
end

--// Colors \\--
function Library:GetBetterColor(Color: Color3, Add: number): Color3
    Add = Add * (Library.IsLightTheme and -4 or 2)
    return Color3.fromRGB(
        math.clamp(Color.R * 255 + Add, 0, 255),
        math.clamp(Color.G * 255 + Add, 0, 255),
        math.clamp(Color.B * 255 + Add, 0, 255)
    )
end

function Library:GetLighterColor(Color: Color3): Color3
    local H, S, V = Color:ToHSV()
    return Color3.fromHSV(H, math.max(0, S - 0.1), math.min(1, V + 0.1))
end

function Library:GetDarkerColor(Color: Color3): Color3
    local H, S, V = Color:ToHSV()
    return Color3.fromHSV(H, S, V / 2)
end

function Library:GetKeyString(KeyCode: Enum.KeyCode)
    if KeyCode.EnumType == Enum.KeyCode and KeyCode.Value > 33 and KeyCode.Value < 127 then
        return string.char(KeyCode.Value)
    end

    return KeyCode.Name
end

function Library:GetTextBounds(Text: string, Font: Font, Size: number, Width: number?): (number, number)
    local Scale = Library.DPIScale
    local Params = Instance.new("GetTextBoundsParams")
    Params.Text = Text
    Params.RichText = true
    Params.Font = Font
    Params.Size = Size * Scale
    if Width then
        Params.Width = Width * Scale
    else
        Params.Width = workspace.CurrentCamera.ViewportSize.X - 32
    end

    local Bounds = TextService:GetTextBoundsAsync(Params)
    return math.ceil(Bounds.X / Scale), math.ceil(Bounds.Y / Scale)
end

function Library:MouseIsOverFrame(Frame: GuiObject, Mouse: Vector2): boolean
    local AbsPos, AbsSize = Frame.AbsolutePosition, Frame.AbsoluteSize
    return Mouse.X >= AbsPos.X
        and Mouse.X <= AbsPos.X + AbsSize.X
        and Mouse.Y >= AbsPos.Y
        and Mouse.Y <= AbsPos.Y + AbsSize.Y
end

function Library:IsInsideFrame(ParentFrame: GuiObject, Frame: GuiObject)
    local GuiPos = Frame.AbsolutePosition
    local GuiSize = Frame.AbsoluteSize

    local FramePos = ParentFrame.AbsolutePosition
    local FrameSize = ParentFrame.AbsoluteSize

    return GuiPos.X >= FramePos.X
        and GuiPos.X + GuiSize.X <= FramePos.X + FrameSize.X
        and GuiPos.Y >= FramePos.Y
        and GuiPos.Y + GuiSize.Y <= FramePos.Y + FrameSize.Y
end

function Library:SafeCallback(Func: (...any) -> ...any, ...: any)
    if not (Func and typeof(Func) == "function") then
        return
    end

    local Result = table.pack(xpcall(Func, function(Error)
        task.defer(error, debug.traceback(Error, 2))
        if Library.NotifyOnError and Library.Notify then
            Library:Notify(Error)
        end

        return Error
    end, ...))

    if not Result[1] then
        return nil
    end

    return table.unpack(Result, 2, Result.n)
end

function GetOverlappingDraggable(UI: GuiObject, TargetPos: Vector2?)
    local Pos1 = TargetPos or UI.AbsolutePosition
    local Size1 = UI.AbsoluteSize

    for _, Other in ipairs(Library.DraggableElements) do
        if Other == UI or not Other.Visible or not Other.Parent then
            continue
        end

        local Pos2 = Other.AbsolutePosition
        local Size2 = Other.AbsoluteSize

        if Pos1.X < Pos2.X + Size2.X and
            Pos1.X + Size1.X > Pos2.X and
            Pos1.Y < Pos2.Y + Size2.Y and
            Pos1.Y + Size1.Y > Pos2.Y then
            return Other
        end
    end

    return nil
end

function GetNonOverlappingPosition(UI: GuiObject, StartPos: UDim2?)
    local ScreenSize = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)) - Vector2.new(100, 100)
    local Start = StartPos and Vector2.new(StartPos.X.Offset, StartPos.Y.Offset) or Vector2.new(6, 6)
    local Padding = 6

    local CurrentX = Start.X
    local CurrentY = Start.Y

    local Size = UI.AbsoluteSize
    if Size.X == 0 and Size.Y == 0 then
        RunService.RenderStepped:Wait()
        Size = UI.AbsoluteSize
    end

    if Size.X == 0 then Size = Vector2.new(150, 40) end

    local MaxXInColumn = Size.X

    while true do
        local Obstacle = GetOverlappingDraggable(UI, Vector2.new(CurrentX, CurrentY))
        if not Obstacle then
            break
        end

        if Obstacle.AbsoluteSize.X > MaxXInColumn then
            MaxXInColumn = Obstacle.AbsoluteSize.X
        end

        local NextY = Obstacle.AbsolutePosition.Y + Obstacle.AbsoluteSize.Y + Padding
        if NextY + Size.Y > ScreenSize.Y - Padding then
            local NextX = CurrentX + MaxXInColumn + Padding

            if NextX + Size.X > ScreenSize.X - Padding then
                break
            end

            CurrentY = Start.Y
            CurrentX = NextX
            MaxXInColumn = Size.X
        else
            CurrentY = NextY
        end
    end

    return UDim2.fromOffset(CurrentX, CurrentY)
end

function PositionDraggable(UI: GuiObject, StartPos: UDim2?)
    UI.Position = GetNonOverlappingPosition(UI, StartPos)
end

--// Window Snapping \\--
local function GetCoreGuiInset(): (Vector2, Vector2)
    local Success, TopLeft, BottomRight = pcall(function()
        return GuiService:GetGuiInset()
    end)

    if Success and TopLeft and BottomRight then
        return TopLeft, BottomRight
    end

    return Vector2.zero, Vector2.zero
end

local function GetSnapEdges(ElemSize: Vector2, ViewportSize: Vector2, Margin: number, AvoidCoreGui: boolean)
    local SafeMin, SafeMax = Vector2.zero, ViewportSize

    if AvoidCoreGui then
        local TopLeftInset, BottomRightInset = GetCoreGuiInset()
        SafeMin = TopLeftInset
        SafeMax = ViewportSize - BottomRightInset
    end

    local TargetsX = {
        LeftEdge = SafeMin.X + Margin,
        Center = SafeMin.X + (SafeMax.X - SafeMin.X - ElemSize.X) / 2,
        RightEdge = SafeMax.X - ElemSize.X - Margin,
    }
    local TargetsY = {
        TopEdge = SafeMin.Y + Margin,
        Center = SafeMin.Y + (SafeMax.Y - SafeMin.Y - ElemSize.Y) / 2,
        BottomEdge = SafeMax.Y - ElemSize.Y - Margin,
    }

    return TargetsX, TargetsY
end

local function GetClosestSnapTarget(Value: number, Targets: { [string]: number }, Distance: number): (number?, string?)
    local ClosestName, ClosestValue, ClosestDist = nil, nil, Distance

    for Name, Target in Targets do
        local Dist = math.abs(Value - Target)
        if Dist <= ClosestDist then
            ClosestDist = Dist
            ClosestName = Name
            ClosestValue = Target
        end
    end

    return ClosestValue, ClosestName
end

local function GetSnapGuideOffset(Name: string, SnappedValue: number, ElemDimension: number): number
    if Name == "RightEdge" or Name == "BottomEdge" then
        return SnappedValue + ElemDimension
    elseif Name == "Center" then
        return SnappedValue + ElemDimension / 2
    end

    return SnappedValue -- LeftEdge / TopEdge
end

function Library:MakeDraggable(
    UI: GuiObject,
    DragFrame: GuiObject,
    IgnoreToggled: boolean?,
    IsMainWindow: boolean?,
    SnapConfig: { Enabled: boolean, Distance: number?, Margin: number?, AvoidCoreGui: boolean? }?
)
    local StartPos
    local FramePos
    local Dragging = false
    local Changed
    local InputBegan
    local InputChanged

    local SnapGuideX, SnapGuideY

    local function GetSnapGuides()
        if not SnapGuideX then
            SnapGuideX = New("Frame", {
                BackgroundColor3 = "AccentColor",
                BackgroundTransparency = 0.25,
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(0.5, 0),
                Size = UDim2.new(0, 2, 1, 0),
                Visible = false,
                ZIndex = 10000,
                Parent = ScreenGui,
            })
        end

        if not SnapGuideY then
            SnapGuideY = New("Frame", {
                BackgroundColor3 = "AccentColor",
                BackgroundTransparency = 0.25,
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(0, 0.5),
                Size = UDim2.new(1, 0, 0, 2),
                Visible = false,
                ZIndex = 10000,
                Parent = ScreenGui,
            })
        end

        return SnapGuideX, SnapGuideY
    end

    local function HideSnapGuides()
        if SnapGuideX then
            SnapGuideX.Visible = false
        end
        if SnapGuideY then
            SnapGuideY.Visible = false
        end
    end

    InputBegan = DragFrame.InputBegan:Connect(function(Input: InputObject)
        if not IsClickInput(Input) or IsMainWindow and Library.CantDragForced then
            return
        end

        StartPos = Input.Position
        FramePos = UI.Position
        Dragging = true

        local IsMascotWindow = IsMainWindow and Library.Window ~= nil and UI == Library.Window.MainFrame
        if IsMascotWindow then
            Library.MascotWindowDragging = true
        end

        Changed = Input.Changed:Connect(function()
            if Input.UserInputState ~= Enum.UserInputState.End then
                return
            end

            Dragging = false
            if IsMascotWindow then
                Library.MascotWindowDragging = false
            end
            HideSnapGuides()

            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end
        end)
    end)

    InputChanged = UserInputService.InputChanged:Connect(function(Input: InputObject)
        if
            (not IgnoreToggled and not Library.Toggled)
            or (IsMainWindow and Library.CantDragForced)
            or not (ScreenGui and ScreenGui.Parent)
        then
            Dragging = false
            if IsMainWindow then
                Library.MascotWindowDragging = false
            end
            HideSnapGuides()

            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end

            return
        end

        if Dragging and IsHoverInput(Input) then
            local Delta = Input.Position - StartPos
            local NewX = FramePos.X.Offset + Delta.X
            local NewY = FramePos.Y.Offset + Delta.Y

            if SnapConfig and SnapConfig.Enabled then
                local ViewportSize = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
                local Distance = SnapConfig.Distance or 28
                local Margin = SnapConfig.Margin or 8

                local AbsX = FramePos.X.Scale * ViewportSize.X + NewX
                local AbsY = FramePos.Y.Scale * ViewportSize.Y + NewY

                local ElemSize = UI.AbsoluteSize
                local TargetsX, TargetsY = GetSnapEdges(ElemSize, ViewportSize, Margin, SnapConfig.AvoidCoreGui ~= false)
                local SnappedX, SnappedXName = GetClosestSnapTarget(AbsX, TargetsX, Distance)
                local SnappedY, SnappedYName = GetClosestSnapTarget(AbsY, TargetsY, Distance)

                if SnappedX then
                    NewX = SnappedX - FramePos.X.Scale * ViewportSize.X
                end
                if SnappedY then
                    NewY = SnappedY - FramePos.Y.Scale * ViewportSize.Y
                end

                local GuideX, GuideY = GetSnapGuides()
                GuideX.Visible = SnappedX ~= nil
                if SnappedX then
                    GuideX.Position = UDim2.fromOffset(GetSnapGuideOffset(SnappedXName, SnappedX, ElemSize.X), 0)
                end

                GuideY.Visible = SnappedY ~= nil
                if SnappedY then
                    GuideY.Position = UDim2.fromOffset(0, GetSnapGuideOffset(SnappedYName, SnappedY, ElemSize.Y))
                end
            end

            UI.Position = UDim2.new(FramePos.X.Scale, NewX, FramePos.Y.Scale, NewY)
        end
    end)

    Library:GiveSignal(InputChanged)
    Library:GiveSignal(InputBegan)

    UI.Destroying:Once(function()
        if InputChanged and InputChanged.Connected then
            InputChanged:Disconnect()
        end

        if InputBegan and InputBegan.Connected then
            InputBegan:Disconnect()
        end

        if Changed and Changed.Connected then
            Changed:Disconnect()
        end

        if SnapGuideX then
            SnapGuideX:Destroy()
        end
        if SnapGuideY then
            SnapGuideY:Destroy()
        end

        local IdxChanged = table.find(Library.Signals, InputChanged)
        if IdxChanged then
            table.remove(Library.Signals, IdxChanged)
        end

        local IdxBegan = table.find(Library.Signals, InputBegan)
        if IdxBegan then
            table.remove(Library.Signals, IdxBegan)
        end
    end)
end

function Library:MakeResizable(UI: GuiObject, DragFrame: GuiObject, Callback: () -> ()?)
    local StartPos
    local FrameSize
    local Dragging = false
    local Changed
    local InputBegan
    local InputChanged

    InputBegan = DragFrame.InputBegan:Connect(function(Input: InputObject)
        if not IsClickInput(Input) then
            return
        end

        StartPos = Input.Position
        FrameSize = UI.Size
        Dragging = true

        Changed = Input.Changed:Connect(function()
            if Input.UserInputState ~= Enum.UserInputState.End then
                return
            end

            Dragging = false
            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end
        end)
    end)

    InputChanged = UserInputService.InputChanged:Connect(function(Input: InputObject)
        if not UI.Visible or not (ScreenGui and ScreenGui.Parent) then
            Dragging = false
            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end

            return
        end

        if Dragging and IsHoverInput(Input) then
            local Delta = Input.Position - StartPos
            UI.Size = UDim2.new(
                FrameSize.X.Scale,
                math.clamp(FrameSize.X.Offset + Delta.X, Library.MinSize.X, math.huge),
                FrameSize.Y.Scale,
                math.clamp(FrameSize.Y.Offset + Delta.Y, Library.MinSize.Y, math.huge)
            )
            if Callback then
                Library:SafeCallback(Callback)
            end
        end
    end)

    Library:GiveSignal(InputChanged)
    Library:GiveSignal(InputBegan)

    UI.Destroying:Once(function()
        if InputChanged and InputChanged.Connected then
            InputChanged:Disconnect()
        end

        if InputBegan and InputBegan.Connected then
            InputBegan:Disconnect()
        end

        if Changed and Changed.Connected then
            Changed:Disconnect()
        end

        local IdxChanged = table.find(Library.Signals, InputChanged)
        if IdxChanged then
            table.remove(Library.Signals, IdxChanged)
        end

        local IdxBegan = table.find(Library.Signals, InputBegan)
        if IdxBegan then
            table.remove(Library.Signals, IdxBegan)
        end
    end)
end

function Library:MakeCover(Holder: GuiObject, Place: string)
    local Pos = Places[Place] or { 0, 0 }
    local Size = Sizes[Place] or { 1, 0.5 }

    local Cover = New("Frame", {
        AnchorPoint = Vector2.new(Pos[1], Pos[2]),
        BackgroundColor3 = Holder.BackgroundColor3,
        Position = UDim2.fromScale(Pos[1], Pos[2]),
        Size = UDim2.fromScale(Size[1], Size[2]),
        Parent = Holder,
    })

    return Cover
end

function Library:MakeLine(Frame: GuiObject, Info)
    local Line = New("Frame", {
        AnchorPoint = Info.AnchorPoint or Vector2.zero,
        BackgroundColor3 = "OutlineColor",
        LayoutOrder = Info.LayoutOrder or 0,
        Position = Info.Position,
        Size = Info.Size,
        ZIndex = Info.ZIndex or Frame.ZIndex,
        Parent = Frame,
    })

    return Line
end

function Library:AddOutline(Frame: GuiObject)
    local OutlineStroke = New("UIStroke", {
        Color = "OutlineColor",
        Thickness = 1,
        ZIndex = 2,
        Parent = Frame,
    })
    local ShadowStroke = New("UIStroke", {
        Color = "DarkColor",
        Thickness = 1.5,
        ZIndex = 1,
        Parent = Frame,
    })
    return OutlineStroke, ShadowStroke
end

function Library:AddBlank(Frame: GuiObject, Size: UDim2)
    return New("Frame", {
        BackgroundTransparency = 1,
        Size = Size or UDim2.fromScale(0, 0),
        Parent = Frame,
    })
end

--// Animations \\--
local ActiveTabTweens = setmetatable({}, { __mode = "k" })
do
    local Strokes = setmetatable({}, { __mode = "k" })
    local Texts = setmetatable({}, { __mode = "k" })

    local function Sample(Object)
        local Main = Library.Window and Library.Window.MainFrame
        if not Main then return Library.Fx.TextA end

        local Alpha = (Object.AbsolutePosition.X - Main.AbsolutePosition.X) / math.max(Main.AbsoluteSize.X, 1)
        return Library.Fx.TextA:Lerp(Library.Fx.TextB, math.clamp(Alpha, 0, 1))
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
        local Fx = Library.Fx
        Data.Gradient.Color = if Property == "Color" then ColorSequence.new(Fx.OutlineA, Fx.OutlineB) else ColorSequence.new(Fx.TextA, Fx.TextB)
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

function Library:PlayTabAnimation(Tab, Showing: boolean, OnComplete: (() -> ())?, PreviousTab: any?)
    if type(Tab) ~= "table" or not Tab.Container then
        if OnComplete then
            OnComplete()
        end

        return
    end

    local TabContainer = Tab.Container :: Frame
    local Existing = ActiveTabTweens[TabContainer]
    if Existing then
        StopTween(Existing, true)
        ActiveTabTweens[TabContainer] = nil
    end

    local BaseZIndex = TabContainer.ZIndex
    if not (Library.Animations and Library.Animations.TabSwitch) then
        TabContainer.Visible = Showing
        TabContainer.Position = UDim2.fromScale(0, 0)
        TabContainer.ZIndex = BaseZIndex

        if OnComplete then
            OnComplete()
        end

        return
    end

    if Showing then
        local TweenInfo = Library.TabTransitionInfo or TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        local Offset = Library.TabSwipeOffset or 26
        local SwipeFrom = string.lower(Library.TabSwipeFrom or "bottom")
        local StartPosition
        local StartingPositions = {
            Left = UDim2.fromOffset(-Offset, 0),
            Right = UDim2.fromOffset(Offset, 0),
            Top = UDim2.fromOffset(0, -Offset),
            Bottom = UDim2.fromOffset(0, Offset),
        }

        PreviousTab = PreviousTab or Library.PreviousTab
        if SwipeFrom == "auto" and PreviousTab then
            local CurrentOrder = Tab.Button.LayoutOrder
            local PreviousOrder = PreviousTab.Button.LayoutOrder
            if CurrentOrder and PreviousOrder and Tab.IsSubTab then
                StartPosition = CurrentOrder > PreviousOrder and StartingPositions.Right or StartingPositions.Left
            elseif CurrentOrder and PreviousOrder then -- this may be unnecessary but oh well
                StartPosition = CurrentOrder > PreviousOrder and StartingPositions.Top or StartingPositions.Bottom -- bigger order means its under the current button
            else
                StartPosition = StartingPositions.Bottom
            end
        elseif SwipeFrom == "left" then
            StartPosition = StartingPositions.Left
        elseif SwipeFrom == "top" then
            StartPosition = StartingPositions.Top
        elseif SwipeFrom == "right" then
            StartPosition = StartingPositions.Right
        else -- bottom (Default)
            StartPosition = StartingPositions.Bottom
        end

        TabContainer.ZIndex = BaseZIndex + 1
        TabContainer.Position = StartPosition
        TabContainer.Visible = true

        local Tween = TweenService:Create(TabContainer, TweenInfo, {
            Position = UDim2.fromScale(0, 0)
        })

        ActiveTabTweens[TabContainer] = Tween
        Tween:Play()

        local Connection; Connection = Tween.Completed:Connect(function(PlaybackState)
            if Connection then
                Connection:Disconnect()
            end

            if ActiveTabTweens[TabContainer] == Tween then
                ActiveTabTweens[TabContainer] = nil
            end

            if PlaybackState == Enum.PlaybackState.Cancelled then
                return
            end

            TabContainer.ZIndex = BaseZIndex
            if OnComplete then
                OnComplete()
            end
        end)
    else
        TabContainer.Visible = false
        TabContainer.Position = UDim2.fromScale(0, 0)
        TabContainer.ZIndex = BaseZIndex

        if OnComplete then
            OnComplete()
        end
    end
end

--// Pop Out \\--
function Library:MakeBoxPopOut(Box: any, Options: {
    Enabled: boolean?,
    Header: GuiObject?,
    Children: (() -> { GuiObject })?,
    Before: (() -> ())?,
    After: (() -> ())?,
    MaxPopOutHeight: number?,
    PopOutWidth: number?,
})
    Box.PoppedOut = false
    Box.PopOutEnabled = Options.Enabled ~= false
    Box.PopOutFloat = nil
    Box.PopOutPlaceholder = nil
    Box.PopOutMaxHeight = if typeof(Options.MaxPopOutHeight) == "number" then Options.MaxPopOutHeight else nil
    Box.PopOutWidth = if typeof(Options.PopOutWidth) == "number" then Options.PopOutWidth else nil

    if not Box.PopOutEnabled then
        function Box:SetPoppedOut(_Value: boolean, _SetPoppedOut: UDim2) end
        function Box:TogglePoppedOut() end
        function Box:RefreshPopOutPlaceholder() end
        function Box:SetMaxPopOutHeight(_Height: number?) end
        function Box:SetPopOutWidth(_Width: number?) end
        return
    end

    local BoxHolder = Box.BoxHolder
    local Holder = Box.Holder
    local Header = Options.Header

    local Placeholder
    local PlaceholderHeader
    local Float
    local FloatScale

    local HandledChildren: { GuiObject } = {}
    local OriginalParents: { [GuiObject]: Instance? } = {}
    local OriginalLayoutOrders: { [GuiObject]: number } = {}

    local DragState: "Idle" | "Holding" | "Dragging" = "Idle"
    local DragInput: InputObject?
    local PressMouse: Vector2?

    local DragStartPos: UDim2?
    local DragChanged: RBXScriptConnection?
    local DragDidMove = false

    --// UI Handler
    local function GetPopOutWidth(): number
        if typeof(Box.PopOutWidth) == "number" then
            return math.max(50, math.floor(Box.PopOutWidth + 0.5))
        end

        if typeof(Box.PopOutDockedWidth) == "number" then
            return math.max(50, math.floor(Box.PopOutDockedWidth + 0.5))
        end

        local Width = Holder.AbsoluteSize.X / Library.DPIScale
        if Width < 50 then
            Width = 200
        end

        return math.max(50, math.floor(Width + 0.5))
    end

    local function ApplyPopOutWidth()
        if not (Box.PoppedOut and Float) then
            return
        end

        Float.Size = UDim2.fromOffset(GetPopOutWidth(), Float.Size.Y.Offset)
        if Box.Resize then
            Box:Resize()
        end
    end

    local function RaiseFloat()
        if not Float or not Floats then
            return
        end

        local MaxZ = Float.ZIndex
        for _, Child in Floats:GetChildren() do
            if Child:IsA("GuiObject") and Child ~= Float then
                MaxZ = math.max(MaxZ, Child.ZIndex)
            end
        end

        Float.ZIndex = MaxZ + 1
        if Float.Parent == Floats then
            Float.Parent = Overlay
        end
        Float.Parent = Floats
    end

    local function CreatePlaceholder()
        local Frame = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = "BackgroundColor",
            BackgroundTransparency = 0.12,
            ClipsDescendants = true,
            Size = UDim2.new(1, 0, 0, 0),
            Parent = BoxHolder,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius),
                Parent = Frame,
            })
        )
        Library:AddOutline(Frame)

        PlaceholderHeader = Header:Clone()
        PlaceholderHeader.Parent = Frame
        RegisterPopOutClone(Header, PlaceholderHeader)
        DimPopOutClone(PlaceholderHeader)

        if PopOutIcon then
            local PlaceholderDockIcon = Library:CreateIcon(PopOutIcon, {
                AnchorPoint = Vector2.new(1, 0.5),
                ImageColor3 = "WhiteColor",
                Position = UDim2.new(1, -8, 0.5, 0),
                Size = UDim2.fromOffset(22, 22),
                ZIndex = PlaceholderHeader.ZIndex + 1,
                Parent = Frame,
            }, true)
            PlaceholderDockIcon.MouseButton1Click:Connect(function()
                Box:SetPoppedOut(false)
            end)
        end

        return Frame
    end

    function Box:RefreshPopOutPlaceholder()
        if not Box.PoppedOut or not Placeholder or not Header then
            return
        end

        if PlaceholderHeader then
            PlaceholderHeader:Destroy()
            PlaceholderHeader = nil
        end

        PlaceholderHeader = Header:Clone()
        PlaceholderHeader.Parent = Placeholder
        RegisterPopOutClone(Header, PlaceholderHeader)
        DimPopOutClone(PlaceholderHeader)
    end

    function Box:SetPoppedOut(Value: boolean, FloatPosition: UDim2?)
        if not Box.PopOutEnabled or Box.Destroyed then
            return
        end

        Value = Value == true
        if Box.PoppedOut == Value then
            if Value and FloatPosition and Float then
                Float.Position = FloatPosition
            end
            return
        end

        if Value then
            if Options.Before then
                Options.Before()
            end

            local BoxChildren = if Options.Children then Options.Children() else { Holder }
            HandledChildren = {}

            table.clear(OriginalParents)
            table.clear(OriginalLayoutOrders)

            for _, Child in BoxChildren do
                if not Child or not Child.Parent then
                    continue
                end

                table.insert(HandledChildren, Child)
                OriginalParents[Child] = Child.Parent
                OriginalLayoutOrders[Child] = Child.LayoutOrder
            end

            if #HandledChildren == 0 then
                return
            end

            local DockedWidth = Holder.AbsoluteSize.X / Library.DPIScale
            if DockedWidth < 50 then
                DockedWidth = 200
            end
            Box.PopOutDockedWidth = math.max(50, math.floor(DockedWidth + 0.5))

            local Width = GetPopOutWidth()

            local AbsolutePosition = Holder.AbsolutePosition
            Placeholder = CreatePlaceholder()
            Box.PopOutPlaceholder = Placeholder

            Float = New("Frame", {
                Active = true,
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Position = FloatPosition or UDim2.fromOffset(
                    AbsolutePosition.X / Library.DPIScale,
                    AbsolutePosition.Y / Library.DPIScale
                ),
                Size = UDim2.fromOffset(Width, 0),
                ZIndex = 1,
                Parent = Floats,
            })
            FloatScale = New("UIScale", {
                Parent = Float,
            })
            table.insert(Library.Scales, FloatScale)
            FloatScale.Scale = Library.DPIScale - (tonumber(Library.ScalesOffset[FloatScale]) or 0)

            New("UIListLayout", {
                Padding = UDim.new(0, 6),
                Parent = Float,
            })

            for _, Child in HandledChildren do
                Child.Parent = Float
            end

            if not table.find(Library.DraggableElements, Float) then
                table.insert(Library.DraggableElements, Float)
            end

            Box.PopOutFloat = Float
            Box.PoppedOut = true
            SyncPopOutVisibility(Box)
            RaiseFloat()

            Float:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
                Box:Resize()
            end)

            if Options.After then
                Options.After()
            end

            return
        end

        if Float then
            local DraggableIndex = table.find(Library.DraggableElements, Float)
            if DraggableIndex then
                table.remove(Library.DraggableElements, DraggableIndex)
            end
        end

        if FloatScale then
            local ScaleIndex = table.find(Library.Scales, FloatScale)
            if ScaleIndex then
                table.remove(Library.Scales, ScaleIndex)
            end

            FloatScale = nil
        end

        for _, Child in HandledChildren do
            if not Child or not Child.Parent then
                continue
            end

            Child.Parent = OriginalParents[Child] or BoxHolder
            Child.LayoutOrder = OriginalLayoutOrders[Child] or 0
        end

        if Placeholder then
            Placeholder:Destroy()
            Placeholder = nil
        end

        PlaceholderHeader = nil

        if Float then
            Float:Destroy()
            Float = nil
        end

        Box.PopOutFloat = nil
        Box.PopOutPlaceholder = nil
        Box.PopOutDockedWidth = nil
        Box.PoppedOut = false

        table.clear(HandledChildren)
        table.clear(OriginalParents)
        table.clear(OriginalLayoutOrders)

        if Options.After then
            Options.After()
        end
    end

    function Box:TogglePoppedOut()
        Box:SetPoppedOut(not Box.PoppedOut)
    end

    function Box:SetMaxPopOutHeight(Height: number?)
        if Height ~= nil then
            assert(typeof(Height) == "number", "Height must be a number or nil")
            assert(Height >= 0, "Height must be higher than 0")
        end

        Box.PopOutMaxHeight = Height
        if Box.PoppedOut and Box.Resize then
            Box:Resize()
        end
    end

    function Box:SetPopOutWidth(Width: number?)
        if Width ~= nil then
            assert(typeof(Width) == "number", "Width must be a number or nil")
            assert(Width >= 0, "Width must be higher than 0")
        end

        Box.PopOutWidth = Width
        ApplyPopOutWidth()
    end

    --// Drag Handler
    local function StopDrag()
        if DragState == "Idle" then
            return
        end

        local WasDragging = DragState == "Dragging"
        local DidMove = DragDidMove
        DragState = "Idle"
        DragInput = nil
        PressMouse = nil
        DragStartPos = nil
        DragDidMove = false

        if DragChanged and DragChanged.Connected then
            DragChanged:Disconnect()
            DragChanged = nil
        end

        if not WasDragging or not Box.PoppedOut or not Float then
            return
        end

        local FloatCenter = Float.AbsolutePosition + (Float.AbsoluteSize * 0.5)
        local NearPlaceholder = false
        if Library.Toggled and Placeholder and Placeholder.Parent then
            local PlaceholderCenter = Placeholder.AbsolutePosition + (Placeholder.AbsoluteSize * 0.5)
            NearPlaceholder = (FloatCenter - PlaceholderCenter).Magnitude <= Library.PopOutSnapDistance
        end

        if NearPlaceholder or (DidMove and not IsScreenPointOutsideMain(FloatCenter)) then
            Box:SetPoppedOut(false)
        end
    end

    local function BeginDrag(Input: InputObject)
        if DragState ~= "Idle" or Box.Destroyed or not (ScreenGui and ScreenGui.Parent) then
            return
        end

        local Point = Vector2.new(Input.Position.X, Input.Position.Y)
        local Top = GetTopFloatAt(Point)
        if Box.PoppedOut then
            if not Float or Top ~= Float then
                return
            end
        elseif Top ~= nil and not Header:IsDescendantOf(Top) then
            return
        end

        DragState = "Holding"
        DragInput = Input
        PressMouse = Vector2.new(Input.Position.X, Input.Position.Y)
        DragStartPos = nil
        DragDidMove = false

        if Box.PoppedOut and Float then
            RaiseFloat()
        end

        DragChanged = Input.Changed:Connect(function()
            if Input.UserInputState == Enum.UserInputState.End then
                StopDrag()
            end
        end)

        task.delay(Library.PopOutHoldTime, function()
            if (DragState :: any) ~= "Holding" or DragInput ~= Input then
                return
            end

            DragState = "Dragging"
            if Box.PoppedOut and Float then
                RaiseFloat()
                DragStartPos = Float.Position
            end
        end)
    end

    local function UpdateDrag(Input: InputObject)
        if DragState ~= "Dragging" or not PressMouse then
            return
        end
        if not (ScreenGui and ScreenGui.Parent) then
            StopDrag()
            return
        end

        local MousePosition = Vector2.new(Input.Position.X, Input.Position.Y)
        local Delta = MousePosition - PressMouse

        if not Box.PoppedOut then
            if Delta.Magnitude < Library.PopOutDragThreshold then
                return
            end

            Box:SetPoppedOut(true)
            if not Float then
                return
            end

            RaiseFloat()
            DragStartPos = Float.Position
            DragDidMove = true
        elseif Delta.Magnitude >= Library.PopOutDragThreshold then
            DragDidMove = true
        end

        if Float and DragStartPos then
            Float.Position = UDim2.new(
                DragStartPos.X.Scale,
                DragStartPos.X.Offset + Delta.X,
                DragStartPos.Y.Scale,
                DragStartPos.Y.Offset + Delta.Y
            )
        end
    end

    local function BindDragSource(Gui: GuiObject)
        Library:GiveSignal(Gui.InputBegan:Connect(function(Input: InputObject)
            if IsClickInput(Input) then
                BeginDrag(Input)
            end
        end))
    end

    BindDragSource(Header)
    for _, Descendant in Header:QueryDescendants("GuiObject:not(ImageButton)") do
        BindDragSource(Descendant)
    end

    Library:GiveSignal(Header.DescendantAdded:Connect(function(Descendant)
        if Descendant:IsA("GuiObject") and not Descendant:IsA("ImageButton") then
            BindDragSource(Descendant)
        end
    end))

    Library:GiveSignal(UserInputService.InputChanged:Connect(function(Input: InputObject)
        if IsHoverInput(Input) then
            UpdateDrag(Input)
        end
    end))
end

--// Deprecated \\--
function Library:MakeOutline(Frame: GuiObject, Corner: number?, ZIndex: number?)
    warn("Obsidian:MakeOutline is deprecated, please use Obsidian:AddOutline instead.")
    local Holder = New("Frame", {
        BackgroundColor3 = "DarkColor",
        Position = UDim2.fromOffset(-2, -2),
        Size = UDim2.new(1, 4, 1, 4),
        ZIndex = ZIndex,
        Parent = Frame,
    })

    local Outline = New("Frame", {
        BackgroundColor3 = "OutlineColor",
        Position = UDim2.fromOffset(1, 1),
        Size = UDim2.new(1, -2, 1, -2),
        ZIndex = ZIndex,
        Parent = Holder,
    })

    if Corner and Corner > 0 then
        New("UICorner", {
            CornerRadius = UDim.new(0, Corner + 1),
            Parent = Holder,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, Corner),
            Parent = Outline,
        })
    end

    return Holder, Outline
end

function Library:AddDraggableLabel(...)
    local Params = select(1, ...)
    local Text
    local Icon
    local IconPosition = "left"

    if typeof(Params) == "table" then
        Text = Params.Text
        Icon = Params.Icon
        IconPosition = Params.IconPosition or "left"
    elseif typeof(Params) == "string" then
        Text = Params
        Icon = select(2, ...)
        IconPosition = select(3, ...) or "left"
    end

    if typeof(IconPosition) ~= "string" then
        IconPosition = "left"
    end

    IconPosition = string.lower(IconPosition)
    assert(IconPosition == "left" or IconPosition == "right", "Icon Position needs to be either 'left' or 'right'.")

    local DraggableLabel = {
        Connections = {},
        Destroyed = false
    }

    local IconImage
    local Label = New("TextLabel", {
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundColor3 = "BackgroundColor",
        Size = UDim2.fromOffset(0, 0),
        Position = UDim2.fromOffset(6, 6),
        Text = Text,
        TextSize = 15,
        ZIndex = 1,
        Parent = Floats,
    })

    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Label,
        })
    )

    local Padding = New("UIPadding", {
        PaddingBottom = UDim.new(0, 6),
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        PaddingTop = UDim.new(0, 6),
        Parent = Label,
    })
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = Label,
        })
    )

    Library:AddOutline(Label)
    Library:MakeDraggable(Label, Label, true)

    function DraggableLabel:SetText(Text: string)
        Label.Text = Text
    end

    function DraggableLabel:SetIcon(NewIcon: string)
        Icon = NewIcon

        local IsNotEmpty = Icon and Trim(tostring(Icon)) ~= ""
        if IsNotEmpty then
            local CustomIcon = Library:GetCustomIcon(Icon)
            assert(CustomIcon, "Icon must be a valid Roblox asset or a valid URL or a valid lucide icon.")

            IconImage = if IconImage then Library:ApplyIcon(IconImage, CustomIcon) else Library:CreateIcon(CustomIcon, {
                ImageColor3 = "FontColor",
                Size = UDim2.fromOffset(16, 16),
                ZIndex = 2,
                Parent = Label,
            })
        end

        if IconImage then IconImage.Visible = IsNotEmpty end
        DraggableLabel:SetIconPosition(IconPosition)
    end

    function DraggableLabel:SetIconPosition(NewPosition: string)
        IconPosition = string.lower(NewPosition)
        assert(IconPosition == "left" or IconPosition == "right", "Icon Position needs to be either 'left' or 'right'.")

        local IsNotEmpty = Icon and Trim(tostring(Icon)) ~= ""
        Padding.PaddingLeft = UDim.new(0, (IsNotEmpty and IconPosition == "left") and 34 or 12)
        Padding.PaddingRight = UDim.new(0, (IsNotEmpty and IconPosition == "right") and 34 or 12)

        if IconImage then
            if IconPosition == "left" then
                IconImage.AnchorPoint = Vector2.new(0, 0.5)
                IconImage.Position = UDim2.new(0, -22, 0.5, 0)
            else
                IconImage.AnchorPoint = Vector2.new(1, 0.5)
                IconImage.Position = UDim2.new(1, 22, 0.5, 0)
            end
        end
    end

    function DraggableLabel:SetVisible(Visible: boolean)
        Label.Visible = Visible
    end

    DraggableLabel:SetIcon(Icon)
    DraggableLabel.Label = Label

    if not table.find(Library.DraggableElements, Label) then
        table.insert(Library.DraggableElements, Label)
    end

    PositionDraggable(Label, Label.Position)

    function DraggableLabel:Destroy()
        DraggableLabel.Destroyed = true

        if DraggableLabel.Connections then
            for _, connection in DraggableLabel.Connections do
                connection:Disconnect()
            end
        end

        local ElemIdx = table.find(Library.DraggableElements, Label)
        if ElemIdx then
            table.remove(Library.DraggableElements, ElemIdx)
        end

        if Label then
            Label:Destroy()
        end
    end

    return DraggableLabel
end

function Library:AddDraggableButton(...)
    local Params = select(1, ...)

    local Text
    local Func
    local ExcludeScaling
    local ExcludeDragging

    if typeof(Params) == "table" then
        Text = Params.Text
        Func = Params.Callback or Params.Func
        ExcludeScaling = Params.ExcludeScaling
        ExcludeDragging = Params.ExcludeDragging
    elseif typeof(Params) == "string" then
        Text = Params
        Func = select(2, ...)
        ExcludeScaling = select(3, ...)
        ExcludeDragging = select(4, ...)
    end

    local DraggableButton = {
        Connections = {},
        Destroyed = false
    }

    local Button = New("TextButton", {
        BackgroundColor3 = "BackgroundColor",
        Position = UDim2.fromOffset(6, 6),
        TextSize = 16,
        ZIndex = 1,
        Parent = Floats,
    })
    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Button,
        })
    )
    if not ExcludeScaling then
        table.insert(
            Library.Scales,
            New("UIScale", {
                Parent = Button,
            })
        )
    end
    Library:AddOutline(Button)

    local PressPosition
    Button.InputBegan:Connect(function(Input: InputObject)
        if IsMouseInput(Input) then
            PressPosition = Button.AbsolutePosition
        end
    end)
    Button.Activated:Connect(function()
        if PressPosition and (Button.AbsolutePosition - PressPosition).Magnitude > 10 then
            return
        end

        Library:SafeCallback(Func, DraggableButton)
    end)

    function DraggableButton:SetText(Text: string)
        local X, Y = Library:GetTextBounds(Text, Library.Scheme.Font, 16)

        Button.Text = Text
        Button.Size = UDim2.fromOffset(X * 2, Y * 2)
    end

    if not ExcludeDragging then
        Library:MakeDraggable(Button, Button, true)
    end
    DraggableButton:SetText(Text)
    DraggableButton.Button = Button

    if not table.find(Library.DraggableElements, Button) then
        table.insert(Library.DraggableElements, Button)
    end

    PositionDraggable(Button, Button.Position)

    function DraggableButton:Destroy()
        DraggableButton.Destroyed = true

        if DraggableButton.Connections then
            for _, connection in DraggableButton.Connections do
                connection:Disconnect()
            end
        end

        local ElemIdx = table.find(Library.DraggableElements, Button)
        if ElemIdx then
            table.remove(Library.DraggableElements, ElemIdx)
        end

        if Button then
            Button:Destroy()
        end
    end

    return DraggableButton
end

function Library:AddDraggableMenu(Name: string)
    local Holder = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundColor3 = "BackgroundColor",
        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.fromOffset(0, 0),
        ZIndex = 1,
        Parent = Floats,
    })
    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Holder,
        })
    )
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = Holder,
        })
    )
    Library:AddOutline(Holder)

    local DividerLine = Library:MakeLine(Holder, {
        Position = UDim2.fromOffset(0, 34),
        Size = UDim2.new(1, 0, 0, 1),
    })

    local Label = New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 34),
        Text = Name,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Holder,
    })
    local LabelPadding = New("UIPadding", {
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        Parent = Label,
    })

    local Container = New("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 35),
        Size = UDim2.new(1, 0, 1, -35),
        Parent = Holder,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 7),
        Parent = Container,
    })
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 7),
        PaddingLeft = UDim.new(0, 7),
        PaddingRight = UDim.new(0, 7),
        PaddingTop = UDim.new(0, 7),
        Parent = Container,
    })

    Library:MakeDraggable(Holder, Label, true)

    if not table.find(Library.DraggableElements, Holder) then
        table.insert(Library.DraggableElements, Holder)
    end

    PositionDraggable(Holder, Holder.Position)

    return Holder, Container, Label, DividerLine, LabelPadding
end

function Library:AddDraggableImageButton(...)
    local Params = select(1, ...)

    local Icon
    local IconSize
    local Func
    local ExcludeScaling
    local ExcludeDragging

    if typeof(Params) == "table" then
        Icon = Params.Icon
        IconSize = Params.IconSize or 24
        Func = Params.Callback or Params.Func
        ExcludeScaling = Params.ExcludeScaling
        ExcludeDragging = Params.ExcludeDragging
    elseif typeof(Params) == "string" or typeof(Params) == "number" then
        Icon = Params
        IconSize = select(2, ...)
        Func = select(3, ...)
        ExcludeScaling = select(4, ...)
        ExcludeDragging = select(5, ...)
    end

    local DraggableImageButton = {}

    local Button = New("TextButton", {
        BackgroundColor3 = "BackgroundColor",
        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.fromOffset(IconSize + 12, IconSize + 12),
        Text = "",
        ZIndex = 1,
        Parent = Floats,
    })

    local IconImage = Library:CreateIcon(nil, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(IconSize, IconSize),
        ImageColor3 = "FontColor",
        ZIndex = 2,
        Parent = Button,
    })

    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Button,
        })
    )
    if not ExcludeScaling then
        table.insert(
            Library.Scales,
            New("UIScale", {
                Parent = Button,
            })
        )
    end
    Library:AddOutline(Button)

    local PressPosition
    Button.InputBegan:Connect(function(Input: InputObject)
        if IsMouseInput(Input) then
            PressPosition = Button.AbsolutePosition
        end
    end)
    Button.Activated:Connect(function()
        if PressPosition and (Button.AbsolutePosition - PressPosition).Magnitude > 10 then
            return
        end

        Library:SafeCallback(Func, DraggableImageButton)
    end)

    function DraggableImageButton:SetIcon(NewIcon: string)
        Icon = NewIcon or Icon

        local CustomIcon = Library:GetCustomIcon(Icon)
        assert(CustomIcon, "Icon must be a valid Roblox asset or a valid URL or a valid lucide icon.")

        IconImage = Library:ApplyIcon(IconImage, CustomIcon)
    end

    function DraggableImageButton:SetIconSize(NewSize: number)
        IconSize = NewSize
        IconImage.Size = UDim2.fromOffset(IconSize, IconSize)
        Button.Size = UDim2.fromOffset(IconSize + 12, IconSize + 12)
    end

    if not ExcludeDragging then
        Library:MakeDraggable(Button, Button, true)
    end
    DraggableImageButton:SetIcon(Icon)
    DraggableImageButton.Button = Button

    if not table.find(Library.DraggableElements, Button) then
        table.insert(Library.DraggableElements, Button)
    end

    PositionDraggable(Button, Button.Position)

    return DraggableImageButton
end

--// Watermark - Deprecated \\--
do
    local WatermarkLabel = Library:AddDraggableLabel("")
    WatermarkLabel:SetVisible(false)

    function Library:SetWatermark(Text: string)
        warn("Watermark is deprecated, please use Library:AddDraggableLabel instead.")
        WatermarkLabel:SetText(Text)
    end

    function Library:SetWatermarkVisibility(Visible: boolean)
        warn("Watermark is deprecated, please use Library:AddDraggableLabel instead.")
        WatermarkLabel:SetVisible(Visible)
    end
end

--// Context Menu \\--
local CurrentMenu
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

local function CloseMenus(Until: any?, ShouldClose: ((Menu: any) -> boolean)?)
    local Closed = {}

    while CurrentMenu and CurrentMenu ~= Until and not Closed[CurrentMenu] do
        local Menu = CurrentMenu
        if ShouldClose and not ShouldClose(Menu) then
            break
        end

        Closed[Menu] = true
        Menu:Close()
    end
end

function Library:AddContextMenu(
    Holder: GuiObject,
    Size: UDim2 | () -> (),
    Offset: { [number]: number } | () -> {},
    List: number?,
    ActiveCallback: (Active: boolean) -> ()?,
    IgnoreCornerRadius: boolean?,
    SpecificCornersOnly: ("top" | "bottom" | "no_left" | "no_top_left")?, -- stupid way of doing this
    AnimationType: ("Dropdown" | "KeyPicker" | "ColorPicker" | "none")?
)
    local Menu
    local HolderGui = Holder:FindFirstAncestorOfClass("ScreenGui")
    local ParentGui = Overlay
    if HolderGui and HolderGui ~= ScreenGui and Library.ActiveLoading and HolderGui == Library.ActiveLoading.ScreenGui then
        ParentGui = HolderGui
    end

    if List then
        Menu = New("ScrollingFrame", {
            AutomaticCanvasSize = Enum.AutomaticSize.None,
            AutomaticSize = List == 1 and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
            BackgroundColor3 = "BackgroundColor",
            BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
            CanvasSize = UDim2.fromOffset(0, 0),
            ScrollBarImageColor3 = "OutlineColor",
            ScrollBarThickness = List == 2 and 2 or 0,
            Size = typeof(Size) == "function" and UDim2.new() or Size,
            TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
            Visible = false,
            ZIndex = 1,
            Parent = ParentGui,
        })
    else
        Menu = New("Frame", {
            BackgroundColor3 = "BackgroundColor",
            Size = typeof(Size) == "function" and UDim2.new() or Size,
            Visible = false,
            ZIndex = 1,
            Parent = ParentGui,
        })
    end
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = Menu,
        })
    )

    New("UIStroke", {
        Color = "OutlineColor",
        Parent = Menu,
    })

    local Corner;
    if IgnoreCornerRadius ~= true then
        if SpecificCornersOnly == "top" then
            Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomRightRadius = UDim.new(0, 0),
                BottomLeftRadius = UDim.new(0, 0),
                Parent = Menu,
            }); table.insert(Library.SpecificCorners, Corner)
        elseif SpecificCornersOnly == "bottom" then
            Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, 0),
                BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Menu,
            }); table.insert(Library.SpecificCorners, Corner)
        elseif SpecificCornersOnly == "no_left" then
            Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomLeftRadius = UDim.new(0, 0),
                Parent = Menu,
            }); table.insert(Library.SpecificCorners, Corner)
        elseif SpecificCornersOnly == "no_top_left" then
            Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Menu,
            }); table.insert(Library.SpecificCorners, Corner)
        else
            Corner = New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Menu,
            }); table.insert(Library.Corners, Corner)
        end
    end

    local Table = {
        Connections = {},
        Destroyed = false,

        Active = false,
        ActiveCallback = ActiveCallback,

        Holder = Holder,
        Menu = Menu,
        Corner = Corner,

        List = nil,
        Signal = nil,
        SizeSignal = nil,

        Size = Size,
        Offset = Offset,
        AutoSizeY = List == 1,

        OpenCloseTween = nil,
        Animated = function()
            if not AnimationType or AnimationType == "none" then
                return false
            end

            if not (Library.Animations and Library.Animations[AnimationType] == true) then
                return false
            end

            return true, Library[string.format("%sTransitionInfo", AnimationType)] or TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        end
    }

    if List == 1 then
        Table.List = New("UIListLayout", {
            Parent = Menu,
        })
    end

    local function GetTargetSize()
        return typeof(Table.Size) == "function" and Table.Size() or Table.Size
    end

    local function SetPosition()
        local OffsetValue = typeof(Table.Offset) == "function" and Table.Offset() or Table.Offset

        Menu.Position = UDim2.fromOffset(
            math.floor(Holder.AbsolutePosition.X + OffsetValue[1]),
            math.floor(Holder.AbsolutePosition.Y + OffsetValue[2])
        )
    end

    function Table:Open()
        if CurrentMenu == Table then
            return
        end

        local NestedParent = nil
        local Check = CurrentMenu
        while Check do
            if Holder:IsDescendantOf(Check.Menu) then
                NestedParent = Check
                break
            end
            Check = Check.ParentMenu
        end

        CloseMenus(NestedParent)

        Table.ParentMenu = NestedParent
        CurrentMenu = Table
        Table.Active = true
        Menu.ZIndex = NestedParent and NestedParent.Menu.ZIndex + 1 or 1

        local TargetParent = if ParentGui == Overlay then Overlay else ParentGui
        Menu.Parent = nil
        Menu.Parent = TargetParent

        SetPosition()
        local TargetSize = GetTargetSize()

        if typeof(ActiveCallback) == "function" then
            Library:SafeCallback(ActiveCallback, true)
        end

        if Table.OpenCloseTween then
            StopTween(Table.OpenCloseTween, true)
            Table.OpenCloseTween = nil
        end

        local IsAnimated, TweenInfo = Table.Animated()
        if IsAnimated == true then
            local OpenSize = TargetSize
            if Table.AutoSizeY then
                local FullHeight = Menu.AbsoluteSize.Y / Library.DPIScale

                Menu.AutomaticSize = Enum.AutomaticSize.None
                OpenSize = UDim2.new(TargetSize.X.Scale, TargetSize.X.Offset, 0, FullHeight)
            end

            Menu.Size = UDim2.new(OpenSize.X.Scale, OpenSize.X.Offset, 0, 0)
            Menu.Visible = true

            local Tween = TweenService:Create(Menu, TweenInfo, { Size = OpenSize })
            Table.OpenCloseTween = Tween

            Tween.Completed:Once(function()
                if Table.OpenCloseTween == Tween then
                    StopTween(Table.OpenCloseTween, true)
                    Table.OpenCloseTween = nil

                    if Table.AutoSizeY then
                        Menu.AutomaticSize = Enum.AutomaticSize.Y
                    end
                end
            end)

            Tween:Play()
        else
            Menu.Size = TargetSize
            Menu.Visible = true
        end

        Table.SizeSignal = Holder:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
            if not Table.AutoSizeY and not Table.OpenCloseTween then
                Menu.Size = GetTargetSize()
            end
        end)

        Table.Signal = Holder:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
            SetPosition()

            local HolderAllowed = Table.ParentMenu ~= nil or Library:IsInsideFrame(Library.WindowContainer, Holder)
            if not HolderAllowed then
                for _, Surface in Library.DraggableElements do
                    if not (Surface and Library:IsInsideFrame(Surface, Holder)) then
                        continue
                    end

                    HolderAllowed = true
                    break
                end
            end

            if not HolderAllowed and Table.Active then
                Table:Close()
            end
        end)
    end

    function Table:Close()
        if CurrentMenu ~= Table then
            return
        end

        if Table.Signal then
            Table.Signal:Disconnect()
            Table.Signal = nil
        end

        if Table.SizeSignal then
            Table.SizeSignal:Disconnect()
            Table.SizeSignal = nil
        end

        Table.Active = false
        CurrentMenu = Table.ParentMenu
        Table.ParentMenu = nil

        if typeof(ActiveCallback) == "function" then
            Library:SafeCallback(ActiveCallback, false)
        end

        if Table.OpenCloseTween then
            StopTween(Table.OpenCloseTween, true)
            Table.OpenCloseTween = nil
        end

        local IsAnimated, TweenInfo = Table.Animated()
        if IsAnimated == true then
            if Table.AutoSizeY then
                Menu.AutomaticSize = Enum.AutomaticSize.None
            end

            local CurrentSize = Menu.Size
            local CollapsedSize = UDim2.new(CurrentSize.X.Scale, CurrentSize.X.Offset, 0, 0)

            local Tween = TweenService:Create(Menu, TweenInfo, { Size = CollapsedSize })
            Table.OpenCloseTween = Tween

            Tween.Completed:Once(function()
                if Table.OpenCloseTween == Tween then
                    StopTween(Table.OpenCloseTween, true)
                    Table.OpenCloseTween = nil

                    Menu.Visible = false
                    if Table.AutoSizeY then
                        Menu.AutomaticSize = Enum.AutomaticSize.Y
                    end
                end
            end)

            Tween:Play()
        else
            Menu.Visible = false
        end
    end

    function Table:Toggle()
        if Table.Active then
            Table:Close()
        else
            Table:Open()
        end
    end

    function Table:SetSize(Size)
        Table.Size = Size

        if typeof(Size) ~= "function" or Table.Active then
            Menu.Size = GetTargetSize()
        end
    end

    function Table:SetPosition(Offset)
        Table.Offset = Offset

        if Table.Active then
            SetPosition()
        end
    end

    function Table:Destroy()
        Table.Destroyed = true

        if Table.Connections then
            for _, Connection in Table.Connections do
                Connection:Disconnect()
            end
        end

        if Table.Active then
            CloseMenus(Table)
            Table:Close()
        end

        if Table.OpenCloseTween then
            StopTween(Table.OpenCloseTween, true)
            Table.OpenCloseTween = nil
        end

        local MenuIndex = table.find(Library.ContextMenus, Table)
        if MenuIndex then
            table.remove(Library.ContextMenus, MenuIndex)
        end

        if Menu then
            Menu:Destroy()
        end
    end

    table.insert(Library.ContextMenus, Table)
    return Table
end

Library:GiveSignal(UserInputService.InputBegan:Connect(function(Input: InputObject)
    if Library.Unloaded then
        return
    end

    if IsClickInput(Input, true) then
        local Location = Input.Position

        CloseMenus(nil, function(Menu)
            return not (Library:MouseIsOverFrame(Menu.Menu, Location) or Library:MouseIsOverFrame(Menu.Holder, Location))
        end)
    end
end))

--// Tooltip \\--
local TooltipLabel = New("TextLabel", {
    BackgroundColor3 = "BackgroundColor",
    TextSize = 14,
    TextWrapped = true,
    Visible = false,
    ZIndex = 30,
    Parent = ScreenGui,
})
New("UIPadding", {
    PaddingBottom = UDim.new(0, 2),
    PaddingLeft = UDim.new(0, 4),
    PaddingRight = UDim.new(0, 4),
    PaddingTop = UDim.new(0, 2),
    Parent = TooltipLabel,
})
table.insert(
    Library.Scales,
    New("UIScale", {
        Parent = TooltipLabel,
    })
)
New("UIStroke", {
    Color = "OutlineColor",
    Parent = TooltipLabel,
})
table.insert(
    Library.Corners,
    New("UICorner", {
        CornerRadius = UDim.new(0, Library.CornerRadius / 2),
        Parent = TooltipLabel,
    })
)

local TooltipMeasureId = 0
do
    local Tracked = setmetatable({}, { __mode = "k" })

    local function InDialog(Object)
        local Node = Object
        while Node and Node:IsA("GuiObject") do
            if Node.ZIndex >= 9000 then return true end
            Node = Node.Parent
        end
        return false
    end

    --// One see-through base per window, everything on top stays clear so it all matches
    local function Target(Object, Data)
        local Fx = Library.Fx
        local Theme = Library.Registry[Object]
        local Index = Theme and Theme.BackgroundColor3
        local Eligible = Index == "MainColor" or Index == "BackgroundColor" or typeof(Index) == "function"
        local Active = Fx.Glass or Fx.Background ~= "None"

        if not Active or not Eligible or Data.Original >= 0.999 or InDialog(Object) then
            return Data.Original
        end

        local Base = Fx.Glass and 0.03 + 0.97 * Fx.GlassLevel / 15 or 0
        local Main = Library.FxParts.MainFrame

        if Object == Main then
            return Fx.Background ~= "None" and 1 or Base
        elseif Index == "MainColor" then
            return Fx.Glass and 0.9 or 0.5
        elseif not Object:IsDescendantOf(Main) then
            return Base
        end
        return 1
    end

    local function Apply(Object, Data)
        Data.Applied = Target(Object, Data)
        Object.BackgroundTransparency = Data.Applied
    end

    local function Consider(Object)
        if Tracked[Object] or not Object:IsA("GuiObject") then return end
        if Object.Name:sub(1, 2) == "Fx" or Object:GetAttribute("FxClear") then return end

        local Theme = Library.Registry[Object]
        local Index = Theme and Theme.BackgroundColor3
        if not (Index == "MainColor" or Index == "BackgroundColor" or typeof(Index) == "function") then return end

        local Data = { Original = Object.BackgroundTransparency }
        Tracked[Object] = Data
        Apply(Object, Data)

        local function Recheck()
            task.defer(function()
                if math.abs(Object.BackgroundTransparency - Data.Applied) > 0.001 then
                    Data.Original = Object.BackgroundTransparency
                end
                Apply(Object, Data)
            end)
        end

        Library:GiveSignal(Object:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function()
            if math.abs(Object.BackgroundTransparency - Data.Applied) > 0.001 then
                Recheck()
            end
        end))
        Library:GiveSignal(Object:GetPropertyChangedSignal("BackgroundColor3"):Connect(Recheck))
        Library:GiveSignal(Object.AncestryChanged:Connect(Recheck))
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
            Visible = Library.Fx.Glass,
            ZIndex = 0,
            Parent = MainFrame,
        })
        table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius), Parent = Sheen }))
        New("UIGradient", {
            Rotation = 65,
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.92),
                NumberSequenceKeypoint.new(0.35, 0.99),
                NumberSequenceKeypoint.new(0.55, 0.96),
                NumberSequenceKeypoint.new(1, 0.98),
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
local LastTooltipText = ""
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
            local A, B = Base:Lerp(Fx.BackgroundA, 0.8), Base:Lerp(Fx.BackgroundB, 0.8)
            Layer.BackgroundTransparency = Fx.Glass and Fx.GlassLevel / 15 * 0.85 or 0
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
local LastTooltipMaxWidth = 0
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

do
    Library.NotifySound = "Default"
    Library.NotifySoundCustom = ""

    function Library:PlaySoundId(Id)
        if not Id then return end

        local Sound = Instance.new("Sound")
        Sound.SoundId = Id
        Sound.Volume = Library.Fx.Volume
        Sound.PlayOnRemove = true
        Sound.Parent = cloneref(game:GetService("SoundService"))
        Sound:Destroy()
    end

    function Library:GetChosenSound(Choice)
        if Choice == "None" or Choice == "Default" then return nil end
        if Choice == "Custom" then
            return Library:ResolveAudio(Library.NotifySoundCustom)
        end

        local Preset = Library.TabSounds[Choice]
        return Preset or Library:ResolveAudio(Choice)
    end

    --// "Default" keeps whatever each Notify call asks for, anything else replaces it
    function Library:ResolveNotifySound(SoundId, Volume)
        if Library.NotifySound == "Default" then
            return SoundId, Volume
        end
        return Library:GetChosenSound(Library.NotifySound), Library.Fx.Volume
    end

    local SoundDropdowns, SyncingSound = {}, false

    function Library:GetNotificationSounds()
        local List = { "Default", "None", "Click", "Switch", "Ping", "Custom" }
        for _, Path in Library:ListAudio() do
            table.insert(List, Path)
        end
        return List
    end

    --// Changes the sound of every notification and keeps all dropdowns on the same value
    function Library:SetNotificationSound(Value, Preview)
        if SyncingSound then return end
        Value = Value or "Default"
        Library.NotifySound = Value

        SyncingSound = true
        for _, Dropdown in SoundDropdowns do
            if Dropdown.Value ~= Value then
                if not table.find(Dropdown.Values, Value) then Dropdown:SetValues(Library:GetNotificationSounds()) end
                Dropdown:SetValue(Value)
            end
        end
        SyncingSound = false

        if Preview then
            task.spawn(function()
                Library:PlaySoundId(Library:GetChosenSound(Value))
            end)
        end
    end

    --// Idx only needs to be set when the dropdown is added more than once
    function Library:AddNotificationSoundDropdown(Groupbox, Idx, Text)
        local function FileName(Value)
            return (tostring(Value):match("([^/\\]+)$"))
        end

        local Dropdown = Groupbox:AddDropdown(Idx or "NotifySound", {
            Text = Text or "Notification sound",
            Values = Library:GetNotificationSounds(),
            Default = Library.NotifySound,
            FormatDisplayValue = FileName,
            FormatListValue = FileName,
            Callback = function(Value)
                --// Loading a config changes the value too, only a real change is worth a preview
                if Value ~= Library.NotifySound then Library:SetNotificationSound(Value, true) end
            end,
        })
        table.insert(SoundDropdowns, Dropdown)
        return Dropdown
    end

    function Library:AddNotificationSoundControl(Groupbox)
        Groupbox:AddDivider()
        Library:AddNotificationSoundDropdown(Groupbox)
        Groupbox:AddInput("NotifySoundCustom", {
            Text = "Custom sound (link, file or id)",
            Finished = true,
            ClearTextOnFocus = false,
            Callback = function(Value)
                if Value == Library.NotifySoundCustom then return end
                Library.NotifySoundCustom = Value
                if Library.NotifySound == "Custom" then Library:SetNotificationSound("Custom", true) end
            end,
        })
        Groupbox:AddButton("Refresh sounds", function()
            for _, Dropdown in SoundDropdowns do
                Dropdown:SetValues(Library:GetNotificationSounds())
            end
        end)
    end
end

local function UpdateTooltipSize(Force: boolean?)
    if Library.Unloaded or not TooltipLabel.Visible then
        return
    end

    local MaxWidth = math.max(
        40,
        (workspace.CurrentCamera.ViewportSize.X - TooltipLabel.AbsolutePosition.X - 8) / Library.DPIScale
    )

    if
        not Force
        and TooltipLabel.Text == LastTooltipText
        and math.abs(MaxWidth - LastTooltipMaxWidth) < 1
        and TooltipLabel.Size.X.Offset > 0
    then
        return
    end

    TooltipMeasureId += 1
    local MeasureId = TooltipMeasureId
    local Text = TooltipLabel.Text

    local X, Y = Library:GetTextBounds(Text, TooltipLabel.FontFace, TooltipLabel.TextSize, MaxWidth)
    if MeasureId ~= TooltipMeasureId or TooltipLabel.Text ~= Text then
        return
    end

    LastTooltipText = Text
    LastTooltipMaxWidth = MaxWidth
    TooltipLabel.Size = UDim2.fromOffset(X + 8, Y + 4)
end

TooltipLabel:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
    UpdateTooltipSize(false)
end)

local CurrentHoverInstance
do
    local function IsPress(Input)
        return Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch
    end

    local function IsMove(Input)
        return Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch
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
            if Child:IsA("Frame") and Child:FindFirstChildOfClass("UIPadding") then
                return Child
            end
        end
        return nil
    end

    local function NameOf(Button)
        local Label = LabelOf(Button)
        return Label and Label.Text or Button.Name
    end

    --// Highlight that stretches from the old tab to the new one
    local function SetupIndicator(Tabs, Clip)
        local Pill = New("Frame", { Name = "FxPill", BackgroundTransparency = 1, Visible = false, Parent = Clip })
        local Layers = {}

        for Index = 1, 6 do
            Layers[Index] = New("Frame", {
                Name = "FxSelect",
                BackgroundColor3 = function()
                    return Library.Scheme.MainColor:Lerp(Library.Scheme.AccentColor, 0.35)
                end,
                Position = UDim2.fromOffset((Index - 1) * 3, (Index - 1) * 2),
                Size = UDim2.new(1, -(Index - 1) * 6, 1, -(Index - 1) * 4),
                Parent = Pill,
            })
            New("UICorner", { CornerRadius = UDim.new(0, 12 - Index), Parent = Layers[Index] })
        end

        local Bar = New("Frame", { Name = "FxAccent", BackgroundColor3 = "AccentColor", Parent = Pill })
        New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Bar })

        local Left, Top, Right, Bottom, LastParent

        local function Ease(From, To, Speed, Delta)
            return From + (To - From) * (1 - math.exp(-Speed * Delta))
        end

        Library:GiveSignal(RunService.RenderStepped:Connect(function(Delta)
            local Button = Library.ActiveTab and Library.ActiveTab.Button
            if not Button or Button.Parent ~= Tabs or not Button.Visible then
                Pill.Visible = false
                return
            end

            local Scale = Library.DPIScale
            local Start = (Button.AbsolutePosition - Clip.AbsolutePosition) / Scale
            local Offset = Library.FxTabOffsets[Button] or 0
            local Across = Tabs:FindFirstChildOfClass("UIListLayout").FillDirection == Enum.FillDirection.Horizontal
            Start += Across and Vector2.new(Offset, 0) or Vector2.new(0, Offset)
            local Finish = Start + Button.AbsoluteSize / Scale

            if not Left or LastParent ~= Clip.Parent or not Library.Fx.TabAnimation or not Pill.Visible or Offset ~= 0 then
                Left, Top, Right, Bottom, LastParent = Start.X, Start.Y, Finish.X, Finish.Y, Clip.Parent
            else
                --// The leading edge moves faster than the trailing one
                local Forward, Down = Start.X > Left, Start.Y > Top
                Left = Ease(Left, Start.X, Forward and 9 or 17, Delta)
                Right = Ease(Right, Finish.X, Forward and 17 or 9, Delta)
                Top = Ease(Top, Start.Y, Down and 9 or 17, Delta)
                Bottom = Ease(Bottom, Finish.Y, Down and 17 or 9, Delta)
            end

            Pill.Visible = true
            Pill.Position = UDim2.fromOffset(Left, Top)
            Pill.Size = UDim2.fromOffset(Right - Left, Bottom - Top)

            local Moving = math.min((math.abs(Start.X - Left) + math.abs(Start.Y - Top)) / 120, 1)
            for _, Layer in Layers do
                Layer.BackgroundTransparency = 0.82 - Moving * 0.08
            end

            if Tabs:FindFirstChildOfClass("UIListLayout").FillDirection == Enum.FillDirection.Horizontal then
                Bar.AnchorPoint, Bar.Position = Vector2.new(0.5, 1), UDim2.fromScale(0.5, 1)
                Bar.Size = UDim2.new(0.6 + Moving * 0.3, 0, 0, 2)
            else
                Bar.AnchorPoint, Bar.Position = Vector2.new(0, 0.5), UDim2.fromScale(0, 0.5)
                Bar.Size = UDim2.new(0, 3, 0.55 + Moving * 0.3, 0)
            end
        end))
    end

    function Library:SetupExtras(Parts)
        Library.FxParts = Parts
        Library.FxTabOffsets = setmetatable({}, { __mode = "k" })

        local Window, MainFrame, Tabs, Container = Parts.Window, Parts.MainFrame, Parts.Tabs, Parts.Container
        local Layout = Tabs:FindFirstChildOfClass("UIListLayout")
        local Http = Library.FxServices.Http
        local OrderFile = "Obsidian/taborder_" .. tostring(game.PlaceId) .. ".json"
        local Saved = {}
        local Horizontal = false

        if isfile and readfile and isfile(OrderFile) then
            local Success, Data = pcall(function()
                return Http:JSONDecode(readfile(OrderFile))
            end)
            if Success and typeof(Data) == "table" then Saved = Data end
        end

        Tabs:SetAttribute("FxClear", true)
        Tabs.BackgroundTransparency = 1

        local Float = New("Frame", {
            BackgroundColor3 = "BackgroundColor",
            Size = UDim2.fromOffset(170, 300),
            Visible = false,
            Parent = Library.Floats,
        })
        table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius), Parent = Float }))
        table.insert(Library.Scales, New("UIScale", { Scale = Library.DPIScale, Parent = Float }))
        Library:AddOutline(Float)

        local Clip = New("Frame", { Name = "FxClip", BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 0, Parent = MainFrame })
        local BarLine = New("Frame", { Name = "FxBarLine", BackgroundColor3 = "OutlineColor", Visible = false, ZIndex = 5, Parent = MainFrame })

        local Handle = New("TextButton", { BackgroundColor3 = "MainColor", Text = "", ZIndex = 5, Parent = MainFrame })
        local HandleCorner = Instance.new("UICorner")
        HandleCorner.CornerRadius = UDim.new(0, 0)
        HandleCorner.Parent = Handle
        local Arrow = Library:CreateIcon(Library:GetIcon("chevron-up"), {
            AnchorPoint = Vector2.new(0.5, 0.5),
            ImageColor3 = "FontColor",
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(16, 16),
            ZIndex = 6,
            Parent = Handle,
        })

        local Grip = New("TextButton", {
            AnchorPoint = Vector2.new(1, 1),
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -2, 1, -2),
            Size = UDim2.fromOffset(14, 14),
            Text = "",
            ZIndex = 20,
            Parent = Float,
        })
        Library:CreateIcon(Library:GetIcon("move-diagonal-2"), {
            ImageColor3 = "FontColor",
            ImageTransparency = 0.4,
            Size = UDim2.fromScale(1, 1),
            ZIndex = 21,
            Parent = Grip,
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

        --// Text size, side padding and label offset, tried from roomy to tight until every tab fits
        local TabFits = {
            { Text = 16, Pad = 12, Gap = 30 },
            { Text = 15, Pad = 9, Gap = 29 },
            { Text = 14, Pad = 7, Gap = 28 },
            { Text = 13, Pad = 5, Gap = 27 },
            { Text = 12, Pad = 4, Gap = 26 },
        }
        local TextCache, QueueArrange = {}, nil
        local function TextWidth(Label, Size)
            local Font = Label.FontFace
            local Key = Label.Text .. "|" .. Size .. "|" .. tostring(Font)
            if not TextCache[Key] then
                TextCache[Key] = math.ceil(#Label.Text * Size * 0.62)
                --// The exact width arrives asynchronously, then the bar is laid out again
                task.spawn(function()
                    local Success, Width = pcall(Library.GetTextBounds, Library, Label.Text, Font, Size)
                    if Success and Width ~= TextCache[Key] then
                        TextCache[Key] = Width
                        QueueArrange()
                    end
                end)
            end
            return TextCache[Key]
        end
        local function FitTabs(List, Available)
            local Widths, Fit, Total = {}, nil, 0
            for _, Try in TabFits do
                Fit, Total = Try, 0
                for Index, Button in List do
                    local Label = LabelOf(Button)
                    Widths[Index] = Try.Pad * 2 + Try.Gap + (Label and TextWidth(Label, Try.Text) or 0) + 2
                    Total += Widths[Index]
                end
                if Total <= Available then break end
            end
            if #List == 0 then return Widths, Fit end

            if Total <= Available then
                local Extra = (Available - Total) // #List
                for Index in Widths do Widths[Index] += Extra end
            else
                --// Still too long: only the longest names give up room, down to an icon each
                local Low, High = 30, Available
                for _ = 1, 16 do
                    local Cap, Sum = (Low + High) / 2, 0
                    for _, Width in Widths do Sum += math.min(Width, Cap) end
                    if Sum > Available then High = Cap else Low = Cap end
                end
                for Index, Width in Widths do Widths[Index] = math.floor(math.min(Width, Low)) end
            end
            return Widths, Fit
        end

        --// While tabs are dragged their content is offset from the slot the layout gives them
        local Slots, Offsets = {}, Library.FxTabOffsets
        local function PlaceTab(Button)
            local Holder = HolderOf(Button)
            if not Holder then return end
            local Offset = math.round(Offsets[Button] or 0)
            if Layout.FillDirection == Enum.FillDirection.Horizontal then
                Holder.AnchorPoint, Holder.Position = Vector2.new(0.5, 0.5), UDim2.new(0.5, Offset, 0.5, 0)
            else
                Holder.AnchorPoint, Holder.Position = Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0.5, Offset)
            end
        end

        local function Arrange()
            local Mode = Library.Fx.TabMode
            local Top, Floating = Mode == "Top", Mode == "Floating"
            local Row = Top or (Floating and Horizontal)
            local Width = Window:GetSidebarWidth()
            local Host = Floating and Float or MainFrame

            Float.Visible = Floating and MainFrame.Visible
            Handle.Parent, Tabs.Parent, Clip.Parent = Host, Host, Host
            HandleCorner.CornerRadius = UDim.new(0, Floating and Library.CornerRadius or 0)
            Parts.DividerLine.Visible = Mode == "Left"

            Layout.FillDirection = Row and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical
            Layout.VerticalAlignment = Row and Enum.VerticalAlignment.Center or Enum.VerticalAlignment.Top
            Layout.Padding = UDim.new(0, 0)
            Tabs.ScrollingDirection = Row and Enum.ScrollingDirection.X or Enum.ScrollingDirection.Y
            Tabs.AutomaticCanvasSize = Row and Enum.AutomaticSize.X or Enum.AutomaticSize.Y
            Tabs.CanvasSize = UDim2.fromOffset(0, 0)

            if Top then
                Handle.Position, Handle.Size = UDim2.fromOffset(0, 49), UDim2.fromOffset(30, 44)
                Tabs.Position, Tabs.Size = UDim2.fromOffset(30, 49), UDim2.new(1, -30, 0, 44)
                Container.Position, Container.Size = UDim2.new(1, 0, 0, 94), UDim2.new(1, 0, 1, -115)
            elseif Floating then
                Handle.Position = UDim2.fromOffset(0, 0)
                Handle.Size = Row and UDim2.new(0, 30, 1, 0) or UDim2.new(1, 0, 0, 18)
                Tabs.Position = Row and UDim2.fromOffset(30, 0) or UDim2.fromOffset(0, 18)
                Tabs.Size = Row and UDim2.new(1, -46, 1, 0) or UDim2.new(1, 0, 1, -34)
                Container.Position, Container.Size = UDim2.new(1, 0, 0, 49), UDim2.new(1, 0, 1, -70)
            else
                Handle.Position, Handle.Size = UDim2.fromOffset(0, 49), UDim2.fromOffset(Width, 18)
                Tabs.Position, Tabs.Size = UDim2.fromOffset(0, 67), UDim2.new(0, Width, 1, -88)
                Container.Position, Container.Size = UDim2.new(1, 0, 0, 49), UDim2.new(1, -Width - 1, 1, -70)
            end

            Clip.Position, Clip.Size = Tabs.Position, Tabs.Size
            Arrow.Rotation = Top and 180 or 0
            BarLine.Visible = Top
            BarLine.Position, BarLine.Size = UDim2.fromOffset(0, 93), UDim2.new(1, 0, 0, 1)

            local List = {}
            for _, Button in Buttons() do
                if Button.Visible then table.insert(List, Button) end
            end
            local Compact = Window:IsSidebarCompacted()
            local Available = Floating and Float.Size.X.Offset - 46 or MainFrame.AbsoluteSize.X / Library.DPIScale - 30
            local Height = Floating and Float.Size.Y.Offset or 44
            local Widths, Fit = {}, TabFits[1]
            local Total = 0
            if Row then
                if Compact then
                    for Index in List do Widths[Index] = 52 end
                    Total = 52 * #List
                else
                    Widths, Fit = FitTabs(List, math.floor(Available))
                    for _, Width in Widths do Total += Width end
                end
            end
            Layout.HorizontalAlignment = (Row and Total <= Available) and Enum.HorizontalAlignment.Center or Enum.HorizontalAlignment.Left
            if Row and Total <= Available then Tabs.CanvasPosition = Vector2.zero end

            table.clear(Slots)
            for Index, Button in List do
                local Width = Widths[Index] or 0
                Button.Size = Row and UDim2.fromOffset(Width, Height) or UDim2.new(1, 0, 0, 40)
                Slots[Button] = Row and Width or 40

                local Label, Holder = LabelOf(Button), HolderOf(Button)
                if Label and Holder then
                    local Small = Row and not Compact
                    local Padding = Holder:FindFirstChildOfClass("UIPadding")
                    local Pad = if Compact then 6 elseif Small then Fit.Pad else 12
                    local Text = Small and TextWidth(Label, Fit.Text) or 0
                    local Room = Small and Width - Fit.Pad * 2 - Fit.Gap or 0
                    local ShowText = not Compact and (not Small or Room >= math.min(Text, 20))

                    Label.Visible = ShowText
                    Label.TextSize = Small and Fit.Text or 16
                    Label.TextTruncate = (Small and Room < Text) and Enum.TextTruncate.AtEnd or Enum.TextTruncate.None
                    Label.Position = UDim2.fromOffset(Small and Fit.Gap or 30, 0)
                    Label.Size = UDim2.new(1, Small and -Fit.Gap or -30, 1, 0)
                    Padding.PaddingLeft, Padding.PaddingRight = UDim.new(0, Pad), UDim.new(0, Pad)

                    local Inner = if Compact then Width elseif not ShowText then 22 + Pad * 2 else math.min(Width, Text + Fit.Gap + Pad * 2 + 8)
                    Holder.AnchorPoint = Vector2.new(0.5, 0.5)
                    Holder.Size = Row and UDim2.new(0, Inner, 0, math.min(Height, 44)) or UDim2.fromScale(1, 1)
                    PlaceTab(Button)
                end
            end
        end
        local ArrangeQueued = false
        QueueArrange = function()
            if ArrangeQueued then return end
            ArrangeQueued = true
            task.defer(function()
                ArrangeQueued = false
                if not Library.Unloaded then Arrange() end
            end)
        end

        --// A detached bar keeps the size and direction it had while docked
        local function TakeShape()
            local Scale = Library.DPIScale
            local Start = Handle.AbsolutePosition - Library.Floats.AbsolutePosition
            Horizontal = Library.Fx.TabMode == "Top"

            if Horizontal then
                Float.Size = UDim2.fromOffset(Tabs.AbsoluteSize.X / Scale + 30, 44)
            else
                Float.Size = UDim2.fromOffset(Window:GetSidebarWidth(), Tabs.AbsoluteSize.Y / Scale + 18)
            end
            Float.Position = UDim2.fromOffset(Start.X, Start.Y)
        end

        function Library:SetTabMode(Mode)
            if Mode == "Floating" and Library.Fx.TabMode ~= "Floating" then
                TakeShape()
            end
            Library.Fx.TabMode = Mode
            Arrange()
            if Library.SyncFxControls then Library:SyncFxControls("TabMode") end
        end

        local OldGetWidth = Window.GetSidebarWidth
        local StoredWidth = OldGetWidth(Window)
        local Resizing = false
        function Window:GetSidebarWidth()
            return Resizing and OldGetWidth(self) or StoredWidth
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
                Drag = { Start = Input.Position, Moved = false, Handle = true }
                Library.CantDragForced = true
            end
        end))
        Library:GiveSignal(Grip.InputBegan:Connect(function(Input)
            if IsPress(Input) then
                Drag = { Start = Input.Position, Size = Float.Size, Resize = true }
                Library.CantDragForced = true
            end
        end))

        --// Start of every tab along the bar, in layout order
        local function SlotStarts(List)
            local Starts, Total = {}, 0
            for _, Button in List do
                Starts[Button] = Total
                Total += Slots[Button] or 0
            end
            return Starts, Total
        end
        local function Along(Point)
            local Row = Layout.FillDirection == Enum.FillDirection.Horizontal
            return (Row and Point.X + Tabs.CanvasPosition.X or not Row and Point.Y + Tabs.CanvasPosition.Y) / Library.DPIScale
        end
        local function DragTab(Current)
            local Button = Current.Button
            local List = Buttons()
            local Starts, Total = SlotStarts(List)
            if not Current.Slot then
                Current.Slot, Current.Grab = Starts[Button], Along(Current.Start)
                Button.ZIndex += 5
            end

            local Size = Slots[Button] or 0
            local Want = math.clamp(Current.Slot + Along(Current.Point) - Current.Grab, 0, math.max(0, Total - Size))

            --// Swap once the dragged tab is closer to another slot than to its own
            local Others = table.clone(List)
            table.remove(Others, table.find(Others, Button))
            local Best, BestGap, Start = 1, math.huge, 0
            for Index = 1, #Others + 1 do
                local Gap = math.abs(Start - Want)
                if Gap < BestGap then Best, BestGap = Index, Gap end
                if Others[Index] then Start += Slots[Others[Index]] or 0 end
            end
            if List[Best] ~= Button then
                table.insert(Others, Best, Button)
                local NewStarts = SlotStarts(Others)
                for Order, Item in Others do
                    Offsets[Item] = (Offsets[Item] or 0) + Starts[Item] - NewStarts[Item]
                    Item.LayoutOrder = Order
                    Saved[NameOf(Item)] = Order
                end
                Starts = NewStarts
            end
            return Want - Starts[Button]
        end
        Library:GiveSignal(RunService.RenderStepped:Connect(function(Delta)
            local Held, Goal
            if Drag and Drag.Button and Drag.Moved then
                Held, Goal = Drag.Button, DragTab(Drag)
                Offsets[Held] = Offsets[Held] or 0
            end
            for Button, Offset in Offsets do
                local To = Button == Held and Goal or 0
                Offset = To + (Offset - To) * math.exp(-(Button == Held and 38 or 14) * Delta)
                if Button ~= Held and math.abs(Offset) < 0.5 then Offset = nil end
                Offsets[Button] = Offset
                PlaceTab(Button)
            end
        end))

        local function Wire(Button)
            if not Button:IsA("TextButton") then return end

            task.defer(function()
                local Order = Saved[NameOf(Button)]
                if Order then Button.LayoutOrder = Order end
                Arrange()
            end)

            local Holder = HolderOf(Button)
            if Holder then Holder.ZIndex = Button.ZIndex + 1 end

            --// The library tweens a solid fill in, the moving highlight replaces it
            Button.BackgroundTransparency = 1
            Library:GiveSignal(Button:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function()
                if Button.BackgroundTransparency < 1 then Button.BackgroundTransparency = 1 end
            end))

            Library:GiveSignal(Button:GetPropertyChangedSignal("Visible"):Connect(QueueArrange))
            local Label = LabelOf(Button)
            if Label then
                Library:GiveSignal(Label:GetPropertyChangedSignal("Text"):Connect(QueueArrange))
                Library:GiveSignal(Label:GetPropertyChangedSignal("FontFace"):Connect(QueueArrange))
            end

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
            if Drag.Resize then
                local Scale = Library.DPIScale
                Float.Size = UDim2.fromOffset(
                    math.max(Horizontal and 200 or 70, Drag.Size.X.Offset + Delta.X / Scale),
                    math.max(Horizontal and 40 or 100, Drag.Size.Y.Offset + Delta.Y / Scale)
                )
                Arrange()
                return
            end

            if not Drag.Moved and Delta.Magnitude < 8 then return end
            Drag.Moved = true

            if Drag.Button then
                Tabs.ScrollingEnabled = false
                Drag.Point = Input.Position
                return
            end

            if Library.Fx.TabMode ~= "Floating" then
                Library:SetTabMode("Floating")
            end
            if not Drag.Origin then
                Drag.Origin = Float.Position
            end
            Float.Position = UDim2.fromOffset(Drag.Origin.X.Offset + Delta.X, Drag.Origin.Y.Offset + Delta.Y)
        end))

        Library:GiveSignal(UserInputService.InputEnded:Connect(function(Input)
            if not Drag or not IsPress(Input) then return end

            local Current = Drag
            Drag = nil
            Tabs.ScrollingEnabled = true

            if Current.Button then
                if Current.Slot then Current.Button.ZIndex -= 5 end
                if Current.Moved and writefile then
                    if makefolder and isfolder and not isfolder("Obsidian") then makefolder("Obsidian") end
                    pcall(writefile, OrderFile, Http:JSONEncode(Saved))
                end
                return
            end

            Library.CantDragForced = false
            if Current.Resize then return end

            local Mode = Library.Fx.TabMode
            if not Current.Moved then
                if Mode == "Floating" then
                    Library:SetTabMode(Horizontal and "Top" or "Left")
                else
                    Library:SetTabMode(Mode == "Left" and "Top" or "Left")
                end
                return
            end

            --// Drop it back on its old spot to dock it again
            local Offset = Vector2.new(Input.Position.X, Input.Position.Y) - MainFrame.AbsolutePosition
            local Inside = Offset.X >= -20 and Offset.X <= MainFrame.AbsoluteSize.X
            if Horizontal and Inside and Offset.Y >= 30 and Offset.Y <= 110 * Library.DPIScale then
                Library:SetTabMode("Top")
            elseif not Horizontal and Offset.X >= -20 and Offset.X <= 60 and Offset.Y >= 0 and Offset.Y <= MainFrame.AbsoluteSize.Y then
                Library:SetTabMode("Left")
            end
        end))

        Library:GiveSignal(MainFrame:GetPropertyChangedSignal("Visible"):Connect(Arrange))
        Library:GiveSignal(MainFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(Arrange))
        Library:GiveSignal(Tabs.ChildAdded:Connect(Wire))
        for _, Child in Tabs:GetChildren() do
            Wire(Child)
        end

        Library:SetupGlass(MainFrame)
        Library:SetupBackground(MainFrame)
        SetupIndicator(Tabs, Clip)
        Library:SetupOutlineAnimation(MainFrame)
        Arrange()
        Library:SetupGradients()
        Library:RefreshGradients()
    end
end
function Library:AddTooltip(InfoStr: string, DisabledInfoStr: string, HoverInstance: GuiObject)
    local TooltipTable = {
        Disabled = false,
        Hovering = false,
        Signals = {},
    }

    local function DoHover()
        if
            CurrentHoverInstance == HoverInstance
            or Library.ActiveDialog
            or (CurrentMenu and not HoverInstance:IsDescendantOf(CurrentMenu.Menu) and Library:MouseIsOverFrame(CurrentMenu.Menu, Mouse))
            or (TooltipTable.Disabled and typeof(DisabledInfoStr) ~= "string")
            or (not TooltipTable.Disabled and typeof(InfoStr) ~= "string")
        then
            return
        end
        CurrentHoverInstance = HoverInstance

        local HolderGui = HoverInstance:FindFirstAncestorOfClass("ScreenGui")
        if HolderGui and HolderGui ~= ScreenGui and Library.ActiveLoading and HolderGui == Library.ActiveLoading.ScreenGui then
            TooltipLabel.Parent = HolderGui
        else
            TooltipLabel.Parent = ScreenGui
        end

        TooltipLabel.Text = TooltipTable.Disabled and DisabledInfoStr or InfoStr
        TooltipLabel.Position = UDim2.fromOffset(
            Mouse.X + (Library.ShowCustomCursor and 8 or 14),
            Mouse.Y + (Library.ShowCustomCursor and 8 or 12)
        )
        TooltipLabel.Visible = true
        UpdateTooltipSize(true)

        while
            (Library.Toggled or Library.ActiveLoading)
            and not Library.ActiveDialog
            and Library:MouseIsOverFrame(HoverInstance, Mouse)
            and not (CurrentMenu and not HoverInstance:IsDescendantOf(CurrentMenu.Menu) and Library:MouseIsOverFrame(CurrentMenu.Menu, Mouse))
        do
            TooltipLabel.Position = UDim2.fromOffset(
                Mouse.X + (Library.ShowCustomCursor and 8 or 14),
                Mouse.Y + (Library.ShowCustomCursor and 8 or 12)
            )

            RunService.RenderStepped:Wait()
        end

        TooltipLabel.Visible = false
        CurrentHoverInstance = nil
    end

    local function GiveSignal(Connection: RBXScriptConnection | RBXScriptSignal)
        local ConnectionType = typeof(Connection)
        if Connection and (ConnectionType == "RBXScriptConnection" or ConnectionType == "RBXScriptSignal") then
            table.insert(TooltipTable.Signals, Connection)
        end

        return Connection
    end

    GiveSignal(HoverInstance.MouseEnter:Connect(DoHover))
    GiveSignal(HoverInstance.MouseMoved:Connect(DoHover))
    GiveSignal(HoverInstance.MouseLeave:Connect(function()
        if CurrentHoverInstance ~= HoverInstance then
            return
        end

        TooltipLabel.Visible = false
        CurrentHoverInstance = nil
    end))

    function TooltipTable:Destroy()
        for Index = #TooltipTable.Signals, 1, -1 do
            local Connection = table.remove(TooltipTable.Signals, Index)
            if Connection and Connection.Connected then
                Connection:Disconnect()
            end
        end

        if CurrentHoverInstance == HoverInstance then
            if TooltipLabel then
                TooltipLabel.Visible = false
            end

            CurrentHoverInstance = nil
        end
    end

    table.insert(Tooltips, TooltipLabel)
    return TooltipTable
end

function Library:OnUnload(Callback)
    table.insert(Library.UnloadSignals, Callback)
end

local BaseAddons, BaseGroupbox = {}, {}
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
        if Key:sub(1, 8) == "Gradient" or Key:match("^Text[AB]$") or Key:match("^Outline[AB]$") then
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
        Color("TextA", "Text color 1")
        Color("TextB", "Text color 2")
        Color("OutlineA", "Outline color 1")
        Color("OutlineB", "Outline color 2")
        Color("BackgroundA", "Background color 1")
        Color("BackgroundB", "Background color 2")
        Add("AddToggle", "TabAnimation", { Text = "Tab switch animation" })
        Groupbox:AddDivider()
        Add("AddDropdown", "Outline", { Text = "Animated outline", Values = { "None", "Zap", "Sweep" } })
        Color("OutlineColor", "Animation color")
        Add("AddSlider", "OutlineSpeed", { Text = "Speed", Min = 50, Max = 800, Rounding = 0 })
        Add("AddSlider", "OutlineLength", { Text = "Zap length", Min = 30, Max = 300, Rounding = 0 })
        Groupbox:AddDivider()
        Library:AddAudioControls(Groupbox, Prefix)

        -- Seasonal window decorations
        if Library.Seasonal then
            Groupbox:AddDivider()
            Groupbox:AddDropdown(Prefix .. "SeasonPick", {
                Text = "Seasonal event",
                Values = { "Christmas", "Halloween", "Thanksgiving", "New Year" },
                Default = Library.Seasonal.Pick,
                Callback = function(Value)
                    Library.Seasonal.Pick = Value
                    if Library.RefreshSeasonal then Library:RefreshSeasonal() end
                end,
            })
            Groupbox:AddToggle(Prefix .. "SeasonOn", {
                Text = "Seasonal ui change",
                Default = Library.Seasonal.Enabled,
                Callback = function(Value)
                    Library.Seasonal.Enabled = Value
                    if Library.RefreshSeasonal then Library:RefreshSeasonal() end
                end,
            })
            Groupbox:AddToggle(Prefix .. "SeasonKeep", {
                Text = "Keep seasonal ui",
                Default = Library.Seasonal.Keep,
                Callback = function(Value)
                    Library.Seasonal.Keep = Value
                    if Library.RefreshSeasonal then Library:RefreshSeasonal() end
                end,
            })
        end

        -- Mascot controls
        local Api = Library.MascotApi
        if Api then
            Groupbox:AddDivider()
            local UserId, ListId = Prefix .. "MascotUser", Prefix .. "MascotList"
            Groupbox:AddToggle(Prefix .. "MascotMulti", {
                Text = "More than one pet",
                Default = false,
                Callback = function(Value) Api.SetMulti(Value) end,
            })
            Groupbox:AddInput(UserId, {
                Text = "Mascot username",
                Placeholder = "Roblox username, press enter",
                Finished = true,
                ClearTextOnFocus = false,
                Callback = function(Value)
                    -- When adding several the box is emptied for the next name
                    if Api.SetUser(Value) then Library.Options[UserId]:SetValue("") end
                end,
            })
            local PetList = Groupbox:AddDropdown(ListId, {
                Text = "Your mascots (up to " .. Api.Max .. ")",
                Values = Api.Names(),
                AllowNull = true,
            })
            Groupbox:AddButton({
                Text = "Remove",
                Func = function()
                    if not PetList.Value then
                        Library:Notify({ Title = "Mascot", Description = "Pick a mascot in the list first", Time = 3 })
                    else
                        Api.Remove(PetList.Value)
                    end
                end,
            })
            Api.OnChange(function()
                local Names = Api.Names()
                PetList:SetValues(Names)
                if PetList.Value and not table.find(Names, PetList.Value) then PetList:SetValue(nil) end
            end)
            Groupbox:AddSlider(Prefix .. "MascotVolume", {
                Text = "Mascot volume",
                Min = 1, Max = 5, Rounding = 0,
                Default = Library.MascotVolume,
                Callback = function(Value) Library.MascotVolume = Value end,
            })
            Groupbox:AddSlider(Prefix .. "MascotTalkVolume", {
                Text = "Conversation volume",
                Min = 1, Max = 5, Rounding = 0,
                Default = Library.MascotTalkVolume,
                Callback = function(Value) Library.MascotTalkVolume = Value end,
            })
            Groupbox:AddDivider()
            local Kinds = { "Random" }
            for _, Name in ipairs(Api.BallNames) do table.insert(Kinds, Name) end
            local BallPick = "Random"
            Groupbox:AddDropdown(Prefix .. "MascotBall", {
                Text = "Ball",
                Values = Kinds,
                Default = "Random",
                Callback = function(Value) BallPick = Value end,
            })
            Groupbox:AddButton({ Text = "Spawn ball", Func = function() Api.SpawnBall(BallPick) end })
            Groupbox:AddButton({ Text = "Remove ball", Func = function() Api.RemoveBall() end })
            Groupbox:AddDivider()
            Groupbox:AddButton({ Text = "Spawn banana", Func = function() Api.SpawnBanana() end })
                :AddButton({ Text = "Clear bananas", Func = function() Api.ClearBananas() end })
            Groupbox:AddToggle(Prefix .. "BananaKeyOn", {
                Text = "Use banana keybind",
                Default = false,
            })
            Groupbox:AddLabel("Spawn banana key"):AddKeyPicker(Prefix .. "BananaKey", {
                Text = "Spawn banana",
                Default = "None",
                Mode = "Press",
                NoUI = true,
                Callback = function()
                    if Library.Toggles[Prefix .. "BananaKeyOn"].Value then Api.SpawnBanana() end
                end,
            })
            Groupbox:AddDivider()
            Groupbox:AddToggle(Prefix .. "MascotGrab", {
                Text = "Mascot can grab cursor",
                Default = Library.MascotInteract == true,
                Callback = function(Value) Library.MascotInteract = Value end,
            })
        end
    end
end
do
    local Funcs = {}

    function Funcs:AddKeyPicker(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.KeyPicker)

        local ParentObj = self
        local ToggleLabel = ParentObj.TextLabel

        if ParentObj.Type == "Button" or ParentObj.Type == "SubButton" then
            assert(Info.Mode == "Press", "KeyPicker on Buttons can only be applied with the 'Press' mode.")

            ToggleLabel = ParentObj.Base
        end

        local KeyPicker = {
            Connections = {},

            Text = Info.Text,
            Value = Info.Default, -- Key
            Modifiers = Info.DefaultModifiers, -- Modifiers
            DisplayValue = Info.Default, -- Picker Text

            Blacklisted = Info.Blacklisted,
            BlacklistedModifiers = Info.BlacklistedModifiers,
            Whitelisted = Info.Whitelisted,
            WhitelistedModifiers = Info.WhitelistedModifiers,

            Toggled = false,
            Mode = Info.Mode,
            SyncToggleState = Info.SyncToggleState,

            NoUI = Info.NoUI == true,
            MenuVisible = Info.NoUI ~= true,

            Callback = Info.Callback,
            ChangedCallback = Info.ChangedCallback,
            Changed = Info.Changed,
            Clicked = Info.Clicked,

            Type = "KeyPicker",
            Idx = Idx,
        }

        if KeyPicker.Mode == "Press" then
            assert(ParentObj.Type == "Label" or ParentObj.Type == "Button" or ParentObj.Type == "SubButton", "KeyPicker with the mode 'Press' can be only applied on Labels and Buttons.")

            KeyPicker.SyncToggleState = false
            Info.Modes = { "Press" }
            Info.Mode = "Press"
        end

        if KeyPicker.SyncToggleState then
            Info.Modes = { "Toggle", "Hold" }

            if not table.find(Info.Modes, Info.Mode) then
                Info.Mode = "Toggle"
            end
        end

        local Picking = false
        local IsForButton = ParentObj.Type == "Button" or ParentObj.Type == "SubButton"

        -- Special Keys
        local SpecialKeys = {
            ["MB1"] = Enum.UserInputType.MouseButton1,
            ["MB2"] = Enum.UserInputType.MouseButton2,
            ["MB3"] = Enum.UserInputType.MouseButton3,
        }

        local SpecialKeysInput = {
            [Enum.UserInputType.MouseButton1] = "MB1",
            [Enum.UserInputType.MouseButton2] = "MB2",
            [Enum.UserInputType.MouseButton3] = "MB3",
        }

        -- Modifiers
        local Modifiers = {
            ["LAlt"] = Enum.KeyCode.LeftAlt,
            ["RAlt"] = Enum.KeyCode.RightAlt,

            ["LCtrl"] = Enum.KeyCode.LeftControl,
            ["RCtrl"] = Enum.KeyCode.RightControl,

            ["LShift"] = Enum.KeyCode.LeftShift,
            ["RShift"] = Enum.KeyCode.RightShift,

            ["Tab"] = Enum.KeyCode.Tab,
            ["CapsLock"] = Enum.KeyCode.CapsLock,
        }

        local ModifiersInput = {
            [Enum.KeyCode.LeftAlt] = "LAlt",
            [Enum.KeyCode.RightAlt] = "RAlt",

            [Enum.KeyCode.LeftControl] = "LCtrl",
            [Enum.KeyCode.RightControl] = "RCtrl",

            [Enum.KeyCode.LeftShift] = "LShift",
            [Enum.KeyCode.RightShift] = "RShift",

            [Enum.KeyCode.Tab] = "Tab",
            [Enum.KeyCode.CapsLock] = "CapsLock",
        }

        local IsModifierInput = function(Input)
            return Input.UserInputType == Enum.UserInputType.Keyboard and ModifiersInput[Input.KeyCode] ~= nil
        end

        local GetActiveModifiers = function()
            local ActiveModifiers = {}

            for Name, Input in Modifiers do
                if table.find(ActiveModifiers, Name) then
                    continue
                end
                if not UserInputService:IsKeyDown(Input) then
                    continue
                end

                table.insert(ActiveModifiers, Name)
            end

            return ActiveModifiers
        end

        local AreModifiersHeld = function(Required)
            if not (typeof(Required) == "table" and GetTableSize(Required) > 0) then
                return true
            end

            local ActiveModifiers = GetActiveModifiers()
            local Holding = true

            for _, Name in Required do
                if table.find(ActiveModifiers, Name) then
                    continue
                end

                Holding = false
                break
            end

            return Holding
        end

        local IsInputDown = function(Input)
            if not Input then
                return false
            end

            if SpecialKeysInput[Input.UserInputType] ~= nil then
                return UserInputService:IsMouseButtonPressed(Input.UserInputType)
                    and not UserInputService:GetFocusedTextBox()
            elseif Input.UserInputType == Enum.UserInputType.Keyboard then
                return UserInputService:IsKeyDown(Input.KeyCode) and not UserInputService:GetFocusedTextBox()
            else
                return false
            end
        end

        local ConvertToInputModifiers = function(CurrentModifiers)
            local InputModifiers = {}

            for _, name in CurrentModifiers do
                table.insert(InputModifiers, Modifiers[name])
            end

            return InputModifiers
        end

        local VerifyModifiers = function(CurrentModifiers)
            if typeof(CurrentModifiers) ~= "table" then
                return {}
            end

            local ValidModifiers = {}

            for _, name in CurrentModifiers do
                if not Modifiers[name] then
                    continue
                end

                table.insert(ValidModifiers, name)
            end

            return ValidModifiers
        end

        KeyPicker.Modifiers = VerifyModifiers(KeyPicker.Modifiers)

        local SlideOverflow = true
        local LastDisplayText = nil
        local MaxPickerWidth = 85
        local SlidingLabel

        local SlideForwardTween
        local SlideBackTween
        local WipeTween
        local Hovering = false
        local KeyTransitioning = false
        local HandleForwardTween = function(State)
            if State ~= Enum.PlaybackState.Completed then
                return
            end

            task.wait(1.5)
            if SlideBackTween then
                SlideBackTween:Play()
            end
        end

        local HandleBackTween = function(State)
            if State ~= Enum.PlaybackState.Completed then
                return
            end

            task.wait(1.5)
            if SlideForwardTween then
                SlideForwardTween:Play()
            end
        end

        local SlideForwardConn, SlideBackConn
        local CancelSlidingTweens = function()
            if SlideForwardConn then
                SlideForwardConn:Disconnect()
                SlideForwardConn = nil
            end

            if SlideBackConn then
                SlideBackConn:Disconnect()
                SlideBackConn = nil
            end

            if SlideForwardTween then
                StopTween(SlideForwardTween, true)
                SlideForwardTween = nil
            end

            if SlideBackTween then
                StopTween(SlideBackTween, true)
                SlideBackTween = nil
            end

            RunService.RenderStepped:Wait()
        end

        local Picker = New("TextButton", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromOffset(21, 21),
            Text = (IsForButton and SlideOverflow) and "" or KeyPicker.Value,
            TextSize = 14,
            TextTransparency = 0.4,
            Parent = ToggleLabel,
        })

        if IsForButton and SlideOverflow then
            Picker.ClipsDescendants = true

            SlidingLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0),
                Position = UDim2.new(0, 0, 0, 0),
                Text = KeyPicker.Value,
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Center,
                Parent = Picker,
            })
        end

        New("UIStroke", {
            Color = "OutlineColor",
            Parent = Picker,
        })

        local PickerCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = Picker,
        }); table.insert(Library.SpecificCorners, PickerCorner)

        local PickerHoverTween = nil

        local function ApplyPickerTextTransparency(Transparency: number)
            StopTween(PickerHoverTween)
            PickerHoverTween = nil

            Picker.TextTransparency = Transparency
            if SlidingLabel then
                SlidingLabel.TextTransparency = Transparency
            end
        end

        local function TweenPickerTextTransparency(Transparency: number)
            StopTween(PickerHoverTween)

            PickerHoverTween = TweenService:Create(Picker, Library.TweenInfo, {
                TextTransparency = Transparency,
            })
            PickerHoverTween:Play()

            if SlidingLabel then
                TweenService:Create(SlidingLabel, Library.TweenInfo, {
                    TextTransparency = Transparency,
                }):Play()
            end
        end

        table.insert(KeyPicker.Connections, Picker.MouseEnter:Connect(function()
            Hovering = true

            if ParentObj.Disabled or KeyTransitioning then
                return
            end

            TweenPickerTextTransparency(0)
        end))

        table.insert(KeyPicker.Connections, Picker.MouseLeave:Connect(function()
            Hovering = false

            if ParentObj.Disabled or KeyTransitioning then
                return
            end

            TweenPickerTextTransparency(0.4)
        end))

        if IsForButton then
            local Holder = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 21),
                Parent = ToggleLabel.Parent,
            })

            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                Padding = UDim.new(0, 6),
                Parent = Holder,
            })

            New("UIFlexItem", {
                FlexMode = Enum.UIFlexMode.Fill,
                Parent = ToggleLabel,
            })

            ToggleLabel.Parent = Holder
            Picker.Parent = Holder

            Picker.Size = UDim2.new(0, 18, 1, 0)
        end

        local KeybindsToggle = { Normal = KeyPicker.Mode ~= "Toggle" }
        do
            local Holder = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 16),
                Text = "",
                Visible = not Info.NoUI,
                Parent = Library.KeybindContainer,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Holder,
                })
            )
            local ButtonStroke = New("UIStroke", {
                Color = "OutlineColor",
                Enabled = false,
                Parent = Holder,
            })
            local ButtonPadding = New("UIPadding", {
                Parent = Holder,
            })

            local Label = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(0, 1),
                Text = "",
                TextSize = 14,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Holder,
            })

            local Checkbox = New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "MainColor",
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.fromOffset(14, 14),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Parent = Holder,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Checkbox,
                })
            )
            New("UIStroke", {
                Color = "OutlineColor",
                Parent = Checkbox,
            })

            local CheckImage = Library:CreateIcon(CheckIcon, {
                ImageColor3 = "FontColor",
                ImageTransparency = 1,
                Position = UDim2.fromOffset(2, 2),
                Size = UDim2.new(1, -4, 1, -4),
                Parent = Checkbox,
            })

            function KeybindsToggle:Display(State)
                if KeyPicker.Mode == "Press" then
                    Label.TextTransparency = 0.4
                    SetIconProperties(CheckImage, { ImageTransparency = 1 })
                    return
                end

                Label.TextTransparency = State and 0 or 0.5
                SetIconProperties(CheckImage, { ImageTransparency = State and 0 or 1 })
            end

            function KeybindsToggle:SetText(Text)
                Label.Text = Text
            end

            function KeybindsToggle:SetVisibility(Visibility)
                Holder.Visible = Visibility
            end

            function KeybindsToggle:SetNormal(Normal)
                KeybindsToggle.Normal = Normal

                local IsPress = KeyPicker.Mode == "Press"
                Holder.Active = not Normal or IsPress
                Checkbox.Visible = not Normal
                ButtonStroke.Enabled = IsPress
                Holder.BackgroundTransparency = IsPress and 0 or 1
                Holder.AutomaticSize = IsPress and Enum.AutomaticSize.X or Enum.AutomaticSize.None
                Holder.Size = IsPress and UDim2.fromOffset(0, 20) or UDim2.new(1, 0, 0, 16)
                ButtonPadding.PaddingLeft = UDim.new(0, IsPress and 8 or 0)
                ButtonPadding.PaddingRight = UDim.new(0, IsPress and 8 or 0)

                Label.AutomaticSize = Enum.AutomaticSize.X
                Label.Size = UDim2.fromScale(0, 1)
                Label.TextXAlignment = Enum.TextXAlignment.Left
                Label.Position = (not IsPress and not Normal) and UDim2.fromOffset(22, 0) or UDim2.fromOffset(0, 0)
            end

            KeyPicker.DoClick = function(...) end --// make luau lsp shut up
            table.insert(KeyPicker.Connections, Holder.MouseButton1Click:Connect(function()
                if KeyPicker.Mode == "Press" then
                    KeyPicker:DoClick()
                    return
                end

                if KeybindsToggle.Normal then
                    return
                end

                KeyPicker.Toggled = not KeyPicker.Toggled
                KeyPicker:DoClick()
                KeyPicker:Update()
            end))
            table.insert(KeyPicker.Connections, Holder.MouseEnter:Connect(function()
                if KeyPicker.Mode == "Press" and not ParentObj.Disabled then
                    Label.TextTransparency = 0
                end
            end))
            table.insert(KeyPicker.Connections, Holder.MouseLeave:Connect(function()
                if KeyPicker.Mode == "Press" then
                    Label.TextTransparency = 0.4
                end
            end))

            KeybindsToggle.Holder = Holder
            KeybindsToggle.Label = Label
            KeybindsToggle.Checkbox = Checkbox
            KeybindsToggle.Loaded = true
            table.insert(Library.KeybindToggles, KeybindsToggle)
        end

        local ModeButtons = {}
        local ModeCorners = {}
        local TotalModeButtons = GetTableSize(Info.Modes) + 1
        local MenuCornersOnly = if TotalModeButtons == 1 then "no_left" else "no_top_left"

        local MenuTable
        MenuTable = Library:AddContextMenu(Picker, UDim2.fromOffset(62, 0), function()
            return { Picker.AbsoluteSize.X + 1.5, 0.5 }
        end, 1, function(Active: boolean)
            local Half = UDim.new(0, Library.CornerRadius / 2)
            local Zero = UDim.new(0, 0)

            PickerCorner.TopLeftRadius = Half
            PickerCorner.BottomLeftRadius = Half
            PickerCorner.TopRightRadius = Active and Zero or Half
            PickerCorner.BottomRightRadius = Active and Zero or Half

            local MenuCorner = MenuTable and MenuTable.Corner
            if MenuCorner then
                if MenuCornersOnly == "no_left" then
                    MenuCorner.TopLeftRadius = Zero
                    MenuCorner.BottomLeftRadius = Zero
                    MenuCorner.TopRightRadius = Half
                    MenuCorner.BottomRightRadius = Half
                else
                    MenuCorner.TopLeftRadius = Zero
                    MenuCorner.TopRightRadius = Half
                    MenuCorner.BottomRightRadius = Half
                    MenuCorner.BottomLeftRadius = Half
                end
            end

            for _, Entry in ModeCorners do
                local Corner = Entry.Corner
                if Entry.Style == "single" then
                    Corner.TopLeftRadius = Zero
                    Corner.BottomLeftRadius = Zero
                    Corner.TopRightRadius = Half
                    Corner.BottomRightRadius = Half
                elseif Entry.Style == "first" then
                    Corner.TopLeftRadius = Zero
                    Corner.TopRightRadius = Half
                    Corner.BottomLeftRadius = Zero
                    Corner.BottomRightRadius = Zero
                elseif Entry.Style == "last" then
                    Corner.TopLeftRadius = Zero
                    Corner.TopRightRadius = Zero
                    Corner.BottomLeftRadius = Half
                    Corner.BottomRightRadius = Half
                end
            end
        end, false, MenuCornersOnly, "KeyPicker")
        KeyPicker.Menu = MenuTable

        for Index, Mode in Info.Modes do
            local ModeButton = {}

            local Button = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, IsForButton and 21 or (TotalModeButtons == 1 and 18 or 19)),
                Text = Mode,
                TextSize = 14,
                TextTransparency = 0.5,
                Parent = MenuTable.Menu,
            })

            if Index == 1 and TotalModeButtons == 1 then
                local Corner = New("UICorner", {
                    TopLeftRadius = UDim.new(0, 0),
                    TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                    BottomLeftRadius = UDim.new(0, 0),
                    BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Button,
                })
                table.insert(Library.SpecificCorners, Corner)
                table.insert(ModeCorners, { Corner = Corner, Style = "single" })
            elseif Index == 1 then
                local Corner = New("UICorner", {
                    TopLeftRadius = UDim.new(0, 0),
                    TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                    BottomLeftRadius = UDim.new(0, 0),
                    BottomRightRadius = UDim.new(0, 0),
                    Parent = Button,
                })
                table.insert(Library.SpecificCorners, Corner)
                table.insert(ModeCorners, { Corner = Corner, Style = "first" })
            elseif Index == TotalModeButtons then
                local Corner = New("UICorner", {
                    TopLeftRadius = UDim.new(0, 0),
                    TopRightRadius = UDim.new(0, 0),
                    BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                    BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Button,
                })
                table.insert(Library.SpecificCorners, Corner)
                table.insert(ModeCorners, { Corner = Corner, Style = "last" })
            end

            function ModeButton:Select()
                for _, Button in ModeButtons do
                    Button:Deselect()
                end

                KeyPicker.Mode = Mode

                Button.BackgroundTransparency = 0
                Button.TextTransparency = 0

                MenuTable:Close()
                if KeyPicker.Update then
                    KeyPicker:Update()
                end
            end

            function ModeButton:Deselect()
                KeyPicker.Mode = nil

                Button.BackgroundTransparency = 1
                Button.TextTransparency = 0.5
            end

            table.insert(KeyPicker.Connections, Button.MouseButton1Click:Connect(function()
                ModeButton:Select()
            end))

            table.insert(KeyPicker.Connections, Button.MouseEnter:Connect(function()
                if KeyPicker.Mode == Mode then
                    return
                end

                TweenService:Create(Button, Library.TweenInfo, {
                    BackgroundTransparency = 0.7,
                    TextTransparency = 0.1,
                }):Play()
            end))

            table.insert(KeyPicker.Connections, Button.MouseLeave:Connect(function()
                if KeyPicker.Mode == Mode then
                    return
                end

                TweenService:Create(Button, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                    TextTransparency = 0.5,
                }):Play()
            end))

            if KeyPicker.Mode == Mode then
                ModeButton:Select()
            end

            ModeButtons[Mode] = ModeButton
        end

        do
            local RemoveButton = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                LayoutOrder = TotalModeButtons,
                Size = UDim2.new(1, 0, 0, IsForButton and 21 or 19),
                Text = "Remove",
                TextSize = 14,
                TextTransparency = 0.5,
                Parent = MenuTable.Menu,
            })

            local Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, 0),
                BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = RemoveButton,
            })
            table.insert(Library.SpecificCorners, Corner)
            table.insert(ModeCorners, { Corner = Corner, Style = "last" })

            table.insert(KeyPicker.Connections, RemoveButton.MouseButton1Click:Connect(function()
                MenuTable:Close()
                KeyPicker:SetValue({ "None", KeyPicker.Mode, {} })
            end))

            table.insert(KeyPicker.Connections, RemoveButton.MouseEnter:Connect(function()
                TweenService:Create(RemoveButton, Library.TweenInfo, {
                    BackgroundTransparency = 0.7,
                    TextTransparency = 0.1,
                }):Play()
            end))

            table.insert(KeyPicker.Connections, RemoveButton.MouseLeave:Connect(function()
                TweenService:Create(RemoveButton, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                    TextTransparency = 0.5,
                }):Play()
            end))
        end

        local SetPickingState = function(State, SkipUpdate: boolean?)
            Picking = State
            Library.IsPicking = State

            if ParentObj then
                ParentObj.AnyKeyPickerPicking = Picking
            end

            if IsForButton then
                ToggleLabel.Visible = not Picking
                LastDisplayText = nil
                RunService.RenderStepped:Wait()
            end

            if SkipUpdate ~= true then
                (KeyPicker :: any):Update()
            end
        end

        function KeyPicker:Display(PickerText)
            if Library.Unloaded then
                return
            end

            local DisplayText = PickerText or KeyPicker.DisplayValue
            if IsForButton and SlideOverflow then
                local X, _Y = Library:GetTextBounds(
                    DisplayText,
                    Picker.FontFace,
                    Picker.TextSize,
                    10000
                )

                local OffsetScale = X + 9
                local TextChanged = LastDisplayText ~= DisplayText
                local LabelWidth

                SlidingLabel.Text = DisplayText
                LastDisplayText = DisplayText

                if Picking then
                    Picker.Size = UDim2.new(1, 0, 1, 0)
                    RunService.RenderStepped:Wait()
                    LabelWidth = Picker.AbsoluteSize.X

                    if LabelWidth <= 0 then
                        LabelWidth = MaxPickerWidth
                    end
                else
                    LabelWidth = math.min(OffsetScale, MaxPickerWidth)
                    Picker.Size = UDim2.new(0, LabelWidth, 1, 0)
                end

                if OffsetScale > LabelWidth then
                    SlidingLabel.TextXAlignment = Enum.TextXAlignment.Left
                    SlidingLabel.Size = UDim2.new(0, OffsetScale, 1, 0)

                    local OverflowDistance = OffsetScale - LabelWidth - 4.5
                    if OverflowDistance > 0 then
                        if TextChanged or not SlideForwardTween then
                            SlidingLabel.Position = UDim2.fromOffset(4.5, 0)
                            CancelSlidingTweens()

                            local Duration = math.max(OverflowDistance / 25, 0.35)
                            local TweenInfo = TweenInfo.new(
                                Duration,
                                Enum.EasingStyle.Linear,
                                Enum.EasingDirection.InOut
                            )

                            SlideForwardTween = TweenService:Create(SlidingLabel, TweenInfo, {
                                Position = UDim2.fromOffset(-OverflowDistance, 0),
                            })

                            SlideBackTween = TweenService:Create(SlidingLabel, TweenInfo, {
                                Position = UDim2.fromOffset(4.5, 0),
                            })

                            SlideForwardTween:Play()

                            if SlideForwardConn then
                                SlideForwardConn:Disconnect()
                            end

                            if SlideBackConn then
                                SlideBackConn:Disconnect()
                            end

                            SlideForwardConn = SlideForwardTween.Completed:Connect(HandleForwardTween)
                            SlideBackConn = SlideBackTween.Completed:Connect(HandleBackTween)
                        end
                    else
                        CancelSlidingTweens()

                        SlidingLabel.TextXAlignment = Enum.TextXAlignment.Center
                        SlidingLabel.Size = UDim2.new(1, 0, 1, 0)
                        SlidingLabel.Position = UDim2.new(0, 0, 0, 0)
                    end
                else
                    CancelSlidingTweens()

                    SlidingLabel.TextXAlignment = Enum.TextXAlignment.Center
                    SlidingLabel.Size = UDim2.new(1, 0, 1, 0)
                    SlidingLabel.Position = UDim2.new(0, 0, 0, 0)
                end
            else
                local X, Y = Library:GetTextBounds(
                    DisplayText,
                    Picker.FontFace,
                    Picker.TextSize,
                    ToggleLabel.AbsoluteSize.X / Library.DPIScale
                )
                local PickerSize = IsForButton and UDim2.new(0, X + 9, 1, 0) or UDim2.fromOffset(X + 9, 21)
                local IsAnimated = Library.Animations and Library.Animations.KeyPicker == true and Picker.Text ~= DisplayText

                if WipeTween then
                    StopTween(WipeTween, true)
                    WipeTween = nil

                    if not IsAnimated then
                        Picker.TextTransparency = ParentObj.Disabled and 0.8 or (Hovering and 0 or 0.4)
                        KeyTransitioning = false
                    end
                end

                if not IsAnimated then
                    Picker.Text = DisplayText
                    Picker.Size = PickerSize
                    return
                end

                StopTween(PickerHoverTween)
                PickerHoverTween = nil
                KeyTransitioning = true

                local WipeInfo = Library.KeyPickerTransitionInfo or TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                local WipeOut = TweenService:Create(Picker, WipeInfo, { TextTransparency = 1 })
                WipeTween = WipeOut

                WipeOut.Completed:Once(function()
                    if WipeTween ~= WipeOut then
                        return
                    end

                    Picker.Text = DisplayText
                    Picker.Size = PickerSize

                    local WipeIn = TweenService:Create(Picker, WipeInfo, {
                        TextTransparency = ParentObj.Disabled and 0.8 or (Hovering and 0 or 0.4),
                    })
                    WipeTween = WipeIn

                    WipeIn.Completed:Once(function()
                        if WipeTween == WipeIn then
                            WipeTween = nil
                            KeyTransitioning = false
                        end
                    end)

                    WipeIn:Play()
                end)

                WipeOut:Play()
            end
        end

        function KeyPicker:Update()
            local Disabled = ParentObj.Disabled == true

            if Disabled and Picking then
                SetPickingState(false, true)
            end

            KeyPicker:Display()

            Picker.Active = not Disabled
            ApplyPickerTextTransparency(Disabled and 0.8 or 0.4)

            if Disabled then
                if MenuTable.Active then
                    MenuTable:Close()
                end
            end

            if KeyPicker.Mode == "Toggle" and ParentObj.Type == "Toggle" and ParentObj.Disabled then
                KeybindsToggle:SetVisibility(false)
                return
            end

            local State = KeyPicker:GetState()
            local ShowToggle = Library.ShowToggleFrameInKeybinds and KeyPicker.Mode == "Toggle"

            if KeyPicker.SyncToggleState and ParentObj.Value ~= State then
                ParentObj:SetValue(State)
                State = KeyPicker:GetState()
            end

            if Info.NoUI then
                return
            end

            if KeybindsToggle.Loaded then
                if ShowToggle then
                    KeybindsToggle:SetNormal(false)
                else
                    KeybindsToggle:SetNormal(true)
                end

                KeybindsToggle:SetText(("[%s] %s (%s)"):format(KeyPicker.DisplayValue, KeyPicker.Text, KeyPicker.Mode))
                KeybindsToggle:SetVisibility(KeyPicker.MenuVisible ~= false)
                KeybindsToggle:Display(State)
            end
        end

        function KeyPicker:GetState()
            if KeyPicker.Mode == "Always" then
                return true
            elseif KeyPicker.Mode == "Hold" then
                local Key = KeyPicker.Value
                if Key == "None" then
                    return false
                end

                if not AreModifiersHeld(KeyPicker.Modifiers) then
                    return false
                end

                if Picking then
                    return false
                end

                if SpecialKeys[Key] ~= nil then
                    if Library.Toggled then
                        return false
                    end

                    return UserInputService:IsMouseButtonPressed(SpecialKeys[Key])
                        and not UserInputService:GetFocusedTextBox()
                else
                    return UserInputService:IsKeyDown(Enum.KeyCode[Key] :: any) and not UserInputService:GetFocusedTextBox()
                end
            else
                return KeyPicker.Toggled
            end
        end

        function KeyPicker:OnChanged(Func)
            KeyPicker.Changed = Func
        end

        function KeyPicker:OnClick(Func)
            KeyPicker.Clicked = Func
        end

        function KeyPicker:DoClick()
            if Picking or ParentObj.Disabled then
                return
            end

            if KeyPicker.Mode == "Press" then
                if KeyPicker.Toggled and Info.WaitForCallback == true then
                    return
                end

                KeyPicker.Toggled = true
            end

            Library:SafeCallback(KeyPicker.Callback, KeyPicker.Toggled)
            Library:SafeCallback(KeyPicker.Clicked, KeyPicker.Toggled)

            if IsForButton then
                Library:SafeCallback(ParentObj.Func, KeyPicker.Toggled)
            end

            if Library.ToggleKeybind == KeyPicker and Library.Toggle then
                Library:Toggle()
            end

            if KeyPicker.Mode == "Press" then
                KeyPicker.Toggled = false
            end
        end

        function KeyPicker:RunChanged(IsKeyValid, KeyCode)
            if ParentObj.Disabled then
                return
            end

            if IsKeyValid == nil or KeyCode == nil then
                IsKeyValid, KeyCode = pcall(function()
                    if KeyPicker.Value == "None" then
                        return nil
                    end

                    if SpecialKeys[KeyPicker.Value] == nil then
                        return Enum.KeyCode[KeyPicker.Value]
                    end

                    return SpecialKeys[KeyPicker.Value]
                end)
            end

            local NewModifiers = ConvertToInputModifiers(KeyPicker.Modifiers)
            Library:SafeCallback(KeyPicker.ChangedCallback, KeyCode, NewModifiers)
            Library:SafeCallback(KeyPicker.Changed, KeyCode, NewModifiers)
        end

        function KeyPicker:SetValue(Data)
            local Key, Mode, Modifiers = Data[1], Data[2], Data[3]

            local IsKeyValid, KeyCode = pcall(function()
                if Key == "None" then
                    Key = nil
                    return nil
                end

                if SpecialKeys[Key] == nil then
                    return Enum.KeyCode[Key]
                end

                return SpecialKeys[Key]
            end)

            if Key == nil then
                KeyPicker.Value = "None"
            elseif IsKeyValid then
                KeyPicker.Value = Key
            else
                KeyPicker.Value = "Unknown"
            end

            KeyPicker.Modifiers =
                VerifyModifiers(if typeof(Modifiers) == "table" then Modifiers else KeyPicker.Modifiers)
            KeyPicker.DisplayValue = if GetTableSize(KeyPicker.Modifiers) > 0
                then (table.concat(KeyPicker.Modifiers, " + ") .. " + " .. KeyPicker.Value)
                else KeyPicker.Value

            if ModeButtons[Mode] then
                ModeButtons[Mode]:Select()
            end

            KeyPicker:Update()
            KeyPicker:RunChanged(IsKeyValid, KeyCode)
        end

        function KeyPicker:SetText(Text)
            KeyPicker.Text = Text
            KeybindsToggle:SetText(Text)
            KeyPicker:Update()

            local KeybindMenu = Library.KeybindMenu
            if KeybindMenu and KeybindMenu.SettingsOpen then
                KeybindMenu:RefreshSettings()
            end
        end

        function KeyPicker:SetMenuVisibility(Visible: boolean)
            assert(typeof(Visible) == "boolean", "Visible must be a boolean")

            KeyPicker.MenuVisible = Visible
            KeyPicker:Update()

            local KeybindMenu = Library.KeybindMenu
            if KeybindMenu and KeybindMenu.SettingsOpen then
                KeybindMenu:RefreshSettings()
            end
        end

        table.insert(KeyPicker.Connections, Picker.MouseButton1Click:Connect(function()
            if Picking or Library.IsPicking or ParentObj.Disabled then
                return
            end

            SetPickingState(true)

            KeyPicker:Display("...")

            -- Wait for any input --
            local ActiveModifiers = {}
            local CurrentInput = nil

            local IsValidInput = function(InputObj)
                if InputObj.KeyCode == Enum.KeyCode.Escape then
                    return true
                end

                local IsMod = IsModifierInput(InputObj)
                local KeyName
                if SpecialKeysInput[InputObj.UserInputType] ~= nil then
                    KeyName = SpecialKeysInput[InputObj.UserInputType]
                elseif InputObj.UserInputType == Enum.UserInputType.Keyboard then
                    if IsMod then
                        KeyName = ModifiersInput[InputObj.KeyCode]
                    else
                        KeyName = InputObj.KeyCode.Name
                    end
                end

                if KeyName then
                    if IsMod then
                        if KeyPicker.WhitelistedModifiers and #KeyPicker.WhitelistedModifiers > 0 and not table.find(KeyPicker.WhitelistedModifiers, KeyName) then
                            return false
                        end

                        if KeyPicker.BlacklistedModifiers and table.find(KeyPicker.BlacklistedModifiers, KeyName) then
                            return false
                        end
                    else
                        if KeyPicker.Whitelisted and #KeyPicker.Whitelisted > 0 and not table.find(KeyPicker.Whitelisted, KeyName) then
                            return false
                        end

                        if KeyPicker.Blacklisted and table.find(KeyPicker.Blacklisted, KeyName) then
                            return false
                        end
                    end
                end

                return true
            end

            -- Wait for the first valid InputBegan --
            while true do
                local InputObj = UserInputService.InputBegan:Wait()
                if UserInputService:GetFocusedTextBox() ~= nil then
                    SetPickingState(false)
                    return
                end

                if IsValidInput(InputObj) then
                    CurrentInput = InputObj
                    break
                end
            end

            -- If it's a modifier key, we wait for either its release or another input --
            while IsModifierInput(CurrentInput) do
                if CurrentInput.KeyCode == Enum.KeyCode.Escape then
                    break
                end

                -- Display the current state including the current modifier key --
                local ModName = ModifiersInput[CurrentInput.KeyCode]
                if ModName then
                    local text = if #ActiveModifiers > 0 then table.concat(ActiveModifiers, " + ") .. " + " .. ModName .. " + ..." else ModName .. " + ..."
                    KeyPicker:Display(text)
                end

                local NextInput = nil
                local Released = false

                local BeganConn
                local EndedConn

                BeganConn = UserInputService.InputBegan:Connect(function(InputObj)
                    if UserInputService:GetFocusedTextBox() ~= nil then
                        return
                    end
                    if IsValidInput(InputObj) then
                        NextInput = InputObj
                    end
                end)

                EndedConn = UserInputService.InputEnded:Connect(function(InputObj)
                    if InputObj.KeyCode == CurrentInput.KeyCode then
                        Released = true
                    end
                end)

                repeat
                    task.wait()
                until Released or NextInput or UserInputService:GetFocusedTextBox() ~= nil or Library.Unloaded

                if BeganConn then BeganConn:Disconnect() end
                if EndedConn then EndedConn:Disconnect() end

                if UserInputService:GetFocusedTextBox() ~= nil or Library.Unloaded then
                    SetPickingState(false)
                    return
                end

                if Released then
                    break -- Use modifier key as bind
                elseif NextInput then
                    -- Add another modifier or continue to normal key
                    local OldModName = ModifiersInput[CurrentInput.KeyCode]
                    if OldModName and not table.find(ActiveModifiers, OldModName) then
                        ActiveModifiers[#ActiveModifiers + 1] = OldModName
                    end

                    CurrentInput = NextInput
                    if CurrentInput.KeyCode == Enum.KeyCode.Escape then
                        break
                    end
                end
            end

            local Key = "Unknown"
            if SpecialKeysInput[CurrentInput.UserInputType] ~= nil then
                Key = SpecialKeysInput[CurrentInput.UserInputType]
            elseif CurrentInput.UserInputType == Enum.UserInputType.Keyboard then
                Key = CurrentInput.KeyCode == Enum.KeyCode.Escape and "None" or CurrentInput.KeyCode.Name
            end

            ActiveModifiers = if CurrentInput.KeyCode == Enum.KeyCode.Escape or Key == "Unknown" then {} else ActiveModifiers

            KeyPicker.Toggled = if ParentObj.Type == "Toggle" then ParentObj.Value else false
            KeyPicker:SetValue({ Key, KeyPicker.Mode, ActiveModifiers })

            repeat
                task.wait()
            until not IsInputDown(CurrentInput) or UserInputService:GetFocusedTextBox()

            SetPickingState(false)
        end))

        table.insert(KeyPicker.Connections, Picker.MouseButton2Click:Connect(function()
            if ParentObj.Disabled then
                return
            end

            MenuTable:Toggle()
        end))

        table.insert(KeyPicker.Connections, UserInputService.InputBegan:Connect(function(Input: InputObject)
            if Library.Unloaded then
                return
            end

            local IsMouse = IsMouseClickInput(Input)
            if
                ParentObj.Disabled
                or KeyPicker.Mode == "Always"
                or KeyPicker.Value == "Unknown"
                or KeyPicker.Value == "None"
                or Picking
                or Library.IsPicking
                or UserInputService:GetFocusedTextBox()
                or (IsMouse and Library.Toggled)
            then
                return
            end

            local Key = KeyPicker.Value
            local HoldingModifiers = AreModifiersHeld(KeyPicker.Modifiers)
            local HoldingKey = false

            if
                Key
                and HoldingModifiers == true
                and (
                    SpecialKeysInput[Input.UserInputType] == Key
                    or (Input.UserInputType == Enum.UserInputType.Keyboard and Input.KeyCode.Name == Key)
                )
            then
                HoldingKey = true
            end

            if HoldingKey then
                if KeyPicker.Mode == "Toggle" then
                    KeyPicker.Toggled = not KeyPicker.Toggled
                    KeyPicker:DoClick()
                elseif KeyPicker.Mode == "Press" then
                    KeyPicker:DoClick()
                elseif KeyPicker.Mode == "Hold" then
                    InputChanged = Input.Changed:Connect(function()
                        if KeyPicker:GetState() then
                            return
                        end

                        KeyPicker:Update()
                        if InputChanged and InputChanged.Connected then
                            InputChanged:Disconnect()
                            InputChanged = nil
                        end
                    end)
                end

                KeyPicker:Update()
            end
        end))

        KeyPicker:Update()

        if not ParentObj.Addons then
            ParentObj.Addons = {}
        end

        table.insert(ParentObj.Addons, KeyPicker)

        KeyPicker.Default = KeyPicker.Value
        KeyPicker.DefaultModifiers = table.clone(KeyPicker.Modifiers or {})

        function KeyPicker:Destroy()
            KeyPicker.Destroyed = true

            if SlideForwardConn then
                SlideForwardConn:Disconnect()
                SlideForwardConn = nil
            end

            if SlideBackConn then
                SlideBackConn:Disconnect()
                SlideBackConn = nil
            end

            if KeyPicker.Connections then
                for _, Connection in KeyPicker.Connections do
                    Connection:Disconnect()
                end
            end

            if KeybindsToggle and KeybindsToggle.Loaded then
                if KeybindsToggle.Holder then
                    KeybindsToggle.Holder:Destroy()
                end
                local KTIdx = table.find(Library.KeybindToggles, KeybindsToggle)
                if KTIdx then
                    table.remove(Library.KeybindToggles, KTIdx)
                end
            end

            if MenuTable then
                MenuTable:Destroy()
            end

            if IsForButton and SlideOverflow then
                if SlideForwardTween then
                    SlideForwardTween:Destroy()
                end

                if SlideBackTween then
                    SlideBackTween:Destroy()
                end
            end

            if Picker then
                Picker:Destroy()
            end

            if ParentObj and ParentObj.Addons then
                local AddonIdx = table.find(ParentObj.Addons, KeyPicker)

                if AddonIdx then
                    table.remove(ParentObj.Addons, AddonIdx)
                end
            end

            Options[Idx] = nil

            local KeybindMenu = Library.KeybindMenu
            if KeybindMenu and KeybindMenu.SettingsOpen then
                KeybindMenu:RefreshSettings()
            end
        end

        Options[Idx] = KeyPicker

        local KeybindMenu = Library.KeybindMenu
        if KeybindMenu and KeybindMenu.SettingsOpen then
            KeybindMenu:RefreshSettings()
        end

        return self
    end

    local HueSequenceTable = {}
    for Hue = 0, 1, 0.1 do
        table.insert(HueSequenceTable, ColorSequenceKeypoint.new(Hue, Color3.fromHSV(Hue, 1, 1)))
    end
    function Funcs:AddColorPicker(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.ColorPicker)

        local ParentObj = self
        local ToggleLabel = ParentObj.TextLabel

        local ColorPicker = {
            Connections = {},
            Destroyed = false,

            Value = Info.Default,

            Transparency = Info.Transparency or 0,
            Title = Info.Title,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Type = "ColorPicker",
        }
        ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = ColorPicker.Value:ToHSV()

        local Holder = New("TextButton", {
            BackgroundColor3 = ColorPicker.Value,
            Size = UDim2.fromOffset(21, 21),
            Text = "",
            Parent = ToggleLabel,
        })

        local HolderStroke = New("UIStroke", {
            Color = Library:GetDarkerColor(ColorPicker.Value),
            Parent = Holder,
        })

        local ColorPickerCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = Holder,
        }); table.insert(Library.SpecificCorners, ColorPickerCorner)

        local HolderTransparency = New("ImageLabel", {
            Image = CustomImageManager.GetAsset("TransparencyTexture"),
            ImageTransparency = (1 - ColorPicker.Transparency),
            ScaleType = Enum.ScaleType.Tile,
            Position = UDim2.new(0, -1, 0, -1),
            Size = UDim2.new(1, 2, 1, 2),
            TileSize = UDim2.fromOffset(9, 9),
            Parent = Holder,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = HolderTransparency,
            })
        )

        --// Color Menu \\--
        local MapSize = Library.IsMobile and 140 or 200
        local BarWidth = 16
        local MenuWidth = MapSize + BarWidth + 6 + 12
        if Info.Transparency then
            MenuWidth += BarWidth + 6
        end

        local ColorMenu
        local FooterCorner
        ColorMenu = Library:AddContextMenu(
            Holder,
            UDim2.fromOffset(MenuWidth, 0),
            function()
                return { 0.5, Holder.AbsoluteSize.Y + 1.5 }
            end,
            1, function(Active: boolean)
                local Half = UDim.new(0, Library.CornerRadius / 2)
                local Zero = UDim.new(0, 0)

                ColorPickerCorner.TopLeftRadius = Half
                ColorPickerCorner.TopRightRadius = Half
                ColorPickerCorner.BottomRightRadius = Active and Zero or Half
                ColorPickerCorner.BottomLeftRadius = Active and Zero or Half

                local MenuCorner = ColorMenu and ColorMenu.Corner
                if MenuCorner then
                    MenuCorner.TopLeftRadius = Zero
                    MenuCorner.TopRightRadius = Half
                    MenuCorner.BottomRightRadius = Half
                    MenuCorner.BottomLeftRadius = Half
                end

                if FooterCorner then
                    FooterCorner.TopLeftRadius = Zero
                    FooterCorner.TopRightRadius = Zero
                    FooterCorner.BottomLeftRadius = Half
                    FooterCorner.BottomRightRadius = Half
                end
            end, false, "no_top_left", "ColorPicker")
        ColorMenu.List.Padding = UDim.new(0, 0)
        ColorPicker.ColorMenu = ColorMenu

        --// Content Holder \\--
        local ContentHolder = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            Parent = ColorMenu.Menu,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            Parent = ContentHolder,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 6),
            PaddingLeft = UDim.new(0, 6),
            PaddingRight = UDim.new(0, 6),
            PaddingTop = UDim.new(0, 6),
            Parent = ContentHolder,
        })

        --// Footer \\--
        local FooterHeight = Library.IsMobile and 30 or 22

        local FooterBackground = New("Frame", {
            BackgroundColor3 = function()
                return Library:GetBetterColor(Library.Scheme.BackgroundColor, 4)
            end,
            ClipsDescendants = true,
            Size = UDim2.new(1, 0, 0, FooterHeight),
            Parent = ColorMenu.Menu,
        })
        FooterCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, 0),
            TopRightRadius = UDim.new(0, 0),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = FooterBackground,
        })
        table.insert(Library.SpecificCorners, FooterCorner)
        Library:MakeLine(FooterBackground, {
            Position = UDim2.fromScale(0, 0),
            Size = UDim2.new(1, 0, 0, 1),
        })

        local FooterBar = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Parent = FooterBackground,
        })
        New("UIPadding", {
            PaddingLeft = UDim.new(0, 6),
            PaddingRight = UDim.new(0, Info.Resizable and (FooterHeight + 4) or 6),
            Parent = FooterBar,
        })

        local FooterInfoLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = "",
            TextSize = 14,
            TextTransparency = 0.5,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Center,
            Parent = FooterBar,
        })

        local function RefreshFooterInfo()
            FooterInfoLabel.Text = string.format(
                "#%s • %d, %d, %d",
                ColorPicker.Value:ToHex(),
                math.floor(ColorPicker.Value.R * 255),
                math.floor(ColorPicker.Value.G * 255),
                math.floor(ColorPicker.Value.B * 255)
            )
        end
        RefreshFooterInfo()

        if typeof(ColorPicker.Title) == "string" then
            New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 8),
                Text = ColorPicker.Title,
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = ContentHolder,
            })
        end

        local ColorHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, MapSize),
            Parent = ContentHolder,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            Padding = UDim.new(0, 6),
            Parent = ColorHolder,
        })

        --// Sat Map
        local SatVipMap = New("ImageButton", {
            BackgroundColor3 = ColorPicker.Value,
            Image = CustomImageManager.GetAsset("SaturationMap"),
            Size = UDim2.fromOffset(MapSize, MapSize),
            Parent = ColorHolder,
        })

        local SatVibCursor = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = "WhiteColor",
            Size = UDim2.fromOffset(6, 6),
            Parent = SatVipMap,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = SatVibCursor,
        })
        New("UIStroke", {
            Color = "DarkColor",
            Parent = SatVibCursor,
        })

        --// Hue
        local HueSelector = New("TextButton", {
            Size = UDim2.fromOffset(BarWidth, MapSize),
            Text = "",
            Parent = ColorHolder,
        })
        New("UIGradient", {
            Color = ColorSequence.new(HueSequenceTable),
            Rotation = 90,
            Parent = HueSelector,
        })

        local HueCursor = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = "WhiteColor",
            BorderColor3 = "DarkColor",
            BorderSizePixel = 1,
            Position = UDim2.fromScale(0.5, ColorPicker.Hue),
            Size = UDim2.new(1, 2, 0, 1),
            Parent = HueSelector,
        })

        --// Alpha
        local TransparencySelector, TransparencyColor, TransparencyCursor
        if Info.Transparency then
            TransparencySelector = New("ImageButton", {
                Image = CustomImageManager.GetAsset("TransparencyTexture"),
                ScaleType = Enum.ScaleType.Tile,
                Size = UDim2.fromOffset(BarWidth, MapSize),
                TileSize = UDim2.fromOffset(8, 8),
                Parent = ColorHolder,
            })

            TransparencyColor = New("Frame", {
                BackgroundColor3 = ColorPicker.Value,
                Size = UDim2.fromScale(1, 1),
                Parent = TransparencySelector,
            })
            New("UIGradient", {
                Rotation = 90,
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0),
                    NumberSequenceKeypoint.new(1, 1),
                }),
                Parent = TransparencyColor,
            })

            TransparencyCursor = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundColor3 = "WhiteColor",
                BorderColor3 = "DarkColor",
                BorderSizePixel = 1,
                Position = UDim2.fromScale(0.5, ColorPicker.Transparency),
                Size = UDim2.new(1, 2, 0, 1),
                Parent = TransparencySelector,
            })
        end

        --// Resizing \\--
        local ResizeGrabber
        if Info.Resizable then
            local BaseMapSize = 200
            local BaseBarWidth = BarWidth
            local BasePadding = 6
            local MinMapSize = 140

            ColorPicker.MapWidth = MapSize
            ColorPicker.MapHeight = MapSize

            local function GetBarWidth(MapWidth)
                return math.clamp(math.floor((MapWidth / BaseMapSize) * BaseBarWidth + 0.5), 12, 24)
            end

            local function GetContentWidth(MapWidth)
                local CurrentBarWidth = GetBarWidth(MapWidth)
                local Width = MapWidth + CurrentBarWidth + BasePadding
                if Info.Transparency then
                    Width += (CurrentBarWidth + BasePadding)
                end

                return Width + 12
            end

            local FixedVerticalOverhead = 6 + 6 + 8 + 20 + 8 + 20 + FooterHeight
            if typeof(ColorPicker.Title) == "string" then
                FixedVerticalOverhead += 8 + 8
            end

            local function ClampToViewport(NewWidth, NewHeight)
                local Camera = workspace.CurrentCamera
                if not Camera then
                    return NewWidth, NewHeight
                end

                local ViewportSize = Camera.ViewportSize
                local ScreenMargin = 12

                local MaxWidth = (ViewportSize.X - ColorMenu.Menu.AbsolutePosition.X - ScreenMargin) / Library.DPIScale
                local MaxHeight = (ViewportSize.Y - ColorMenu.Menu.AbsolutePosition.Y - ScreenMargin) / Library.DPIScale - FixedVerticalOverhead

                while NewWidth > MinMapSize and GetContentWidth(NewWidth) > MaxWidth do
                    NewWidth -= 4
                end

                if NewHeight > MaxHeight then
                    NewHeight = math.max(MinMapSize, math.floor(MaxHeight))
                end

                return NewWidth, NewHeight
            end

            local function UpdateColorMenuSize(NewWidth, NewHeight)
                NewWidth = math.max(MinMapSize, math.floor(NewWidth + 0.5))
                NewHeight = math.max(MinMapSize, math.floor(NewHeight + 0.5))
                NewWidth, NewHeight = ClampToViewport(NewWidth, NewHeight)

                if NewWidth == ColorPicker.MapWidth and NewHeight == ColorPicker.MapHeight then
                    return
                end

                local CurrentBarWidth = GetBarWidth(NewWidth)
                local CursorSize = math.clamp(math.floor((math.min(NewWidth, NewHeight) / BaseMapSize) * 6 + 0.5), 4, 10)

                ColorHolder.Size = UDim2.new(1, 0, 0, NewHeight)
                SatVipMap.Size = UDim2.fromOffset(NewWidth, NewHeight)
                SatVibCursor.Size = UDim2.fromOffset(CursorSize, CursorSize)
                HueSelector.Size = UDim2.new(0, CurrentBarWidth, 0, NewHeight)

                if TransparencySelector then
                    TransparencySelector.Size = UDim2.new(0, CurrentBarWidth, 0, NewHeight)
                end

                ColorPicker.MapWidth = NewWidth
                ColorPicker.MapHeight = NewHeight
                ColorMenu:SetSize(UDim2.new(0, GetContentWidth(NewWidth), 0, 0))
            end

            ResizeGrabber = New("TextButton", {
                AnchorPoint = Vector2.new(1, 1),
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -Library.CornerRadius / 4, 0.95, 0),
                Size = UDim2.fromScale(0.8, 0.8),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Text = "",
                Parent = FooterBackground,
            })
            Library:CreateIcon(ResizeIcon, {
                ImageColor3 = "FontColor",
                ImageTransparency = 0.5,
                Position = UDim2.fromOffset(2, 2),
                Size = UDim2.new(1, -4, 1, -4),
                Parent = ResizeGrabber,
            })

            table.insert(ColorPicker.Connections, ResizeGrabber.InputBegan:Connect(function(Input: InputObject)
                if not IsDragInput(Input) then
                    return
                end

                Library.CantDragForced = true
                local StartMouse = Vector2.new(Mouse.X, Mouse.Y)
                local StartWidth = ColorPicker.MapWidth
                local StartHeight = ColorPicker.MapHeight

                while IsDragInput(Input) and not ColorPicker.Destroyed do
                    local Delta = (Vector2.new(Mouse.X, Mouse.Y) - StartMouse) / Library.DPIScale
                    UpdateColorMenuSize(StartWidth + Delta.X, StartHeight + Delta.Y)

                    RunService.RenderStepped:Wait()
                end

                Library.CantDragForced = false
            end))
        end

        local InfoHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 20),
            Parent = ContentHolder,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalFlex = Enum.UIFlexAlignment.Fill,
            Padding = UDim.new(0, 8),
            Parent = InfoHolder,
        })

        local HueBox = New("TextBox", {
            BackgroundColor3 = "MainColor",
            ClearTextOnFocus = false,
            Size = UDim2.fromScale(1, 1),
            Text = "#??????",
            TextSize = 14,
            Parent = InfoHolder,
        })

        local HueBoxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = HueBox,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = HueBox,
            })
        )

        local RgbBox = New("TextBox", {
            BackgroundColor3 = "MainColor",
            ClearTextOnFocus = false,
            Size = UDim2.fromScale(1, 1),
            Text = "?, ?, ?",
            TextSize = 14,
            Parent = InfoHolder,
        })

        local RgbBoxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = RgbBox,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = RgbBox,
            })
        )

        --// Context Menu \\--
        local ContextMenu
        ContextMenu = Library:AddContextMenu(Holder, UDim2.fromOffset(93, 0), function()
            return { Holder.AbsoluteSize.X + 1.5, 0.5 }
        end, 1, function(Active: boolean)
            local Half = UDim.new(0, Library.CornerRadius / 2)
            local Zero = UDim.new(0, 0)

            ColorPickerCorner.TopLeftRadius = Half
            ColorPickerCorner.BottomLeftRadius = Half
            ColorPickerCorner.TopRightRadius = Active and Zero or Half
            ColorPickerCorner.BottomRightRadius = Active and Zero or Half

            local MenuCorner = ContextMenu and ContextMenu.Corner
            if MenuCorner then
                MenuCorner.TopLeftRadius = Zero
                MenuCorner.TopRightRadius = Half
                MenuCorner.BottomRightRadius = Half
                MenuCorner.BottomLeftRadius = Half
            end
        end, false, "no_top_left")
        ColorPicker.ContextMenu = ContextMenu
        ContextMenu.List.Padding = UDim.new(0, 6)
        do
            local function CreateButton(Text, Func)
                local Button = New("TextButton", {
                    BackgroundColor3 = "MainColor",
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 21),
                    Text = Text,
                    TextSize = 14,
                    Parent = ContextMenu.Menu,
                })

                table.insert(ColorPicker.Connections, Button.MouseButton1Click:Connect(function()
                    Library:SafeCallback(Func)
                    ContextMenu:Close()
                end))

                table.insert(ColorPicker.Connections, Button.MouseEnter:Connect(function()
                    TweenService:Create(Button, Library.TweenInfo, {
                        BackgroundTransparency = 0.7,
                    }):Play()
                end))

                table.insert(ColorPicker.Connections, Button.MouseLeave:Connect(function()
                    TweenService:Create(Button, Library.TweenInfo, {
                        BackgroundTransparency = 1,
                    }):Play()
                end))
            end

            CreateButton("Copy color", function()
                Library.CopiedColor = { ColorPicker.Value, ColorPicker.Transparency }
            end)

            ColorPicker.SetValueRGB = function(...) end --// make luau lsp shut up
            CreateButton("Paste color", function()
                if not Library.CopiedColor then
                    return
                end

                ColorPicker:SetValueRGB(Library.CopiedColor[1], Library.CopiedColor[2])
            end)

            if setclipboard then
                CreateButton("Copy Hex", function()
                    setclipboard(tostring(ColorPicker.Value:ToHex()))
                end)

                CreateButton("Copy RGB", function()
                    setclipboard(table.concat({
                        math.floor(ColorPicker.Value.R * 255),
                        math.floor(ColorPicker.Value.G * 255),
                        math.floor(ColorPicker.Value.B * 255),
                    }, ", "))
                end)
            end
        end

        --// Copy/Paste Buttons \\--
        local ActionHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 20),
            Parent = ContentHolder,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalFlex = Enum.UIFlexAlignment.Fill,
            Padding = UDim.new(0, 8),
            Parent = ActionHolder,
        })

        local CopyColorButton = New("TextButton", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromScale(1, 1),
            Text = "Copy color",
            TextSize = 14,
            Parent = ActionHolder,
        })
        New("UIStroke", {
            Color = "OutlineColor",
            Parent = CopyColorButton,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = CopyColorButton,
            })
        )

        local PasteColorButton = New("TextButton", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromScale(1, 1),
            Text = "Paste color",
            TextSize = 14,
            Parent = ActionHolder,
        })
        New("UIStroke", {
            Color = "OutlineColor",
            Parent = PasteColorButton,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = PasteColorButton,
            })
        )

        local CopyColorOriginalText = CopyColorButton.Text
        local PasteColorOriginalText = PasteColorButton.Text
        local CopyColorResetId = 0
        local PasteColorResetId = 0

        table.insert(ColorPicker.Connections, CopyColorButton.MouseEnter:Connect(function()
            TweenService:Create(CopyColorButton, Library.TweenInfo, {
                BackgroundColor3 = Library:GetBetterColor(Library.Scheme.MainColor, 10),
            }):Play()
        end))

        table.insert(ColorPicker.Connections, CopyColorButton.MouseLeave:Connect(function()
            TweenService:Create(CopyColorButton, Library.TweenInfo, {
                BackgroundColor3 = Library.Scheme.MainColor,
            }):Play()
        end))

        table.insert(ColorPicker.Connections, PasteColorButton.MouseEnter:Connect(function()
            TweenService:Create(PasteColorButton, Library.TweenInfo, {
                BackgroundColor3 = Library:GetBetterColor(Library.Scheme.MainColor, 10),
            }):Play()
        end))

        table.insert(ColorPicker.Connections, PasteColorButton.MouseLeave:Connect(function()
            TweenService:Create(PasteColorButton, Library.TweenInfo, {
                BackgroundColor3 = Library.Scheme.MainColor,
            }):Play()
        end))

        table.insert(ColorPicker.Connections, CopyColorButton.MouseButton1Click:Connect(function()
            Library.CopiedColor = { ColorPicker.Value, ColorPicker.Transparency }

            CopyColorResetId += 1
            local ThisResetId = CopyColorResetId
            CopyColorButton.Text = "Copied color"

            task.delay(1, function()
                if ColorPicker.Destroyed or ThisResetId ~= CopyColorResetId then
                    return
                end

                CopyColorButton.Text = CopyColorOriginalText
            end)
        end))

        table.insert(ColorPicker.Connections, PasteColorButton.MouseButton1Click:Connect(function()
            PasteColorResetId += 1
            local ThisResetId = PasteColorResetId

            if not Library.CopiedColor then
                PasteColorButton.Text = "Nothing to paste"
            else
                ColorPicker:SetValueRGB(Library.CopiedColor[1], Library.CopiedColor[2])
                PasteColorButton.Text = "Pasted color"
            end

            task.delay(1, function()
                if ColorPicker.Destroyed or ThisResetId ~= PasteColorResetId then
                    return
                end

                PasteColorButton.Text = PasteColorOriginalText
            end)
        end))

        --// End \\--
        function ColorPicker:SetHSVFromRGB(Color)
            ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = Color:ToHSV()
        end

        function ColorPicker:Display()
            if Library.Unloaded then
                return
            end

            ColorPicker.Value = Color3.fromHSV(ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib)

            SatVipMap.BackgroundColor3 = Color3.fromHSV(ColorPicker.Hue, 1, 1)
            if TransparencyColor then
                TransparencyColor.BackgroundColor3 = ColorPicker.Value
            end

            SatVibCursor.Position = UDim2.fromScale(ColorPicker.Sat, 1 - ColorPicker.Vib)
            HueCursor.Position = UDim2.fromScale(0.5, ColorPicker.Hue)
            if TransparencyCursor then
                TransparencyCursor.Position = UDim2.fromScale(0.5, ColorPicker.Transparency)
            end

            HueBox.Text = "#" .. ColorPicker.Value:ToHex()
            RgbBox.Text = table.concat({
                math.floor(ColorPicker.Value.R * 255),
                math.floor(ColorPicker.Value.G * 255),
                math.floor(ColorPicker.Value.B * 255),
            }, ", ")

            RefreshFooterInfo()
        end

        local function ApplyHolderVisual(Disabled: boolean)
            Holder.Active = not Disabled
            HolderStroke.Transparency = Disabled and 0.5 or 0
            Holder.BackgroundTransparency = Disabled and 0.5 or 0

            if Disabled then
                Holder.BackgroundColor3 = ColorPicker.Value:Lerp(Library.Scheme.BackgroundColor, 0.5)
                HolderTransparency.ImageTransparency = math.clamp((1 - ColorPicker.Transparency) + 0.5, 0, 1)
            else
                Holder.BackgroundColor3 = ColorPicker.Value
                HolderStroke.Color = Library:GetDarkerColor(ColorPicker.Value)
                HolderTransparency.ImageTransparency = (1 - ColorPicker.Transparency)
            end
        end

        function ColorPicker:RunChanged()
            if ParentObj.Disabled then
                return
            end

            Library:SafeCallback(ColorPicker.Callback, ColorPicker.Value)
            Library:SafeCallback(ColorPicker.Changed, ColorPicker.Value)
        end

        function ColorPicker:Update()
            ColorPicker:Display()

            local Disabled = ParentObj.Disabled == true
            ApplyHolderVisual(Disabled)

            if Disabled then
                if ColorMenu.Active then
                    ColorMenu:Close()
                end

                if ContextMenu.Active then
                    ContextMenu:Close()
                end
            end

            ColorPicker:RunChanged()
        end

        function ColorPicker:OnChanged(Func)
            ColorPicker.Changed = Func
        end

        function ColorPicker:SetValue(HSV, Transparency)
            if typeof(HSV) == "Color3" then
                ColorPicker:SetValueRGB(HSV, Transparency)
                return
            end

            local Color = Color3.fromHSV(HSV[1], HSV[2], HSV[3])
            ColorPicker.Transparency = Info.Transparency and Transparency or 0
            ColorPicker:SetHSVFromRGB(Color)
            ColorPicker:Update()
        end

        function ColorPicker:SetValueRGB(Color, Transparency)
            ColorPicker.Transparency = Info.Transparency and Transparency or 0
            ColorPicker:SetHSVFromRGB(Color)
            ColorPicker:Update()
        end

        table.insert(ColorPicker.Connections, Holder.MouseButton1Click:Connect(function()
            if ParentObj.Disabled then
                return
            end

            ColorMenu:Toggle()
        end))

        table.insert(ColorPicker.Connections, Holder.MouseButton2Click:Connect(function()
            if ParentObj.Disabled then
                return
            end

            ContextMenu:Toggle()
        end))

        table.insert(ColorPicker.Connections, SatVipMap.InputBegan:Connect(function(Input: InputObject)
            while IsDragInput(Input) and not ColorPicker.Destroyed do
                local MinX = SatVipMap.AbsolutePosition.X
                local MaxX = MinX + SatVipMap.AbsoluteSize.X
                local LocationX = math.clamp(Mouse.X, MinX, MaxX)

                local MinY = SatVipMap.AbsolutePosition.Y
                local MaxY = MinY + SatVipMap.AbsoluteSize.Y
                local LocationY = math.clamp(Mouse.Y, MinY, MaxY)

                local OldSat = ColorPicker.Sat
                local OldVib = ColorPicker.Vib
                ColorPicker.Sat = (LocationX - MinX) / (MaxX - MinX)
                ColorPicker.Vib = 1 - ((LocationY - MinY) / (MaxY - MinY))

                if ColorPicker.Sat ~= OldSat or ColorPicker.Vib ~= OldVib then
                    ColorPicker:Update()
                end

                RunService.RenderStepped:Wait()
            end
        end))

        table.insert(ColorPicker.Connections, HueSelector.InputBegan:Connect(function(Input: InputObject)
            while IsDragInput(Input) and not ColorPicker.Destroyed do
                local Min = HueSelector.AbsolutePosition.Y
                local Max = Min + HueSelector.AbsoluteSize.Y
                local Location = math.clamp(Mouse.Y, Min, Max)

                local OldHue = ColorPicker.Hue
                ColorPicker.Hue = (Location - Min) / (Max - Min)

                if ColorPicker.Hue ~= OldHue then
                    ColorPicker:Update()
                end

                RunService.RenderStepped:Wait()
            end
        end))

        if TransparencySelector then
            table.insert(ColorPicker.Connections, TransparencySelector.InputBegan:Connect(function(Input: InputObject)
                while IsDragInput(Input) and not ColorPicker.Destroyed do
                    local Min = TransparencySelector.AbsolutePosition.Y
                    local Max = TransparencySelector.AbsolutePosition.Y + TransparencySelector.AbsoluteSize.Y
                    local Location = math.clamp(Mouse.Y, Min, Max)

                    local OldTransparency = ColorPicker.Transparency
                    ColorPicker.Transparency = (Location - Min) / (Max - Min)

                    if ColorPicker.Transparency ~= OldTransparency then
                        ColorPicker:Update()
                    end

                    RunService.RenderStepped:Wait()
                end
            end))
        end

        table.insert(ColorPicker.Connections, HueBox.FocusLost:Connect(function(Enter)
            if not Enter then
                return
            end

            local Success, Color = pcall(Color3.fromHex, HueBox.Text)
            if Success and typeof(Color) == "Color3" then
                ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = Color:ToHSV()
            end

            ColorPicker:Update()
        end))

        table.insert(ColorPicker.Connections, RgbBox.FocusLost:Connect(function(Enter)
            if not Enter then
                return
            end

            local R, G, B = RgbBox.Text:match("(%d+),%s*(%d+),%s*(%d+)")
            if R and G and B then
                ColorPicker:SetHSVFromRGB(Color3.fromRGB(R, G, B))
            end

            ColorPicker:Update()
        end))

        for _, BoxPair in {
            { HueBox, HueBoxStroke },
            { RgbBox, RgbBoxStroke }
        } do
            local TextBoxInstance, Stroke = BoxPair[1], BoxPair[2]

            table.insert(ColorPicker.Connections, TextBoxInstance.Focused:Connect(function()
                Library.Registry[Stroke].Color = "AccentColor"
                TweenService:Create(Stroke, Library.TweenInfo, {
                    Color = Library.Scheme.AccentColor,
                }):Play()
            end))

            table.insert(ColorPicker.Connections, TextBoxInstance.FocusLost:Connect(function()
                Library.Registry[Stroke].Color = "OutlineColor"
                TweenService:Create(Stroke, Library.TweenInfo, {
                    Color = Library.Scheme.OutlineColor,
                }):Play()
            end))
        end

        ColorPicker:Update()

        if not ParentObj.Addons then
            ParentObj.Addons = {}
        end

        table.insert(ParentObj.Addons, ColorPicker)

        ColorPicker.Default = ColorPicker.Value

        function ColorPicker:Destroy()
            ColorPicker.Destroyed = true

            if ColorPicker.Connections then
                for _, Connection in ColorPicker.Connections do
                    Connection:Disconnect()
                end
            end

            if ColorMenu then
                ColorMenu:Destroy()
            end

            if ResizeGrabber then
                ResizeGrabber:Destroy()
            end

            if ContextMenu then
                ContextMenu:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            if ParentObj and ParentObj.Addons then
                local AddonIdx = table.find(ParentObj.Addons, ColorPicker)

                if AddonIdx then
                    table.remove(ParentObj.Addons, AddonIdx)
                end
            end

            Options[Idx] = nil
        end

        Options[Idx] = ColorPicker

        return self
    end

    function Funcs:AddSettings(Info)
        if self.Destroyed then return nil end

        local ParentObj = self
        if ParentObj.Settings and not ParentObj.Settings.Destroyed then
            return ParentObj.Settings
        end

        Info = Library:Validate(Info, Templates.Settings)

        local Settings = {
            Connections = {},
            Destroyed = false,

            Elements = {},
            DependencyBoxes = {},

            Width = Info.Width,

            Type = "Settings",
            Parent = ParentObj,
        }

        local IsForButton = ParentObj.Type == "Button" or ParentObj.Type == "SubButton"
        local IsForContainer = ParentObj.Type == "Input" or ParentObj.Type == "Dropdown"
        local ParentContainer = IsForContainer and ParentObj.Container or nil

        local Gear = New("TextButton", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromOffset(18, 18),
            Text = "",
        })

        New("UIStroke", {
            Color = "OutlineColor",
            Parent = Gear,
        })

        local GearCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = Gear,
        }); table.insert(Library.SpecificCorners, GearCorner)

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 3),
            PaddingRight = UDim.new(0, 3),
            PaddingTop = UDim.new(0, 3),
            Parent = Gear,
        })

        local Icon = Library:CreateIcon(SettingsIcon, {
            ImageColor3 = "FontColor",
            ImageTransparency = 0.5,
            Size = UDim2.fromScale(1, 1),
            Parent = Gear,
        })

        if IsForButton then
            New("UIFlexItem", {
                FlexMode = Enum.UIFlexMode.None,
                Parent = Gear,
            })

            Gear.LayoutOrder = ParentObj.Base.LayoutOrder + 1
            Gear.Size = UDim2.new(0, 21, 1, 0)
            Gear.Parent = ParentObj.Base.Parent
        elseif IsForContainer then
            local Height = ParentContainer.Size.Y.Offset
            ParentContainer.Size = UDim2.new(1, -(Height + 6), 0, Height)

            Gear.AnchorPoint = Vector2.new(1, 1)
            Gear.Position = UDim2.fromScale(1, 1)
            Gear.Size = UDim2.fromOffset(Height, Height)
            Gear.Parent = ParentObj.Holder
        else
            Gear.Size = UDim2.fromOffset(21, 21)
            Gear.Parent = ParentObj.TextLabel
        end

        local function GetMenuSize()
            if typeof(Settings.Width) == "number" then
                return UDim2.fromOffset(Settings.Width, 0)
            end

            if not Library.WindowContainer then
                return UDim2.fromOffset(200, 0)
            end

            local Width = (Library.WindowContainer.AbsoluteSize.X / Library.DPIScale - 12) / 2 - 7
            return UDim2.fromOffset(math.floor(Width), 0)
        end

        local SettingsMenu; SettingsMenu = Library:AddContextMenu(Gear, GetMenuSize, function()
            return { 0.5, Gear.AbsoluteSize.Y + 1.5 }
        end, 1, function(Active: boolean)
            local Half = UDim.new(0, Library.CornerRadius / 2)
            local Zero = UDim.new(0, 0)

            GearCorner.TopLeftRadius = Half
            GearCorner.TopRightRadius = Half
            GearCorner.BottomRightRadius = Active and Zero or Half
            GearCorner.BottomLeftRadius = Active and Zero or Half

            local MenuCorner = SettingsMenu and SettingsMenu.Corner
            if MenuCorner then
                MenuCorner.TopLeftRadius = Zero
                MenuCorner.TopRightRadius = Half
                MenuCorner.BottomRightRadius = Half
                MenuCorner.BottomLeftRadius = Half
            end

            if ParentObj.Disabled then
                return
            end

            SetIconProperties(Icon, { ImageTransparency = Active and 0 or 0.5 })
        end, false, "no_top_left")
        Settings.Menu = SettingsMenu

        local Container = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            Parent = SettingsMenu.Menu,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            Parent = Container,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 7),
            PaddingLeft = UDim.new(0, 7),
            PaddingRight = UDim.new(0, 7),
            PaddingTop = UDim.new(0, 7),
            Parent = Container,
        })

        Settings.Holder = Container
        Settings.Container = Container
        Settings.Gear = Gear

        function Settings:Resize() end

        function Settings:SetWidth(Width: number?)
            if Width ~= nil then
                assert(typeof(Width) == "number", "Width must be a number or nil")
                assert(Width >= 0, "Width must be higher than 0")
            end

            Settings.Width = Width
            SettingsMenu:SetSize(GetMenuSize)
        end

        function Settings:Open()
            if ParentObj.Disabled then
                return
            end

            SettingsMenu:Open()
        end

        function Settings:Close()
            if not SettingsMenu.Active then
                return
            end

            CloseMenus(SettingsMenu)

            SettingsMenu:Close()
        end

        function Settings:Toggle()
            if SettingsMenu.Active then
                Settings:Close()
            else
                Settings:Open()
            end
        end

        function Settings:Update()
            local Disabled = ParentObj.Disabled == true

            Gear.Active = not Disabled
            Gear.BackgroundColor3 = Disabled and Library.Scheme.BackgroundColor or Library.Scheme.MainColor
            Library.Registry[Gear].BackgroundColor3 = Disabled and "BackgroundColor" or "MainColor"
            SetIconProperties(Icon, { ImageTransparency = Disabled and 0.8 or (SettingsMenu.Active and 0 or 0.5) })

            if Disabled then
                Settings:Close()
            end
        end

        table.insert(Settings.Connections, Gear.MouseButton1Click:Connect(function()
            Settings:Toggle()
        end))

        table.insert(Settings.Connections, Gear.MouseEnter:Connect(function()
            if ParentObj.Disabled then
                return
            end

            TweenIcon(Icon, { ImageTransparency = 0 })
        end))

        table.insert(Settings.Connections, Gear.MouseLeave:Connect(function()
            if ParentObj.Disabled then
                return
            end

            TweenIcon(Icon, { ImageTransparency = SettingsMenu.Active and 0 or 0.5 })
        end))

        setmetatable(Settings, BaseGroupbox)

        function Settings:Destroy()
            Settings.Destroyed = true

            for _, Connection in Settings.Connections do
                Connection:Disconnect()
            end

            for Index = #Settings.Elements, 1, -1 do
                local Element = Settings.Elements[Index]
                if Element and Element.Destroy then
                    Element:Destroy()
                end
            end

            for Index = #Settings.DependencyBoxes, 1, -1 do
                local SubDepbox = Settings.DependencyBoxes[Index]
                if SubDepbox and SubDepbox.Destroy then
                    SubDepbox:Destroy()
                end
            end

            SettingsMenu:Destroy()

            if ParentContainer and ParentContainer.Parent then
                ParentContainer.Size = UDim2.new(1, 0, 0, ParentContainer.Size.Y.Offset)
            end

            if Gear then
                Gear:Destroy()
            end

            if ParentObj.Addons then
                local AddonIdx = table.find(ParentObj.Addons, Settings)
                if AddonIdx then
                    table.remove(ParentObj.Addons, AddonIdx)
                end
            end

            if ParentObj.Settings == Settings then
                ParentObj.Settings = nil
            end
        end

        if not ParentObj.Addons then
            ParentObj.Addons = {}
        end

        table.insert(ParentObj.Addons, Settings)
        ParentObj.Settings = Settings

        Settings:Update()

        return Settings
    end

    BaseAddons.__index = Funcs
    BaseAddons.__namecall = function(_, Key, ...)
        return Funcs[Key](...)
    end
end

do
    local Funcs = {}

    function Funcs:AddDivider(...)
        if self.Destroyed then return nil end

        local Params = select(1, ...)
        local Text
        local MarginTop = 0
        local MarginBottom = 0

        if typeof(Params) == "table" then
            Text = Params.Text
            MarginTop = Params.MarginTop or Params.Margin or 0
            MarginBottom = Params.MarginBottom or Params.Margin or 0
        elseif typeof(Params) == "string" then
            Text = Params
        end

        local Groupbox = self
        local Container = Groupbox.Container

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 6 + MarginTop + MarginBottom),
            Parent = Container,
        })

        local InnerHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingTop = UDim.new(0, MarginTop),
            PaddingBottom = UDim.new(0, MarginBottom),
            Parent = Holder,
        })

        if Text then
            local TextLabel = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = Text,
                TextSize = 14,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Center,
                Parent = InnerHolder,
            })

            local X, _ = Library:GetTextBounds(Text, TextLabel.FontFace, TextLabel.TextSize, TextLabel.AbsoluteSize.X / Library.DPIScale)
            local SizeX = X // 2 + 10

            New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 1,
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.new(0.5, -SizeX, 0, 2),
                Parent = InnerHolder,
            })
            New("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 1,
                Position = UDim2.fromScale(1, 0.5),
                Size = UDim2.new(0.5, -SizeX, 0, 2),
                Parent = InnerHolder,
            })
        else
            New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 1,
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.new(1, 0, 0, 2),
                Parent = InnerHolder,
            })
        end

        QueueResize(Groupbox)

        local Divider = {
            Connections = {},
            Destroyed = false,

            Holder = Holder,
            Text = Text,
            MarginTop = MarginTop,
            MarginBottom = MarginBottom,
            Type = "Divider",

            Parent = Groupbox,
        }

        function Divider:SetVisible(Value)
            Holder.Visible = Value == true
            QueueResize(Groupbox)
        end

        function Divider:Destroy()
            Divider.Destroyed = true

            if Divider.Connections then
                for _, Connection in Divider.Connections do
                    Connection:Disconnect()
                end
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Divider)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
        end

        table.insert(Groupbox.Elements, Divider)
        return Divider
    end

    function Funcs:AddLabel(...)
        if self.Destroyed then return nil end

        local Data = {}
        local Addons = {}

        local First = select(1, ...)
        local Second = select(2, ...)

        if typeof(First) == "table" or typeof(Second) == "table" then
            local Params = typeof(First) == "table" and First or Second

            Data.Text = Params.Text or ""
            Data.DoesWrap = Params.DoesWrap or false
            Data.Size = Params.Size or 14
            Data.Visible = if typeof(Params.Visible) == "boolean" then Params.Visible else true
            Data.Idx = typeof(Second) == "table" and First or nil
        else
            Data.Text = First or ""
            Data.DoesWrap = Second or false
            Data.Size = 14
            Data.Visible = true
            Data.Idx = select(3, ...) or nil
        end

        local Groupbox = self
        local Container = Groupbox.Container

        local Label = {
            Connections = {},
            Destroyed = false,

            Text = Data.Text,
            DoesWrap = Data.DoesWrap,

            Addons = Addons,

            Visible = Data.Visible,
            Type = "Label",

            Parent = Groupbox,
        }

        local TextLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            Text = Label.Text,
            TextSize = Data.Size,
            TextWrapped = Label.DoesWrap,
            TextXAlignment = Groupbox.IsKeyTab and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
            Visible = Label.Visible,
            Parent = Container,
        })

        function Label:Display()
            if not Label.DoesWrap then
                return
            end

            local Width = TextLabel.AbsoluteSize.X / Library.DPIScale
            if Width <= 0 then return end

            local _, Y = Library:GetTextBounds(Label.Text, TextLabel.FontFace, TextLabel.TextSize, Width)
            TextLabel.Size = UDim2.new(1, 0, 0, Y + 4)
        end

        function Label:SetVisible(Visible: boolean)
            Label.Visible = Visible

            TextLabel.Visible = Label.Visible
            QueueResize(Groupbox)
        end

        function Label:SetText(Text: string)
            Label.Text = Text
            TextLabel.Text = Text

            Label:Display()
            QueueResize(Groupbox)
        end

        if Label.DoesWrap then
            Label:Display()

            local Last = TextLabel.AbsoluteSize
            table.insert(Label.Connections, TextLabel:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                if TextLabel.AbsoluteSize == Last then
                    return
                end

                Label:Display()
                Last = TextLabel.AbsoluteSize

                QueueResize(Groupbox)
            end))
        else
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Right,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDim.new(0, 6),
                Parent = TextLabel,
            })
        end

        QueueResize(Groupbox)

        Label.TextLabel = TextLabel
        Label.Container = Container
        if not Data.DoesWrap then
            setmetatable(Label, BaseAddons)
        end

        Label.Holder = TextLabel
        table.insert(Groupbox.Elements, Label)

        if Data.Idx then
            Labels[Data.Idx] = Label
        else
            table.insert(Labels, Label)
        end

        function Label:Destroy()
            Label.Destroyed = true

            if Label.Connections then
                for _, Connection in Label.Connections do
                    Connection:Disconnect()
                end
            end

            if Label.Addons then
                for Index = #Label.Addons, 1, -1 do
                    local Addon = table.remove(Label.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            if TextLabel then
                TextLabel:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Label)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)

            if Data.Idx then
                Labels[Data.Idx] = nil
            else
                local LblIdx = table.find(Labels, Label)

                if LblIdx then
                    table.remove(Labels, LblIdx)
                end
            end
        end

        return Label
    end

    function Funcs:AddButton(...)
        if self.Destroyed then return nil end

        local function GetInfo(...)
            local Info = {}

            local First = select(1, ...)
            local Second = select(2, ...)

            if typeof(First) == "table" or typeof(Second) == "table" then
                local Params = typeof(First) == "table" and First or Second

                Info.Text = Params.Text or ""
                Info.Func = Params.Func or Params.Callback or function() end
                Info.DoubleClick = Params.DoubleClick
                Info.Icon = Params.Icon or Params.IconName

                Info.Tooltip = Params.Tooltip
                Info.DisabledTooltip = Params.DisabledTooltip

                Info.Risky = Params.Risky or false
                Info.Disabled = Params.Disabled or false
                Info.Visible = if typeof(Params.Visible) == "boolean" then Params.Visible else true
                Info.Idx = typeof(Second) == "table" and First or nil
            else
                Info.Text = First or ""
                Info.Func = Second or function() end
                Info.DoubleClick = false
                Info.Icon = nil

                Info.Tooltip = nil
                Info.DisabledTooltip = nil

                Info.Risky = false
                Info.Disabled = false
                Info.Visible = true
                Info.Idx = select(3, ...) or nil
            end

            return Info
        end
        local Info = GetInfo(...)

        local Groupbox = self
        local Container = Groupbox.Container

        local Button = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Func = Info.Func,
            DoubleClick = Info.DoubleClick,
            Icon = Info.Icon,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Risky = Info.Risky,
            Disabled = Info.Disabled,
            Visible = Info.Visible,
            Locked = false,

            Base = nil,
            Stroke = nil,
            Content = nil,
            Label = nil,
            IconImage = nil,

            Addons = {},

            Tween = nil,
            Type = "Button",

            Parent = Groupbox,
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 21),
            Parent = Container,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalFlex = Enum.UIFlexAlignment.Fill,
            Padding = UDim.new(0, 6),
            Parent = Holder,
        })

        local function ApplyButtonIcon(Button, IconName)
            local Content = Button.Content
            if not Content then
                return
            end

            local ParsedIcon = Library:GetCustomIcon(IconName)
            if ParsedIcon then
                Button.IconImage = if Button.IconImage then Library:ApplyIcon(Button.IconImage, ParsedIcon) else Library:CreateIcon(ParsedIcon, {
                    LayoutOrder = 0,
                    Size = UDim2.fromOffset(14, 14),
                    Parent = Content,
                })

                Button.IconImage.Visible = true
                SetIconProperties(Button.IconImage, {
                    ImageColor3 = if Button.Risky then "RedColor" elseif ParsedIcon.Custom then "WhiteColor" else "FontColor",
                    ImageTransparency = Button.Disabled and 0.8 or 0.4,
                })
            elseif Button.IconImage then
                Button.IconImage.Visible = false
            end
        end

        local function CreateButton(Button)
            local Base = New("TextButton", {
                Active = not Button.Disabled,
                BackgroundColor3 = Button.Disabled and "BackgroundColor" or "MainColor",
                LayoutOrder = Button.Type == "SubButton" and 2 or 0,
                Size = UDim2.fromScale(1, 1),
                Text = "",
                Visible = Button.Visible,
                Parent = Holder,
            })

            local Stroke = New("UIStroke", {
                Color = "OutlineColor",
                Transparency = Button.Disabled and 0.5 or 0,
                Parent = Base,
            })

            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Base,
                })
            )

            local Content = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(0, 16),
                Parent = Base,
            })
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDim.new(0, 6),
                Parent = Content,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 8),
                PaddingRight = UDim.new(0, 8),
                Parent = Content,
            })

            Button.Content = Content
            Button.Label = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                LayoutOrder = 1,
                Size = UDim2.fromOffset(0, 16),
                Text = Button.Text,
                TextSize = 14,
                TextTransparency = Button.Disabled and 0.8 or 0.4,
                Visible = Button.Text ~= "",
                Parent = Content,
            })

            if Button.Risky then
                Button.Label.TextColor3 = Library.Scheme.RedColor
                Library.Registry[Button.Label].TextColor3 = "RedColor"
            end

            ApplyButtonIcon(Button, Button.Icon)

            return Base, Stroke
        end

        local function InitEvents(Button)
            table.insert(Button.Connections, Button.Base.MouseEnter:Connect(function()
                if Button.Disabled then
                    return
                end

                Button.Tween = TweenService:Create(Button.Label, Library.TweenInfo, {
                    TextTransparency = 0,
                })
                Button.Tween:Play()

                if Button.IconImage and Button.IconImage.Visible then
                    TweenIcon(Button.IconImage, { ImageTransparency = 0 })
                end
            end))
            table.insert(Button.Connections, Button.Base.MouseLeave:Connect(function()
                if Button.Disabled then
                    return
                end

                Button.Tween = TweenService:Create(Button.Label, Library.TweenInfo, {
                    TextTransparency = 0.4,
                })
                Button.Tween:Play()

                if Button.IconImage and Button.IconImage.Visible then
                    TweenIcon(Button.IconImage, { ImageTransparency = 0.4 })
                end
            end))

            table.insert(Button.Connections, Button.Base.MouseButton1Click:Connect(function()
                if Button.Disabled or Button.Locked then
                    return
                end

                if Button.DoubleClick then
                    Button.Locked = true

                    local IconWasVisible = false
                    if Button.IconImage then
                        IconWasVisible = Button.IconImage.Visible
                        Button.IconImage.Visible = false
                    end

                    Button.Label.Text = "Are you sure?"
                    Button.Label.Visible = true
                    Button.Label.TextColor3 = Library.Scheme.AccentColor
                    Library.Registry[Button.Label].TextColor3 = "AccentColor"

                    local Clicked = WaitForEvent(Button.Base.MouseButton1Click, 0.5)

                    Button.Label.Text = Button.Text
                    Button.Label.Visible = Button.Text ~= ""
                    Button.Label.TextColor3 = Button.Risky and Library.Scheme.RedColor or Library.Scheme.FontColor
                    Library.Registry[Button.Label].TextColor3 = Button.Risky and "RedColor" or "FontColor"

                    if Button.IconImage then
                        Button.IconImage.Visible = IconWasVisible
                    end

                    if Clicked then
                        Library:SafeCallback(Button.Func)
                    end

                    RunService.RenderStepped:Wait()
                    Button.Locked = false
                    return
                end

                Library:SafeCallback(Button.Func)
            end))
        end

        Button.Base, Button.Stroke = CreateButton(Button)
        InitEvents(Button)

        function Button:AddButton(...)
            local Info = GetInfo(...)

            local SubButton = {
                Connections = {},
                Destroyed = false,

                Text = Info.Text,
                Func = Info.Func,
                DoubleClick = Info.DoubleClick,
                Icon = Info.Icon,

                Tooltip = Info.Tooltip,
                DisabledTooltip = Info.DisabledTooltip,
                TooltipTable = nil,

                Risky = Info.Risky,
                Disabled = Info.Disabled,
                Visible = Info.Visible,
                Locked = false,

                Base = nil,
                Stroke = nil,
                Content = nil,
                Label = nil,
                IconImage = nil,

                Addons = {},

                Tween = nil,
                Type = "SubButton",
            }

            Button.SubButton = SubButton
            SubButton.Base, SubButton.Stroke = CreateButton(SubButton)
            InitEvents(SubButton)

            function SubButton:UpdateColors()
                if Library.Unloaded then
                    return
                end

                StopTween(SubButton.Tween)

                SubButton.Base.BackgroundColor3 = SubButton.Disabled and Library.Scheme.BackgroundColor or Library.Scheme.MainColor
                SubButton.Label.TextTransparency = SubButton.Disabled and 0.8 or 0.4
                SubButton.Stroke.Transparency = SubButton.Disabled and 0.5 or 0

                if SubButton.IconImage and SubButton.IconImage.Visible then
                    SetIconProperties(SubButton.IconImage, { ImageTransparency = SubButton.Disabled and 0.8 or 0.4 })
                end

                Library.Registry[SubButton.Base].BackgroundColor3 = SubButton.Disabled and "BackgroundColor"
                    or "MainColor"
            end

            function SubButton:SetDisabled(Disabled: boolean)
                SubButton.Disabled = Disabled

                if SubButton.TooltipTable then
                    SubButton.TooltipTable.Disabled = SubButton.Disabled
                end

                SubButton.Base.Active = not SubButton.Disabled
                SubButton:UpdateColors()
                Library:UpdateAddons(SubButton)
            end

            function SubButton:SetVisible(Visible: boolean)
                SubButton.Visible = Visible

                SubButton.Base.Visible = SubButton.Visible
                QueueResize(Groupbox)
            end

            function SubButton:SetText(Text: string)
                SubButton.Text = Text
                SubButton.Label.Text = Text
                SubButton.Label.Visible = Text ~= ""
            end

            function SubButton:SetIcon(Icon: string?)
                SubButton.Icon = Icon
                ApplyButtonIcon(SubButton, Icon)
            end

            if typeof(SubButton.Tooltip) == "string" or typeof(SubButton.DisabledTooltip) == "string" then
                SubButton.TooltipTable =
                    Library:AddTooltip(SubButton.Tooltip, SubButton.DisabledTooltip, SubButton.Base)
                SubButton.TooltipTable.Disabled = SubButton.Disabled
            end

            SubButton:UpdateColors()

            if Info.Idx then
                Buttons[Info.Idx] = SubButton
            else
                table.insert(Buttons, SubButton)
            end

            SubButton.AddKeyPicker = BaseAddons.__index.AddKeyPicker
            SubButton.AddSettings = BaseAddons.__index.AddSettings

            function SubButton:Destroy()
                SubButton.Destroyed = true

                if SubButton.Connections then
                    for _, Connection in SubButton.Connections do
                        Connection:Disconnect()
                    end
                end

                if SubButton.Addons then
                    for Index = #SubButton.Addons, 1, -1 do
                        local Addon = table.remove(SubButton.Addons, Index)
                        if Addon and Addon.Destroy then
                            Addon:Destroy()
                        end
                    end
                end

                if SubButton.TooltipTable then
                    SubButton.TooltipTable:Destroy()
                end

                if SubButton.Tween then
                    SubButton.Tween:Destroy()
                end

                if SubButton.Base then
                    SubButton.Base:Destroy()
                end

                if Info.Idx then
                    Buttons[Info.Idx] = nil
                else
                    local BIdx = table.find(Buttons, SubButton)

                    if BIdx then
                        table.remove(Buttons, BIdx)
                    end
                end
            end

            return SubButton
        end

        function Button:UpdateColors()
            if Library.Unloaded then
                return
            end

            StopTween(Button.Tween)

            Button.Base.BackgroundColor3 = Button.Disabled and Library.Scheme.BackgroundColor or Library.Scheme.MainColor
            Button.Label.TextTransparency = Button.Disabled and 0.8 or 0.4
            Button.Stroke.Transparency = Button.Disabled and 0.5 or 0

            if Button.IconImage and Button.IconImage.Visible then
                SetIconProperties(Button.IconImage, { ImageTransparency = Button.Disabled and 0.8 or 0.4 })
            end

            Library.Registry[Button.Base].BackgroundColor3 = Button.Disabled and "BackgroundColor" or "MainColor"
        end

        function Button:SetDisabled(Disabled: boolean)
            Button.Disabled = Disabled

            if Button.TooltipTable then
                Button.TooltipTable.Disabled = Button.Disabled
            end

            Button.Base.Active = not Button.Disabled
            Button:UpdateColors()
            Library:UpdateAddons(Button)
        end

        function Button:SetVisible(Visible: boolean)
            Button.Visible = Visible

            Holder.Visible = Button.Visible
            QueueResize(Groupbox)
        end

        function Button:SetText(Text: string)
            Button.Text = Text
            Button.Label.Text = Text
            Button.Label.Visible = Text ~= ""
        end

        function Button:SetIcon(Icon: string?)
            Button.Icon = Icon
            ApplyButtonIcon(Button, Icon)
        end

        if typeof(Button.Tooltip) == "string" or typeof(Button.DisabledTooltip) == "string" then
            Button.TooltipTable = Library:AddTooltip(Button.Tooltip, Button.DisabledTooltip, Button.Base)
            Button.TooltipTable.Disabled = Button.Disabled
        end

        Button:UpdateColors()
        QueueResize(Groupbox)

        Button.Holder = Holder
        table.insert(Groupbox.Elements, Button)

        if Info.Idx then
            Buttons[Info.Idx] = Button
        else
            table.insert(Buttons, Button)
        end

        Button.AddKeyPicker = BaseAddons.__index.AddKeyPicker
        Button.AddSettings = BaseAddons.__index.AddSettings

        function Button:Destroy()
            Button.Destroyed = true

            if Button.Connections then
                for _, Connection in Button.Connections do
                    Connection:Disconnect()
                end
            end

            if Button.Addons then
                for Index = #Button.Addons, 1, -1 do
                    local Addon = table.remove(Button.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            if Button.TooltipTable then
                Button.TooltipTable:Destroy()
            end

            if Button.Tween then
                Button.Tween:Destroy()
            end

            if Button.SubButton then
                Button.SubButton:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Button)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)

            if Info.Idx then
                Buttons[Info.Idx] = nil
            else
                local BIdx = table.find(Buttons, Button)

                if BIdx then
                    table.remove(Buttons, BIdx)
                end
            end
        end

        return Button
    end

    function Funcs:AddCheckbox(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Toggle)

        local Groupbox = self
        local Container = Groupbox.Container

        local Toggle = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Value = Info.Default,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Risky = Info.Risky,
            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Addons = {},
            AnyKeyPickerPicking = false,

            Variant = "Checkbox",
            Type = "Toggle",

            Parent = Groupbox,
        }

        local Button = New("TextButton", {
            Active = not Toggle.Disabled,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            Text = "",
            Visible = Toggle.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(26, 0),
            Size = UDim2.new(1, -26, 1, 0),
            Text = Toggle.Text,
            TextSize = 14,
            TextTransparency = 0.4,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Button,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 6),
            Parent = Label,
        })

        local Checkbox = New("Frame", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromScale(1, 1),
            SizeConstraint = Enum.SizeConstraint.RelativeYY,
            Parent = Button,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Checkbox,
            })
        )

        local CheckboxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = Checkbox,
        })

        local CheckImage = Library:CreateIcon(CheckIcon, {
            ImageColor3 = "FontColor",
            ImageTransparency = 1,
            Position = UDim2.fromOffset(2, 2),
            Size = UDim2.new(1, -4, 1, -4),
            Parent = Checkbox,
        })

        function Toggle:UpdateColors()
            Toggle:Display()
        end

        function Toggle:Display()
            if Library.Unloaded then
                return
            end

            CheckboxStroke.Transparency = Toggle.Disabled and 0.5 or 0

            if Toggle.Disabled then
                Label.TextTransparency = 0.8
                SetIconProperties(CheckImage, { ImageTransparency = Toggle.Value and 0.8 or 1 })

                Checkbox.BackgroundColor3 = Library.Scheme.BackgroundColor
                Library.Registry[Checkbox].BackgroundColor3 = "BackgroundColor"

                return
            end

            TweenService:Create(Label, Library.TweenInfo, {
                TextTransparency = Toggle.Value and 0 or 0.4,
            }):Play()
            TweenIcon(CheckImage, { ImageTransparency = Toggle.Value and 0 or 1 })

            Checkbox.BackgroundColor3 = Library.Scheme.MainColor
            Library.Registry[Checkbox].BackgroundColor3 = "MainColor"
        end

        function Toggle:OnChanged(Func)
            Toggle.Changed = Func
        end

        function Toggle:RunChanged()
            if Toggle.Disabled then
                return
            end

            Library:SafeCallback(Toggle.Callback, Toggle.Value)
            Library:SafeCallback(Toggle.Changed, Toggle.Value)
        end

        function Toggle:SetValue(Value)
            Toggle.Value = Value
            Toggle:Display()

            for _, Addon in Toggle.Addons do
                if Addon.Type == "KeyPicker" and Addon.SyncToggleState then
                    Addon.Toggled = Toggle.Value
                    Addon:Update()
                end
            end

            if not Toggle.Disabled then
                Library:UpdateDependencyBoxes()
            end

            if not Toggle.AnyKeyPickerPicking then
                Toggle:RunChanged()
            end
        end

        function Toggle:SetDisabled(Disabled: boolean)
            Toggle.Disabled = Disabled

            if Toggle.TooltipTable then
                Toggle.TooltipTable.Disabled = Toggle.Disabled
            end

            Library:UpdateAddons(Toggle)

            Button.Active = not Toggle.Disabled
            Toggle:Display()

            Library:UpdateDependencyBoxes()
        end

        function Toggle:SetVisible(Visible: boolean)
            Toggle.Visible = Visible

            Button.Visible = Toggle.Visible
            QueueResize(Groupbox)
        end

        function Toggle:SetText(Text: string)
            Toggle.Text = Text
            Label.Text = Text
        end

        table.insert(Toggle.Connections, Button.MouseButton1Click:Connect(function()
            if Toggle.Disabled then
                return
            end

            Toggle:SetValue(not Toggle.Value)
        end))

        if typeof(Toggle.Tooltip) == "string" or typeof(Toggle.DisabledTooltip) == "string" then
            Toggle.TooltipTable = Library:AddTooltip(Toggle.Tooltip, Toggle.DisabledTooltip, Button)
            Toggle.TooltipTable.Disabled = Toggle.Disabled
        end

        if Toggle.Risky then
            Label.TextColor3 = Library.Scheme.RedColor
            Library.Registry[Label].TextColor3 = "RedColor"
        end

        Toggle:Display()
        QueueResize(Groupbox)

        Toggle.TextLabel = Label
        Toggle.Container = Container
        setmetatable(Toggle, BaseAddons)

        Toggle.Holder = Button
        table.insert(Groupbox.Elements, Toggle)

        Toggle.Default = Toggle.Value

        Toggles[Idx] = Toggle

        function Toggle:Destroy()
            Toggle.Destroyed = true

            if Toggle.Connections then
                for _, Connection in Toggle.Connections do
                    Connection:Disconnect()
                end
            end

            if Toggle.TooltipTable then
                Toggle.TooltipTable:Destroy()
            end

            if Button then
                Button:Destroy()
            end

            if Toggle.Addons then
                for Index = #Toggle.Addons, 1, -1 do
                    local Addon = table.remove(Toggle.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            local ElemIdx = table.find(Groupbox.Elements, Toggle)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Toggles[Idx] = nil
        end

        return Toggle
    end

    function Funcs:AddToggle(Idx, Info)
        if self.Destroyed then return nil end

        if Library.ForceCheckbox then
            return Funcs.AddCheckbox(self, Idx, Info)
        end

        Info = Library:Validate(Info, Templates.Toggle)

        local Groupbox = self
        local Container = Groupbox.Container

        local Toggle = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Value = Info.Default,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Risky = Info.Risky,
            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Addons = {},
            AnyKeyPickerPicking = false,

            Variant = "Switch",
            Type = "Toggle",

            Parent = Groupbox,
        }

        local Button = New("TextButton", {
            Active = not Toggle.Disabled,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            Text = "",
            Visible = Toggle.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, -38, 1, 0),
            Text = Toggle.Text,
            TextSize = 14,
            TextTransparency = 0.4,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Button,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 6),
            Parent = Label,
        })

        local Switch = New("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            BackgroundColor3 = "MainColor",
            Position = UDim2.fromScale(1, 0),
            Size = UDim2.fromOffset(32, 18),
            Parent = Button,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = Switch,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 2),
            PaddingLeft = UDim.new(0, 2),
            PaddingRight = UDim.new(0, 2),
            PaddingTop = UDim.new(0, 2),
            Parent = Switch,
        })
        local SwitchStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = Switch,
        })

        local Ball = New("Frame", {
            BackgroundColor3 = "FontColor",
            Size = UDim2.fromScale(1, 1),
            SizeConstraint = Enum.SizeConstraint.RelativeYY,
            Parent = Switch,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = Ball,
        })

        function Toggle:UpdateColors()
            Toggle:Display()
        end

        function Toggle:Display()
            if Library.Unloaded then
                return
            end

            local Offset = Toggle.Value and 1 or 0

            Switch.BackgroundTransparency = Toggle.Disabled and 0.75 or 0
            SwitchStroke.Transparency = Toggle.Disabled and 0.75 or 0

            Switch.BackgroundColor3 = Toggle.Value and Library.Scheme.AccentColor or Library.Scheme.MainColor
            SwitchStroke.Color = Toggle.Value and Library.Scheme.AccentColor or Library.Scheme.OutlineColor

            Library.Registry[Switch].BackgroundColor3 = Toggle.Value and "AccentColor" or "MainColor"
            Library.Registry[SwitchStroke].Color = Toggle.Value and "AccentColor" or "OutlineColor"

            if Toggle.Disabled then
                Label.TextTransparency = 0.8
                Ball.AnchorPoint = Vector2.new(Offset, 0)
                Ball.Position = UDim2.fromScale(Offset, 0)

                Ball.BackgroundColor3 = Library:GetDarkerColor(Library.Scheme.FontColor)
                Library.Registry[Ball].BackgroundColor3 = function()
                    return Library:GetDarkerColor(Library.Scheme.FontColor)
                end

                return
            end

            TweenService:Create(Label, Library.TweenInfo, {
                TextTransparency = Toggle.Value and 0 or 0.4,
            }):Play()
            TweenService:Create(Ball, Library.TweenInfo, {
                AnchorPoint = Vector2.new(Offset, 0),
                Position = UDim2.fromScale(Offset, 0),
            }):Play()

            Ball.BackgroundColor3 = Library.Scheme.FontColor
            Library.Registry[Ball].BackgroundColor3 = "FontColor"
        end

        function Toggle:OnChanged(Func)
            Toggle.Changed = Func
        end

        function Toggle:RunChanged()
            if Toggle.Disabled then
                return
            end

            Library:SafeCallback(Toggle.Callback, Toggle.Value)
            Library:SafeCallback(Toggle.Changed, Toggle.Value)
        end

        function Toggle:SetValue(Value)
            Toggle.Value = Value
            Toggle:Display()

            for _, Addon in Toggle.Addons do
                if Addon.Type == "KeyPicker" and Addon.SyncToggleState then
                    Addon.Toggled = Toggle.Value
                    Addon:Update()
                end
            end

            if not Toggle.Disabled then
                Library:UpdateDependencyBoxes()
            end

            if not Toggle.AnyKeyPickerPicking then
                Toggle:RunChanged()
            end
        end

        function Toggle:SetDisabled(Disabled: boolean)
            Toggle.Disabled = Disabled

            if Toggle.TooltipTable then
                Toggle.TooltipTable.Disabled = Toggle.Disabled
            end

            Library:UpdateAddons(Toggle)

            Button.Active = not Toggle.Disabled
            Toggle:Display()

            Library:UpdateDependencyBoxes()
        end

        function Toggle:SetVisible(Visible: boolean)
            Toggle.Visible = Visible

            Button.Visible = Toggle.Visible
            QueueResize(Groupbox)
        end

        function Toggle:SetText(Text: string)
            Toggle.Text = Text
            Label.Text = Text
        end

        table.insert(Toggle.Connections, Button.MouseButton1Click:Connect(function()
            if Toggle.Disabled then
                return
            end

            Toggle:SetValue(not Toggle.Value)
        end))

        if typeof(Toggle.Tooltip) == "string" or typeof(Toggle.DisabledTooltip) == "string" then
            Toggle.TooltipTable = Library:AddTooltip(Toggle.Tooltip, Toggle.DisabledTooltip, Button)
            Toggle.TooltipTable.Disabled = Toggle.Disabled
        end

        if Toggle.Risky then
            Label.TextColor3 = Library.Scheme.RedColor
            Library.Registry[Label].TextColor3 = "RedColor"
        end

        Toggle:Display()
        QueueResize(Groupbox)

        Toggle.TextLabel = Label
        Toggle.Container = Container
        setmetatable(Toggle, BaseAddons)

        Toggle.Holder = Button
        table.insert(Groupbox.Elements, Toggle)

        Toggle.Default = Toggle.Value

        Toggles[Idx] = Toggle

        function Toggle:Destroy()
            Toggle.Destroyed = true

            if Toggle.Connections then
                for _, Connection in Toggle.Connections do
                    Connection:Disconnect()
                end
            end

            if Toggle.TooltipTable then
                Toggle.TooltipTable:Destroy()
            end

            if Button then
                Button:Destroy()
            end

            if Toggle.Addons then
                for Index = #Toggle.Addons, 1, -1 do
                    local Addon = table.remove(Toggle.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            local ElemIdx = table.find(Groupbox.Elements, Toggle)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Toggles[Idx] = nil
        end

        return Toggle
    end

    function Funcs:AddInput(Idx, Info)
        if self.Destroyed then return nil end

        if typeof(Info) == "table" and (typeof(Info.VerifyValue) == "function" and Info.Finished ~= true) then
            Info.Finished = true
        end

        Info = Library:Validate(Info, Templates.Input)

        local Groupbox = self
        local Container = Groupbox.Container

        local Input = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Value = Info.Default,

            Finished = Info.Finished,
            Numeric = Info.Numeric,
            ClearTextOnFocus = Info.ClearTextOnFocus,
            ClearTextOnBlur = Info.ClearTextOnBlur,
            Placeholder = Info.Placeholder,
            AllowEmpty = Info.AllowEmpty,
            EmptyReset = Info.EmptyReset,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,
            VerifyValue = Info.VerifyValue,

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Addons = {},

            Holder = nil,
            Label = nil,
            Container = nil,

            Type = "Input",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 39),
            Visible = Input.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 14),
            Text = Input.Text,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Holder,
        })

        local Box = New("TextBox", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            ClearTextOnFocus = not Input.Disabled and Input.ClearTextOnFocus,
            PlaceholderText = Input.Placeholder,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 21),
            Text = Input.Value,
            TextEditable = not Input.Disabled,
            TextScaled = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        local BoxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = Box,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Box,
            })
        )

        function Input:UpdateColors()
            if Library.Unloaded then
                return
            end

            Label.TextTransparency = Input.Disabled and 0.8 or 0
            Box.TextTransparency = Input.Disabled and 0.8 or 0
            BoxStroke.Transparency = Input.Disabled and 0.5 or 0

            Box.BackgroundColor3 = Input.Disabled and Library.Scheme.BackgroundColor or Library.Scheme.MainColor
            Library.Registry[Box].BackgroundColor3 = Input.Disabled and "BackgroundColor" or "MainColor"
        end

        function Input:OnChanged(Func)
            Input.Changed = Func
        end

        function Input:RunChanged()
            if Input.Disabled then
                return
            end

            Library:SafeCallback(Input.Callback, Input.Value)
            Library:SafeCallback(Input.Changed, Input.Value)
        end

        function Input:SetValue(Text)
            if not Input.AllowEmpty and Trim(Text) == "" then
                Text = Input.EmptyReset
            end

            if Info.MaxLength and #Text > Info.MaxLength then
                Text = Text:sub(1, Info.MaxLength)
            end

            if Input.Numeric then
                if #tostring(Text) > 0 and not tonumber(Text) then
                    Text = Input.Value
                end
            end

            if typeof(Info.VerifyValue) == "function" and (Text ~= Input.EmptyReset and Info.VerifyValue(Text) ~= true) then
                Text = Input.EmptyReset
            end

            Input.Value = Text
            Box.Text = Text

            Input:RunChanged()
        end

        function Input:SetDisabled(Disabled: boolean)
            Input.Disabled = Disabled

            if Input.TooltipTable then
                Input.TooltipTable.Disabled = Input.Disabled
            end

            Box.ClearTextOnFocus = not Input.Disabled and Input.ClearTextOnFocus
            Box.TextEditable = not Input.Disabled
            Input:UpdateColors()

            Library:UpdateAddons(Input)
        end

        function Input:SetVisible(Visible: boolean)
            Input.Visible = Visible

            Holder.Visible = Input.Visible
            QueueResize(Groupbox)
        end

        function Input:SetText(Text: string)
            Input.Text = Text
            Label.Text = Text
        end

        if Input.Finished then
            table.insert(Input.Connections, Box.FocusLost:Connect(function(Enter)
                if not Enter then
                    if Input.ClearTextOnBlur then
                        Box.Text = Input.Value
                    end

                    return
                end

                Input:SetValue(Box.Text)
            end))
        else
            table.insert(Input.Connections, Box:GetPropertyChangedSignal("Text"):Connect(function()
                if Box.Text == Input.Value then return end
                if Input.Numeric and not tonumber(Box.Text) and IsNumberPrefix(Box.Text) then return end

                Input:SetValue(Box.Text)
            end))
        end

        table.insert(Input.Connections, Box.Focused:Connect(function()
            if Input.Disabled then
                return
            end

            Library.Registry[BoxStroke].Color = "AccentColor"
            TweenService:Create(BoxStroke, Library.TweenInfo, {
                Color = Library.Scheme.AccentColor,
            }):Play()
        end))

        table.insert(Input.Connections, Box.FocusLost:Connect(function()
            if Input.Disabled then
                return
            end

            if not Input.Finished and Box.Text ~= Input.Value then
                Box.Text = Input.Value
            end

            Library.Registry[BoxStroke].Color = "OutlineColor"
            TweenService:Create(BoxStroke, Library.TweenInfo, {
                Color = Library.Scheme.OutlineColor,
            }):Play()
        end))

        if typeof(Input.Tooltip) == "string" or typeof(Input.DisabledTooltip) == "string" then
            Input.TooltipTable = Library:AddTooltip(Input.Tooltip, Input.DisabledTooltip, Box)
            Input.TooltipTable.Disabled = Input.Disabled
        end

        QueueResize(Groupbox)

        Input.Holder = Holder
        Input.Label = Label
        Input.Container = Box

        Input.AddSettings = BaseAddons.__index.AddSettings
        table.insert(Groupbox.Elements, Input)

        Input.Default = Input.Value
        if typeof(Info.VerifyValue) == "function" and (Input.Default ~= Input.EmptyReset and Info.VerifyValue(Input.Default) ~= true) then
            Input:SetValue(Input.EmptyReset)
            Input.Default = Input.EmptyReset
        end

        Input:UpdateColors()
        Options[Idx] = Input

        function Input:Destroy()
            Input.Destroyed = true

            if Input.Connections then
                for _, Connection in Input.Connections do
                    Connection:Disconnect()
                end
            end

            if Input.Addons then
                for Index = #Input.Addons, 1, -1 do
                    local Addon = table.remove(Input.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            if Input.TooltipTable then
                Input.TooltipTable:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Input)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Options[Idx] = nil
        end

        return Input
    end

    function Funcs:AddSlider(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Slider)

        local Groupbox = self
        local Container = Groupbox.Container

        local Slider = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Value = Info.Default,

            Min = Info.Min,
            Max = Info.Max,

            Prefix = Info.Prefix,
            Suffix = Info.Suffix,
            Compact = Info.Compact,
            Rounding = Info.Rounding,
            HideMax = Info.HideMax,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            AllowRightClickInput = Info.AllowRightClickInput,

            Type = "Slider",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Compact and 15 or 33),
            Visible = Slider.Visible,
            Parent = Container,
        })

        local SliderLabel
        if not Info.Compact then
            SliderLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 14),
                Text = Slider.Text,
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Holder,
            })
        end

        local Bar = New("TextButton", {
            Active = not Slider.Disabled,
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 15),
            Text = "",
            Parent = Holder,
        })

        New("UIStroke", {
            Color = "OutlineColor",
            Parent = Bar,
        })

        local DisplayLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = "",
            TextSize = 14,
            ZIndex = Bar.ZIndex + 2,
            Parent = Bar,
        })
        New("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
            Color = GetTextStrokeColor,
            LineJoinMode = Enum.LineJoinMode.Miter,
            Parent = DisplayLabel,
        })

        local InputTextBox
        if Info.AllowRightClickInput then
            InputTextBox = New("TextBox", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = "",
                TextSize = 14,
                ZIndex = Bar.ZIndex + 3,
                Visible = false,
                ClearTextOnFocus = false,
                Parent = Bar,
            })
            New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                Color = GetTextStrokeColor,
                LineJoinMode = Enum.LineJoinMode.Miter,
                Parent = InputTextBox,
            })
        end

        local Fill = New("Frame", {
            BackgroundColor3 = "AccentColor",
            Size = UDim2.fromScale(0.5, 1),
            ZIndex = Bar.ZIndex + 1,
            Parent = Bar,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Bar,
            })
        )

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Fill,
            })
        )

        function Slider:UpdateColors()
            if Library.Unloaded then
                return
            end

            if SliderLabel then
                SliderLabel.TextTransparency = Slider.Disabled and 0.8 or 0
            end
            DisplayLabel.TextTransparency = Slider.Disabled and 0.8 or 0

            if Info.AllowRightClickInput then
                InputTextBox.TextTransparency = Slider.Disabled and 0.8 or 0
            end

            Fill.BackgroundColor3 = Slider.Disabled and Library.Scheme.OutlineColor or Library.Scheme.AccentColor
            Library.Registry[Fill].BackgroundColor3 = Slider.Disabled and "OutlineColor" or "AccentColor"
        end

        function Slider:Display()
            if Library.Unloaded then
                return
            end

            local CustomDisplayText = nil
            if Info.FormatDisplayValue then
                CustomDisplayText = Info.FormatDisplayValue(Slider, Slider.Value)
            end

            if CustomDisplayText then
                DisplayLabel.Text = tostring(CustomDisplayText)
            else
                if Info.Compact then
                    DisplayLabel.Text =
                        string.format("%s: %s%s%s", Slider.Text, Slider.Prefix, Slider.Value, Slider.Suffix)
                elseif Info.HideMax then
                    DisplayLabel.Text = string.format("%s%s%s", Slider.Prefix, Slider.Value, Slider.Suffix)
                else
                    DisplayLabel.Text = string.format(
                        "%s%s%s/%s%s%s",
                        Slider.Prefix,
                        Slider.Value,
                        Slider.Suffix,
                        Slider.Prefix,
                        Slider.Max,
                        Slider.Suffix
                    )
                end
            end

            local X = (Slider.Value - Slider.Min) / (Slider.Max - Slider.Min)
            Fill.Size = UDim2.fromScale(X, 1)
        end

        function Slider:OnChanged(Func)
            Slider.Changed = Func
        end

        function Slider:SetMax(Value)
            assert(Value > Slider.Min, "Max value cannot be less than the current min value.")

            Slider:SetValue(math.clamp(Slider.Value, Slider.Min, Value))
            Slider.Max = Value
            Slider:Display()
        end

        function Slider:SetMin(Value)
            assert(Value < Slider.Max, "Min value cannot be greater than the current max value.")

            Slider:SetValue(math.clamp(Slider.Value, Value, Slider.Max))
            Slider.Min = Value
            Slider:Display()
        end

        function Slider:RunChanged()
            if Slider.Disabled then
                return
            end

            Library:SafeCallback(Slider.Callback, Slider.Value)
            Library:SafeCallback(Slider.Changed, Slider.Value)
        end

        function Slider:SetValue(Str)
            local Num = tonumber(Str)
            if not Num or Num == Slider.Value then
                return
            end

            Num = math.clamp(Num, Slider.Min, Slider.Max)

            Slider.Value = Num
            Slider:Display()

            Slider:RunChanged()
        end

        function Slider:SetDisabled(Disabled: boolean)
            Slider.Disabled = Disabled

            if Slider.TooltipTable then
                Slider.TooltipTable.Disabled = Slider.Disabled
            end

            Bar.Active = not Slider.Disabled
            Slider:UpdateColors()
        end

        function Slider:SetVisible(Visible: boolean)
            Slider.Visible = Visible

            Holder.Visible = Slider.Visible
            QueueResize(Groupbox)
        end

        function Slider:SetText(Text: string)
            Slider.Text = Text
            if SliderLabel then
                SliderLabel.Text = Text
                return
            end
            Slider:Display()
        end

        function Slider:SetPrefix(Prefix: string)
            Slider.Prefix = Prefix
            Slider:Display()
        end

        function Slider:SetSuffix(Suffix: string)
            Slider.Suffix = Suffix
            Slider:Display()
        end

        if Info.AllowRightClickInput then
            local LastValidText = ""
            table.insert(Slider.Connections, InputTextBox:GetPropertyChangedSignal("Text"):Connect(function()
                local Text = InputTextBox.Text

                if #Text > 0 and not IsNumberPrefix(Text) then
                    InputTextBox.Text = LastValidText
                else
                    if Slider.Rounding == 0 and Text:find("%.") then
                        InputTextBox.Text = LastValidText
                        return
                    end

                    local Decimals = Text:match("%.(%d*)")
                    if Decimals and Slider.Rounding > 0 then
                        if #Decimals > Slider.Rounding then
                            InputTextBox.Text = LastValidText
                            return
                        end
                    end

                    LastValidText = Text
                end
            end))

            table.insert(Slider.Connections, InputTextBox.FocusLost:Connect(function()
                InputTextBox.Visible = false
                DisplayLabel.Visible = true

                local Num = tonumber(InputTextBox.Text)
                if not Num then
                    return
                end

                Num = Round(Num, Slider.Rounding)
                Slider:SetValue(Num)
            end))
        end

        local LastTap = 0
        table.insert(Slider.Connections, Bar.InputBegan:Connect(function(Input: InputObject)
            local ValidInput = IsClickInput(Input) or Input.UserInputType == Enum.UserInputType.MouseButton2
            if not ValidInput or Slider.Disabled then
                return
            end

            if Info.AllowRightClickInput then
                local IsRightClick = Input.UserInputType == Enum.UserInputType.MouseButton2
                local IsDoubleTap = false

                if Library.IsMobile and Input.UserInputType == Enum.UserInputType.Touch then
                    if tick() - LastTap < 0.3 then
                        IsDoubleTap = true
                    end

                    LastTap = tick()
                end

                if IsRightClick or IsDoubleTap then
                    InputTextBox.Text = tostring(Slider.Value)
                    InputTextBox.Visible = true
                    DisplayLabel.Visible = false

                    task.spawn(InputTextBox.CaptureFocus, InputTextBox)
                    return
                end
            end

            if not IsClickInput(Input) then
                return
            end

            if Library.ActiveTab then
                for _, Side in Library.ActiveTab.Sides do
                    Side.ScrollingEnabled = false
                end
            end

            if Library.ActiveLoading and Library.ActiveLoading.Sidebar then
                Library.ActiveLoading.Sidebar.Container.ScrollingEnabled = false
            end

            while IsDragInput(Input) and not Slider.Destroyed do
                local Location = Mouse.X
                local Scale = math.clamp((Location - Bar.AbsolutePosition.X) / Bar.AbsoluteSize.X, 0, 1)

                local OldValue = Slider.Value
                Slider.Value = Round(Slider.Min + ((Slider.Max - Slider.Min) * Scale), Slider.Rounding)

                Slider:Display()
                if Slider.Value ~= OldValue then
                    Slider:RunChanged()
                end

                RunService.RenderStepped:Wait()
            end

            if Library.ActiveTab then
                for _, Side in Library.ActiveTab.Sides do
                    Side.ScrollingEnabled = true
                end
            end

            if Library.ActiveLoading and Library.ActiveLoading.Sidebar then
                Library.ActiveLoading.Sidebar.Container.ScrollingEnabled = true
            end
        end))

        if typeof(Slider.Tooltip) == "string" or typeof(Slider.DisabledTooltip) == "string" then
            Slider.TooltipTable = Library:AddTooltip(Slider.Tooltip, Slider.DisabledTooltip, Bar)
            Slider.TooltipTable.Disabled = Slider.Disabled
        end

        Slider:UpdateColors()
        Slider:Display()
        QueueResize(Groupbox)

        Slider.Holder = Holder
        table.insert(Groupbox.Elements, Slider)

        Slider.Default = Slider.Value

        Options[Idx] = Slider

        function Slider:Destroy()
            Slider.Destroyed = true

            if Slider.Connections then
                for _, Connection in Slider.Connections do
                    Connection:Disconnect()
                end
            end

            if Slider.TooltipTable then
                Slider.TooltipTable:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Slider)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Options[Idx] = nil
        end

        return Slider
    end

    function Funcs:AddDropdown(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Dropdown)

        local Groupbox = self
        local Container = Groupbox.Container

        if Info.SpecialType == "Player" then
            Info.Values = GetPlayers(Info.ExcludeLocalPlayer)
            Info.AllowNull = true
        elseif Info.SpecialType == "Team" then
            Info.Values = GetTeams()
            Info.AllowNull = true
        end

        local Dropdown = {
            Connections = {},
            Destroyed = false,

            Text = typeof(Info.Text) == "string" and Info.Text or nil,

            Value = Info.Multi and {} or nil,
            Values = Info.Values,
            DisabledValues = Info.DisabledValues,
            ValueImages = Info.ValueImages,
            FormatValue = Info.FormatValue,
            FormatDisplayValue = Info.FormatDisplayValue,
            FormatListValue = Info.FormatListValue,

            Multi = Info.Multi,
            DragSelect = Info.Multi and not Library.IsMobile and Info.DragSelect == true,
            KeepDisabledValuePosition = Info.KeepDisabledValuePosition == true,

            SpecialType = Info.SpecialType,
            ExcludeLocalPlayer = Info.ExcludeLocalPlayer,
            EnablePlayerImages = Info.EnablePlayerImages,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Addons = {},

            Holder = nil,
            Label = nil,
            Container = nil,

            Type = "Dropdown",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Dropdown.Text and 39 or 21),
            Visible = Dropdown.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 14),
            Text = Dropdown.Text,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            Visible = not not Info.Text,
            ZIndex = 3,
            Parent = Holder,
        })

        local DisplayContainer = New("TextButton", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 21),
            Text = "",
            TextTransparency = 1,
            ZIndex = 2,
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 4),
            Parent = DisplayContainer,
        })

        local DisplayStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = DisplayContainer,
        })

        local DropdownCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = DisplayContainer,
        }); table.insert(Library.SpecificCorners, DropdownCorner)

        local DisplayImage = Library:CreateIcon(nil, {
            Position = UDim2.fromOffset(-4, 3),
            Size = UDim2.fromOffset(16, 16),
            ImageTransparency = 1,
            ZIndex = 2,
            Parent = DisplayContainer,
        })

        local DisplayButton = New("TextButton", {
            Active = not Dropdown.Disabled,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 21),
            Text = "---",
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 2,
            Parent = DisplayContainer,
        })

        local ArrowImage = Library:CreateIcon(ArrowIcon, {
            AnchorPoint = Vector2.new(1, 0.5),
            ImageColor3 = "FontColor",
            ImageTransparency = 0.5,
            Position = UDim2.fromScale(1, 0.5),
            Size = UDim2.fromOffset(16, 16),
            Parent = DisplayContainer,
        })

        local SearchBox
        if Info.Searchable then
            SearchBox = New("TextBox", {
                BackgroundTransparency = 1,
                PlaceholderText = "Search...",
                Position = UDim2.fromOffset(-8, 0),
                Size = UDim2.new(1, -12, 1, 0),
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Visible = false,
                Parent = DisplayButton,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 8),
                Parent = SearchBox,
            })

            table.insert(Dropdown.Connections, SearchBox.Focused:Connect(function()
                Library.Registry[DisplayStroke].Color = "AccentColor"
                TweenService:Create(DisplayStroke, Library.TweenInfo, {
                    Color = Library.Scheme.AccentColor,
                }):Play()
            end))

            table.insert(Dropdown.Connections, SearchBox.FocusLost:Connect(function()
                Library.Registry[DisplayStroke].Color = "OutlineColor"
                TweenService:Create(DisplayStroke, Library.TweenInfo, {
                    Color = Library.Scheme.OutlineColor,
                }):Play()
            end))
        end

        local GetValueImage = function(Value, RawValue)
            if not Value then
                return nil
            end

            local ValueImage = nil
            if Dropdown.SpecialType == "Player" and Dropdown.EnablePlayerImages == true then
                local PlayerValue = Value
                if typeof(PlayerValue) ~= "Instance" and RawValue ~= nil then
                    PlayerValue = RawValue
                end

                if typeof(PlayerValue) == "Instance" and PlayerValue:IsA("Player") then
                    ValueImage = { Url = string.format("rbxthumb://type=AvatarHeadShot&id=%s&w=48&h=48", tostring(PlayerValue.UserId)) }
                end
            end

            if Dropdown.ValueImages then
                local IconRef = Dropdown.ValueImages[Value]
                if IconRef == nil and RawValue ~= nil then
                    IconRef = Dropdown.ValueImages[RawValue]
                end

                if IconRef then
                    ValueImage = Library:GetCustomIcon(IconRef)
                end
            end

            return ValueImage
        end

        local function GetAlignedWidth()
            local Left = math.floor(DisplayContainer.AbsolutePosition.X + 0.5)
            local Right = math.floor(DisplayContainer.AbsolutePosition.X + DisplayContainer.AbsoluteSize.X + 0.5)

            return (Right - Left) / Library.DPIScale
        end

        local MenuTable
        MenuTable = Library:AddContextMenu(
            DisplayContainer,
            function()
                return UDim2.new(ToUDim(GetAlignedWidth(), MenuTable.Menu.Parent.AbsoluteSize.X), UDim.new())
            end,
            function()
                return { 0.5, DisplayContainer.AbsoluteSize.Y + 1.5 }
            end,
            2,
            function(Active: boolean)
                DisplayButton.TextTransparency = (Active and SearchBox) and 1 or 0

                SetIconProperties(ArrowImage, { ImageTransparency = Active and 0 or 0.5, Rotation = Active and 180 or 0 })

                if SearchBox then
                    SearchBox.Text = ""
                    SearchBox.Visible = Active
                end

                local Half = UDim.new(0, Library.CornerRadius / 2)
                local Zero = UDim.new(0, 0)

                DropdownCorner.TopLeftRadius = Half
                DropdownCorner.TopRightRadius = Half
                DropdownCorner.BottomRightRadius = Active and Zero or Half
                DropdownCorner.BottomLeftRadius = Active and Zero or Half

                local MenuCorner = MenuTable and MenuTable.Corner
                if MenuCorner then
                    MenuCorner.TopLeftRadius = Zero
                    MenuCorner.TopRightRadius = Zero
                    MenuCorner.BottomRightRadius = Half
                    MenuCorner.BottomLeftRadius = Half
                end
            end,
            false,
            "bottom",
            "Dropdown"
        )
        Dropdown.Menu = MenuTable

        local ItemHeight = 21
        local PoolSize = math.max(1, Info.MaxVisibleDropdownItems + 2)
        local Pool = {}
        local FilteredEntries = {}
        local TextWidths = {}

        local function GetListWidth()
            local Width = GetAlignedWidth()
            if not Info.AutoWidth then
                return Width
            end

            for _, Entry in FilteredEntries do
                local TextWidth = TextWidths[Entry.FormattedValue]
                if not TextWidth then
                    TextWidth = Library:GetTextBounds(Entry.FormattedValue, Library.Scheme.Font, 14)
                    TextWidths[Entry.FormattedValue] = TextWidth
                end

                local Extra = 16
                if Entry.ValueImage then
                    Extra += 18
                end

                if Entry.IsDivider and Entry.Title then
                    Extra += 40
                end

                Width = math.max(Width, math.ceil(TextWidth + Extra))
            end

            return Width
        end

        function Dropdown:RecalculateListSize(Count)
            local ItemCount = Count or #FilteredEntries
            local Y = math.clamp(ItemCount * ItemHeight, 0, Info.MaxVisibleDropdownItems * ItemHeight)

            MenuTable.Menu.CanvasSize = UDim2.fromOffset(0, ItemCount * ItemHeight)
            MenuTable.Menu.ScrollBarThickness = ItemCount * ItemHeight > Y and 2 or 0

            MenuTable:SetSize(function()
                return UDim2.new(ToUDim(GetListWidth(), MenuTable.Menu.Parent.AbsoluteSize.X), UDim.new(0, Y))
            end)
        end

        function Dropdown:UpdateColors()
            if Library.Unloaded then
                return
            end

            Label.TextTransparency = Dropdown.Disabled and 0.8 or 0
            DisplayButton.TextTransparency = Dropdown.Disabled and 0.8 or 0
            SetIconProperties(DisplayImage, { ImageTransparency = Dropdown.Disabled and 0.8 or 0 })
            SetIconProperties(ArrowImage, { ImageTransparency = Dropdown.Disabled and 0.8 or MenuTable.Active and 0 or 0.5 })
        end

        function Dropdown:Display()
            if Library.Unloaded then
                return
            end

            local Str = ""
            local ValueImage = nil
            local IsDictionary = not IsSequentialArray(Dropdown.Values)
            local FormatDisplayValue = Dropdown.FormatDisplayValue or Dropdown.FormatValue

            if Info.Multi then
                for Key, RawValue in Dropdown.Values do
                    local Value = IsDictionary and Key or RawValue

                    if not IsDropdownDivider(RawValue) and Dropdown.Value[Value] then
                        if not ValueImage then
                            ValueImage = GetValueImage(Value, RawValue)
                        end

                        Str = Str
                            .. (FormatDisplayValue and tostring(FormatDisplayValue(RawValue)) or tostring(RawValue))
                            .. ", "
                    end
                end

                Str = Str:sub(1, #Str - 2)
            else
                local DisplayValue = Dropdown.Value
                if IsDictionary and Dropdown.Value ~= nil then
                    DisplayValue = Dropdown.Values[Dropdown.Value]
                end

                ValueImage = GetValueImage(Dropdown.Value, DisplayValue)
                Str = DisplayValue and tostring(DisplayValue) or ""

                if Str ~= "" and FormatDisplayValue then
                    Str = tostring(FormatDisplayValue(Str))
                end
            end

            local PlainStr = Str:gsub("<[^>]*>", "")
            if utf8.len(PlainStr) and utf8.len(PlainStr) > 25 then
                Str = PlainStr:sub(1, utf8.offset(PlainStr, 23) - 1) .. "..."
            end

            DisplayButton.Text = (Str == "" and "---" or Str)

            DisplayImage = Library:ApplyIcon(DisplayImage, ValueImage)
            SetIconProperties(DisplayImage, { ImageTransparency = if ValueImage then 0 else 1 })

            DisplayButton.Size = ValueImage and UDim2.new(1, -8, 0, 21) or UDim2.new(1, 0, 0, 21)
            DisplayButton.Position = ValueImage and UDim2.fromOffset(14, 0) or UDim2.fromOffset(0, 0)
        end

        function Dropdown:OnChanged(Func)
            Dropdown.Changed = Func
        end

        function Dropdown:GetActiveValues(ReturnCount)
            local Table = {}

            if Info.Multi then
                for Value, _ in Dropdown.Value do
                    table.insert(Table, Value)
                end
            else
                if Dropdown.Value then
                    table.insert(Table, Dropdown.Value)
                end
            end

            return ReturnCount == true and GetTableSize(Table) or Table
        end

        local DragSelecting = false
        local DragStartIndex = nil
        local DragPrevMin = nil
        local DragPrevMax = nil
        local DragLastIndex = nil
        local DragInitialValues = {}
        local DragInputEndedConn = nil
        local DragInputChangedConn = nil

        local function RecomputeFilteredEntries()
            local Values = Dropdown.Values
            local DisabledValues = Dropdown.DisabledValues
            local IsDictionary = not IsSequentialArray(Values)
            local FormatListValue = Dropdown.FormatListValue or Dropdown.FormatValue

            --// Fuzzy-match dropdown values the same way the sidebar search
            --// does, so e.g. "clr" can find "Clear Inventory" in a list \\--
            local SearchQuery = SearchBox and NormalizeSearch(LowerText(SearchBox.Text)) or ""
            local IsSearching = SearchQuery ~= ""

            local Keys = {}
            for Key in Values do
                table.insert(Keys, Key)
            end

            if not IsDictionary then
                table.sort(Keys)
            end

            local Groups = { { Items = {} } }
            local Count = 0

            for _, Key in Keys do
                local RawValue = Values[Key]

                if IsDropdownDivider(RawValue) then
                    if not IsDictionary then
                        local Title = RawValue.Title and tostring(RawValue.Title) or nil

                        table.insert(Groups, {
                            Divider = {
                                IsDivider = true,
                                Title = Title,
                                FormattedValue = Title or "",
                            },
                            Items = {},
                        })
                    end

                    continue
                end

                local Value = IsDictionary and Key or RawValue
                local FormattedValue = tostring(FormatListValue and FormatListValue(RawValue) or RawValue)

                local MatchScore = 0
                if IsSearching then
                    local Matched, Score = FuzzyScore(LowerText((FormattedValue:gsub("<[^>]*>", ""))), SearchQuery)
                    if not Matched then
                        continue
                    end
                    MatchScore = Score
                end

                local IsDisabled = table.find(DisabledValues, Value) ~= nil
                    or (RawValue ~= nil and RawValue ~= Value and table.find(DisabledValues, RawValue) ~= nil)

                local Entry = {
                    Value = Value,
                    RawValue = RawValue,
                    FormattedValue = FormattedValue,
                    IsDisabled = IsDisabled,
                    ValueImage = GetValueImage(Value, RawValue),
                    MatchScore = MatchScore,
                    Order = Count + 1,
                }

                Count += 1
                table.insert(Groups[#Groups].Items, Entry)
            end

            table.clear(FilteredEntries)

            for _, Group in Groups do
                local Items = Group.Items
                if IsSearching then
                    if #Items == 0 then
                        continue
                    end

                    --// Best matches first; ties fall back to original order \\--
                    table.sort(Items, function(A, B)
                        if A.MatchScore ~= B.MatchScore then
                            return A.MatchScore > B.MatchScore
                        end
                        return A.Order < B.Order
                    end)
                end

                if Group.Divider then
                    table.insert(FilteredEntries, Group.Divider)
                end

                if Dropdown.KeepDisabledValuePosition then
                    for _, Entry in Items do
                        table.insert(FilteredEntries, Entry)
                    end

                    continue
                end

                for _, Entry in Items do
                    if not Entry.IsDisabled then
                        table.insert(FilteredEntries, Entry)
                    end
                end

                for _, Entry in Items do
                    if Entry.IsDisabled then
                        table.insert(FilteredEntries, Entry)
                    end
                end
            end
        end

        local function GetFirstVisibleIndex()
            local Total = #FilteredEntries
            if Total <= PoolSize then
                return 1
            end

            local MaxFirst = Total - PoolSize + 1
            local ScrollY = MenuTable.Menu.CanvasPosition.Y / Library.DPIScale
            local Index = math.floor(ScrollY / ItemHeight) + 1
            return math.clamp(Index, 1, MaxFirst)
        end

        function Dropdown:RefreshPool()
            local Total = #FilteredEntries
            local First = GetFirstVisibleIndex()

            for SlotIndex, Row in Pool do
                local DataIndex = First + SlotIndex - 1
                local Entry = FilteredEntries[DataIndex]

                Row.Entry = Entry
                Row.Index = Entry and DataIndex or nil

                if not Entry then
                    Row.Container.Visible = false
                    continue
                end

                Row.Container.Visible = true
                Row.Container.Position = UDim2.fromOffset(0, (DataIndex - 1) * ItemHeight)

                local IsLast = DataIndex == Total
                Row.Corner.BottomRightRadius = IsLast and UDim.new(0, Library.CornerRadius / 2) or UDim.new(0, 0)
                Row.Corner.BottomLeftRadius = IsLast and UDim.new(0, Library.CornerRadius / 2) or UDim.new(0, 0)

                Row.Button.Text = Entry.FormattedValue
                Row.Button.TextXAlignment = Entry.IsDivider and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
                Row.LeftLine.Visible = Entry.IsDivider == true
                Row.RightLine.Visible = Entry.IsDivider == true and Entry.Title ~= nil

                if Entry.IsDivider then
                    Row.Image.Visible = false
                    Row.Button.Size = UDim2.new(1, 0, 0, ItemHeight - 1)
                    Row.Button.Position = UDim2.fromOffset(0, 0)

                    if Entry.Title then
                        local TitleWidth = Library:GetTextBounds(Entry.Title, Library.Scheme.Font, 14)
                        local HalfWidth = TitleWidth // 2 + 10

                        Row.LeftLine.Size = UDim2.new(0.5, -7 - HalfWidth, 0, 2)
                        Row.RightLine.Size = UDim2.new(0.5, -7 - HalfWidth, 0, 2)
                    else
                        Row.LeftLine.Size = UDim2.new(1, -14, 0, 2)
                    end

                    Row:UpdateButton()
                    continue
                end

                if Entry.ValueImage then
                    Row.Image = Library:ApplyIcon(Row.Image, Entry.ValueImage)
                    Row.Image.Visible = true
                    Row.Button.Size = UDim2.new(1, -18, 0, ItemHeight)
                    Row.Button.Position = UDim2.fromOffset(18, 0)
                else
                    Row.Image.Visible = false
                    Row.Button.Size = UDim2.new(1, 0, 0, ItemHeight)
                    Row.Button.Position = UDim2.fromOffset(0, 0)
                end

                Row:UpdateButton()
            end
        end

        function Dropdown:RunChanged()
            if Dropdown.Disabled then
                return
            end

            Library:SafeCallback(Dropdown.Callback, Dropdown.Value)
            Library:SafeCallback(Dropdown.Changed, Dropdown.Value)
        end

        local function StopDragSelect()
            DragSelecting = false
            DragStartIndex = nil
            DragPrevMin = nil
            DragPrevMax = nil
            DragLastIndex = nil
            table.clear(DragInitialValues)

            if DragInputEndedConn then
                DragInputEndedConn:Disconnect()
                DragInputEndedConn = nil
            end

            if DragInputChangedConn then
                DragInputChangedConn:Disconnect()
                DragInputChangedConn = nil
            end
        end

        local DragActiveCount = 0

        local function ApplyDragIndex(Index, InRange)
            local Entry = FilteredEntries[Index]
            if not Entry or Entry.IsDisabled or Entry.IsDivider then
                return
            end

            local Try = DragInitialValues[Entry.Value]
            if InRange then
                Try = not Try
            end

            local WantActive = Try and true or false
            local IsActive = Dropdown.Value[Entry.Value] and true or false
            if WantActive == IsActive then
                return
            end

            if not WantActive and DragActiveCount == 1 and not Info.AllowNull then
                return
            end

            Dropdown.Value[Entry.Value] = WantActive and true or nil
            DragActiveCount += WantActive and 1 or -1
        end

        local function ApplyDragRange(From, To, InRange)
            for Index = From, To do
                ApplyDragIndex(Index, InRange)
            end
        end

        local function UpdateDrag(CurrentIndex)
            if CurrentIndex == nil or CurrentIndex == DragLastIndex then
                return
            end

            DragLastIndex = CurrentIndex

            local Min = math.min(DragStartIndex, CurrentIndex)
            local Max = math.max(DragStartIndex, CurrentIndex)
            DragActiveCount = Dropdown:GetActiveValues(true)

            if DragPrevMin == nil then
                ApplyDragRange(Min, Max, true)
            else
                if DragPrevMin < Min then
                    ApplyDragRange(DragPrevMin, Min - 1, false)
                end
                if DragPrevMax > Max then
                    ApplyDragRange(Max + 1, DragPrevMax, false)
                end
                if Min < DragPrevMin then
                    ApplyDragRange(Min, DragPrevMin - 1, true)
                end
                if Max > DragPrevMax then
                    ApplyDragRange(DragPrevMax + 1, Max, true)
                end
            end

            DragPrevMin = Min
            DragPrevMax = Max

            for _, OtherRow in Pool do
                OtherRow:UpdateButton()
            end
        end

        local function CreatePoolRow()
            local Row = {
                Entry = nil,
                Index = nil
            }

            local Container = New("Frame", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, ItemHeight),
                Visible = false,
                Parent = MenuTable.Menu,
            })

            local Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, 0),
                BottomRightRadius = UDim.new(0, 0),
                BottomLeftRadius = UDim.new(0, 0),
                Parent = Container,
            }); table.insert(Library.SpecificCorners, Corner)

            local Image = Library:CreateIcon(nil, {
                ImageTransparency = 0.5,
                Size = UDim2.fromOffset(16, 16),
                Position = UDim2.fromOffset(4, 3),
                Visible = false,
                Parent = Container,
            })

            local Button = New("TextButton", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, ItemHeight),
                RichText = true,
                Text = "",
                TextSize = 14,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Container,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 7),
                PaddingRight = UDim.new(0, 7),
                Parent = Button,
            })

            local LeftLine = New("Frame", {
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 1,
                Position = UDim2.fromOffset(7, (ItemHeight - 1) / 2 - 1),
                Visible = false,
                Parent = Container,
            })

            local RightLine = New("Frame", {
                AnchorPoint = Vector2.new(1, 0),
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 1,
                Position = UDim2.new(1, -7, 0, (ItemHeight - 1) / 2 - 1),
                Visible = false,
                Parent = Container,
            })

            Row.Container = Container
            Row.Corner = Corner
            Row.Image = Image
            Row.Button = Button
            Row.LeftLine = LeftLine
            Row.RightLine = RightLine

            function Row:UpdateButton()
                local Entry = Row.Entry
                if not Entry then
                    return
                end

                if Entry.IsDivider then
                    Row.Selected = false
                    Container.BackgroundTransparency = 1
                    Button.TextTransparency = 0.5
                    return
                end

                local Selected
                if Info.Multi then
                    Selected = Dropdown.Value[Entry.Value]
                else
                    Selected = Dropdown.Value == Entry.Value
                end

                Row.Selected = Selected and true or false

                Container.BackgroundTransparency = Selected and 0 or 1
                Button.TextTransparency = Entry.IsDisabled and 0.8 or Selected and 0 or 0.5

                if Entry.ValueImage then
                    SetIconProperties(Row.Image, { ImageTransparency = Entry.IsDisabled and 0.8 or Selected and 0 or 0.5 })
                end
            end

            table.insert(Dropdown.Connections, Button.MouseButton1Click:Connect(function()
                local Entry = Row.Entry
                if not Entry or Entry.IsDisabled or Entry.IsDivider or DragSelecting then
                    return
                end

                local Selected
                if Info.Multi then
                    Selected = Dropdown.Value[Entry.Value]
                else
                    Selected = Dropdown.Value == Entry.Value
                end

                local Try = not Selected
                if not (Dropdown:GetActiveValues(true) == 1 and not Try and not Info.AllowNull) then
                    Selected = Try
                    if Info.Multi then
                        Dropdown.Value[Entry.Value] = Selected and true or nil
                    else
                        Dropdown.Value = Selected and Entry.Value or nil
                    end

                    for _, OtherRow in Pool do
                        OtherRow:UpdateButton()
                    end
                end

                Row:UpdateButton()
                Dropdown:Display()

                Library:UpdateDependencyBoxes()
                Dropdown:RunChanged()
            end))

            table.insert(Dropdown.Connections, Button.MouseEnter:Connect(function()
                local Entry = Row.Entry
                if not Entry or Entry.IsDisabled or Entry.IsDivider then
                    return
                end

                if Row.Selected then
                    return
                end

                TweenService:Create(Container, Library.TweenInfo, {
                    BackgroundTransparency = 0.85,
                }):Play()
                TweenService:Create(Button, Library.TweenInfo, {
                    TextTransparency = 0.25,
                }):Play()

                TweenIcon(Row.Image, { ImageTransparency = 0.25 })
            end))

            table.insert(Dropdown.Connections, Button.MouseLeave:Connect(function()
                local Entry = Row.Entry
                if not Entry or Entry.IsDisabled or Entry.IsDivider then
                    return
                end

                if Row.Selected then
                    return
                end

                TweenService:Create(Container, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                }):Play()
                TweenService:Create(Button, Library.TweenInfo, {
                    TextTransparency = 0.5,
                }):Play()

                TweenIcon(Row.Image, { ImageTransparency = 0.5 })
            end))

            table.insert(Dropdown.Connections, Button.InputBegan:Connect(function(StartInput)
                if not (Info.Multi and Dropdown.DragSelect and not Library.IsMobile) then
                    return
                end

                local Entry = Row.Entry
                if not Entry or Entry.IsDisabled or Entry.IsDivider then
                    return
                end

                if not IsMouseInput(StartInput) then
                    return
                end

                DragSelecting = true
                DragStartIndex = Row.Index
                table.clear(DragInitialValues)

                for _, FilteredEntry in FilteredEntries do
                    if FilteredEntry.IsDivider then continue end
                    DragInitialValues[FilteredEntry.Value] = Dropdown.Value[FilteredEntry.Value]
                end

                UpdateDrag(Row.Index)

                if DragInputEndedConn then DragInputEndedConn:Disconnect() end
                if DragInputChangedConn then DragInputChangedConn:Disconnect() end

                DragInputChangedConn = Library:GiveSignal(UserInputService.InputChanged:Connect(function(ChangeInput)
                    if not IsMovementInput(ChangeInput) and ChangeInput ~= StartInput then
                        return
                    end

                    local Pos = ChangeInput.Position
                    for _, OtherRow in Pool do
                        if OtherRow.Entry and Library:MouseIsOverFrame(OtherRow.Button, Pos) then
                            UpdateDrag(OtherRow.Index)
                            break
                        end
                    end
                end))

                DragInputEndedConn = Library:GiveSignal(UserInputService.InputEnded:Connect(function(EndInput)
                    if EndInput ~= StartInput and not (IsMouseInput(EndInput) and EndInput.UserInputType == StartInput.UserInputType) then
                        return
                    end

                    Dropdown:Display()
                    Library:UpdateDependencyBoxes()
                    Dropdown:RunChanged()

                    StopDragSelect()
                end))

                table.insert(Dropdown.Connections, DragInputEndedConn)
                table.insert(Dropdown.Connections, DragInputChangedConn)
            end))

            return Row
        end

        function Dropdown:BuildDropdownList()
            StopDragSelect()

            RecomputeFilteredEntries()

            if MenuTable.Menu.CanvasPosition ~= Vector2.zero then
                MenuTable.Menu.CanvasPosition = Vector2.zero
            end

            Dropdown:RefreshPool()
            Dropdown:RecalculateListSize(#FilteredEntries)
        end

        local EnsurePool = function()
            if #Pool > 0 then
                return
            end

            for _ = 1, PoolSize do
                table.insert(Pool, CreatePoolRow())
            end

            Dropdown:RefreshPool()
        end

        table.insert(Dropdown.Connections, MenuTable.Menu:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
            Dropdown:RefreshPool()
        end))

        local function ValueExists(Val)
            if IsDropdownDivider(Val) then
                return false
            end

            if IsSequentialArray(Dropdown.Values) then
                for _, Existing in Dropdown.Values do
                    if Existing == Val then
                        return true
                    end
                end

                return false
            end

            return Dropdown.Values[Val] ~= nil
        end

        function Dropdown:SetValue(Value)
            if Info.Multi then
                if typeof(Value) == "string" then
                    Value = if Value == "" then {} else { [Value] = true }
                end

                local Table = {}

                for Val, Active in Value or {} do
                    if typeof(Active) ~= "boolean" then
                        Table[Active] = true
                    elseif Active and ValueExists(Val) then
                        Table[Val] = true
                    end
                end

                Dropdown.Value = Table
            else
                if ValueExists(Value) then
                    Dropdown.Value = Value
                elseif not Value then
                    Dropdown.Value = nil
                end
            end

            Dropdown:Display()
            for _, Row in Pool do
                Row:UpdateButton()
            end

            if not Dropdown.Disabled then
                Library:UpdateDependencyBoxes()
            end

            Dropdown:RunChanged()
        end

        function Dropdown:SetValues(Values)
            Dropdown.Values = Values

            local Changed = false
            if Info.Multi then
                for Val in Dropdown.Value do
                    if not ValueExists(Val) then
                        Dropdown.Value[Val] = nil
                        Changed = true
                    end
                end

            elseif Dropdown.Value ~= nil and not ValueExists(Dropdown.Value) then
                Dropdown.Value = nil
                Changed = true
            end

            Dropdown:BuildDropdownList()
            Dropdown:Display()

            if Changed and not Dropdown.Disabled then
                Library:UpdateDependencyBoxes()
            end

            if Changed then
                Dropdown:RunChanged()
            end
        end

        function Dropdown:AddValues(Values)
            if typeof(Values) ~= "table" and typeof(Values) ~= "string" then
                return
            end

            local IsDictionary = not IsSequentialArray(Dropdown.Values)
            if IsDictionary then
                if typeof(Values) == "string" then
                    Dropdown.Values[Values] = Values

                elseif IsSequentialArray(Values) then
                    for _, Val in Values do
                        Dropdown.Values[Val] = Val
                    end

                else
                    for Key, Val in Values do
                        Dropdown.Values[Key] = Val
                    end
                end
            else
                if typeof(Values) == "table" then
                    for _, Val in Values do
                        table.insert(Dropdown.Values, Val)
                    end
                else
                    table.insert(Dropdown.Values, Values)
                end
            end

            Dropdown:BuildDropdownList()
        end

        function Dropdown:SetDisabledValues(DisabledValues)
            Dropdown.DisabledValues = DisabledValues
            Dropdown:BuildDropdownList()
        end

        function Dropdown:AddDisabledValues(DisabledValues)
            if typeof(DisabledValues) == "table" then
                for _, val in DisabledValues do
                    table.insert(Dropdown.DisabledValues, val)
                end
            elseif typeof(DisabledValues) == "string" then
                table.insert(Dropdown.DisabledValues, DisabledValues)
            else
                return
            end

            Dropdown:BuildDropdownList()
        end

        function Dropdown:SetValueImages(ValueImages)
            if typeof(ValueImages) ~= "table" then
                return
            end

            Dropdown.ValueImages = ValueImages
            Dropdown:BuildDropdownList()
        end

        function Dropdown:AddValueImages(ValueImages)
            if typeof(ValueImages) ~= "table" then
                return
            end

            for key, val in ValueImages do
                Dropdown.ValueImages[key] = val
            end

            Dropdown:BuildDropdownList()
        end

        function Dropdown:SetDisabled(Disabled: boolean)
            Dropdown.Disabled = Disabled

            if Dropdown.TooltipTable then
                Dropdown.TooltipTable.Disabled = Dropdown.Disabled
            end

            MenuTable:Close()
            DisplayButton.Active = not Dropdown.Disabled
            Dropdown:UpdateColors()
            Library:UpdateAddons(Dropdown)

            Library:UpdateDependencyBoxes()
        end

        function Dropdown:SetVisible(Visible: boolean)
            Dropdown.Visible = Visible

            Holder.Visible = Dropdown.Visible
            QueueResize(Groupbox)
        end

        function Dropdown:SetText(Text: string)
            Dropdown.Text = Text
            Holder.Size = UDim2.new(1, 0, 0, Text and 39 or 21)

            Label.Text = Text and Text or ""
            Label.Visible = not not Text
        end

        function Dropdown:SetDragSelect(Value: boolean)
            if not Info.Multi or Library.IsMobile then
                Value = false
            end

            Dropdown.DragSelect = Value == true
            Dropdown:BuildDropdownList()
        end

        local ToggleDropdown = function()
            if Dropdown.Disabled then
                return
            end

            EnsurePool()
            MenuTable:Toggle()
        end

        table.insert(Dropdown.Connections, DisplayContainer.MouseButton1Click:Connect(ToggleDropdown))
        table.insert(Dropdown.Connections, DisplayButton.MouseButton1Click:Connect(ToggleDropdown))

        if SearchBox then
            table.insert(Dropdown.Connections, SearchBox:GetPropertyChangedSignal("Text"):Connect(Dropdown.BuildDropdownList))
        end

        local Defaults = (function()
            local Resolved = {}
            local Default = Info.Default
            if Default == nil then
                return Resolved
            end

            local IsDictionary = not IsSequentialArray(Dropdown.Values)
            local function ResolveOne(Candidate)
                if IsDictionary then
                    return Dropdown.Values[Candidate] ~= nil and Candidate or nil
                end

                for _, Existing in Dropdown.Values do
                    if Existing == Candidate then
                        return Existing
                    end
                end

                return nil
            end

            local DefaultType = typeof(Default)
            if DefaultType == "string" then
                local Value = ResolveOne(Default)
                if Value ~= nil then
                    table.insert(Resolved, Value)
                end

            elseif DefaultType == "table" then
                for _, Candidate in Default do
                    local Value = ResolveOne(Candidate)
                    if Value ~= nil then
                        table.insert(Resolved, Value)
                    end
                end

            elseif Dropdown.Values[Default] ~= nil and not IsDropdownDivider(Dropdown.Values[Default]) then
                table.insert(Resolved, IsDictionary and Default or Dropdown.Values[Default])
            end

            return Resolved
        end)()

        for _, SelectValue in Defaults do
            if Info.Multi then
                Dropdown.Value[SelectValue] = true
            else
                Dropdown.Value = SelectValue
                break
            end
        end

        if typeof(Dropdown.Tooltip) == "string" or typeof(Dropdown.DisabledTooltip) == "string" then
            Dropdown.TooltipTable = Library:AddTooltip(Dropdown.Tooltip, Dropdown.DisabledTooltip, DisplayContainer)
            Dropdown.TooltipTable.Disabled = Dropdown.Disabled
        end

        Dropdown:UpdateColors()
        Dropdown:Display()
        Dropdown:BuildDropdownList()
        QueueResize(Groupbox)

        Dropdown.Holder = Holder
        Dropdown.Label = Label
        Dropdown.Container = DisplayContainer

        Dropdown.AddSettings = BaseAddons.__index.AddSettings
        table.insert(Groupbox.Elements, Dropdown)

        Dropdown.Default = Defaults
        Dropdown.DefaultValues = Dropdown.Values

        Options[Idx] = Dropdown

        function Dropdown:Destroy()
            Dropdown.Destroyed = true

            StopDragSelect()

            if Dropdown.Connections then
                for _, Connection in Dropdown.Connections do
                    Connection:Disconnect()
                end
            end

            if Dropdown.Addons then
                for Index = #Dropdown.Addons, 1, -1 do
                    local Addon = table.remove(Dropdown.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            if Dropdown.TooltipTable then
                Dropdown.TooltipTable:Destroy()
            end

            if MenuTable then
                MenuTable:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Dropdown)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Options[Idx] = nil
        end

        return Dropdown
    end

    function Funcs:AddViewport(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Viewport)

        local Groupbox = self
        local Container = Groupbox.Container

        local Dragging, Pinching = false, false
        local LastMousePos, LastPinchDist = nil, 0

        local ViewportObject = Info.Object
        if Info.Clone and typeof(Info.Object) == "Instance" then
            if Info.Object.Archivable then
                ViewportObject = ViewportObject:Clone()
            else
                Info.Object.Archivable = true
                ViewportObject = ViewportObject:Clone()
                Info.Object.Archivable = false
            end
        end

        local Viewport = {
            Connections = {},
            Destroyed = false,

            Object = ViewportObject :: PVInstance,
            Camera = if not Info.Camera then Instance.new("Camera") else Info.Camera,
            Interactive = Info.Interactive,
            AutoFocus = Info.AutoFocus,
            Visible = Info.Visible,
            Type = "Viewport",
        }

        assert(
            typeof(Viewport.Object) == "Instance" and (Viewport.Object:IsA("BasePart") or Viewport.Object:IsA("Model")),
            "Instance must be a BasePart or Model."
        )

        assert(
            typeof(Viewport.Camera) == "Instance" and Viewport.Camera:IsA("Camera"),
            "Camera must be a valid Camera instance."
        )

        local function GetModelSize(model)
            if model:IsA("BasePart") then
                return model.Size
            end

            return select(2, model:GetBoundingBox())
        end

        local function FocusCamera()
            local ModelSize = GetModelSize(Viewport.Object)
            local MaxExtent = math.max(ModelSize.X, ModelSize.Y, ModelSize.Z)
            local CameraDistance = MaxExtent * 2
            local ModelPosition = (Viewport.Object :: PVInstance):GetPivot().Position

            Viewport.Camera.CFrame = CFrame.new(ModelPosition + Vector3.new(0, MaxExtent / 2, CameraDistance), ModelPosition)
        end

        local function GetPivotPosition()
            return (Viewport.Object :: PVInstance):GetPivot().Position
        end

        local function OrbitCamera(Yaw: number, Pitch: number)
            local Position = GetPivotPosition()
            local Camera = Viewport.Camera

            local RotationY = CFrame.fromAxisAngle(Vector3.new(0, 1, 0), Yaw)
            Camera.CFrame = CFrame.new(Position) * RotationY * CFrame.new(-Position) * Camera.CFrame

            local RotationX = CFrame.fromAxisAngle(Camera.CFrame.RightVector, Pitch)
            local PitchedCFrame = CFrame.new(Position) * RotationX * CFrame.new(-Position) * Camera.CFrame

            if PitchedCFrame.UpVector.Y > 0.1 then
                Camera.CFrame = PitchedCFrame
            end
        end

        local function ZoomCamera(Amount: number)
            Viewport.Camera.CFrame += Viewport.Camera.CFrame.LookVector * Amount
        end

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Viewport.Visible,
            Parent = Container,
        })

        local Box = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            BorderColor3 = "OutlineColor",
            BorderSizePixel = 1,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 1),
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        local ViewportFrame = New("ViewportFrame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Parent = Box,
            CurrentCamera = Viewport.Camera,
            Active = Viewport.Interactive,
        })

        table.insert(Viewport.Connections, ViewportFrame.MouseEnter:Connect(function()
            if not Viewport.Interactive then
                return
            end

            for _, Side in Groupbox.Tab.Sides do
                Side.ScrollingEnabled = false
            end
        end))

        table.insert(Viewport.Connections, ViewportFrame.MouseLeave:Connect(function()
            if not Viewport.Interactive then
                return
            end

            for _, Side in Groupbox.Tab.Sides do
                Side.ScrollingEnabled = true
            end
        end))

        table.insert(Viewport.Connections, ViewportFrame.InputBegan:Connect(function(input)
            if not Viewport.Interactive then
                return
            end

            if input.UserInputType == Enum.UserInputType.MouseButton2 or (input.UserInputType == Enum.UserInputType.Touch and not Pinching) then
                Dragging = true
                LastMousePos = input.Position
            end
        end))

        table.insert(Viewport.Connections, UserInputService.InputEnded:Connect(function(input)
            if Library.Unloaded then
                return
            end

            if not Viewport.Interactive then
                return
            end

            if input.UserInputType == Enum.UserInputType.MouseButton2 or input.UserInputType == Enum.UserInputType.Touch then
                Dragging = false
            end
        end))

        table.insert(Viewport.Connections, UserInputService.InputChanged:Connect(function(input)
            if Library.Unloaded then
                return
            end

            if not Viewport.Interactive or not Dragging or Pinching then
                return
            end

            if
                input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch
            then
                local MouseDelta = input.Position - LastMousePos
                LastMousePos = input.Position

                OrbitCamera(-MouseDelta.X * 0.01, -MouseDelta.Y * 0.01)
            end
        end))

        table.insert(Viewport.Connections, ViewportFrame.InputChanged:Connect(function(input)
            if not Viewport.Interactive then
                return
            end

            if input.UserInputType == Enum.UserInputType.MouseWheel then
                ZoomCamera(input.Position.Z * 2)
            end
        end))

        table.insert(Viewport.Connections, UserInputService.TouchPinch:Connect(function(touchPositions, _, _, state)
            if Library.Unloaded then
                return
            end

            if not Viewport.Interactive or not Library:MouseIsOverFrame(ViewportFrame, touchPositions[1]) then
                return
            end

            if state == Enum.UserInputState.Begin then
                Pinching = true
                Dragging = false
                LastPinchDist = (touchPositions[1] - touchPositions[2]).Magnitude
            elseif state == Enum.UserInputState.Change then
                local currentDist = (touchPositions[1] - touchPositions[2]).Magnitude
                local delta = (currentDist - LastPinchDist) * 0.1
                LastPinchDist = currentDist
                ZoomCamera(delta)
            elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
                Pinching = false
            end
        end))

        ;(Viewport.Object :: PVInstance).Parent = ViewportFrame
        if Viewport.AutoFocus then
            FocusCamera()
        end

        function Viewport:SetObject(Object: Instance, Clone: boolean?)
            assert(Object, "Object cannot be nil.")

            if Clone then
                Object = Object:Clone()
            end

            if Viewport.Object then
                Viewport.Object:Destroy()
            end

            Viewport.Object = Object
            ;(Viewport.Object :: PVInstance).Parent = ViewportFrame

            QueueResize(Groupbox)
        end

        function Viewport:SetHeight(Height: number)
            assert(Height > 0, "Height must be greater than 0.")

            Holder.Size = UDim2.new(1, 0, 0, Height)
            QueueResize(Groupbox)
        end

        function Viewport:Focus()
            if not Viewport.Object then
                return
            end

            FocusCamera()
        end

        function Viewport:SetCamera(Camera: Instance)
            assert(
                Camera and typeof(Camera) == "Instance" and Camera:IsA("Camera"),
                "Camera must be a valid Camera instance."
            )

            Viewport.Camera = Camera
            ViewportFrame.CurrentCamera = Camera
        end

        function Viewport:SetCameraCFrame(NewCFrame: CFrame)
            assert(typeof(NewCFrame) == "CFrame", "CFrame must be a valid CFrame.")

            Viewport.Camera.CFrame = NewCFrame
        end

        function Viewport:GetCameraCFrame(): CFrame
            return Viewport.Camera.CFrame
        end

        function Viewport:Rotate(Yaw: number, Pitch: number?)
            if not Viewport.Object then
                return
            end

            OrbitCamera(math.rad(Yaw or 0), math.rad(Pitch or 0))
        end

        function Viewport:Zoom(Amount: number)
            assert(typeof(Amount) == "number", "Amount must be a number.")

            ZoomCamera(Amount)
        end

        function Viewport:LookAt(Target: Vector3?)
            if not Target and not Viewport.Object then
                return
            end

            Viewport.Camera.CFrame = CFrame.lookAt(Viewport.Camera.CFrame.Position, Target or GetPivotPosition())
        end

        function Viewport:SetDistance(Distance: number)
            assert(typeof(Distance) == "number" and Distance > 0, "Distance must be greater than 0.")
            if not Viewport.Object then
                return
            end

            local Position = GetPivotPosition()
            local Offset = Viewport.Camera.CFrame.Position - Position
            local Direction = Offset.Magnitude > 0 and Offset.Unit or -Viewport.Camera.CFrame.LookVector

            Viewport.Camera.CFrame = CFrame.lookAt(Position + Direction * Distance, Position)
        end

        function Viewport:GetDistance(): number
            if not Viewport.Object then
                return 0
            end

            return (Viewport.Camera.CFrame.Position - GetPivotPosition()).Magnitude
        end

        function Viewport:SetFieldOfView(FieldOfView: number)
            assert(typeof(FieldOfView) == "number", "FieldOfView must be a number.")

            Viewport.Camera.FieldOfView = math.clamp(FieldOfView, 1, 120)
        end

        function Viewport:SetInteractive(Interactive: boolean)
            Viewport.Interactive = Interactive
            ViewportFrame.Active = Interactive
        end

        function Viewport:SetVisible(Visible: boolean)
            Viewport.Visible = Visible

            Holder.Visible = Viewport.Visible
            QueueResize(Groupbox)
        end

        QueueResize(Groupbox)

        Viewport.Holder = Holder
        table.insert(Groupbox.Elements, Viewport)

        Options[Idx] = Viewport

        function Viewport:Destroy()
            Viewport.Destroyed = true

            if Viewport.Connections then
                for _, Connection in Viewport.Connections do
                    Connection:Disconnect()
                end
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Viewport)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Options[Idx] = nil
        end

        return Viewport
    end

    function Funcs:AddImage(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Image)

        local Groupbox = self
        local Container = Groupbox.Container

        local Image = {
            Connections = {},
            Destroyed = false,

            Image = Info.Image,
            Color = Info.Color,
            RectOffset = Info.RectOffset,
            RectSize = Info.RectSize,
            Height = Info.Height,
            ScaleType = Info.ScaleType,
            Transparency = Info.Transparency,
            BackgroundTransparency = Info.BackgroundTransparency,

            Visible = Info.Visible,
            Type = "Image",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Image.Visible,
            Parent = Container,
        })

        local Box = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            BackgroundTransparency = Image.BackgroundTransparency,
            ClipsDescendants = true,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 1),
            Parent = Holder,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Box,
            })
        )
        New("UIStroke", {
            Color = "OutlineColor",
            Parent = Box,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        local Icon = Library:GetCustomIcon(Image.Image)
        assert(Icon, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

        local ImageLabel = New("ImageLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            ImageTransparency = Image.Transparency,
            ImageColor3 = Image.Color,
            ScaleType = Image.ScaleType,
            Parent = Box,
        })
        FillInstance(ImageContent(Icon), ImageLabel)

        function Image:SetHeight(Height: number)
            assert(Height > 0, "Height must be greater than 0.")

            Image.Height = Height
            Holder.Size = UDim2.new(1, 0, 0, Height)
            QueueResize(Groupbox)
        end

        function Image:SetImage(NewImage: string)
            assert(typeof(NewImage) == "string", "Image must be a string.")

            local Icon = Library:GetCustomIcon(NewImage)
            assert(Icon, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

            Image.RectOffset = Icon.ImageRectOffset
            Image.RectSize = Icon.ImageRectSize

            FillInstance(ImageContent(Icon), ImageLabel)
            Image.Image = Icon.Url
        end

        function Image:SetColor(Color: Color3)
            assert(typeof(Color) == "Color3", "Color must be a Color3 value.")

            ImageLabel.ImageColor3 = Color
            Image.Color = Color
        end

        function Image:SetRectOffset(RectOffset: Vector2)
            assert(typeof(RectOffset) == "Vector2", "RectOffset must be a Vector2 value.")

            ImageLabel.ImageRectOffset = RectOffset
            Image.RectOffset = RectOffset
        end

        function Image:SetRectSize(RectSize: Vector2)
            assert(typeof(RectSize) == "Vector2", "RectSize must be a Vector2 value.")

            ImageLabel.ImageRectSize = RectSize
            Image.RectSize = RectSize
        end

        function Image:SetScaleType(ScaleType: Enum.ScaleType)
            assert(
                typeof(ScaleType) == "EnumItem" and ScaleType:IsA("ScaleType"),
                "ScaleType must be a valid Enum.ScaleType."
            )

            ImageLabel.ScaleType = ScaleType
            Image.ScaleType = ScaleType
        end

        function Image:SetTransparency(Transparency: number)
            assert(typeof(Transparency) == "number", "Transparency must be a number between 0 and 1.")
            assert(Transparency >= 0 and Transparency <= 1, "Transparency must be between 0 and 1.")

            ImageLabel.ImageTransparency = Transparency
            Image.Transparency = Transparency
        end

        function Image:SetVisible(Visible: boolean)
            Image.Visible = Visible

            Holder.Visible = Image.Visible
            QueueResize(Groupbox)
        end

        QueueResize(Groupbox)

        Image.Holder = Holder
        table.insert(Groupbox.Elements, Image)

        Options[Idx] = Image

        function Image:Destroy()
            Image.Destroyed = true

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Image)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Options[Idx] = nil
        end

        return Image
    end

    function Funcs:AddVideo(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Video)

        local Groupbox = self
        local Container = Groupbox.Container

        local Video = {
            Connections = {},
            Destroyed = false,

            Video = Info.Video,
            Looped = Info.Looped,
            Playing = Info.Playing,
            Volume = Info.Volume,
            Height = Info.Height,
            Visible = Info.Visible,

            Type = "Video",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Video.Visible,
            Parent = Container,
        })

        local Box = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            BorderColor3 = "OutlineColor",
            BorderSizePixel = 1,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 1),
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        local VideoFrameInstance = New("VideoFrame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Video = Video.Video,
            Looped = Video.Looped,
            Volume = Video.Volume,
            Parent = Box,
        })

        VideoFrameInstance.Playing = Video.Playing

        function Video:SetHeight(Height: number)
            assert(Height > 0, "Height must be greater than 0.")

            Video.Height = Height
            Holder.Size = UDim2.new(1, 0, 0, Height)
            QueueResize(Groupbox)
        end

        function Video:SetVideo(NewVideo: string)
            assert(typeof(NewVideo) == "string", "Video must be a string.")

            VideoFrameInstance.Video = NewVideo
            Video.Video = NewVideo
        end

        function Video:SetLooped(Looped: boolean)
            assert(typeof(Looped) == "boolean", "Looped must be a boolean.")

            VideoFrameInstance.Looped = Looped
            Video.Looped = Looped
        end

        function Video:SetVolume(Volume: number)
            assert(typeof(Volume) == "number", "Volume must be a number between 0 and 10.")

            VideoFrameInstance.Volume = Volume
            Video.Volume = Volume
        end

        function Video:SetPlaying(Playing: boolean)
            assert(typeof(Playing) == "boolean", "Playing must be a boolean.")

            VideoFrameInstance.Playing = Playing
            Video.Playing = Playing
        end

        function Video:Play()
            VideoFrameInstance.Playing = true
            Video.Playing = true
        end

        function Video:Pause()
            VideoFrameInstance.Playing = false
            Video.Playing = false
        end

        function Video:SetVisible(Visible: boolean)
            Video.Visible = Visible

            Holder.Visible = Video.Visible
            QueueResize(Groupbox)
        end

        QueueResize(Groupbox)

        Video.Holder = Holder
        Video.VideoFrame = VideoFrameInstance
        table.insert(Groupbox.Elements, Video)

        Options[Idx] = Video

        function Video:Destroy()
            Video.Destroyed = true

            if Video.Connections then
                for _, Connection in Video.Connections do
                    Connection:Disconnect()
                end
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Video)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Options[Idx] = nil
        end

        return Video
    end

    function Funcs:AddUIPassthrough(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.UIPassthrough)

        local Groupbox = self
        local Container = Groupbox.Container

        assert(Info.Instance, "Instance must be provided.")
        assert(
            typeof(Info.Instance) == "Instance" and Info.Instance:IsA("GuiBase2d"),
            "Instance must inherit from GuiBase2d."
        )
        assert(typeof(Info.Height) == "number" and Info.Height > 0, "Height must be a number greater than 0.")

        local Passthrough = {
            Connections = {},
            Destroyed = false,

            Instance = Info.Instance,
            Height = Info.Height,
            Visible = Info.Visible,

            Type = "UIPassthrough",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Passthrough.Visible,
            Parent = Container,
        })

        Passthrough.Instance.Parent = Holder

        QueueResize(Groupbox)

        function Passthrough:SetHeight(Height: number)
            assert(typeof(Height) == "number" and Height > 0, "Height must be a number greater than 0.")

            Passthrough.Height = Height
            Holder.Size = UDim2.new(1, 0, 0, Height)
            QueueResize(Groupbox)
        end

        function Passthrough:SetInstance(Instance: Instance)
            assert(Instance, "Instance must be provided.")
            assert(
                typeof(Instance) == "Instance" and Instance:IsA("GuiBase2d"),
                "Instance must inherit from GuiBase2d."
            )

            if Passthrough.Instance then
                Passthrough.Instance.Parent = nil
            end

            Passthrough.Instance = Instance
            Passthrough.Instance.Parent = Holder
        end

        function Passthrough:SetVisible(Visible: boolean)
            Passthrough.Visible = Visible

            Holder.Visible = Passthrough.Visible
            QueueResize(Groupbox)
        end

        Passthrough.Holder = Holder
        table.insert(Groupbox.Elements, Passthrough)

        Options[Idx] = Passthrough

        function Passthrough:Destroy()
            Passthrough.Destroyed = true

            if Passthrough.Connections then
                for _, Connection in Passthrough.Connections do
                    Connection:Disconnect()
                end
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Passthrough)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Options[Idx] = nil
        end

        return Passthrough
    end

    function Funcs:AddDependencyBox()
        if self.Destroyed then return nil end

        local Groupbox = self
        local Container = Groupbox.Container

        local DepboxContainer
        local DepboxList

        do
            DepboxContainer = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                Parent = Container,
            })

            DepboxList = New("UIListLayout", {
                Padding = UDim.new(0, 8),
                Parent = DepboxContainer,
            })
        end

        local Depbox = {
            Connections = {},
            Destroyed = false,

            Visible = false,
            Dependencies = {},

            Holder = DepboxContainer,
            Container = DepboxContainer,

            Elements = {},
            DependencyBoxes = {}
        }

        function Depbox:Resize()
            DepboxContainer.Size = UDim2.new(1, 0, 0, DepboxList.AbsoluteContentSize.Y / Library.DPIScale)
            QueueResize(Groupbox)
        end

        function Depbox:Update(CancelSearch)
            for _, Dependency in Depbox.Dependencies do
                local Element = Dependency[1]
                local Value = Dependency[2]

                if Element.Disabled then
                    DepboxContainer.Visible = false
                    Depbox.Visible = false
                    return
                end

                if Element.Type == "Toggle" and Element.Value ~= Value then
                    DepboxContainer.Visible = false
                    Depbox.Visible = false
                    return
                elseif Element.Type == "Dropdown" then
                    if typeof(Element.Value) == "table" then
                        if not Element.Value[Value] then
                            DepboxContainer.Visible = false
                            Depbox.Visible = false
                            return
                        end
                    else
                        if Element.Value ~= Value then
                            DepboxContainer.Visible = false
                            Depbox.Visible = false
                            return
                        end
                    end
                end
            end

            Depbox.Visible = true
            DepboxContainer.Visible = true
            if not Library.Searching then
                QueueResize(Depbox)
            elseif not CancelSearch then
                QueueSearchUpdate()
            end
        end

        table.insert(Depbox.Connections, DepboxList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            if not Depbox.Visible then
                return
            end

            QueueResize(Depbox)
        end))

        function Depbox:SetupDependencies(Dependencies)
            for _, Dependency in Dependencies do
                assert(typeof(Dependency) == "table", "Dependency should be a table.")
                assert(Dependency[1] ~= nil, "Dependency is missing element.")
                assert(Dependency[2] ~= nil, "Dependency is missing expected value.")
            end

            Depbox.Dependencies = Dependencies
            Depbox:Update()
        end

        table.insert(Depbox.Connections, DepboxContainer:GetPropertyChangedSignal("Visible"):Connect(function()
            QueueResize(Depbox)
        end))

        setmetatable(Depbox, BaseGroupbox)

        table.insert(Groupbox.DependencyBoxes, Depbox)
        table.insert(Library.DependencyBoxes, Depbox)

        function Depbox:Destroy()
            Depbox.Destroyed = true

            if Depbox.Connections then
                for _, Connection in Depbox.Connections do
                    Connection:Disconnect()
                end
            end

            for _, Element in Depbox.Elements do
                if Element.Destroy then
                    Element:Destroy()
                end
            end

            for _, SubDepbox in Depbox.DependencyBoxes do
                if SubDepbox.Destroy then
                    SubDepbox:Destroy()
                end
            end

            if DepboxContainer then
                DepboxContainer:Destroy()
            end

            local ElemIdx = table.find(Groupbox.DependencyBoxes, Depbox)
            if ElemIdx then
                table.remove(Groupbox.DependencyBoxes, ElemIdx)
            end

            local LibIdx = table.find(Library.DependencyBoxes, Depbox)
            if LibIdx then
                table.remove(Library.DependencyBoxes, LibIdx)
            end
        end

        return Depbox
    end

    function Funcs:AddDependencyGroupbox()
        if self.Destroyed then return nil end

        local Groupbox = self
        local Tab = Groupbox.Tab
        local BoxHolder = Groupbox.BoxHolder

        local DepGroupboxContainer
        local DepGroupboxList

        do
            DepGroupboxContainer = New("Frame", {
                BackgroundColor3 = "BackgroundColor",
                Size = UDim2.fromScale(1, 0),
                Visible = false,
                Parent = BoxHolder,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = DepGroupboxContainer,
                })
            )
            Library:AddOutline(DepGroupboxContainer)

            DepGroupboxList = New("UIListLayout", {
                Padding = UDim.new(0, 8),
                Parent = DepGroupboxContainer,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 7),
                PaddingLeft = UDim.new(0, 7),
                PaddingRight = UDim.new(0, 7),
                PaddingTop = UDim.new(0, 7),
                Parent = DepGroupboxContainer,
            })
        end

        local DepGroupbox = {
            Connections = {},
            Destroyed = false,

            Visible = false,
            Dependencies = {},

            BoxHolder = BoxHolder,
            Holder = DepGroupboxContainer,
            Container = DepGroupboxContainer,

            Tab = Tab,
            Elements = {},
            DependencyBoxes = {},
        }

        function DepGroupbox:Resize()
            DepGroupboxContainer.Size = UDim2.new(1, 0, 0, (DepGroupboxList.AbsoluteContentSize.Y / Library.DPIScale) + 18)
            if Groupbox.RefreshBoxHolderLayout then
                Groupbox.RefreshBoxHolderLayout()
            end
        end

        function DepGroupbox:Update(CancelSearch)
            for _, Dependency in DepGroupbox.Dependencies do
                local Element = Dependency[1]
                local Value = Dependency[2]

                if Element.Disabled then
                    DepGroupboxContainer.Visible = false
                    DepGroupbox.Visible = false
                    return
                end

                if Element.Type == "Toggle" and Element.Value ~= Value then
                    DepGroupboxContainer.Visible = false
                    DepGroupbox.Visible = false
                    return
                elseif Element.Type == "Dropdown" then
                    if typeof(Element.Value) == "table" then
                        if not Element.Value[Value] then
                            DepGroupboxContainer.Visible = false
                            DepGroupbox.Visible = false
                            return
                        end
                    else
                        if Element.Value ~= Value then
                            DepGroupboxContainer.Visible = false
                            DepGroupbox.Visible = false
                            return
                        end
                    end
                end
            end

            DepGroupbox.Visible = true
            if not Library.Searching then
                DepGroupboxContainer.Visible = true
                DepGroupbox:Resize()
            elseif not CancelSearch then
                QueueSearchUpdate()
            end
        end

        function DepGroupbox:SetupDependencies(Dependencies)
            for _, Dependency in Dependencies do
                assert(typeof(Dependency) == "table", "Dependency should be a table.")
                assert(Dependency[1] ~= nil, "Dependency is missing element.")
                assert(Dependency[2] ~= nil, "Dependency is missing expected value.")
            end

            DepGroupbox.Dependencies = Dependencies
            DepGroupbox:Update()
        end

        setmetatable(DepGroupbox, BaseGroupbox)

        table.insert(Tab.DependencyGroupboxes, DepGroupbox)
        table.insert(Library.DependencyBoxes, DepGroupbox :: any)

        function DepGroupbox:Destroy()
            DepGroupbox.Destroyed = true

            if DepGroupbox.Connections then
                for _, Connection in DepGroupbox.Connections do
                    Connection:Disconnect()
                end
            end

            for _, Element in DepGroupbox.Elements do
                if Element.Destroy then
                    Element:Destroy()
                end
            end

            for _, SubDepbox in DepGroupbox.DependencyBoxes do
                if SubDepbox.Destroy then
                    SubDepbox:Destroy()
                end
            end

            if DepGroupboxContainer then
                DepGroupboxContainer:Destroy()
            end

            local ElemIdx = table.find(Tab.DependencyGroupboxes, DepGroupbox)
            if ElemIdx then
                table.remove(Tab.DependencyGroupboxes, ElemIdx)
            end

            local LibIdx = table.find(Library.DependencyBoxes, DepGroupbox)
            if LibIdx then
                table.remove(Library.DependencyBoxes, LibIdx)
            end
        end

        return DepGroupbox
    end

    BaseGroupbox.__index = Funcs
    BaseGroupbox.__namecall = function(_, Key, ...)
        return Funcs[Key](...)
    end
end

function Library:SetFont(FontFace)
    if typeof(FontFace) == "EnumItem" then
        FontFace = Font.fromEnum(FontFace :: any)
    end

    Library.Scheme.Font = FontFace
    Library:UpdateColorsUsingRegistry()

    for _, Label in Labels do
        if Label.DoesWrap then
            Label:Display()
            Label.Parent:Resize()
        end
    end

    if Library.Window and Library.Window.RefreshTitleSize then
        Library.Window:RefreshTitleSize()
    end
end

function Library:SetBackgroundImage(Image: string | number)
    assert(typeof(Image) == "string" or typeof(Image) == "number", "Expected string/number got " .. typeof(Image))

    Library.Scheme.BackgroundImage = Image
    if Library.Window then
        Library.Window:SetBackgroundImage(Image)
    end

    Library:UpdateColorsUsingRegistry()
end

local function GetNotifySide(): (boolean, boolean)
    local Side = tostring(Library.NotifySide):lower()
    return Side:find("left") ~= nil, Side:find("bottom") ~= nil
end

function Library:UpdateNotificationPositions(Snap: boolean?)
    local IsLeft, IsBottom = GetNotifySide()
    local XScale, YScale, YSign = IsLeft and 0 or 1, IsBottom and 1 or 0, IsBottom and -1 or 1
    local RunningY = 0

    for _, FakeBackground in NotifyOrder do
        local Data = Library.Notifications[FakeBackground]
        if not (Data and FakeBackground.Parent) then continue end

        local Target = UDim2.new(XScale, 0, YScale, RunningY * YSign)
        if Snap or not Data.PositionInitialized then
            FakeBackground.Position = Target
            Data.PositionInitialized = true

        elseif FakeBackground.Position ~= Target then
            TweenService:Create(FakeBackground, Library.NotifyTweenInfo, {
                Position = Target,
            }):Play()
        end

        RunningY = RunningY + FakeBackground.AbsoluteSize.Y / Library.DPIScale + 8
    end
end

function Library:SetNotifySide(Side: "Left" | "Right" | "TopLeft" | "TopRight" | "BottomLeft" | "BottomRight" | string)
    Library.NotifySide = Side

    local IsLeft, IsBottom = GetNotifySide()
    local Anchor = Vector2.new(IsLeft and 0 or 1, IsBottom and 1 or 0)
    NotificationArea.AnchorPoint = Anchor
    NotificationArea.Position = UDim2.new(Anchor.X, IsLeft and 6 or -6, Anchor.Y, IsBottom and -6 or 6)

    for FakeBackground in Library.Notifications do
        if not (FakeBackground and FakeBackground.Parent) then continue end
        FakeBackground.AnchorPoint = Anchor
    end

    if Library.UpdateNotificationPositions then
        Library:UpdateNotificationPositions(true)
    end
end

function Library:Notify(...)
    local Data = {}
    local Info = select(1, ...)

    if typeof(Info) == "table" then
        Data.Title = tostring(Info.Title)
        Data.TitleColor = Info.TitleColor

        Data.Description = tostring(Info.Description)
        Data.DescriptionColor = Info.DescriptionColor

        Data.Time = Info.Time or 5
        Data.SoundId = Info.SoundId
        Data.Steps = Info.Steps
        Data.Persist = Info.Persist

        Data.Callback = typeof(Info.Callback) == "function" and Info.Callback or nil
        Data.Closable = Info.Closable == true

        Data.Icon = Info.Icon
        Data.BigIcon = Info.BigIcon
        Data.IconColor = Info.IconColor

        Data.Volume = tonumber(Info.Volume) or 3
    else
        Data.Description = tostring(Info)
        Data.Time = select(2, ...) or 5
        Data.SoundId = select(3, ...)
        Data.Volume = select(4, ...) or 3
    end
    Data.Destroyed = false
    Data.SoundId, Data.Volume = Library:ResolveNotifySound(Data.SoundId, Data.Volume)

    local DeletedInstance = false
    local DeleteConnection = nil
    if typeof(Data.Time) == "Instance" then
        DeleteConnection = Data.Time.Destroying:Connect(function()
            DeletedInstance = true

            DeleteConnection:Disconnect()
            DeleteConnection = nil
        end)
    end

    local IsLeft, IsBottom = GetNotifySide()
    local FakeBackground = New("Frame", {
        AnchorPoint = Vector2.new(IsLeft and 0 or 1, IsBottom and 1 or 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(0, 0),
        Visible = false,
        Parent = NotificationArea,
    })

    local Holder = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = "MainColor",
        Position = IsLeft and UDim2.new(-1, -8, 0, 0) or UDim2.new(1, 8, 0, 0),
        Size = UDim2.new(1, 0, 0, 0),
        ZIndex = 5,
        Parent = FakeBackground,
    })
    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Holder,
        })
    )
    Library:AddOutline(Holder)

    local ContentHolder = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        Parent = Holder,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 4),
        Parent = ContentHolder,
    })
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 8),
        PaddingRight = UDim.new(0, 8),
        PaddingTop = UDim.new(0, 8),
        Parent = ContentHolder,
    })

    local CloseButton
    if Data.Closable then
        CloseButton = Library:CreateIcon(CloseIcon, {
            AnchorPoint = Vector2.new(1, 0),
            ImageColor3 = "FontColor",
            ImageTransparency = 0.5,
            Position = UDim2.new(1, -8, 0, 8),
            Size = UDim2.fromOffset(14, 14),
            ZIndex = 6,
            Parent = Holder,
        }, true)

        CloseButton.MouseEnter:Connect(function()
            TweenIcon(CloseButton, { ImageTransparency = 0 })
        end)
        CloseButton.MouseLeave:Connect(function()
            TweenIcon(CloseButton, { ImageTransparency = 0.5 })
        end)
        CloseButton.MouseButton1Click:Connect(function()
            Data:Destroy("user")
        end)
    end

    local ContentContainer = New("Frame", {
        BackgroundTransparency = 1,
        AutomaticSize = Enum.AutomaticSize.XY,
        Size = UDim2.fromOffset(0, 0),
        Parent = ContentHolder,
    })

    if Data.BigIcon then
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Parent = ContentContainer,
        })
    end

    local BigIconLabel
    if Data.BigIcon then
        local ParsedIcon = Library:GetCustomIcon(Data.BigIcon)
        if ParsedIcon then
            BigIconLabel = Library:CreateIcon(ParsedIcon, {
                Size = UDim2.fromOffset(24, 24),
                ImageColor3 = Data.IconColor or "AccentColor",
                Parent = ContentContainer,
            })
        end
    end

    local TextContainer = New("Frame", {
        BackgroundTransparency = 1,
        AutomaticSize = Enum.AutomaticSize.XY,
        Size = UDim2.fromOffset(0, 0),
        Parent = ContentContainer,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 4),
        Parent = TextContainer,
    })

    local TitleContainer
    if Data.Title then
        TitleContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(0, 0),
            Parent = TextContainer,
        })
    end

    local IconLabel
    if Data.Icon and TitleContainer then
        local ParsedIcon = Library:GetCustomIcon(Data.Icon)
        if ParsedIcon then
            IconLabel = Library:CreateIcon(ParsedIcon, {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 0, 0.5, 1),
                Size = UDim2.fromOffset(15, 15),
                ImageColor3 = Data.IconColor or "FontColor",
                Parent = TitleContainer,
            })
        end
    end

    local Title
    local Desc
    local TitleX = 0
    local DescX = 0

    local TimerFill

    if Data.Title then
        Title = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.None,
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, (IconLabel and 21 or 0), 0.5, 0),
            Size = UDim2.fromScale(0, 0),
            Text = Data.Title,
            TextColor3 = Data.TitleColor or "FontColor",
            TextSize = 15,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            TextWrapped = true,
            Parent = TitleContainer,
        })
    end

    if Data.Description then
        Desc = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.None,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(0, 0),
            Text = Data.Description,
            TextColor3 = Data.DescriptionColor or "FontColor",
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            Parent = TextContainer,
        })
    end

    function Data:Resize()
        local ExtraWidth = BigIconLabel and 32 or 0
        local IconWidth = IconLabel and 21 or 0
        local CloseWidth = Data.Closable and 20 or 0
        local MaxTextWidth = math.max(
            40,
            (NotificationArea.AbsoluteSize.X / Library.DPIScale) - 24 - ExtraWidth - CloseWidth
        )

        if Title then
            local X, Y = Library:GetTextBounds(Title.Text, Title.FontFace, Title.TextSize, MaxTextWidth - IconWidth)
            Title.Size = UDim2.fromOffset(X, Y)
            TitleX = X + IconWidth
            TitleContainer.Size = UDim2.fromOffset(TitleX, math.max(Y, IconLabel and 16 or 0))
        end

        if Desc then
            local X, Y = Library:GetTextBounds(Desc.Text, Desc.FontFace, Desc.TextSize, MaxTextWidth)
            Desc.Size = UDim2.fromOffset(X, Y)
            DescX = X
        end

        FakeBackground.Size = UDim2.fromOffset(math.max(TitleX, DescX) + 24 + ExtraWidth + CloseWidth, 0)

        if Library.Notifications[FakeBackground] then
            task.defer(function()
                if Data.Destroyed or not FakeBackground.Parent then
                    return
                end

                if FakeBackground.AbsoluteSize.Y <= 0 then
                    task.defer(function()
                        if Data.Destroyed or not FakeBackground.Parent then
                            return
                        end

                        Library:UpdateNotificationPositions(true)
                    end)
                    return
                end

                Library:UpdateNotificationPositions(true)
            end)
        end
    end

    function Data:ChangeTitle(Text)
        if Title then
            Data.Title = tostring(Text)
            Title.Text = Data.Title
            Data:Resize()
        end
    end

    function Data:ChangeDescription(Text)
        if Desc then
            Data.Description = tostring(Text)
            Desc.Text = Data.Description
            Data:Resize()
        end
    end

    function Data:ChangeStep(NewStep)
        if TimerFill and Data.Steps then
            NewStep = math.clamp(NewStep or 0, 0, Data.Steps)
            TimerFill.Size = UDim2.fromScale(NewStep / Data.Steps, 1)
        end
    end

    function Data:Destroy(Reason)
        if Data.Destroyed then
            return
        end

        Reason = Reason or "script"
        Data.Destroyed = true

        if Data.Callback then
            pcall(Data.Callback, Reason)
        end

        if typeof(Data.Time) == "Instance" then
            pcall(Data.Time.Destroy, Data.Time)
        end

        if DeleteConnection then
            DeleteConnection:Disconnect()
        end

        if FakeBackground then
            local Idx = table.find(NotifyOrder, FakeBackground)
            if Idx then
                table.remove(NotifyOrder, Idx)
            end
        end

        Library:UpdateNotificationPositions()

        TweenService
            :Create(Holder, Library.NotifyTweenInfo, {
                Position = GetNotifySide() and UDim2.new(-1, -8, 0, -2) or UDim2.new(1, 8, 0, -2),
            })
            :Play()

        task.delay(Library.NotifyTweenInfo.Time, function()
            Library.Notifications[FakeBackground] = nil
            FakeBackground:Destroy()
        end)
    end

    local TimerHolder = New("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 7),
        Visible = (Data.Persist ~= true and typeof(Data.Time) ~= "Instance") or typeof(Data.Steps) == "number",
        Parent = ContentHolder,
    })
    local TimerBar = New("Frame", {
        BackgroundColor3 = "BackgroundColor",
        BorderColor3 = "OutlineColor",
        BorderSizePixel = 1,
        Position = UDim2.fromOffset(0, 3),
        Size = UDim2.new(1, 0, 0, 2),
        Parent = TimerHolder,
    })
    TimerFill = New("Frame", {
        BackgroundColor3 = "AccentColor",
        Size = UDim2.fromScale(1, 1),
        Parent = TimerBar,
    })

    if typeof(Data.Time) == "Instance" then
        TimerFill.Size = UDim2.fromScale(0, 1)
    end
    if Data.SoundId then
        local SoundId = Data.SoundId
        if typeof(SoundId) == "number" then
            SoundId = string.format("rbxassetid://%d", SoundId)
        end

        New("Sound", {
            SoundId = SoundId,
            Volume = tonumber(Data.Volume) or 3,
            PlayOnRemove = true,
            Parent = SoundService,
        }):Destroy()
    end

    Data.Holder = Holder

    table.insert(NotifyOrder, FakeBackground)
    Library.Notifications[FakeBackground] = Data

    Data:Resize()

    FakeBackground.Visible = true
    TweenService:Create(Holder, Library.NotifyTweenInfo, {
        Position = UDim2.fromOffset(0, 0),
    }):Play()

    task.defer(function()
        if not Data.Destroyed then
            Library:UpdateNotificationPositions(true)
        end
    end)

    task.delay(Library.NotifyTweenInfo.Time, function()
        if Data.Persist then
            return
        elseif typeof(Data.Time) == "Instance" then
            repeat
                task.wait()
            until DeletedInstance or Data.Destroyed
        else
            TweenService
                :Create(TimerFill, TweenInfo.new(Data.Time, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {
                    Size = UDim2.fromScale(0, 1),
                })
                :Play()
            task.wait(Data.Time)
        end

        Data:Destroy("timer")
    end)

    return Data
end

-- Seasonal window decorations. The artwork is embedded as PNG data and loaded through the executor's
-- custom asset functions; without them everything falls back to plain shapes and emoji.
local SeasonArt = {}
do
    local Data = {
        Atlas = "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",
        Glow = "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",
    }
    local Rects = {
        snowman = { 0, 0, 176, 248 },
        sleigh = { 0, 250, 400, 136 },
        ball = { 0, 388, 128, 128 },
        shade = { 130, 388, 128, 128 },
        hat = { 260, 388, 140, 124 },
        pumpkin = { 0, 518, 124, 108 },
        jack = { 126, 518, 124, 108 },
        smoke1 = { 252, 518, 104, 104 },
        smoke2 = { 358, 518, 104, 104 },
        leaf1 = { 0, 628, 72, 72 },
        leaf2 = { 74, 628, 72, 72 },
        leaf3 = { 148, 628, 72, 72 },
        leaf4 = { 222, 628, 72, 72 },
        leaf5 = { 296, 628, 72, 72 },
        leaf6 = { 370, 628, 72, 72 },
        star1 = { 0, 702, 72, 72 },
        star2 = { 74, 702, 72, 72 },
        alert = { 148, 702, 40, 72 },
        banana = { 256, 702, 80, 56 },
        clump0 = { 338, 702, 56, 40 },
        clump1 = { 396, 702, 56, 40 },
        clump2 = { 454, 702, 56, 40 },
        clump3 = { 0, 776, 56, 40 },
    }
    local Fallback = {
        leaf1 = "🍁", leaf2 = "🍁", leaf3 = "🍂", leaf4 = "🍃", leaf5 = "🍃", leaf6 = "🍂",
        snowman = "⛄", pumpkin = "🎃", jack = "🎃", hat = "🎩", sleigh = "🛷", banana = "🍌",
    }
    local Ids, Tried = {}, false

    local function Decode(Text)
        local Alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
        local Lookup = {}
        for I = 1, 64 do Lookup[Alphabet:byte(I)] = I - 1 end
        local Out, Count = table.create(#Text // 4), 0
        for I = 1, #Text, 4 do
            local A, B, C, D = Text:byte(I, I + 3)
            local N = Lookup[A] * 262144 + Lookup[B] * 4096 + (Lookup[C] or 0) * 64 + (Lookup[D] or 0)
            local Bytes = string.char(N // 65536, N // 256 % 256, N % 256)
            Count += 1
            Out[Count] = if D ~= 61 then Bytes elseif C ~= 61 then Bytes:sub(1, 2) else Bytes:sub(1, 1)
        end
        return table.concat(Out)
    end

    local function Load()
        if Tried then return end
        Tried = true
        if not (getcustomasset and writefile and isfile) then return end
        for Name, Text in Data do
            pcall(function()
                local Path = "Obsidian/assets/season_" .. Name .. "_b6d861.png"
                if not isfile(Path) then
                    if makefolder and isfolder then
                        for _, Folder in { "Obsidian", "Obsidian/assets" } do
                            if not isfolder(Folder) then makefolder(Folder) end
                        end
                    end
                    writefile(Path, Decode(Text))
                end
                Ids[Name] = getcustomasset(Path)
            end)
        end
    end

    -- Returns a centred sprite. Resize it freely; Name is a key of Rects or "glow".
    function SeasonArt.Sprite(Name, Parent, ZIndex)
        Load()
        local Id = Name == "glow" and Ids.Glow or Ids.Atlas
        local Gui
        if Id then
            Gui = Instance.new("ImageLabel")
            Gui.Image = Id
            local Rect = Rects[Name]
            if Rect then
                Gui.ImageRectOffset = Vector2.new(Rect[1], Rect[2])
                Gui.ImageRectSize = Vector2.new(Rect[3], Rect[4])
            end
        elseif Fallback[Name] then
            Gui = Instance.new("TextLabel")
            Gui.Text = Fallback[Name]
            Gui.TextScaled = true
            Gui.TextColor3 = Color3.new(1, 1, 1)
        else
            Gui = Instance.new("Frame")
            Gui.BackgroundColor3 = Color3.fromRGB(246, 250, 255)
            local Corner = Instance.new("UICorner")
            Corner.CornerRadius = UDim.new(1, 0)
            Corner.Parent = Gui
        end
        Gui.Name = "Season_" .. Name
        Gui.BackgroundTransparency = Gui:IsA("Frame") and 0 or 1
        Gui.BorderSizePixel = 0
        Gui.AnchorPoint = Vector2.new(0.5, 0.5)
        Gui.ZIndex = ZIndex or 1
        Gui.Parent = Parent
        return Gui
    end

    function SeasonArt.Tint(Gui, Color, Transparency)
        if Gui:IsA("ImageLabel") then
            Gui.ImageColor3, Gui.ImageTransparency = Color, Transparency
        elseif Gui:IsA("Frame") then
            Gui.BackgroundColor3, Gui.BackgroundTransparency = Color, Transparency
        else
            Gui.TextTransparency = Transparency
        end
    end
end

-- A local-only 3D avatar pet. Its simulation uses GUI pixels, never world physics.
local function CreateMascots(Main, Content, Header, Rail, Config)
    local Player = Players.LocalPlayer
    if not Player then return end
    local Cfg = Config or {}
    local MAX_PETS = 5
    -- Everything the mascots have in common: the ball, bananas, surfaces, running scenes
    local Shared = {Pets = {}, Bananas = {}, Scenes = {}, Moved = Vector2.zero, Multi = false, Pending = 0,
        NextSocial = os.clock()+12, Shake = {Count=0, Last=0, X=0, Y=0}}
    Library.MascotWorld = Shared
    Library.MascotVolume = Library.MascotVolume or 3
    Library.MascotTalkVolume = Library.MascotTalkVolume or 3

    local function Rand(A, B) return A + math.random()*(B-A) end
    local function IdList(V)
        local Out = {}
        local function Add(X)
            X = tostring(X or ""):gsub("%s+", "")
            if X == "" or X == "0" or X == "nil" then return end
            if X:match("^%d+$") then X = "rbxassetid://"..X end
            Out[#Out+1] = X
        end
        if typeof(V) == "table" then
            for _, X in ipairs(V) do Add(X) end
        else
            Add(V)
        end
        return Out
    end
    -- True when the gui and every ancestor up to its ScreenGui is visible.
    local function Shown(Gui)
        local Node = Gui
        while Node do
            if Node:IsA("LayerCollector") then return Node.Enabled end
            if Node:IsA("GuiObject") and not Node.Visible then return false end
            Node = Node.Parent
        end
        return false
    end
    local function ClampV(V, Max)
        return V.Magnitude > Max and V.Unit * Max or V
    end
    local function Rect(Gui)
        local P, A = Gui.AbsolutePosition, Gui.AbsoluteSize
        return {L=P.X, T=P.Y, R=P.X+A.X, B=P.Y+A.Y}
    end
    local function InRect(P, R, Margin)
        Margin = Margin or 0
        return P.X >= R.L-Margin and P.X <= R.R+Margin and P.Y >= R.T-Margin and P.Y <= R.B+Margin
    end
    local function SafeRange(A, B)
        if B < A then local Mid = (A+B)/2; return Mid, Mid end
        return A, B
    end
    local function InputPoint(Input)
        if Input and Input.UserInputType == Enum.UserInputType.Touch then
            return Vector2.new(Input.Position.X, Input.Position.Y)
        end
        -- GetMouseLocation counts the top bar, gui positions do not
        return Vector2.new(Mouse.X, Mouse.Y)
    end
    -- The seat is on the Overview / Account header inside the Home dashboard.
    local function overviewSeatPoint()
        -- CreateWindow is called before the actual Home groupbox exists.
        -- Its real header is published by AddGroupbox when Overview is created.
        local OverviewHeader = Library.MascotOverviewHeader
        if not OverviewHeader or not OverviewHeader.Parent then return nil end
        local size = OverviewHeader.AbsoluteSize
        if size.X < 4 or size.Y < 2 then return nil end
        local corner = OverviewHeader.AbsolutePosition
        local point = Vector2.new(corner.X + size.X * 0.90, corner.Y)
        local node = OverviewHeader
        while node and node ~= ScreenGui do
            if node:IsA("GuiObject") then
                if not node.Visible then return nil end
                if node.ClipsDescendants and not InRect(point, Rect(node), 4) then return nil end
            end
            node = node.Parent
        end
        -- Still a seat while the window is dragged partly off screen
        if node == ScreenGui then return point end
        return nil
    end

    local Sounds = {
        Scream = IdList(Cfg.Scream), Hit = IdList(Cfg.Hit), Slip = IdList(Cfg.Slip), Talk = IdList(Cfg.Talk),
        Fight = IdList(Cfg.Fight), Stolen = IdList(Cfg.BallAngry), FightAngry = IdList(Cfg.FightAngry),
    }
    local GAIN = {0.3, 0.6, 1, 1.7, 2.6} -- the 1 to 5 volume sliders, 3 leaves sounds as they are
    -- Plays one sound of a group, picked at random; an empty list plays nothing.
    local function Play(Group, Volume, Parent)
        local List = Sounds[Group]
        if #List == 0 then return nil end
        local Level = Group == "Talk" and Library.MascotTalkVolume or Library.MascotVolume
        local Snd = Instance.new("Sound")
        Snd.Name = "Mascot" .. Group
        Snd.SoundId = List[math.random(#List)]
        Snd.Volume = (Volume or 1)*GAIN[math.clamp(math.round(tonumber(Level) or 3), 1, 5)]
        Snd.Parent = Parent or ScreenGui
        Snd:Play()
        Snd.Ended:Once(function() Snd:Destroy() end)
        task.delay(12, function() if Snd.Parent then Snd:Destroy() end end)
        return Snd
    end
    local function IsPress(Input)
        return Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch
    end
    local function Hidden(P)
        return not P.S.Ready or not P.S.Initialized or not (P.Info.Visible or P.S.Veil)
    end

    local function BuildPlatforms(C)
        local List, Seen = {}, {}
        local Tab = Library.ActiveTab
        if not Tab then return List end
        local function Add(Box)
            local Holder = Box and Box.BoxHolder
            if not Holder or Seen[Holder] or not Holder.Parent or not Shown(Holder) then return end
            Seen[Holder] = true
            local R = Rect(Holder)
            if R.R-R.L < 24 or R.T < C.T-1 or R.T > C.B-26 or R.R < C.L or R.L > C.R then return end
            List[#List+1] = {L=math.max(R.L,C.L), R=math.min(R.R,C.R), Y=R.T, Gui=Holder}
        end
        for _, B in pairs(Tab.Groupboxes or {}) do Add(B) end
        for _, B in pairs(Tab.Tabboxes or {}) do Add(B) end
        return List
    end
    -- Windows of other scripts (Obsidian, its forks and similar libraries). Their top edge and
    -- groupboxes become platforms. Library:AddMascotSurface(Frame) adds one by hand.
    local Windows, NextScan = {}, 0
    local RobloxGuis = {"robloxgui", "experiencechat", "topbar", "playerlist", "purchaseprompt", "devconsole", "captureoverlay",
        "headset", "toast", "bubblechat", "inexperience", "foundation", "themeprovider", "teleport", "notification", "roblox"}
    local function FindBoxes(Win)
        local Boxes, Width, Budget = {}, Win.AbsoluteSize.X, 900
        local function Walk(Node, Clip, Depth)
            for _, Child in ipairs(Node:GetChildren()) do
                Budget = Budget - 1
                if Budget <= 0 then return end
                if Child:IsA("GuiObject") and Child.Visible then
                    local Size = Child.AbsoluteSize
                    if Clip and Size.X >= Width*0.22 and Size.Y >= 40 and Child.BackgroundTransparency < 1 and not Child:IsA("TextLabel") then
                        Boxes[#Boxes+1] = {Gui=Child, Clip=Clip}
                    elseif Depth < 12 then
                        Walk(Child, Child:IsA("ScrollingFrame") and Child or Clip, Depth+1)
                    end
                end
            end
        end
        Walk(Win, nil, 0)
        return Boxes
    end
    local function ScanWindows(Screen)
        local Found, Seen = {}, {}
        local function Add(Gui)
            if not Seen[Gui] then
                Seen[Gui] = true
                Found[#Found+1] = {Gui=Gui, Boxes=FindBoxes(Gui)}
            end
        end
        local SW, SH = Screen.R-Screen.L, Screen.B-Screen.T
        local function LooksLikeWindow(Gui)
            local Size = Gui.AbsoluteSize
            if Size.X < 220 or Size.Y < 140 or Size.X > SW*0.92 or Size.Y > SH*0.95 then return false end
            if Gui.BackgroundTransparency > 0.95 and not Gui:IsA("ImageLabel") and not Gui:IsA("CanvasGroup") then return false end
            return Gui:FindFirstChildWhichIsA("ScrollingFrame", true) ~= nil and Gui:FindFirstChildWhichIsA("TextLabel", true) ~= nil
        end
        local function Search(Node, Depth)
            for _, Child in ipairs(Node:GetChildren()) do
                if Child:IsA("GuiObject") and Child.Visible then
                    if LooksLikeWindow(Child) then Add(Child)
                    elseif Depth < 3 then Search(Child, Depth+1) end
                end
            end
        end
        local function Root(Holder, NamedOnly)
            for _, Gui in ipairs(Holder:GetChildren()) do
                pcall(function()
                    if not Gui:IsA("ScreenGui") then
                        if Gui:IsA("Folder") then Root(Gui, NamedOnly) end
                        return
                    end
                    if Gui == ScreenGui or not Gui.Enabled then return end
                    local Name = Gui.Name:lower()
                    if NamedOnly and not (Name:find("obsidian") or Name:find("linoria") or Name:find("oblivion")) then return end
                    for _, Skip in ipairs(RobloxGuis) do
                        if Name:find(Skip, 1, true) then return end
                    end
                    Search(Gui, 1)
                end)
            end
        end
        local Hidden = select(2, pcall(gethui))
        if typeof(Hidden) == "Instance" then pcall(Root, Hidden) end
        if Hidden ~= CoreGui then pcall(Root, CoreGui) end
        pcall(function() Root(Player:FindFirstChildOfClass("PlayerGui"), true) end)
        for _, Gui in ipairs(Library.MascotSurfaces or {}) do
            if typeof(Gui) == "Instance" and Gui:IsA("GuiObject") and Gui.Parent then Add(Gui) end
        end
        return Found
    end
    -- Everything he can stand on outside the menu: its own top edge plus other windows
    local function BuildOuter(UIOpen, M, Screen, Now)
        local List = {}
        if UIOpen then
            List[1] = {L=M.L, R=M.R, Y=M.T, Gui=Main, Win=Main, W=M, Top=true, Solid=true}
        end
        if Now > NextScan then
            NextScan = Now + 2
            Windows = ScanWindows(Screen)
        end
        for _, Win in ipairs(Windows) do
            if Win.Gui.Parent and Shown(Win.Gui) then
                local W = Rect(Win.Gui)
                if W.T > Screen.T+20 then
                    List[#List+1] = {L=W.L, R=W.R, Y=W.T, Gui=Win.Gui, Win=Win.Gui, W=W, Top=true}
                end
                for _, Box in ipairs(Win.Boxes) do
                    if Box.Gui.Parent and Box.Clip.Parent and Shown(Box.Gui) then
                        local R, Cl = Rect(Box.Gui), Rect(Box.Clip)
                        if R.T > math.max(Cl.T-1, W.T+14) and R.T < math.min(Cl.B, W.B)-26 and R.R > Cl.L and R.L < Cl.R then
                            List[#List+1] = {L=math.max(R.L,Cl.L), R=math.min(R.R,Cl.R), Y=R.T, Gui=Box.Gui, Win=Win.Gui, W=W}
                        end
                    end
                end
            end
        end
        return List
    end

    -- ======================================================================
    -- Ball (soccer, basketball, beach ball ...) with its own screen-space physics
    -- ======================================================================
    local BallKinds = {
        ["Soccer ball"] = {Emoji="⚽"}, ["Basketball"] = {Emoji="🏀"}, ["Volleyball"] = {Emoji="🏐"},
        ["Tennis ball"] = {Emoji="🎾"}, ["Football"] = {Emoji="🏈"}, ["Baseball"] = {Emoji="⚾"},
        ["Bowling ball"] = {Emoji="🎳"}, ["Eight ball"] = {Emoji="🎱"}, ["Beach ball"] = {Beach=true},
    }
    local BallNames = {"Soccer ball","Basketball","Volleyball","Tennis ball","Football","Baseball","Bowling ball","Eight ball","Beach ball"}

    local function RemoveBall()
        if Shared.Ball then
            Shared.Ball.Gui:Destroy()
            Shared.Ball = nil
        end
    end
    -- Lets go of the ball if this mascot carries it
    local function DropBall(S, Velocity)
        local B = Shared.Ball
        if B and B.Holder == S then
            B.Holder = nil
            B.Vel = Velocity or Vector2.new(0,-160)
        end
    end
    local function SpawnBall(Kind)
        RemoveBall()
        if not BallKinds[Kind] then Kind = BallNames[math.random(#BallNames)] end
        local Def = BallKinds[Kind]
        local Gui = Instance.new("TextButton")
        Gui.Name = "MascotBall"
        Gui.AutoButtonColor = false
        Gui.AnchorPoint = Vector2.new(0.5, 0.5)
        Gui.BorderSizePixel = 0
        Gui.ZIndex = 14
        Gui.Selectable = false
        if Def.Beach then
            Gui.Text = ""
            Gui.BackgroundColor3 = Color3.new(1,1,1)
            local Round = Instance.new("UICorner"); Round.CornerRadius = UDim.new(1,0); Round.Parent = Gui
            local Stripes = Instance.new("UIGradient")
            Stripes.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(235,60,60)), ColorSequenceKeypoint.new(0.2, Color3.fromRGB(235,60,60)),
                ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255,255,255)), ColorSequenceKeypoint.new(0.4, Color3.fromRGB(255,255,255)),
                ColorSequenceKeypoint.new(0.4, Color3.fromRGB(60,140,235)), ColorSequenceKeypoint.new(0.6, Color3.fromRGB(60,140,235)),
                ColorSequenceKeypoint.new(0.6, Color3.fromRGB(255,215,60)), ColorSequenceKeypoint.new(0.8, Color3.fromRGB(255,215,60)),
                ColorSequenceKeypoint.new(0.8, Color3.fromRGB(60,200,110)), ColorSequenceKeypoint.new(1, Color3.fromRGB(60,200,110)),
            })
            Stripes.Rotation = 35
            Stripes.Parent = Gui
        else
            Gui.BackgroundTransparency = 1
            Gui.Text = Def.Emoji
            Gui.TextColor3 = Color3.new(1,1,1)
        end
        Gui.Parent = ScreenGui
        -- Next to the first mascot that is around, inside the menu if that is where he is
        local Ctx, Near = Shared.Ctx, nil
        for _, P in ipairs(Shared.Pets) do
            if not Near and not Hidden(P) then Near = P end
        end
        local Inside = Ctx ~= nil and Ctx.UIOpen and (Near == nil or Near.S.Inside or Near.SeatInside())
        local Spawn = (Near and Near.S.Position or Vector2.new(Mouse.X, Mouse.Y)) + Vector2.new((math.random()<0.5 and -1 or 1)*90, -80)
        if Ctx then
            local Sp = Inside and Ctx.C or Ctx.Screen
            Spawn = Vector2.new(math.clamp(Spawn.X, Sp.L+20, math.max(Sp.L+20, Sp.R-20)), math.max(Spawn.Y, Sp.T+20))
        end
        local B = {Gui=Gui, Pos=Spawn, Vel=Vector2.new(0,-120), Rot=0, R=15, Inside=Inside}
        Shared.Ball = B
        Gui.InputBegan:Connect(function(Input)
            if B.Drag or not IsPress(Input) then return end
            B.Holder, B.Owner = nil, nil
            B.Drag = Input
            B.Samples = {{P=InputPoint(Input), T=os.clock()}}
        end)
    end
    local function BallStep(D, Ctx)
        local B = Shared.Ball
        if not B then return end
        if not B.Gui.Parent then Shared.Ball = nil return end
        local Scale, Root = Ctx.Scale, ScreenGui.AbsolutePosition
        B.R = 15*Scale
        B.Gui.Size = UDim2.fromOffset(B.R*2, B.R*2)
        B.Gui.TextSize = math.floor(B.R*1.7)
        local Holder = B.Holder
        if Holder and (Holder.Dead or Holder.Down or Holder.Grab) then DropBall(Holder) Holder = nil end
        if Holder then B.Inside = Holder.Inside end
        if B.Inside and not Ctx.UIOpen then B.Gui.Visible = false return end
        B.Gui.Visible = not (Holder and Holder.Veil)
        if B.Drag then
            local P = InputPoint(B.Drag)
            local Now = os.clock()
            B.Samples[#B.Samples+1] = {P=P, T=Now}
            while #B.Samples > 1 and Now-B.Samples[1].T > 0.1 do table.remove(B.Samples,1) end
            B.Pos = B.Pos:Lerp(P, 1-math.exp(-40*D))
            B.Vel = Vector2.zero
        elseif Holder then
            -- Carried above the head in both hands
            local Bob = Holder.Mode == "Walk" and math.abs(math.sin(Holder.Clock*9))*2 or 0
            local Goal = Holder.Position - Vector2.new(0, Holder.RY + B.R*0.8 + Bob)
            B.Pos = B.Pos:Lerp(Goal, 1-math.exp(-26*D))
            B.Vel = Vector2.zero
            B.Rot = B.Rot + Holder.WalkDir*(Holder.Mode == "Walk" and 30 or 0)*D
        else
            if (B.Inside or B.OnMain) and Ctx.UIOpen then B.Pos = B.Pos + Shared.Moved end
            B.OnMain = false
            local Rest = 0.72
            -- Short steps at high speed, so it can never jump through a surface
            local Steps = math.clamp(math.ceil(B.Vel.Magnitude*D/(B.R*0.5)), 3, 16)
            local Step = D/Steps
            for _=1,Steps do
                local Before = B.Pos
                B.Vel = ClampV(B.Vel + Vector2.new(0,900*Step), 2400)
                B.Pos = B.Pos + B.Vel*Step
                -- The mascots are soft ellipses; the ball bounces off them. Surfaces come after,
                -- otherwise a shove could press it through the floor.
                for _, P in ipairs(Shared.Pets) do
                    local S = P.S
                    if not Hidden(P) and not S.Perch and not S.Veil and not S.Cross and (S.Inside == true) == (B.Inside == true) then
                        local Ex = (B.Pos.X-S.Position.X)/(S.RX+B.R)
                        local Ey = (B.Pos.Y-S.Position.Y)/(S.RY+B.R)
                        local Len2 = Ex*Ex+Ey*Ey
                        if Len2 < 1 then
                            local Nrm = Len2 > 1e-4 and Vector2.new(Ex,Ey).Unit or Vector2.new(0,-1)
                            B.Pos = S.Position + Vector2.new(Nrm.X*(S.RX+B.R), Nrm.Y*(S.RY+B.R))
                            local Dn = (B.Vel - S.Velocity):Dot(Nrm)
                            if Dn < 0 then B.Vel = B.Vel - Nrm*(Dn*1.7) + Vector2.new(S.WalkDir*S.WalkPx*0.5,0) end
                        end
                    end
                end
                local function FloorHit(Y)
                    B.Pos = Vector2.new(B.Pos.X, Y-B.R)
                    if B.Vel.Y > 90 then B.Vel = Vector2.new(B.Vel.X*0.985, -B.Vel.Y*Rest) else B.Vel = Vector2.new(B.Vel.X*math.exp(-0.9*Step), math.min(B.Vel.Y, 0)) end
                end
                local function Top(L, R, Y)
                    if B.Vel.Y >= 0 and Before.Y+B.R <= Y+5 and B.Pos.Y+B.R >= Y and B.Pos.X >= L and B.Pos.X <= R then
                        FloorHit(Y)
                        return true
                    end
                    return false
                end
                local function Sides(L, R)
                    if B.Pos.X < L+B.R then B.Pos = Vector2.new(L+B.R,B.Pos.Y); B.Vel = Vector2.new(math.abs(B.Vel.X)*Rest,B.Vel.Y) end
                    if B.Pos.X > R-B.R then B.Pos = Vector2.new(R-B.R,B.Pos.Y); B.Vel = Vector2.new(-math.abs(B.Vel.X)*Rest,B.Vel.Y) end
                end
                if B.Inside then
                    local Sp = Ctx.C
                    Sides(Sp.L, Sp.R)
                    if B.Vel.Y < 0 and Before.Y-B.R >= Sp.T-1 and B.Pos.Y-B.R < Sp.T then
                        B.Pos = Vector2.new(B.Pos.X,Sp.T+B.R); B.Vel = Vector2.new(B.Vel.X,-B.Vel.Y*Rest)
                    end
                    for _, P in ipairs(Ctx.Plats) do Top(P.L, P.R, P.Y) end
                    if B.Pos.Y+B.R >= Sp.B then FloorHit(Sp.B) end
                else
                    local M = Ctx.M
                    if Ctx.UIOpen and B.Pos.X+B.R > M.L and B.Pos.X-B.R < M.R and B.Pos.Y+B.R > M.T and B.Pos.Y-B.R < M.B then
                        -- The menu is solid from outside; whatever starts within it belongs inside
                        if Before.Y+B.R <= M.T+5 then
                            FloorHit(M.T)
                            B.OnMain = true
                        elseif Before.X+B.R <= M.L+1 then
                            B.Pos = Vector2.new(M.L-B.R,B.Pos.Y); B.Vel = Vector2.new(-math.abs(B.Vel.X)*Rest,B.Vel.Y)
                        elseif Before.X-B.R >= M.R-1 then
                            B.Pos = Vector2.new(M.R+B.R,B.Pos.Y); B.Vel = Vector2.new(math.abs(B.Vel.X)*Rest,B.Vel.Y)
                        elseif Before.Y-B.R >= M.B-1 then
                            B.Pos = Vector2.new(B.Pos.X,M.B+B.R); B.Vel = Vector2.new(B.Vel.X,math.abs(B.Vel.Y)*Rest)
                        else
                            B.Inside = true
                        end
                    end
                    if not B.Inside then
                        if Ctx.UIOpen and Rail.Visible then Top(Ctx.N.L, Ctx.N.R, Ctx.N.T) end
                        for _, P in ipairs(Ctx.Outer) do if not P.Solid then Top(P.L, P.R, P.Y) end end
                        local Sc = Ctx.Screen
                        Sides(Sc.L, Sc.R)
                        if B.Pos.Y+B.R >= Sc.B then FloorHit(Sc.B) end
                    end
                end
            end
        end
        B.Rot = B.Rot + (B.Vel.X/B.R)*D*57.3
        B.Gui.Rotation = B.Rot % 360
        B.Gui.Position = UDim2.fromOffset(B.Pos.X-Root.X, B.Pos.Y-Root.Y)
    end

    -- ======================================================================
    -- Bananas
    -- ======================================================================
    local MAX_BANANAS, BANANA_LIFE = 10, 600
    -- Drops a banana at X; it falls onto whatever is below. Returns false when ten are out already.
    local function DropBanana(X, Y, Inside, Scale)
        if #Shared.Bananas >= MAX_BANANAS then return false end
        local Gui = SeasonArt.Sprite("banana", ScreenGui, 14)
        Gui.Name = "MascotBanana"
        Gui.Size = UDim2.fromOffset(34*Scale, 24*Scale)
        local B = {Gui=Gui, X=X, Y=Y, VY=0, Inside=Inside, Born=os.clock()}
        local Grip = Instance.new("TextButton")
        Grip.Name = "Grip"
        Grip.Text = ""
        Grip.AutoButtonColor = false
        Grip.BackgroundTransparency = 1
        Grip.Size = UDim2.fromScale(1, 1)
        Grip.ZIndex = 14
        Grip.Parent = Gui
        Grip.InputBegan:Connect(function(Input)
            if B.Drag or not IsPress(Input) then return end
            B.Drag = Input
            B.Grab = Vector2.new(B.X, B.Y) - InputPoint(Input)
        end)
        table.insert(Shared.Bananas, B)
        return true
    end
    local function ClearBananas()
        for _, B in ipairs(Shared.Bananas) do B.Gui:Destroy() end
        table.clear(Shared.Bananas)
    end
    local function SpawnBanana()
        local Ctx, Near = Shared.Ctx, {}
        for _, P in ipairs(Shared.Pets) do
            if not Hidden(P) then Near[#Near+1] = P end
        end
        if not Ctx or #Near == 0 then return false end
        local Who = Near[math.random(#Near)]
        local S = Who.S
        local Inside = Ctx.UIOpen and (S.Inside or Who.SeatInside())
        local Sp = Inside and Ctx.C or Ctx.Screen
        local Dir = S.Mode == "Walk" and S.WalkDir or (math.random() < 0.5 and -1 or 1)
        local X = S.Position.X + Dir*Rand(50,200)*Ctx.Scale
        if X < Sp.L+20 or X > Sp.R-20 then X = S.Position.X*2 - X end
        X = math.clamp(X, Sp.L+20, math.max(Sp.L+20, Sp.R-20))
        if DropBanana(X, S.Position.Y - S.RY, Inside, Ctx.Scale) then return true end
        Library:Notify({Title = "Mascot", Description = "10 bananas are already out", Time = 3})
        return false
    end
    local function BananaStep(D, Ctx, Now)
        local Root = ScreenGui.AbsolutePosition
        for I = #Shared.Bananas, 1, -1 do
            local B = Shared.Bananas[I]
            if not B.Gui.Parent or (Now-B.Born > BANANA_LIFE and not B.Drag) then
                B.Gui:Destroy()
                table.remove(Shared.Bananas, I)
            elseif B.Drag then
                local P = InputPoint(B.Drag) + B.Grab
                local Sc = Ctx.Screen
                B.X, B.Y = math.clamp(P.X, Sc.L+8, Sc.R-8), math.clamp(P.Y, Sc.T+20, Sc.B)
                B.VY, B.Sup, B.Born = 0, nil, Now
                B.Gui.Visible = true
            elseif B.Inside and not Ctx.UIOpen then
                B.Gui.Visible = false
            else
                -- Nearest surface at or below it, checked every frame so it rides moving windows
                local Sp = B.Inside and Ctx.C or Ctx.Screen
                if B.Inside then B.X, B.Y = B.X+Shared.Moved.X, B.Y+Shared.Moved.Y end
                local Floor, On = Sp.B, nil
                if B.Sup and B.Sup.Parent and Shown(B.Sup) then
                    local R = Rect(B.Sup)
                    if math.abs(R.T-B.Y) < 60 then
                        B.X, B.Y = R.L+B.Off, R.T
                    end
                end
                for _, P in ipairs(B.Inside and Ctx.Plats or Ctx.Outer) do
                    if B.X >= P.L and B.X <= P.R and P.Y >= B.Y-4 and P.Y < Floor then Floor, On = P.Y, P.Gui end
                end
                if B.Inside then B.X = math.clamp(B.X, Sp.L+8, math.max(Sp.L+8, Sp.R-8)) end
                if B.Y < Floor-1 then
                    B.Sup = nil
                    B.VY = B.VY + 900*D
                    B.Y = B.Y + B.VY*D
                end
                if B.Y >= Floor-1 then
                    B.Y, B.VY, B.Sup = Floor, 0, On
                    B.Off = On and B.X-Rect(On).L or 0
                end
                B.Gui.Visible = true
                for _, P in ipairs(Shared.Pets) do
                    local S = P.S
                    if B.VY == 0 and not Hidden(P) and S.Ground and not S.Down and not S.Grab and not S.Perch and not S.Climb and not S.Veil
                        and (B.Inside == true) == (S.Inside == true)
                        and math.abs(S.Position.X-B.X) < S.RX*0.7 and math.abs((S.Position.Y+S.RY)-B.Y) < 16 then
                        table.remove(Shared.Bananas, I)
                        B.Gui:Destroy()
                        P.Slip()
                        break
                    end
                end
            end
            B.Gui.Position = UDim2.fromOffset(B.X-Root.X, B.Y-10*Ctx.Scale-Root.Y)
        end
    end
    Library:GiveSignal(UserInputService.InputEnded:Connect(function(Input)
        local function Mine(Drag)
            return Drag and (Input == Drag or (Drag.UserInputType == Enum.UserInputType.MouseButton1 and Input.UserInputType == Enum.UserInputType.MouseButton1))
        end
        local Ctx = Shared.Ctx
        local function Within(X, Y)
            return Ctx ~= nil and Ctx.UIOpen and X > Ctx.M.L and X < Ctx.M.R and Y > Ctx.M.T+4 and Y < Ctx.M.B+4
        end
        local B = Shared.Ball
        if B and Mine(B.Drag) then
            local First, Last = B.Samples[1], B.Samples[#B.Samples]
            local V = Vector2.zero
            if First and Last and Last.T-First.T > 0.01 then V = (Last.P-First.P)/(Last.T-First.T) end
            B.Vel = ClampV(V, 1800)
            B.Drag = nil
            B.Inside = Within(B.Pos.X, B.Pos.Y)
        end
        for _, Ba in ipairs(Shared.Bananas) do
            if Mine(Ba.Drag) then
                Ba.Drag = nil
                Ba.Inside = Within(Ba.X, Ba.Y)
                if Ba.Inside then Ba.Y = math.min(Ba.Y, Ctx.C.B) end
            end
        end
    end))

    -- ======================================================================
    -- Social life: conversations, shoving, ball theft and cartoon fights.
    -- Every scene ends on its own after SCENE_MAX seconds at the latest.
    -- ======================================================================
    local SCENE_MAX = 19
    local function SideOf(A, B) return A.S.Position.X >= B.S.Position.X and 1 or -1 end
    local function Range(P)
        local S = P.S
        if S.SupL and S.SupR then return S.SupL, S.SupR end
        return P.LastL or S.Position.X, P.LastR or S.Position.X
    end
    local function SameSurface(A, B)
        local SA, SB = A.S, B.S
        if not SA.Ground or not SB.Ground or (SA.Inside or A.SeatInside()) ~= (SB.Inside or B.SeatInside()) then return false end
        if math.abs((SA.Position.Y+SA.RY)-(SB.Position.Y+SB.RY)) > 16 then
            -- A seated body reaches lower than its seat
            if not SB.Perch or not SB.Perch.LastPoint or math.abs(SB.Perch.LastPoint.Y-(SA.Position.Y+SA.RY)) > 16 then return false end
        end
        local L, R = Range(A)
        return SB.Position.X >= L-SA.RX and SB.Position.X <= R+SA.RX
    end
    local function EndScene(Sc)
        if Sc.Done then return end
        Sc.Done = true
        local Index = table.find(Shared.Scenes, Sc)
        if Index then table.remove(Shared.Scenes, Index) end
        if Sc.Cloud then
            Sc.Cloud.Fade = 0.45
            Sc.Cloud = nil
        end
        for _, P in ipairs({Sc.A, Sc.B}) do
            local S = P.S
            if S.Scene == Sc then
                S.Scene, S.Veil, S.Look = nil, false, nil
                S.SocialCD = os.clock() + Rand(20, 50)
                if S.AI.State == "Scene" then
                    local B = Shared.Ball
                    S.AI = B and B.Holder == S and {State="Carry", Timer=Rand(6,12)} or {State="Idle", Timer=Rand(0.6,1.6)}
                    S.Mode, S.WalkPx = nil, 0
                end
            end
        end
    end
    local function WalkOff(P, Dir, Speed)
        local L, R = Range(P)
        local S = P.S
        if S.Perch or S.Down then return end
        local X = S.Position.X + Dir*Rand(110,260)
        if X < L or X > R then X = Dir > 0 and R or L end
        S.AI = {State="Walk", TargetX=X, Timer=8, LastX=S.Position.X, Stuck=0, Speed=Speed}
    end
    local function StartScene(Kind, A, B, Extra)
        local Sc = {Kind=Kind, A=A, B=B, T=0, PT=0, Phase="Go"}
        if Extra then for K, V in pairs(Extra) do Sc[K] = V end end
        for _, P in ipairs({A, B}) do
            P.S.Scene, P.S.Emote, P.S.Look = Sc, nil, nil
            P.S.LastInteract = os.clock()
            if not P.S.Perch then P.S.AI = {State="Scene"} end
        end
        table.insert(Shared.Scenes, Sc)
        return Sc
    end
    local function Phase(Sc, Name) Sc.Phase, Sc.PT = Name, 0 end
    local function Stand(P, Look)
        P.S.Mode, P.S.WalkPx, P.S.Look = nil, 0, Look
    end
    -- Smoke cloud with stars popping out of it
    local Clouds = {}
    local function NewCloud()
        local Cloud = {Parts={}, T=0, X=0, Y=0}
        for I = 1, 13 do
            Cloud.Parts[I] = {Gui=SeasonArt.Sprite(I%2 == 0 and "smoke1" or "smoke2", ScreenGui, 18), A=I/12*math.pi*2, Seed=Rand(0,9), Centre=I == 13}
        end
        for I = 14, 18 do
            Cloud.Parts[I] = {Gui=SeasonArt.Sprite(I%2 == 0 and "star1" or "star2", ScreenGui, 19), Star=true, Life=Rand(-0.3,0)}
        end
        for _, Part in ipairs(Cloud.Parts) do Part.Gui.Name = "MascotCloud" end
        table.insert(Clouds, Cloud)
        return Cloud
    end
    local function CloudStep(D, Ctx)
        local Root, White = ScreenGui.AbsolutePosition, Color3.new(1,1,1)
        for I = #Clouds, 1, -1 do
            local Cl = Clouds[I]
            Cl.T = Cl.T + D
            if Cl.Fade then Cl.Fade = Cl.Fade - D end
            local Alpha = Cl.Fade and math.clamp(Cl.Fade/0.45, 0, 1) or 1
            local Grow = math.min(1, Cl.T*5)*(Cl.Fade and 1.5-0.5*Alpha or 1)
            for _, Part in ipairs(Cl.Parts) do
                local X, Y, Size, Fade = 0, 0, 0, 1-Alpha
                if Part.Star then
                    Part.Life = Part.Life - D
                    if Part.Life <= -0.12 and not Cl.Fade then
                        Part.Life, Part.Max = Rand(0.18,0.34), 0.34
                        local A = Rand(0, math.pi*2)
                        Part.X, Part.Y, Part.Rot = math.cos(A)*Rand(34,58), math.sin(A)*Rand(28,46), Rand(-40,40)
                    end
                    if Part.Life > 0 then
                        X, Y = Part.X, Part.Y
                        Size = 34*math.sin(math.pi*math.clamp(Part.Life/Part.Max, 0, 1))
                        Part.Gui.Rotation = Part.Rot
                    end
                else
                    local Wob = math.sin(Cl.T*11+Part.Seed*3)
                    local Spin = Part.A + Cl.T*1.6
                    local Far = Part.Centre and 0 or 30+Wob*5
                    X, Y = math.cos(Spin)*Far, math.sin(Spin)*Far*0.78
                    Size = (Part.Centre and 78 or 50)+Wob*7
                    Part.Gui.Rotation = Wob*14
                end
                Size = math.max(1, math.round(Size*Ctx.Scale*Grow))
                Part.Gui.Size = UDim2.fromOffset(Size, Size)
                Part.Gui.Position = UDim2.fromOffset(Cl.X+X*Ctx.Scale*Grow-Root.X, Cl.Y+Y*Ctx.Scale*Grow-Root.Y)
                Part.Gui.Visible = not (Cl.Inside and not Ctx.UIOpen)
                SeasonArt.Tint(Part.Gui, White, Fade)
            end
            if Cl.Fade and Cl.Fade <= 0 then
                for _, Part in ipairs(Cl.Parts) do Part.Gui:Destroy() end
                table.remove(Clouds, I)
            end
        end
    end
    local function BeginFight(Sc)
        local A, B = Sc.A.S, Sc.B.S
        Phase(Sc, "Fight")
        Sc.Len, Sc.NextHit = math.clamp(18-Sc.T, 1.6, Rand(2.6,4)), 0
        Sc.Dir = SideOf(Sc.A, Sc.B)
        for _, S in ipairs({A, B}) do
            DropBall(S, Vector2.new(Rand(-160,160), -430))
            S.Veil, S.Emote = true, nil
            S.Velocity, S.Spin = Vector2.zero, 0
        end
        Sc.Mid = (A.Position.X+B.Position.X)/2
        Sc.Cloud = NewCloud()
        Sc.Cloud.X, Sc.Cloud.Y, Sc.Cloud.Inside = Sc.Mid, (A.Position.Y+B.Position.Y)/2, A.Inside
    end
    -- What each participant does this frame. Runs inside his own behaviour step.
    local function Act(Sc, P, D, Ctx)
        local S = P.S
        local Me, Other = P == Sc.A, P == Sc.A and Sc.B or Sc.A
        local O = Other.S
        local Gap = S.RX+O.RX
        local L, R = Range(P)
        local function Beside(Side, Extra)
            local X = O.Position.X + Side*(Gap+Extra)
            if X < L or X > R then X = O.Position.X - Side*(Gap+Extra) end
            return X
        end
        if Sc.Kind == "Talk" then
            if Me and Sc.Phase == "Go" then
                S.Look = nil
                if P.WalkTo(Beside(SideOf(P, Other), 10), 1.35, D, Ctx) then
                    Phase(Sc, "Chat")
                    Sc.Len, Sc.Next = Rand(5,10), 0
                end
            else
                Stand(P, -SideOf(P, Other))
            end
        elseif Sc.Kind == "Push" then
            if Sc.Phase == "Go" then
                if Me then
                    S.Look = nil
                    if P.WalkTo(O.Position.X - Sc.Dir*(Gap-4), 1.35, D, Ctx) then
                        Phase(Sc, "Shove")
                        P.SetEmote("Push", 0.5)
                        Stand(P, Sc.Dir)
                    end
                else
                    Stand(P, nil)
                end
            elseif not Me and Sc.Stumble and table.find(Shared.Bananas, Sc.Banana) then
                -- Arms flailing, backwards, straight onto the peel
                S.Look = -Sc.Dir
                P.WalkTo(Sc.Banana.X + Sc.Dir*30, 3, D, Ctx)
            else
                Stand(P, Me and Sc.Dir or nil)
            end
        elseif Sc.Kind == "Steal" then
            local B = Shared.Ball
            if Sc.Phase == "Go" and B then
                if Me then
                    if P.WalkTo(B.Pos.X, 1.6, D, Ctx) or math.abs(B.Pos.X-S.Position.X) < S.RX+B.R+8 then
                        if (B.Holder == O or B.Holder == nil) and not B.Drag and math.abs(B.Pos.Y-S.Position.Y) < S.RY*2+B.R*2 then
                            B.Holder, B.Owner = S, O
                            Phase(Sc, "Chase")
                            Sc.Dir, Sc.GiveUp = SideOf(P, Other), Rand(5.5,8.5)
                            Other.Angry(6, "Stolen")
                        end
                    end
                else
                    Stand(P, nil)
                end
            elseif Sc.Phase == "Chase" then
                S.Look = nil
                local Dx = O.Position.X-S.Position.X
                if Me then
                    -- Run away; cornered at an edge he leaps back over his pursuer
                    local Edge = Sc.Dir > 0 and R-S.RX or L+S.RX
                    if math.abs(Edge-S.Position.X) < 8 then
                        Sc.Dir = -Sc.Dir
                        Sc.Jump = true
                    end
                    if Sc.Jump and math.abs(Dx) < 80*Ctx.Scale then
                        Sc.Jump = false
                        P.Hop(440, Sc.Dir*260)
                    else
                        P.WalkTo(S.Position.X + Sc.Dir*60, 1.95, D, Ctx)
                    end
                elseif Sc.PT > 0.7 then
                    P.WalkTo(O.Position.X, 1.8+math.min(Sc.PT*0.06, 0.45), D, Ctx)
                else
                    Stand(P, Dx > 0 and 1 or -1)
                end
            end
        end
        if Sc.Phase == "Fight" then Stand(P, nil) end
    end
    Shared.Act = Act
    local function SceneStep(Sc, D, Ctx, Now)
        Sc.T, Sc.PT = Sc.T+D, Sc.PT+D
        local A, B = Sc.A, Sc.B
        local SA, SB = A.S, B.S
        for _, P in ipairs({A, B}) do
            if P.S.Dead or P.S.Grab or P.S.Hold or P.S.Scene ~= Sc or Hidden(P) then return EndScene(Sc) end
        end
        if Sc.T > SCENE_MAX then return EndScene(Sc) end
        local Dx = SB.Position.X-SA.Position.X

        if Sc.Phase == "Go" then
            if Sc.PT > 8 or (SA.Ground and SB.Ground and not SameSurface(A, B)) then return EndScene(Sc) end
            if Sc.Kind == "Steal" then
                local Ball = Shared.Ball
                if not Ball or Ball.Drag or not (Ball.Holder == SB or (Ball.Holder == nil and Ball.Owner == SB)) then return EndScene(Sc) end
            end
        elseif Sc.Phase == "Chat" then
            SA.Look, SB.Look = Dx > 0 and 1 or -1, Dx > 0 and -1 or 1
            SA.LastInteract, SB.LastInteract = Now, Now
            if math.abs(Dx) > 220*Ctx.Scale or Sc.PT > Sc.Len then
                A.SetEmote("Wave", 1.2)
                if not SB.Perch then B.SetEmote("Wave", 1.2) end
                EndScene(Sc)
                WalkOff(A, Dx > 0 and -1 or 1)
                WalkOff(B, Dx > 0 and 1 or -1)
                return
            end
            if Now >= Sc.Next then
                Sc.Speaker = Sc.Speaker == A and B or A
                local Dur = math.min(Rand(1,2.3), math.max(0.6, Sc.Len-Sc.PT))
                Sc.Speaker.Say(Dur)
                Sc.Next = Now + Dur + Rand(0.1,0.5)
            end
        elseif Sc.Phase == "Shove" then
            if Sc.PT > 0.2 and not Sc.Hit then
                Sc.Hit = true
                Play("Hit", 0.7, B.Gui)
                if Sc.Banana and table.find(Shared.Bananas, Sc.Banana) and not Sc.Banana.Drag then
                    Sc.Stumble = true
                    B.SetEmote("Flail", 3)
                else
                    Sc.Safe = true
                    B.Shove(Sc.Dir)
                    Sc.Safe = false
                end
            end
            if Sc.Hit and not Sc.Laughed and (not Sc.Stumble or not table.find(Shared.Bananas, Sc.Banana)) then
                Sc.Laughed, Sc.PT = true, 1
                A.SetEmote("Cheer", 1.3)
            end
            if (Sc.Laughed and Sc.PT > 2.4) or Sc.PT > 4 then
                EndScene(Sc)
                WalkOff(A, -Sc.Dir)
            end
        elseif Sc.Phase == "Chase" then
            local Ball = Shared.Ball
            if not Ball or Ball.Holder ~= SA then return EndScene(Sc) end
            if Sc.PT > 1.8 and math.abs(Dx) < (SA.RX+SB.RX)*0.8 and math.abs(SA.Position.Y-SB.Position.Y) < SA.RY then
                if math.random() < 0.7 then
                    BeginFight(Sc)
                else
                    -- He simply snatches it back
                    Ball.Holder, Ball.Owner = SB, SB
                    EndScene(Sc)
                    A.SetEmote("Look", 2)
                    WalkOff(B, Dx > 0 and 1 or -1)
                    SB.AI = {State="Carry", Timer=Rand(6,12)}
                end
            elseif Sc.PT > Sc.GiveUp then
                Ball.Owner = SA
                EndScene(Sc)
                B.SetEmote("Look", 2.5)
                SA.AI = {State="Carry", Timer=Rand(6,12)}
            end
        elseif Sc.Phase == "Fight" then
            Sc.Mid = Sc.Mid + (SA.Inside and Shared.Moved.X or 0)
            SA.Position = Vector2.new(Sc.Mid+4, SA.Position.Y)
            SB.Position = Vector2.new(Sc.Mid-4, SB.Position.Y)
            Sc.Cloud.X = Sc.Mid + Rand(-2,2)
            Sc.Cloud.Y = (SA.Position.Y+SB.Position.Y)/2 + Rand(-2,2)
            Sc.NextHit = Sc.NextHit - D
            if Sc.NextHit <= 0 then
                Sc.NextHit = Rand(0.18,0.45)
                Play("Fight", 1, ScreenGui)
            end
            if Sc.PT > Sc.Len then
                -- Out they come, one of them or both still fuming
                local Dir = Sc.Dir
                SA.Position = Vector2.new(Sc.Mid+Dir*SA.RX, SA.Position.Y)
                SB.Position = Vector2.new(Sc.Mid-Dir*SB.RX, SB.Position.Y)
                EndScene(Sc)
                local Who = math.random(3)
                if Who ~= 2 then A.Angry(Rand(4,7), "FightAngry") end
                if Who ~= 1 then B.Angry(Rand(4,7), "FightAngry") end
                WalkOff(A, Dir, 1.25)
                WalkOff(B, -Dir, 1.25)
            end
        end
    end
    local function Free(P, Seated)
        local S = P.S
        if Hidden(P) or S.Grab or S.Hold or S.Scene or S.Climb or S.Cross or S.Down or S.Rise or S.Sleeping or not S.Ground then return false end
        if S.Perch then return Seated == true end
        local St = S.AI.State
        return St == "Idle" or St == "Walk" or St == "Play" or St == "Carry"
    end
    local function BananaFor(B)
        for _, Ba in ipairs(Shared.Bananas) do
            local Off = Ba.X-B.S.Position.X
            local L, R = Range(B)
            if not Ba.Drag and (Ba.Inside == true) == (B.S.Inside == true) and math.abs(Ba.Y-(B.S.Position.Y+B.S.RY)) < 10
                and math.abs(Off) > B.S.RX and math.abs(Off) < 280 and Ba.X > L-10 and Ba.X < R+10 then
                return Ba, Off > 0 and 1 or -1
            end
        end
        return nil, 0
    end
    -- Tries to start one scene. Kind forces a type, otherwise the situation decides.
    local function Socialise(Kind)
        local Pairs, Apart, Theft, Now = {}, {}, {}, os.clock()
        for _, A in ipairs(Shared.Pets) do
            for _, B in ipairs(Shared.Pets) do
                local Ready = Kind ~= nil or (Now > A.S.SocialCD and Now > B.S.SocialCD)
                if A ~= B and Free(A) and Free(B) and SameSurface(A, B) then Theft[#Theft+1] = {A, B} end
                if A ~= B and Ready and Free(A) and Free(B, true) then
                    local List = SameSurface(A, B) and Pairs or Apart
                    List[#List+1] = {A, B}
                end
            end
        end
        local Ball = Shared.Ball
        if (Kind == nil and math.random() < 0.7) or Kind == "Steal" then
            for _, Pair in ipairs(Theft) do
                local A, B = Pair[1], Pair[2]
                if Ball and not B.S.Perch and (Ball.Holder == B.S or (Ball.Holder == nil and Ball.Owner == B.S and B.S.AI.State == "Play")) then
                    return StartScene("Steal", A, B)
                end
            end
        end
        if Kind == "Steal" then return nil end
        if #Pairs > 0 then
            local Pair = Pairs[math.random(#Pairs)]
            local A, B = Pair[1], Pair[2]
            local Carrying = Ball and (Ball.Holder == A.S or Ball.Holder == B.S)
            local Peel, Dir = BananaFor(B)
            local Chance = Peel and 0.5 or 0.22
            if not B.S.Perch and not Carrying and (Kind == "Push" or (Kind == nil and math.random() < Chance)) then
                if not Peel then Dir = -SideOf(A, B) end
                return StartScene("Push", A, B, {Dir=Dir, Banana=Peel})
            end
            if Kind ~= "Push" and not Carrying then return StartScene("Talk", A, B) end
        elseif Kind == nil and #Apart > 0 and math.random() < 0.6 then
            -- Nobody on the same level: one of them goes visiting
            local Pair = Apart[math.random(#Apart)]
            Pair[1].Visit(Pair[2])
        end
        return nil
    end

    local SpawnPet
    SpawnPet = function(Opts)
    local REST_SECONDS = 0.85
    local IDLE_TO_SLEEP = 90   -- seconds seated without interaction before he lies down
    local ZZZ_AFTER = 60       -- seconds asleep before the Z's start floating
    local RISE_SECONDS = 0.27
    local CLIMB_REACH = 220    -- how high above his head he can still jump and grab an edge
    local SLIP_CHANCE = 0.3
    local Info = {Visible=false, X=0, FeetY=0, RX=10, RY=20, Ground=false, Moving=false, Dir=1, Velocity=Vector2.zero}
    local Me = {Name=Opts.Name, Home=Opts.Home, Info=Info}
    local Signals = {}
    local function Own(Connection)
        table.insert(Signals, Connection)
        return Library:GiveSignal(Connection)
    end
    local Pet = Instance.new("TextButton")
    Pet.Name = "AvatarMascot"
    Pet.Text = ""
    Pet.AutoButtonColor = false
    Pet.BackgroundTransparency = 1
    Pet.BorderSizePixel = 0
    Pet.AnchorPoint = Vector2.new(0.5, 0.5)
    Pet.Size = UDim2.fromOffset(84, 84)
    Pet.ZIndex = 15
    Pet.Active = true
    Pet.Selectable = false
    Pet.Visible = false
    Pet.Parent = ScreenGui

    local View = Instance.new("ViewportFrame")
    View.Name = "AvatarViewport"
    View.BackgroundTransparency = 1
    View.Size = UDim2.fromScale(1.22, 1.22)
    View.AnchorPoint = Vector2.new(0.5, 0.5)
    View.Position = UDim2.fromScale(0.5, 0.5)
    View.Ambient = Color3.fromRGB(175, 175, 175)
    View.LightColor = Color3.fromRGB(255, 250, 242)
    View.LightDirection = Vector3.new(-1, -1, -2)
    View.Active = false
    View.ZIndex = 15
    View.Parent = Pet
    local World = Instance.new("WorldModel")
    World.Parent = View
    local Cam = Instance.new("Camera")
    Cam.FieldOfView = 34
    Cam.Parent = View
    View.CurrentCamera = Cam

    local S = {Position = Vector2.zero, Velocity = Vector2.zero, Spin = 0, Angle = 0,
        Ready = false, Initialized = false, Inside = true, Ground = false,
        Clock = 0, Pose = 0, Facing = 0, Generation = 0, Prev = nil,
        Ragdoll = 0, Impact = Vector2.zero, LastPoseVelocity = Vector2.zero,
        Perch = nil, Still = 0, Down = false, DownBlend = 0, DownSide = 1, SnapPose = false,
        GroundVX = 0, LastRadiusY = nil, Rise = nil,
        Tracks = {}, AnimOK = false, WalkBlend = 0, WalkDir = 1, WalkPx = 0, Mode = nil,
        AI = {State="Idle", Timer=2}, Throws = {}, RevengeCD = 0, NextBeg = os.clock()+math.random(60,150),
        LastInteract = os.clock(), Sleeping = false, Emote = nil, Climb = nil, ClimbMoving = false,
        Hold = nil, Ctx = nil, OverrideId = Opts.UserId, RX = 25, RY = 36, AngryUntil = 0, SocialCD = 0,
        Scene = nil, Veil = false, Look = nil, Cross = nil, WasOpen = true, Gone = false}
    Me.S, Me.Gui = S, Pet
    local Rig, Joints, Focus, Distance, RigHeight = nil, {}, Vector3.zero, 10, 5
    local SeatMarker
    local StartRevenge
    local R15Anims = {Walk="rbxassetid://507777826", Climb="rbxassetid://507765644"}
    local R6Anims = {Walk="rbxassetid://180426354", Climb="rbxassetid://180436334"}
    local CarryPose = {Kind="Carry", T=0.5, Dur=1}
    local function SetEmote(Kind, Dur, Extra)
        local E = {Kind=Kind, T=0, Dur=Dur}
        if Extra then for K, V in pairs(Extra) do E[K] = V end end
        S.Emote = E
    end
    -- A viewport rig is not stepped by Workspace physics. Each motor has its own
    -- damped angular state, driven by screen-space impulses and drag acceleration.
    local function Knock(Impulse, Strength)
        S.Ragdoll = math.max(S.Ragdoll, Strength or 0.65)
        S.Still = 0
        S.Sleeping = false
        S.Climb, S.ClimbMoving, S.Mode, S.Emote, S.SoftUntil, S.Cross = nil, false, nil, nil, nil, nil
        S.Look = nil
        if S.Scene and not S.Scene.Safe then EndScene(S.Scene) end
        DropBall(S, Vector2.new(math.clamp(Impulse.X*0.3,-260,260), -220))
        S.LastInteract = os.clock()
        -- Landing after the throw must not make him forget his revenge
        if not S.Hold and S.AI.State ~= "Chase" then S.AI = {State="Idle", Timer=2.5} end
        if not S.Down or S.Rise then
            S.DownSide = math.abs(Impulse.X) > 20 and (Impulse.X < 0 and -1 or 1) or (S.Spin < 0 and -1 or 1)
        end
        S.Rise = nil
        S.Down = true
        S.Impact = ClampV(S.Impact + Impulse, 2200)
        for _, E in ipairs(Joints) do
            local Side = E.Name:find("left",1,true) and -1 or 1
            local Weight = E.Weight or 1
            local Kick = math.clamp(Impulse.Magnitude/125,0,14)*Weight
            E.WX = math.clamp((E.WX or 0) - Impulse.Y/105*Weight + Kick*E.Phase*0.24,-20,20)
            E.WZ = math.clamp((E.WZ or 0) + Impulse.X/85*Weight + Kick*Side*0.30,-20,20)
            E.WY = math.clamp((E.WY or 0) + Kick*E.Phase*0.45,-15,15)
        end
    end
    local function OnImpact(Before, After)
        if S.Veil then return end -- busy inside the smoke cloud
        local Change = After-Before
        local Now = os.clock()
        -- Planned hops and wall steps land softly instead of ragdolling him.
        if S.SoftUntil and Now < S.SoftUntil and Change.Magnitude < 1100 then
            if Change.Magnitude > 60 then S.SoftUntil = nil end
            return
        end
        if Change.Magnitude > 260 and Now-(S.LastHit or 0) > 0.35 then
            S.LastHit = Now
            Play("Hit", 1, Pet)
        end
        if Change.Magnitude > 115 then
            Knock(Change, math.clamp(0.35+Change.Magnitude/900,0.45,1.25))
        end
    end
    local function RailSeat(R, RX, RY, Force)
        -- Rail.Visible alone stays true while the whole menu is closed
        if not Shown(Rail) or R.R-R.L < 10 or R.B-R.T < 10 or (S.Down and not Force) then return false end
        local P = S.Position
        local Feet = P.Y+RY
        if P.X < R.L-RX*0.35 or P.X > R.R+RX*0.35 then return false end
        if Feet < R.T-20 or Feet > R.T+(Force and 22 or 9) then return false end
        local Margin = math.min(8,(R.R-R.L)/2)
        local X = math.clamp(P.X,R.L+Margin,R.R-Margin)
        S.Down = false
        S.Rise = nil
        S.DownBlend = 0
        S.Perch = {Fraction=(X-R.L)/math.max(1,R.R-R.L),Velocity=Vector2.zero}
        S.Position = Vector2.new(X,R.T-RY)
        S.Velocity = Vector2.zero
        S.Ground = true
        S.Spin = 0
        return true
    end
    -- Seated on a groupbox his body can reach above the content area, he still belongs inside
    local function SeatInside()
        return S.Perch ~= nil and (S.Perch.Overview == true or S.Perch.Inner == true)
    end
    local function sitOnOverview(RY)
        local P = overviewSeatPoint()
        if not P then return false end
        S.Perch = {Overview=true, Velocity=Vector2.zero, LastPoint=P}
        S.Position=Vector2.new(P.X,P.Y-RY)
        S.Velocity=Vector2.zero
        S.Spin,S.Angle,S.Pose,S.Still,S.Ragdoll=0,0,1,1,0
        S.Rise=nil
        S.LastRadiusY=nil
        S.Down,S.DownBlend,S.Ground,S.Inside,S.SnapPose=false,0,true,false,true
        S.Initialized=true
        return true
    end
    local function FitCamera()
        local Yaw = S.Facing
        local Aim = Focus + Vector3.new(0, RigHeight * S.Pose * 0.12, 0)
        local Eye = Aim + Vector3.new(math.sin(Yaw)*Distance, Distance*0.055, -math.cos(Yaw)*Distance)
        Cam.CFrame = CFrame.lookAt(Eye, Aim) * CFrame.Angles(0, 0, S.Angle)
        Cam.Focus = CFrame.new(Aim)
    end
    local function SeatOffset(Pixels, Fallback)
        if SeatMarker then
            local p = Cam.CFrame:PointToObjectSpace(SeatMarker)
            if p.Z < -0.01 then
                local scale = Pixels / (-2*p.Z*math.tan(math.rad(Cam.FieldOfView*0.5)))
                return Vector2.new(p.X*scale,-p.Y*scale)
            end
        end
        return Vector2.new(0,Fallback)
    end
    local function Rebuild(Character)
        S.Generation = S.Generation + 1
        local Version = S.Generation
        task.spawn(function()
            local Model
            if Character and not S.OverrideId then
                Character:WaitForChild("Humanoid", 5)
                Character:WaitForChild("HumanoidRootPart", 5)
                local Was = Character.Archivable
                local OK, Copy = pcall(function()
                    Character.Archivable = true
                    return Character:Clone()
                end)
                pcall(function() Character.Archivable = Was end)
                if OK then Model = Copy end
            end
            if Model and not (Model:FindFirstChild("HumanoidRootPart") or Model.PrimaryPart) then Model:Destroy(); Model=nil end
            if not Model then
                local OK, Copy = pcall(function() return Players:CreateHumanoidModelFromUserId(S.OverrideId or Player.UserId) end)
                if OK then Model = Copy end
            end
            if not Model then return end
            if Version ~= S.Generation or Library.Unloaded or not Pet.Parent then Model:Destroy(); return end
            for _, D in ipairs(Model:GetDescendants()) do
                if D:IsA("LuaSourceContainer") or D:IsA("Tool") or D:IsA("Animator") or D:IsA("BodyMover")
                    or D:IsA("ParticleEmitter") or D:IsA("Trail") or D:IsA("Beam") or D:IsA("Sound")
                    or D:IsA("BillboardGui") or D:IsA("SurfaceGui") or D:IsA("Highlight") or D:IsA("ForceField")
                    or D:IsA("Constraint") or D:IsA("Fire") or D:IsA("Smoke") or D:IsA("Sparkles") then
                    D:Destroy()
                end
            end
            local Root = Model:FindFirstChild("HumanoidRootPart") or Model.PrimaryPart
            if not Root or not Root:IsA("BasePart") then Model:Destroy(); return end
            -- R6 has a single Torso; R15 uses UpperTorso/LowerTorso with elbow, knee, wrist and ankle joints.
            local RigHum = Model:FindFirstChildOfClass("Humanoid")
            local IsR15 = (RigHum ~= nil and RigHum.RigType == Enum.HumanoidRigType.R15)
                or Model:FindFirstChild("UpperTorso") ~= nil
            local NewJoints = {}
            for _, D in ipairs(Model:GetDescendants()) do
                if D:IsA("BasePart") then
                    D.Anchored = D == Root
                    D.CanCollide = false
                    D.CanTouch = false
                    D.CanQuery = false
                    D.LocalTransparencyModifier = 0
                elseif D:IsA("Motor6D") then
                    D.Transform = CFrame.identity
                    local N = D.Name:lower():gsub("%s+", "")
                    local W = (N:find("root") or N:find("waist")) and 0.30 or (N:find("neck") and 0.50 or 1)
                    local Hinge, MinX, MaxX = false, nil, nil
                    if IsR15 then
                        -- R15 chains more joints per limb, so each one carries less of the swing.
                        if N:find("wrist",1,true) then W = 0.35; MinX, MaxX = -0.6, 0.6
                        elseif N:find("ankle",1,true) then W = 0.45; MinX, MaxX = -0.6, 0.6
                        elseif N:find("elbow",1,true) then W = 0.75; Hinge = true; MinX, MaxX = -0.12, 2.45
                        elseif N:find("knee",1,true) then W = 0.75; Hinge = true; MinX, MaxX = -2.45, 0.12 end
                    end
                    local I = #NewJoints+1
                    NewJoints[I] = {Joint=D, Base=D.C0, Name=N, Weight=W, Phase=math.sin(I*2.39996),
                        X=0,Y=0,Z=0,WX=0,WY=0,WZ=0, R15=IsR15, Hinge=Hinge, MinX=MinX, MaxX=MaxX}
                elseif D:IsA("Humanoid") then
                    D.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
                    D.AutoRotate = false
                    D.BreakJointsOnDeath = false
                    pcall(function() D.EvaluateStateMachine = false end)
                end
            end
            Model.PrimaryPart = Root
            Model:PivotTo(CFrame.new())
            Model.Parent = World
            if IsR15 then
                -- Let the R15 motors settle into the rest pose before measuring it.
                RunService.RenderStepped:Wait()
                if Version ~= S.Generation or Library.Unloaded or not Pet.Parent then Model:Destroy(); return end
            end
            local CF, Size = Model:GetBoundingBox()
            local Extent = math.max(Size.X, Size.Y, Size.Z, 1)
            Focus = CF.Position
            RigHeight = Size.Y
            -- Use the hip pivot to put the seated body on the edge while the legs hang over it.
            local HipSum, HipCount, ThighThick = Vector3.zero, 0, 1
            for _, Entry in ipairs(NewJoints) do
                local Joint = Entry.Joint
                if Entry.Name:find("hip", 1, true) and Joint.Part0 then
                    HipSum = HipSum + Joint.Part0.CFrame:PointToWorldSpace(Entry.Base.Position)
                    HipCount = HipCount + 1
                    if Joint.Part1 then ThighThick = Joint.Part1.Size.Z end
                end
            end
            -- R6 keeps the original drop; R15 scales it from the real thigh thickness.
            local SeatDrop = IsR15 and ThighThick * 0.175 or Size.Y * 0.035
            SeatMarker = HipCount > 0 and HipSum / HipCount - Vector3.new(0, SeatDrop, 0) or nil
            S.SnapPose = S.Perch ~= nil
            Distance = Extent / (2*math.tan(math.rad(Cam.FieldOfView/2))) * 1.43 + Size.Z/2
            if Rig then Rig:Destroy() end
            Rig, Joints = Model, NewJoints
            for _, T in pairs(S.Tracks) do pcall(function() T:Stop(0) end) end
            S.Tracks, S.AnimOK = {}, false
            local RigHum2 = Model:FindFirstChildOfClass("Humanoid")
            if RigHum2 then
                local Anim = RigHum2:FindFirstChildOfClass("Animator") or Instance.new("Animator", RigHum2)
                for Name, Id in pairs(IsR15 and R15Anims or R6Anims) do
                    local A = Instance.new("Animation")
                    A.AnimationId = Id
                    local OK, Track = pcall(function() return Anim:LoadAnimation(A) end)
                    if OK and Track then
                        Track.Looped = true
                        Track.Priority = Enum.AnimationPriority.Action
                        S.Tracks[Name] = Track
                    end
                end
                local Mine = S.Tracks
                task.spawn(function()
                    for _ = 1, 25 do
                        if S.Tracks ~= Mine or not Mine.Walk then return end
                        if Mine.Walk.Length > 0 then S.AnimOK = true return end
                        task.wait(0.1)
                    end
                end)
            end
            S.Ready = true
            FitCamera()
        end)
    end
    Rebuild(not S.OverrideId and Player.Character or nil)
    Own(Player.CharacterAdded:Connect(function(Character)
        task.delay(0.45, function() if Pet.Parent and Player.Character == Character and not S.OverrideId then Rebuild(Character) end end)
    end))
    Own(Player.CharacterAppearanceLoaded:Connect(function(Character)
        if Character == Player.Character and Pet.Parent and not S.OverrideId then Rebuild(Character) end
    end))

    -- Input events can arrive between two renders, especially on a phone.
    -- Keep a short time window so a final flick counts and a held finger drops softly.
    local samples = {}
    local function samplePointer(point, now)
        local last = samples[#samples]
        if last and now-last.time < 0.001 then
            last.point = point
        else
            samples[#samples+1] = {point=point,time=now}
        end
        while #samples>1 and now-samples[1].time > 0.10 do table.remove(samples,1) end
    end
    local function trackPointer(input)
        local point = InputPoint(input)
        S.Target = S.Target + point - S.LastPointer
        S.LastPointer = point
        samplePointer(point,os.clock())
    end
    local function radii(size)
        -- The same rounded body presents a narrower vertical profile when it tumbles side-on.
        local halfWidth = size*(0.245 - 0.025*S.DownBlend)
        local halfHeight = size*(0.36 - 0.065*S.Pose)
        local c, s = math.cos(S.Angle), math.sin(S.Angle)
        return math.sqrt((halfWidth*c)^2+(halfHeight*s)^2), math.sqrt((halfHeight*c)^2+(halfWidth*s)^2)
    end
    local function Begin(Input)
        if S.Grab or S.Hold or not S.Ready or not Pet.Visible then return end
        if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then return end
        if S.Scene then EndScene(S.Scene) end
        S.Grab = Input
        S.PressPos = S.Position
        S.Perch = nil
        S.Still = 0
        Knock(Vector2.new(0,-160),0.75)
        S.LastPointer = InputPoint(Input)
        S.Target = S.Position
        S.Throw = Vector2.zero
        S.Velocity = Vector2.zero
        S.Ground = false
        S.PressTime = os.clock()
        table.clear(samples)
        samplePointer(S.LastPointer,S.PressTime)
    end
    local function SetId(Id, Name)
        Me.Name = Name
        if S.OverrideId == Id then return end
        S.OverrideId = Id
        Rebuild(not Id and Player.Character or nil)
    end
    -- One click sits him on the nearest suitable surface.
    local function ClickSit(RX, RY)
        local Ctx = S.Ctx
        local FeetY = S.Position.Y + RY
        local X = S.Position.X
        local Best, BestD
        local function Offer(Gui, Edge, Dd, L, R, Other)
            if Dd > 240 or X < L-RX*0.3 or X > R+RX*0.3 then return end
            if not BestD or Dd < BestD then
                BestD = Dd
                Best = {Gui=Gui, Edge=Edge, Other=Other, Frac=math.clamp((X-L)/math.max(1,R-L), 0.04, 0.96)}
            end
        end
        local Point = Opts.Home and overviewSeatPoint()
        if Point and math.abs(Point.Y-FeetY) < 240 and math.abs(Point.X-X) < 140 then
            S.AI = {State="Idle", Timer=2}
            return sitOnOverview(RY)
        end
        if Ctx and Ctx.UIOpen then
            for _, P in ipairs(Ctx.Plats) do Offer(P.Gui, "T", math.abs(P.Y-FeetY), P.L, P.R) end
            if Rail.Visible and Shown(Rail) then
                local R = Rect(Rail)
                Offer(Rail, "T", math.abs(R.T-FeetY), R.L, R.R)
            end
            local M = Rect(Main)
            Offer(Main, "T", math.abs(M.T-FeetY), M.L, M.R)
        end
        if Ctx and not S.Inside then
            for _, P in ipairs(Ctx.Outer) do Offer(P.Gui, "T", math.abs(P.Y-FeetY), P.L, P.R, P.Win ~= Main) end
        end
        if Ctx and Ctx.UIOpen then
            if S.Inside then
                local C = Rect(Content)
                Offer(Content, "B", math.abs(C.B-FeetY), C.L, C.R)
            end
        end
        local Sc = Rect(ScreenGui)
        Offer(ScreenGui, "B", math.abs(Sc.B-FeetY), Sc.L, Sc.R)
        if not Best then return false end
        local Gui, Edge, Frac = Best.Gui, Best.Edge, Best.Frac
        local function Fn()
            if not Gui.Parent or not Shown(Gui) then return nil end
            local R = Rect(Gui)
            return Vector2.new(R.L+(R.R-R.L)*Frac, Edge == "T" and R.T or R.B)
        end
        local P0 = Fn()
        if not P0 then return false end
        S.Perch = {Fn=Fn, Velocity=Vector2.zero, LastPoint=P0, Screen=(Gui == ScreenGui or Best.Other == true), Inner=Gui ~= Main and Gui:IsDescendantOf(Main)}
        S.Rise, S.Down, S.DownBlend, S.Sleeping, S.Climb = nil, false, 0, false, nil
        S.Ground, S.Velocity, S.Spin, S.Ragdoll = true, Vector2.zero, 0, 0
        S.Position = Vector2.new(P0.X, P0.Y-RY)
        S.AI = {State="Idle", Timer=2}
        return true
    end
    local function Release(Input, Throw)
        if not S.Grab then return end
        if Input then
            if S.Grab.UserInputType == Enum.UserInputType.Touch then
                if Input ~= S.Grab then return end
            elseif Input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
        end
        local velocity = S.Throw or Vector2.zero
        if Throw then
            trackPointer(Input or S.Grab)
            local first, last = samples[1], samples[#samples]
            if first and last and last.time-first.time >= 0.008 then
                velocity = (last.point-first.point)/(last.time-first.time)
            elseif os.clock()-S.PressTime>0.12 then
                velocity = Vector2.zero
            end
            -- Keep the release on the finger even when a flick starts and ends between frames.
            local screen=Rect(ScreenGui)
            S.Position=Vector2.new(math.clamp(S.Target.X,screen.L,screen.R),math.clamp(S.Target.Y,screen.T,screen.B))
        end
        S.Grab = nil
        S.Inside = Main.Visible and Library.Toggled ~= false and InRect(S.Position, Rect(Content), 0)
        S.Velocity = Throw and ClampV(velocity,1800) or Vector2.zero
        local Scale=math.clamp(Library.DPIScale or 1,0.65,1.55)
        local Size=math.floor(102*Scale+0.5)
        local RX,RY=radii(Size)
        local Now = os.clock()
        S.LastInteract = Now
        if Throw and Now-S.PressTime < 0.2 and S.Velocity.Magnitude < 70
            and (S.Position-(S.PressPos or S.Position)).Magnitude < 14 and ClickSit(RX,RY) then
            return
        end
        local Revenge = false
        if Throw and S.Velocity.Magnitude > 650 then
            table.insert(S.Throws, Now)
            while #S.Throws > 0 and Now-S.Throws[1] > 40 do table.remove(S.Throws, 1) end
            if #S.Throws >= 4 and Now > S.RevengeCD then
                table.clear(S.Throws)
                Revenge = true
            end
        end
        if Throw and S.Velocity.Magnitude < 180 then
            local point = Opts.Home and overviewSeatPoint()
            local hip = S.Position + SeatOffset(Size,RY)
            if point and (hip-point).Magnitude <= math.max(10,Size*0.21) then
                sitOnOverview(RY)
                return
            end
        end
        if Throw and S.Velocity.Magnitude < 220 and RailSeat(Rect(Rail),RX,RY,true) then
            S.Ragdoll = math.min(S.Ragdoll,0.22)
            return
        end
        if Throw and os.clock() - S.PressTime < 0.19 and S.Velocity.Magnitude < 60 then
            S.Velocity = Vector2.new(0, -330)
        end
        S.Spin = math.clamp(S.Velocity.X/125, -10, 10)
        S.Ground = false
        if Throw then Knock(S.Velocity*0.48,0.55) end
        if Revenge and S.Ctx and StartRevenge then StartRevenge(S.Ctx, Now) end
    end
    Own(Pet.InputBegan:Connect(Begin))
    Own(Pet.MouseEnter:Connect(function() S.LastInteract = os.clock() end))
    Own(UserInputService.InputChanged:Connect(function(Input)
        if S.Grab and (Input == S.Grab or (S.Grab.UserInputType == Enum.UserInputType.MouseButton1 and
                Input.UserInputType == Enum.UserInputType.MouseMovement)) then
            trackPointer(Input)
        end
    end))
    Own(UserInputService.InputEnded:Connect(function(Input)
        Release(Input, true)
    end))
    Own(UserInputService.WindowFocusReleased:Connect(function()
        Release(nil, false)
    end))

    -- Moving-wall response is calculated relative to the impacted surface.
    local function Reflect(V, Wall, Positive, Bounce)
        local Relative = V-Wall
        if (Positive and Relative < 0) or (not Positive and Relative > 0) then
            if math.abs(Relative) < 95 then return Wall, 0 end
            return Wall-Relative*Bounce, math.abs(Relative)
        end
        return V, 0
    end
    local function Bounds(R, Prev, Dt, RX, RY, Restitution)
        local P,V = S.Position,S.Velocity
        local L,RR = SafeRange(R.L+RX, R.R-RX)
        local T,B = SafeRange(R.T+RY, R.B-RY)
        Prev = Prev or R
        local function Speed(Key) return math.clamp((R[Key]-Prev[Key])/Dt, -1900, 1900) end
        local X,Y,VX,VY = P.X,P.Y,V.X,V.Y
        local Hit = 0
        if X < L then X=L; VX,Hit=Reflect(VX, Speed("L"), true, Restitution); S.Spin=S.Spin-Hit/125 end
        if X > RR then X=RR; VX,Hit=Reflect(VX, Speed("R"), false, Restitution); S.Spin=S.Spin+Hit/125 end
        if Y < T then Y=T; VY,Hit=Reflect(VY, Speed("T"), true, Restitution); S.Spin=S.Spin+VX/300 end
        if Y >= B then
            Y=B
            local Wall=Speed("B")
            VY,Hit=Reflect(VY, Wall, false, Restitution)
            if Hit==0 and math.abs(VY-Wall) < 95 then
                VY=Wall; S.Ground=true; S.SupL,S.SupR=L,RR
                local Carry=math.clamp((R.L-Prev.L)/Dt,-1900,1900)
                S.GroundVX=Carry
                VX=Carry+(VX-Carry)*math.exp(-9*Dt)
            else S.Spin=S.Spin+VX/220 end
        end
        S.Position,S.Velocity=Vector2.new(X,Y),Vector2.new(VX,VY)
        OnImpact(V,S.Velocity)
    end
    -- Outside the panel, its four sides and detached bars are solid obstacles.
    local function Solid(R, Prev, Dt, RX, RY)
        Prev = Prev or R
        local P = S.Position
        if R.R-R.L < 1 or R.B-R.T < 1 then return end
        local L,T,RR,B=R.L-RX,R.T-RY,R.R+RX,R.B+RY
        if P.X <= L or P.X >= RR or P.Y <= T or P.Y >= B then return end
        local Old = S.Before or P
        local Depths = {P.X-L,RR-P.X,P.Y-T,B-P.Y}
        local Side=1
        -- Prefer the side crossed, falling back to minimum penetration.
        if Old.Y <= Prev.T-RY+1 then Side=3
        elseif Old.Y >= Prev.B+RY-1 then Side=4
        elseif Old.X <= Prev.L-RX+1 then Side=1
        elseif Old.X >= Prev.R+RX-1 then Side=2
        else for I=2,4 do if Depths[I]<Depths[Side] then Side=I end end end
        local BeforeV=S.Velocity
        local VX,VY=BeforeV.X,BeforeV.Y
        local X,Y=P.X,P.Y
        local Keys={"L","R","T","B"}
        local Key=Keys[Side]
        local Wall=math.clamp((R[Key]-Prev[Key])/Dt,-1900,1900)
        local Hit
        if Side==1 then X=L; VX,Hit=Reflect(VX,Wall,false,0.40); S.Spin=S.Spin+Hit/120
        elseif Side==2 then X=RR; VX,Hit=Reflect(VX,Wall,true,0.40); S.Spin=S.Spin-Hit/120
        elseif Side==3 then
            Y=T; VY,Hit=Reflect(VY,Wall,false,0.34)
            if Hit==0 and math.abs(VY-Wall)<95 then
                S.Ground=true; VY=Wall; S.SupL,S.SupR=R.L,R.R
                local Carry=math.clamp((R.L-Prev.L)/Dt,-1900,1900)
                S.GroundVX=Carry
                VX=Carry+(VX-Carry)*math.exp(-9*Dt)
            end
        else Y=B; VY,Hit=Reflect(VY,Wall,true,0.40) end
        S.Position,S.Velocity=Vector2.new(X,Y),Vector2.new(VX,VY)
        OnImpact(BeforeV,S.Velocity)
        return Side
    end
    -- ======================================================================
    -- Pose: springs per Motor6D, plus walk / emote / sleep layers
    -- ======================================================================
    local function Pose(Dt)
        if S.Emote then
            S.Emote.T = S.Emote.T + Dt
            if S.Emote.T >= S.Emote.Dur then S.Emote = nil end
        end
        local Resting = S.Ground and not S.Grab and (S.Perch ~= nil or math.abs(S.Velocity.X-S.GroundVX)<55)
        S.Still = Resting and S.Still+Dt or 0
        S.Ragdoll = math.max(0,S.Ragdoll-Dt*(Resting and 2.4 or 0.7))
        local Lying = (S.Down and Resting and S.Still>0.12) or (S.Sleeping and Resting)
        if Lying and not S.Rise and not S.Sleeping and S.Still >= REST_SECONDS then
            S.Rise = {Time=0, Unsupported=0, Angle=math.atan2(math.sin(S.Angle), math.cos(S.Angle)), Blend=S.DownBlend}
            S.Spin = 0
        end
        if S.Rise then
            S.Rise.Unsupported = Resting and 0 or S.Rise.Unsupported + Dt
            if S.Rise.Unsupported > 0.09 then
                S.Rise = nil
                S.Ragdoll = math.max(S.Ragdoll,0.5)
                S.Still = 0
            end
        end
        if S.Rise then
            if Resting then S.Rise.Time = S.Rise.Time + Dt end
            local T = math.min(1, S.Rise.Time / RISE_SECONDS)
            local Remaining = 1 - T*T*(3-2*T)
            S.Angle = S.Rise.Angle * Remaining
            S.DownBlend = S.Rise.Blend * Remaining
            if T >= 1 then
                S.Down, S.Rise, S.DownBlend, S.Angle = false, nil, 0, 0
            end
        elseif S.Down then
            local Target = Lying and 1 or S.DownBlend
            if S.Grab then Target=0 end
            S.DownBlend=S.DownBlend+(Target-S.DownBlend)*(1-math.exp(-10*Dt))
            if Lying then
                local Goal=S.DownSide*math.pi/2
                local Difference=math.atan2(math.sin(Goal-S.Angle),math.cos(Goal-S.Angle))
                S.Angle=S.Angle+Difference*(1-math.exp(-8*Dt))
            end
        else
            S.DownBlend=0
        end
        local Limp = not S.Rise and (S.Grab ~= nil or S.Ragdoll > 0 or not S.Ground)
        local Sitting = S.Perch ~= nil and not S.Grab and not S.Down
        S.Pose = S.Pose + ((Sitting and 1 or 0)-S.Pose)*(1-math.exp(-12*Dt))
        local Bend = S.Pose
        local Speed = math.clamp(S.Velocity.X/500,-1,1)
        local Accel = ClampV((S.Velocity-S.LastPoseVelocity)/math.max(Dt,1/240),6500)
        S.LastPoseVelocity = S.Velocity
        local E = S.Emote
        if Shared.Ball and Shared.Ball.Holder == S and (not E or E.Kind ~= "Cheer") then E = CarryPose end
        local Walking = S.Mode == "Walk" and S.Ground and not S.Grab and not S.Down and not S.Rise
            and S.Ragdoll <= 0.05 and S.Perch == nil
        local TargetFacing=Speed*0.55 + math.sin(S.Clock*1.5)*0.055
        if Walking then TargetFacing = (S.Look or S.WalkDir)*1.25
        elseif S.Climb then TargetFacing = (S.Climb.Win and -S.Climb.Side or S.Climb.Side)*1.3 -- towards the wall
        elseif S.Look then TargetFacing = S.Look*0.95
        elseif E and E.Kind == "Look" then TargetFacing = math.sin(S.Clock*1.6)*0.85
        elseif E and E.Kind == "Point" then TargetFacing = E.Dir*0.55 end
        S.Facing = S.Facing+(TargetFacing-S.Facing)*(1-math.exp(-7*Dt))

        -- Default Roblox animations (R6 / R15 ids) with a procedural fallback.
        S.WalkBlend = S.WalkBlend + (((Walking and not S.AnimOK) and 1 or 0)-S.WalkBlend)*(1-math.exp(-10*Dt))
        for Name, Track in pairs(S.Tracks) do
            local Want = (Name == "Walk" and Walking and S.AnimOK) or (Name == "Climb" and S.Climb ~= nil)
            if Want then
                if not Track.IsPlaying then Track:Play(0.15) end
                if Name == "Walk" then Track:AdjustSpeed(math.clamp(S.WalkPx/78,0.5,2.4))
                else Track:AdjustSpeed(S.ClimbMoving and 1 or 0) end
            elseif Track.IsPlaying then
                Track:Stop(0.15)
            end
        end

        local Steps=math.max(1,math.ceil(Dt*180))
        local Step=Dt/Steps
        for _, Entry in ipairs(Joints) do
            local N=Entry.Name
            local X,Y,Z=0,0,0
            local Side=N:find("left",1,true) and -1 or 1
            if N:find("shoulder",1,true) then X=Bend*0.16; Z=Side*(0.08+Bend*0.03)
            elseif N:find("elbow",1,true) then X=Entry.R15 and (0.12+Bend*0.14) or (-0.12-Bend*0.14)
            elseif N:find("hip",1,true) then X=Bend*1.48; Z=Side*Bend*0.07
            elseif N:find("knee",1,true) then X=-Bend*1.38
            elseif N:find("ankle",1,true) then X=Bend*0.12
            elseif N:find("neck",1,true) then X=0.04*math.sin(S.Clock*2); Z=-Speed*0.10
            elseif N:find("waist",1,true) then X=Bend*0.10; Z=Speed*0.10 end
            local Weight=Entry.Weight or 1
            local Shoulder = N:find("shoulder",1,true) ~= nil
            if S.WalkBlend > 0.01 then
                local Ph = S.Clock*9
                if N:find("hip",1,true) then X = X + Side*math.sin(Ph)*0.75*S.WalkBlend
                elseif N:find("knee",1,true) then X = X - math.max(0, Side*math.cos(Ph))*0.9*S.WalkBlend
                elseif Shoulder then X = X - Side*math.sin(Ph)*0.6*S.WalkBlend end
            end
            if E and not S.Rise and not Lying then
                local F = math.clamp(E.T/E.Dur,0,1)
                if E.Kind == "Wave" and Shoulder and Side == 1 then X=0; Z=2.7+math.sin(S.Clock*10)*0.28
                elseif E.Kind == "Wave" and N:find("elbow",1,true) and Side == 1 then
                    X=(Entry.R15 and 1 or -1)*(0.5+math.sin(S.Clock*10)*0.4)
                elseif E.Kind == "Point" and Shoulder and Side == E.Dir then X=0; Z=E.Dir*(E.Up and 2.6 or 1.55)
                elseif E.Kind == "Cheer" and Shoulder then X=0; Z=Side*(2.7+math.sin(S.Clock*14)*0.2)
                elseif E.Kind == "Look" and N:find("neck",1,true) then Z=math.sin(S.Clock*2.2)*0.5
                elseif E.Kind == "Carry" and Shoulder then X=0; Z=Side*2.95
                elseif E.Kind == "Carry" and N:find("elbow",1,true) then X=0
                elseif E.Kind == "Flail" and Shoulder then X=0.5*math.sin(S.Clock*17+Side); Z=Side*(1.7+0.9*math.sin(S.Clock*21+Side))
                elseif E.Kind == "Rage" and Shoulder then X=0.35; Z=Side*(0.75+0.3*math.sin(S.Clock*26))
                elseif E.Kind == "Rage" and N:find("neck",1,true) then Z=0.14*math.sin(S.Clock*30)
                elseif E.Kind == "Talk" and Shoulder then X=0.45+0.35*math.sin(S.Clock*6+Side*1.3); Z=Side*(0.35+0.3*math.sin(S.Clock*4.3+Side))
                elseif E.Kind == "Talk" and N:find("neck",1,true) then X=0.16*math.sin(S.Clock*8)
                elseif E.Kind == "Push" and Shoulder then X=1.6*math.sin(math.pi*math.sqrt(F)); Z=0
                elseif E.Kind == "Kick" then
                    local Sw = math.sin(math.pi*F)
                    if N:find("hip",1,true) and Side == 1 then X = X + 1.0*Sw
                    elseif N:find("knee",1,true) and Side == 1 and Entry.R15 then X = X - 0.7*Sw end
                end
            end
            if Lying or S.Rise then
                local StandX, StandY, StandZ = X, Y, Z
                -- Unfold the limbs progressively while the torso rolls upright.
                if N:find("shoulder",1,true) then X=0.24+Entry.Phase*0.45; Z=Side*(0.33+0.17*Entry.Phase)
                elseif N:find("elbow",1,true) then X=Entry.R15 and (0.32+0.22*Entry.Phase) or (-0.32-0.22*Entry.Phase)
                elseif N:find("hip",1,true) then X=0.25+Entry.Phase*0.28; Z=Side*0.14
                elseif N:find("knee",1,true) then X=-0.28-0.2*Entry.Phase
                elseif N:find("neck",1,true) then X=0.08; Z=0.16*S.DownSide
                elseif N:find("waist",1,true) then Z=-0.10*S.DownSide end
                local Blend=S.DownBlend
                X,Y,Z=StandX+(X-StandX)*Blend, StandY+(Y-StandY)*Blend, StandZ+(Z-StandZ)*Blend
            end
            if S.Rise then
                -- A floor-side hand braces; the near knee tucks before the feet take the weight.
                local push=math.sin(math.pi*math.min(1,S.Rise.Time/RISE_SECONDS))
                if N:find("shoulder",1,true) and Side==S.DownSide then
                    X=X-0.6*push; Z=Z+Side*0.36*push
                elseif N:find("knee",1,true) then X=X-(Side==S.DownSide and 0.70 or 0.32)*push
                elseif N:find("hip",1,true) then X=X+0.38*push
                elseif N:find("waist",1,true) then X=X+0.22*push end
            end
            local Stiffness=S.Rise and 170 or ((Lying and S.Down) and 19 or (Limp and 14 or 105))
            local Damping=S.Rise and 21 or ((Lying and S.Down) and 9 or (Limp and 3.4 or 19))
            local FX,FY,FZ=0,0,0
            if Limp and not Lying then
                -- Separate inertia and angular limits for each limb, no looping swing animation.
                FX=math.clamp(-Accel.Y/165+S.Spin*1.5*Entry.Phase,-45,45)*Weight
                FZ=math.clamp(Accel.X/135-S.Spin*4.0,-55,55)*Weight
                FY=math.clamp(Accel.X/380*Entry.Phase,-20,20)*Weight
                X=X+math.sin(S.Angle)*Side*0.17*Weight
                Z=Z+math.sin(S.Angle)*0.40*Weight
            end
            local Limit=(Weight<0.6 and 0.55 or 1.9)
            if S.SnapPose then Entry.X,Entry.Y,Entry.Z=X,Y,Z; Entry.WX,Entry.WY,Entry.WZ=0,0,0 end
            local Side2 = Entry.Hinge and 0.12 or Limit
            local ZMax = Side2*0.85
            if E and Shoulder and (E.Kind == "Wave" or E.Kind == "Point" or E.Kind == "Cheer" or E.Kind == "Carry" or E.Kind == "Flail") then ZMax = 3.0 end
            for I=1,Steps do
                local function Axis(A,V,T,F,Max,Min)
                    if Min then T=math.clamp(T,Min,Max) else Min=-Max end
                    V=math.clamp(V+((T-A)*Stiffness+F-V*Damping)*Step,-22,22)
                    A=A+V*Step
                    if A>Max then A=Max; V=-math.abs(V)*0.15 elseif A < Min then A=Min; V=math.abs(V)*0.15 end
                    return A,V
                end
                Entry.X,Entry.WX=Axis(Entry.X,Entry.WX,X,FX,Entry.MaxX or Limit,Entry.MinX)
                Entry.Y,Entry.WY=Axis(Entry.Y,Entry.WY,Y,FY,Side2*0.65)
                Entry.Z,Entry.WZ=Axis(Entry.Z,Entry.WZ,Z,FZ,ZMax)
            end
            if Entry.Joint.Parent then
                Entry.Joint.C0=CFrame.new(Entry.Base.Position)*CFrame.Angles(Entry.X,Entry.Y,Entry.Z)*Entry.Base.Rotation
            end
        end
        S.SnapPose=false
        S.Impact=S.Impact*math.exp(-7*Dt)
        FitCamera()
    end

    -- ======================================================================
    -- Zzz particles while sleeping
    -- ======================================================================
    local ZList = {}
    local function ClearZ()
        for _, Z in ipairs(ZList) do Z.Gui:Destroy() end
        table.clear(ZList)
    end
    local function UpdateZ(D, RootPos, Now)
        if S.Sleeping and S.SleepStart and Now - S.SleepStart > ZZZ_AFTER and Rig then
            if Now >= (S.NextZ or 0) then
                S.NextZ = Now + 1.5
                local Head = Rig:FindFirstChild("Head")
                if Head then
                    -- A viewport camera has no real ViewportSize, so project by hand
                    local V = Cam.CFrame:PointToObjectSpace(Head.Position)
                    local Half = View.AbsoluteSize.Y / 2
                    local Zoom = Half / (-V.Z * math.tan(math.rad(Cam.FieldOfView / 2)))
                    local P = Vector2.new(View.AbsoluteSize.X / 2 + V.X * Zoom, Half - V.Y * Zoom)
                    local Label = Instance.new("TextLabel")
                    Label.BackgroundTransparency = 1
                    Label.Text = "Z"
                    Label.Font = Enum.Font.GothamBold
                    Label.TextColor3 = Color3.fromRGB(225, 238, 255)
                    Label.TextStrokeTransparency = 0.4
                    Label.TextSize = 14
                    Label.AnchorPoint = Vector2.new(0.5, 0.5)
                    Label.Size = UDim2.fromOffset(24, 24)
                    Label.ZIndex = 16
                    Label.Parent = ScreenGui
                    ZList[#ZList+1] = {Gui=Label, Pos=View.AbsolutePosition+Vector2.new(P.X,P.Y), T=0,
                        Phase=math.random()*6.28, Big=0.7+math.random()*0.6}
                end
            end
        end
        for I=#ZList,1,-1 do
            local Z = ZList[I]
            Z.T = Z.T + D
            local A = Z.T/2.6
            if A >= 1 or not Z.Gui.Parent then
                Z.Gui:Destroy()
                table.remove(ZList,I)
            else
                Z.Pos = Z.Pos + Vector2.new(math.sin(Z.T*2+Z.Phase)*12*D, -30*D)
                Z.Gui.Position = UDim2.fromOffset(Z.Pos.X-RootPos.X, Z.Pos.Y-RootPos.Y)
                Z.Gui.TextSize = math.floor((14+14*A)*Z.Big)
                Z.Gui.TextTransparency = A > 0.6 and (A-0.6)/0.4 or 0
                Z.Gui.TextStrokeTransparency = 0.4+0.6*A
                Z.Gui.Rotation = math.sin(Z.T*2+Z.Phase)*12
            end
        end
    end

    -- ======================================================================
    -- Behaviour: idle, walking, jumping, climbing, ball play, banana, begging, cursor grab
    -- ======================================================================
    local function Walkable()
        return S.Ground and not S.Grab and not S.Perch and not S.Down and S.Ragdoll <= 0.05 and not S.Rise and not S.Climb and not S.Cross
    end
    local function SupRange(Ctx)
        if S.SupL and S.SupR and S.SupR-S.SupL > 8 then return S.SupL, S.SupR end
        return Ctx.Space.L+Ctx.RX, Ctx.Space.R-Ctx.RX
    end
    local function WalkTo(TargetX, SpeedMul, D, Ctx)
        local Dx = TargetX - S.Position.X
        if math.abs(Dx) < 5 then S.Mode = nil; S.WalkPx = 0; return true end
        local Dir = Dx > 0 and 1 or -1
        local Sp = 78*Ctx.Scale*SpeedMul
        S.Position = Vector2.new(S.Position.X + Dir*math.min(math.abs(Dx), Sp*D), S.Position.Y)
        S.Velocity = Vector2.new(0, S.Velocity.Y)
        S.Mode, S.WalkDir, S.WalkPx = "Walk", Dir, Sp
        return false
    end
    local function Hop(Vy, Vx)
        S.Velocity = Vector2.new(Vx or 0, -Vy)
        S.SoftUntil = os.clock() + 2.2
        S.Ground = false
        S.Mode = nil
    end
    local function DropOne(X, Y, Ctx) return DropBanana(X, Y, Ctx.Inside, Ctx.Scale) end
    local function Slip()
        local Dir = (S.WalkDir ~= 0) and S.WalkDir or 1
        Play("Slip", 1.2, Pet)
        S.Mode, S.Climb = nil, nil
        S.Position = S.Position + Vector2.new(0,-6)
        S.Ground = false
        S.Velocity = Vector2.new(Dir*520, -1150)
        S.Spin = Dir*13
        if S.Scene then S.Scene.Safe = true end
        Knock(Vector2.new(Dir*700, -1100), 1.3)
        if S.Scene then S.Scene.Safe = false end
        S.AI = {State="Idle", Timer=3}
    end
    -- Which side of the menu has room to step out, preferring the shorter way
    local function ExitSide(Ctx)
        local Left, Right = Ctx.M.L-Ctx.Screen.L > Ctx.RX*2+24, Ctx.Screen.R-Ctx.M.R > Ctx.RX*2+24
        if Left and Right then
            local DL, DR = Ctx.C.L-Ctx.M.L, Ctx.M.R-Ctx.C.R
            if math.abs(DL-DR) < 30 then return math.random() < 0.5 and -1 or 1 end
            return DL < DR and -1 or 1
        end
        return Left and -1 or Right and 1 or nil
    end
    -- Can he grab the bottom edge of this window from where he stands, jumping if needed?
    local function CanReach(W, Ctx)
        local Hands = S.Position.Y-Ctx.RY
        return S.Position.Y+Ctx.RY > W.T+20 and Hands-W.B+14 <= CLIMB_REACH*Ctx.Scale
    end
    -- He lines up beside the wall first; the grip itself pulls him in close
    local function WallSpot(W, Side, Ctx)
        return Side == -1 and W.L-Ctx.RX-2 or W.R+Ctx.RX+2
    end
    local function StartClimb(Side, Target, Win, Ctx)
        local Top = Target.Y
        S.Climb = {Side=Side, Gui=Target.Gui, Win=Win}
        if math.random() < SLIP_CHANCE then
            local From = S.Position.Y
            S.Climb.SlipY = From+(Top-Ctx.RY-From)*Rand(0.3,0.85)
        end
        S.Velocity, S.Emote = Vector2.zero, nil
    end
    local function PlanPlatform(Ctx, Want)
        local FeetY = S.Position.Y + Ctx.RY
        local WL, WR = SupRange(Ctx)
        local Cands = {}
        for _, P in ipairs(Ctx.Inside and Ctx.Plats or Ctx.Outer) do
            local H = FeetY - P.Y
            local Plan = {P=P, H=H}
            if P.Gui == S.SupGui or (P.Solid and math.abs(H) < 14) or (Want and P.Gui ~= Want) then
                Plan = nil
            elseif not Ctx.Inside and H > 12 and (P.Solid or H > 260*Ctx.Scale) then
                -- Outside he scales the side of a window, if he can get to it from where he stands
                Plan = nil
                local W = P.W
                if P.Top and CanReach(W, Ctx) then
                    for _, Side in ipairs(math.random() < 0.5 and {-1,1} or {1,-1}) do
                        local X = WallSpot(W, Side, Ctx)
                        if X >= WL-4 and X <= WR+4 and X > Ctx.Screen.L+Ctx.RX and X < Ctx.Screen.R-Ctx.RX then
                            Plan = {P=P, H=H, Side=Side, Climb=true}
                            break
                        end
                    end
                end
            end
            if Plan then Cands[#Cands+1] = Plan end
        end
        local Plan = Cands[math.random(math.max(1,#Cands))]
        if not Plan then return false end
        local P, H = Plan.P, Plan.H
        local Lo, Hi = P.L+Ctx.RX, P.R-Ctx.RX
        local TX = Hi > Lo and Lo+math.random()*(Hi-Lo) or (P.L+P.R)/2
        if Plan.Climb then
            S.AI = {State="ClimbWalk", Target=P, Timer=25, Wall=Plan.Side}
        elseif Ctx.Inside and H > 260*Ctx.Scale then
            S.AI = {State="ClimbWalk", Target=P, Timer=18,
                Wall=((P.L+P.R)/2 < (Ctx.Space.L+Ctx.Space.R)/2) and -1 or 1}
        elseif H > 12 then
            S.AI = {State="JumpUp", Target=P, TX=TX, Timer=10}
        else
            S.AI = {State="Walk", TargetX=TX, Timer=10, LastX=S.Position.X, Stuck=0}
        end
        return true
    end
    local function Decide(Ctx, Now)
        local R = math.random()
        local L, Rr = SupRange(Ctx)
        if Ctx.UIOpen and not Ctx.Inside and Now > S.NextBeg and S.Position.Y+Ctx.RY > Ctx.M.B-30
            and not InRect(S.Position, Ctx.M, 0) then
            local Lo, Hi = math.max(Ctx.M.L+Ctx.RX, Ctx.Screen.L+Ctx.RX), math.min(Ctx.M.R-Ctx.RX, Ctx.Screen.R-Ctx.RX)
            if Hi > Lo then
                -- Counted from the start: getting knocked over must not make him start again at once
                S.NextBeg = Now + math.random(200,420)
                S.AI = {State="BegWalk", TargetX=Lo+math.random()*(Hi-Lo), Timer=12}
                return
            end
        end
        local Ball = Shared.Ball
        if Ball and not Ball.Holder and not Ball.Drag then
            if (Ball.Inside == true) == (Ctx.Inside == true) then
                if R < 0.45 and math.abs(Ball.Pos.X-S.Position.X) < 700 then
                    S.AI = {State="Play", Timer=14, Kicks=0, NextKick=0, Lift=math.random() < 0.5}
                    return
                end
            elseif Ctx.Inside and R < 0.35 then
                -- The ball lies outside: go and get it
                local Side = ExitSide(Ctx)
                if Side then S.AI = {State="Exit", Side=Side, Timer=20}; return end
            end
        end
        if Ctx.Inside and math.random() < 0.05 then
            local Side = ExitSide(Ctx)
            if Side then S.AI = {State="Exit", Side=Side, Timer=20}; return end
        end
        if #Shared.Bananas > 0 and math.random() < 0.35 then
            -- He never learns: stroll right across a banana lying on the same surface
            for _, B in ipairs(Shared.Bananas) do
                if not B.Drag and math.abs(B.Y-(S.Position.Y+Ctx.RY)) < 10 and B.X > L and B.X < Rr then
                    local Past = math.clamp(B.X+(B.X > S.Position.X and 60 or -60), L, Rr)
                    S.AI = {State="Walk", TargetX=Past, Timer=12, LastX=S.Position.X, Stuck=0}
                    return
                end
            end
        end
        local High = not Ctx.Inside and Ctx.Screen.B-(S.Position.Y+Ctx.RY) > 40
        if High and R < 0.5 then
            -- On top of a window he likes long walks through the snow or leaves, and sometimes hops off
            local TX = (S.Position.X-L > Rr-S.Position.X) and L+Ctx.RX or Rr-Ctx.RX
            if math.random() < 0.3 then
                local Off = TX < S.Position.X and L-Ctx.RX*3 or Rr+Ctx.RX*3
                if Off > Ctx.Screen.L+Ctx.RX and Off < Ctx.Screen.R-Ctx.RX then TX = Off end
            end
            S.AI = {State="Walk", TargetX=TX, Timer=20, LastX=S.Position.X, Stuck=0}
            return
        end
        if R < 0.58 and PlanPlatform(Ctx) then return end
        if R < 0.82 and Rr-L > 40 then
            local TX = L+math.random()*(Rr-L)
            local Dir = TX > S.Position.X and 1 or -1
            if math.random() < 0.2 and #Shared.Bananas == 0 then
                local BX = S.Position.X + Dir*(90+math.random()*110)
                if BX > L+10 and BX < Rr-10 then DropOne(BX, S.Position.Y+Ctx.RY-30, Ctx) end
            end
            S.AI = {State="Walk", TargetX=TX, Timer=10, LastX=S.Position.X, Stuck=0}
        elseif R < 0.93 then
            local Kinds = {"Wave","Look","Cheer"}
            local Kind = Kinds[math.random(#Kinds)]
            local Dur = Kind == "Look" and 3 or 2.2
            SetEmote(Kind, Dur)
            S.AI = {State="Idle", Timer=Dur+0.8}
        else
            Hop(380+math.random()*120)
            S.AI = {State="Idle", Timer=1.5}
        end
    end
    local function InteractOK()
        return Library.MascotInteract == true and typeof(mousemoverel) == "function"
            and (typeof(isrbxactive) ~= "function" or isrbxactive())
    end
    -- Things he continues after being in the air for a moment
    local KeepState = {Idle=true, Chase=true, Hold=true, Beg=true, Scene=true, Carry=true, Exit=true}
    local function PickUp(Ctx)
        local B = Shared.Ball
        B.Holder, B.Owner = S, S
        S.AI = {State="Carry", Timer=Rand(9,18), Out=Ctx.Inside and math.random() < 0.6}
    end
    local function AIStep(D, Ctx, Now)
        local A = S.AI
        if S.Climb then S.Mode = nil; return end
        if A.State == "Leap" then
            S.Mode, S.WalkPx = nil, 0
            A.Timer = A.Timer - D
            local W = A.Win.Parent and Shown(A.Win) and Rect(A.Win)
            local Side = W and math.abs(S.Position.X-WallSpot(W, A.Wall, Ctx)) < 12
            if Side and S.Position.Y-Ctx.RY <= W.B-7 then
                StartClimb(A.Wall, A.Target, A.Win, Ctx)
                S.AI = {State="Idle", Timer=1}
            elseif not Side or A.Timer <= 0 or (S.Ground and A.Timer < 1.4) then
                S.AI = {State="Idle", Timer=1.5}
            end
            return
        end
        if not Walkable() then
            S.Mode, S.WalkPx = nil, 0
            if not KeepState[A.State] then
                S.AI = {State="Idle", Timer=1.2}
            end
            if S.Hold and (S.Down or S.Grab) then S.Hold = nil; S.AI = {State="Idle", Timer=2} end
            return
        end
        local St = A.State
        if St == "Idle" then
            S.Mode, S.WalkPx = nil, 0
            if S.Emote then return end
            A.Timer = A.Timer - D
            if A.Timer <= 0 then Decide(Ctx, Now) end
        elseif St == "Walk" then
            A.Timer = A.Timer - D
            local Done = WalkTo(A.TargetX, A.Speed or 1, D, Ctx)
            if math.abs(S.Position.X - A.LastX) < 0.2*D*78 then A.Stuck = A.Stuck + D else A.Stuck = 0 end
            A.LastX = S.Position.X
            if Done or A.Timer <= 0 or A.Stuck > 0.6 then S.Mode = nil; S.AI = {State="Idle", Timer=1+math.random()*3} end
        elseif St == "JumpUp" then
            A.Timer = A.Timer - D
            local TX = math.clamp(A.TX, A.Target.L+Ctx.RX*0.5, A.Target.R-Ctx.RX*0.5)
            if WalkTo(TX, 1.1, D, Ctx) then
                local H = (S.Position.Y+Ctx.RY) - A.Target.Y
                local Vy = math.sqrt(1800*math.max(H+55, 60))
                Hop(Vy, math.clamp((A.TX-S.Position.X)*0.3, -160, 160))
                S.AI = {State="Idle", Timer=2}
            elseif A.Timer <= 0 then S.AI = {State="Idle", Timer=1} end
        elseif St == "ClimbWalk" then
            A.Timer = A.Timer - D
            local Wx = A.Wall == -1 and (Ctx.Space.L+Ctx.RX*0.9) or (Ctx.Space.R-Ctx.RX*0.9)
            local Win = A.Target.Win
            if Win then
                if not Win.Parent or not Shown(Win) then S.AI = {State="Idle", Timer=1}; return end
                local W = Rect(Win)
                Wx = WallSpot(W, A.Wall, Ctx)
                if not CanReach(W, Ctx) then S.AI = {State="Idle", Timer=1}; return end
            end
            if WalkTo(Wx, 1.1, D, Ctx) then
                local Over = Win and S.Position.Y-Ctx.RY-Rect(Win).B or -99
                if Over > -6 then
                    -- The window starts above his head: a real jump, and only a hand on the edge starts the climb
                    Hop(math.sqrt(1800*(Over+22)))
                    S.AI = {State="Leap", Target=A.Target, Wall=A.Wall, Win=Win, Timer=1.6}
                else
                    StartClimb(A.Wall, A.Target, Win, Ctx)
                    S.AI = {State="Idle", Timer=1}
                end
            elseif A.Timer <= 0 then S.AI = {State="Idle", Timer=1} end
        elseif St == "Play" then
            local B = Shared.Ball
            if not B or B.Holder or B.Drag or (B.Inside == true) ~= (Ctx.Inside == true) then S.AI = {State="Idle", Timer=1}; return end
            if B.Owner == nil then B.Owner = S end
            A.Timer = A.Timer - D
            local Dx = B.Pos.X - S.Position.X
            local Reach = Ctx.RX + B.R + 6
            if math.abs(Dx) > Reach then
                WalkTo(B.Pos.X - (Dx > 0 and 1 or -1)*(Reach-4), 1.5, D, Ctx)
            else
                S.Mode, S.WalkPx = nil, 0
                S.WalkDir = Dx >= 0 and 1 or -1
                if A.Lift and B.Vel.Magnitude < 260 and math.abs(B.Pos.Y-S.Position.Y) < Ctx.RY+B.R then
                    PickUp(Ctx)
                    return
                end
                if Now >= A.NextKick and math.abs(B.Pos.Y-S.Position.Y) < Ctx.RY+B.R then
                    local Dir = Dx >= 0 and 1 or -1
                    B.Vel = Vector2.new(Dir*(330+math.random()*320), -(180+math.random()*320))
                    SetEmote("Kick", 0.3)
                    A.NextKick = Now + 1.0
                    A.Kicks = A.Kicks + 1
                end
            end
            if A.Timer <= 0 or A.Kicks > 5 then
                S.Mode = nil
                S.AI = {State="Idle", Timer=2}
                if B.Owner == S then B.Owner = nil end
            end
        elseif St == "Scene" then
            if S.Scene then Shared.Act(S.Scene, Me, D, Ctx) else S.AI = {State="Idle", Timer=1} end
        elseif St == "Exit" then
            -- To the edge of the menu, then a hop out through it
            A.Timer = A.Timer - D
            if not Ctx.Inside or A.Timer <= 0 then S.AI = A.Then or {State="Idle", Timer=1}; return end
            if WalkTo(A.Side == -1 and Ctx.C.L+Ctx.RX or Ctx.C.R-Ctx.RX, 1.1, D, Ctx) then
                local X = A.Side == -1 and Ctx.M.L-Ctx.RX-7 or Ctx.M.R+Ctx.RX+7
                S.Cross = {A=S.Position, B=Vector2.new(X, S.Position.Y-8), T=0, Side=A.Side,
                    Dur=math.clamp(math.abs(X-S.Position.X)/230, 0.35, 0.9), Then=A.Then}
            end
        elseif St == "Carry" then
            local B = Shared.Ball
            if not B or B.Holder ~= S then S.AI = {State="Idle", Timer=1}; return end
            A.Timer = A.Timer - D
            if A.Out and Ctx.Inside then
                A.Out = false
                local Side = ExitSide(Ctx)
                if Side then
                    A.Timer, A.X = Rand(10,18), nil
                    S.AI = {State="Exit", Side=Side, Timer=20, Then=A}
                    return
                end
            end
            local L, R = SupRange(Ctx)
            if A.Rest and A.Rest > 0 then
                A.Rest = A.Rest - D
                S.Mode, S.WalkPx = nil, 0
            elseif not A.X or WalkTo(math.clamp(A.X, L, math.max(L, R)), 0.9, D, Ctx) then
                if A.X then A.Rest = Rand(0.3,1.6) end
                A.X = L+math.random()*(R-L)
            end
            if A.Timer <= 0 then
                DropBall(S, Vector2.new(S.WalkDir*Rand(120,420), -Rand(320,520)))
                SetEmote("Cheer", 0.8)
                S.AI = {State="Idle", Timer=2}
            end
        elseif St == "BegWalk" then
            A.Timer = A.Timer - D
            if WalkTo(A.TargetX, 1.2, D, Ctx) then
                S.AI = {State="Beg", Timer=6, NextHop=Now+0.4}
                SetEmote("Point", 1e9, {Dir=((Ctx.M.L+Ctx.M.R)/2 > S.Position.X) and 1 or -1, Up=true})
            elseif A.Timer <= 0 or not Ctx.UIOpen then
                S.NextBeg = Now + math.random(200,420)
                S.AI = {State="Idle", Timer=2}
            end
        elseif St == "Beg" then
            S.Mode = nil
            A.Timer = A.Timer - D
            if Now >= A.NextHop and S.Ground then
                -- Jump as high as the gap allows without hitting his head on the window
                local Gap = S.Position.Y-Ctx.RY-Ctx.M.B-6
                Hop(math.clamp(math.sqrt(1800*math.max(Gap,0)), 130, 480))
                A.NextHop = Now + 0.95
            end
            if A.Timer <= 0 or not Ctx.UIOpen then
                S.Emote = nil
                S.NextBeg = Now + math.random(200,420)
                S.AI = {State="Idle", Timer=2}
            end
        elseif St == "Chase" then
            if not InteractOK() then S.AI = {State="Idle", Timer=2}; return end
            A.Timer = A.Timer - D
            local Cursor = InputPoint()
            local Dx = Cursor.X - S.Position.X
            local Dist = (Cursor - S.Position).Magnitude
            if Dist < 46*Ctx.Scale then
                S.Hold = {Until=Now+math.random(4,7), Dir=Dx >= 0 and 1 or -1, Flip=Now+1.3}
                S.AI = {State="Hold"}
                SetEmote("Cheer", 0.8)
            elseif A.Timer <= 0 then
                S.Mode = nil
                S.AI = {State="Idle", Timer=2}
            else
                local Above = (S.Position.Y+Ctx.RY) - Cursor.Y
                if math.abs(Dx) < 70*Ctx.Scale and Above > 40*Ctx.Scale and Above < 330*Ctx.Scale and Now >= (A.NextJump or 0) then
                    Hop(math.sqrt(1800*(Above+60)), math.clamp(Dx*2.5,-300,300))
                    A.NextJump = Now + 0.9
                else
                    WalkTo(Cursor.X, 1.8, D, Ctx)
                end
            end
        elseif St == "Hold" then
            if not InteractOK() or not S.Hold or Now >= S.Hold.Until then
                S.Hold = nil
                S.Mode = nil
                Hop(420, S.WalkDir*140)
                S.AI = {State="Idle", Timer=3}
                return
            end
            local L, R = SupRange(Ctx)
            if Now >= S.Hold.Flip or S.Position.X <= L+2 or S.Position.X >= R-2 then
                S.Hold.Dir = -S.Hold.Dir
                S.Hold.Flip = Now + 1.1 + math.random()*0.8
            end
            WalkTo(S.Position.X + S.Hold.Dir*200, 1.7, D, Ctx)
        end
    end
    StartRevenge = function(Ctx, Now)
        if not InteractOK() then return end
        for _, P in ipairs(Shared.Pets) do
            if P.S.Hold or P.S.AI.State == "Chase" then return end -- one thief at a time
        end
        S.RevengeCD = Now + 120
        S.Sleeping = false
        S.AI = {State="Chase", Timer=6.5}
        SetEmote("Cheer", 0.6)
    end

    -- ======================================================================
    -- Little signs: anger, speech bubble and the "let me in" mark
    -- ======================================================================
    local Alert, Bubble, Dots
    local function UpdateSigns(D, Now, Ctx, Root)
        local Heat = math.clamp((S.AngryUntil-Now)*1.5, 0, 1)
        local Pulse = 0.82+0.18*math.sin(Now*13)
        View.ImageColor3 = Color3.new(1,1,1):Lerp(Color3.fromRGB(255,62,48), Heat*Pulse)

        local Asking = S.AI.State == "Beg" and not S.Down
        if Asking and not Alert then Alert = SeasonArt.Sprite("alert", ScreenGui, 17) Alert.Name = "MascotAlert" end
        if Alert then
            Alert.Visible = Asking and Now%0.5 < 0.34
            local Size = (26+3*math.sin(Now*12))*Ctx.Scale
            Alert.Size = UDim2.fromOffset(math.round(Size*0.56), math.round(Size))
            Alert.Rotation = math.sin(Now*9)*7
            Alert.Position = UDim2.fromOffset(S.Position.X+Ctx.RX*1.15-Root.X, S.Position.Y-Ctx.RY*0.85-Root.Y)
        end

        local Talking = (S.TalkUntil or 0) > Now
        if Talking and not Bubble then
            Bubble = Instance.new("Frame")
            Bubble.Name = "MascotBubble"
            Bubble.AnchorPoint = Vector2.new(0.5, 1)
            Bubble.BackgroundColor3 = Color3.fromRGB(250,251,255)
            Bubble.BorderSizePixel = 0
            Bubble.ZIndex = 17
            local Corner = Instance.new("UICorner")
            Corner.CornerRadius = UDim.new(0.5, 0)
            Corner.Parent = Bubble
            local Line = Instance.new("UIStroke")
            Line.Color = Color3.fromRGB(70,76,92)
            Line.Thickness = 1.5
            Line.Parent = Bubble
            Dots = {}
            for I = 1, 3 do
                local Dot = Instance.new("Frame")
                Dot.AnchorPoint = Vector2.new(0.5, 0.5)
                Dot.BackgroundColor3 = Line.Color
                Dot.BorderSizePixel = 0
                Dot.ZIndex = 18
                local Round = Instance.new("UICorner")
                Round.CornerRadius = UDim.new(1, 0)
                Round.Parent = Dot
                Dot.Parent = Bubble
                Dots[I] = Dot
            end
            Bubble.Parent = ScreenGui
        end
        if Bubble then
            Bubble.Visible = Talking
            Bubble.Size = UDim2.fromOffset(34*Ctx.Scale, 18*Ctx.Scale)
            Bubble.Position = UDim2.fromOffset(S.Position.X+(S.Look or 1)*8-Root.X, S.Position.Y-Ctx.RY-5*Ctx.Scale-Root.Y)
            for I, Dot in ipairs(Dots) do
                Dot.Size = UDim2.fromOffset(4*Ctx.Scale, 4*Ctx.Scale)
                Dot.Position = UDim2.new(0.25*I, 0, 0.5, math.round(math.sin(Now*11-I*0.9)*3*Ctx.Scale))
            end
        end
    end
    local function HideSigns()
        if Alert then Alert.Visible = false end
        if Bubble then Bubble.Visible = false end
    end
    local function HideAll(Info)
        Pet.Visible = false
        S.Prev = nil
        Release(nil, false)
        Info.Visible = false
        if S.Scene then EndScene(S.Scene) end
        HideSigns()
        ClearZ()
    end
    local function Step(FrameDt, World)
        if not Pet.Parent then return end
        local Now = os.clock()
        local UIOpen = World.UIOpen
        if not S.Ready then Pet.Visible = false; Info.Visible = false; return end
        local D=math.clamp(FrameDt,1/360,0.12)
        local Scale=World.Scale
        local Size=math.floor(102*Scale+0.5)
        local RX,RY=radii(Size)
        S.RX, S.RY = RX, RY
        local RootPos=ScreenGui.AbsolutePosition
        local Screen,C,M,H,N=World.Screen,World.C,World.M,World.H,World.N
        if not UIOpen then
            if not S.Initialized then
                S.StartupPoint,S.StartupMain,S.StartupStable=nil,nil,0
                HideAll(Info)
                return
            end
            -- Decided once, at the moment the menu closes: whoever is in it goes along. Later the hidden
            -- window is just empty space, so landing where it used to be changes nothing.
            if S.WasOpen then
                S.WasOpen = false
                S.Gone = (S.Perch ~= nil and not S.Perch.Screen) or S.Inside or S.Cross ~= nil
                    or (S.Climb ~= nil and S.Climb.Win == Main)
                    or (InRect(S.Position, M, 0) and not S.SupOther and not (S.Perch and S.Perch.Screen))
            end
            if S.Gone then HideAll(Info) return end
        else
            if not World.Usable then
                if not S.Initialized then S.StartupPoint,S.StartupMain,S.StartupStable=nil,nil,0 end
                S.Prev=nil
                Pet.Visible=false
                Info.Visible=false
                return
            end
            if not S.WasOpen then
                -- The menu opened on top of him
                if not S.Gone and not S.Perch and InRect(S.Position, M, 0) then S.Inside = true end
                S.WasOpen, S.Gone, S.Prev = true, false, nil
            end
        end
        local Current={C=C,M=M,H=H,N=N}
        if not S.Initialized and not Me.Home then
            -- Company drops in from the top of the open tab
            if Library.MascotStartupReady ~= true then return end
            S.Position = Vector2.new(Rand(C.L+RX+10, math.max(C.L+RX+11, C.R-RX-10)), C.T+RY+4)
            S.Inside, S.Initialized, S.SoftUntil, S.LastInteract = true, true, Now+3, Now
        elseif not S.Initialized then
            -- Wait for a visible Overview header with its final layout coordinates.
            RY=Size*0.30
            local point = overviewSeatPoint()
            if Library.MascotStartupReady~=true or (Library.MascotLayoutPending or 0)>0
                or Library.MascotWindowDragging or not point then
                S.StartupPoint, S.StartupMain, S.StartupStable = nil, nil, 0
                Pet.Visible=false
                Info.Visible=false
                return
            end
            local oldMain = S.StartupMain
            local steady = S.StartupPoint and (point-S.StartupPoint).Magnitude < 0.75 and oldMain
                and math.abs(M.L-oldMain.L)+math.abs(M.T-oldMain.T)+math.abs(M.R-oldMain.R)+math.abs(M.B-oldMain.B)<1.5
            S.StartupPoint, S.StartupMain = point, M
            S.StartupStable = steady and (S.StartupStable or 0)+D or 0
            if S.StartupStable < 0.14 or not sitOnOverview(RY) then Pet.Visible=false; Info.Visible=false; return end
            S.LastInteract = Now
        end
        S.Clock=S.Clock+D
        if not UIOpen then S.Inside = false end
        local Plats, Outer = World.Plats, World.Outer
        local Ctx = {UIOpen=UIOpen, Inside=UIOpen and S.Inside, Plats=Plats, Outer=Outer, C=C, M=M, N=N, H=H, Screen=Screen,
            Space=(UIOpen and S.Inside) and C or Screen, RX=RX, RY=RY, Scale=Scale}
        S.Ctx = Ctx
        local Moved = Shared.Moved
        local Aboard = UIOpen and not S.Grab and (S.Inside or S.OnMain or (S.Perch ~= nil and not S.Perch.Screen))
        if Aboard and Shared.Shaken then
            -- Several hard jerks in a row: now he does lose his hold
            S.Inside = SeatInside() or S.Inside
            S.Perch, S.Sleeping, S.Ground = nil, false, false
            S.Velocity = ClampV(Shared.Shaken*0.7+Vector2.new(0,-220),1200)
            S.Spin = math.clamp(S.Velocity.X/90,-12,12)
            Knock(S.Velocity,0.9)
            S.Prev = nil
        elseif Aboard and not S.Climb and (Moved.X ~= 0 or Moved.Y ~= 0) then
            S.Position = S.Position + Moved
            if S.FallY then S.FallY = S.FallY + Moved.Y end
            if S.Cross then S.Cross.A, S.Cross.B = S.Cross.A+Moved, S.Cross.B+Moved end
            S.Prev = nil
        end
        if S.Ground and not S.Perch and not S.Grab and S.LastRadiusY then
            -- Keep contact with the floor as the body becomes flatter or taller.
            S.Position = S.Position + Vector2.new(0, S.LastRadiusY-RY)
        end
        S.LastRadiusY = RY
        -- Follow the groupbox he stands on while the tab scrolls or resizes.
        if S.Ground and S.SupGui and not S.Perch and not S.Grab then
            for _, P in ipairs(S.Inside and Plats or Outer) do
                if P.Gui == S.SupGui and math.abs(P.Y-(S.Position.Y+RY)) < 60 then
                    -- Other windows also carry him sideways
                    local Shift = (P.Win and S.SupX) and P.L-S.SupX or 0
                    S.Position = Vector2.new(S.Position.X+Shift, P.Y-RY)
                end
            end
        end
        S.Ground=false
        S.SupL, S.SupR, S.SupGui, S.SupX, S.SupOther = nil, nil, nil, nil, nil
        if S.Perch and not S.Grab then
            local Point
            if S.Perch.Overview then
                Point=overviewSeatPoint()
            elseif S.Perch.Fn then
                Point=S.Perch.Fn()
            else
                local F=S.Perch.Fraction
                Point=Vector2.new(N.L+(N.R-N.L)*F,N.T)
                if not Shown(Rail) or N.R-N.L<10 or N.B-N.T<10 then Point=nil end
            end
            if Point then
                S.Perch.Lost, S.Perch.Tab = 0, Library.ActiveTab
            elseif S.Perch.LastPoint and S.Perch.Tab == Library.ActiveTab then
                -- A single odd frame while the layout catches up is no reason to stand up
                S.Perch.Lost = (S.Perch.Lost or 0) + D
                if S.Perch.Lost < 0.25 then Point = S.Perch.LastPoint + (S.Perch.Screen and Vector2.zero or Moved) end
            end
            if not Point then
                -- The seat disappeared (tab switch / scroll): he falls to the next surface below.
                S.Inside = UIOpen and (SeatInside() or InRect(S.Position, C, 30))
                S.Perch=nil
                S.Sleeping=false
                S.Down=false
                S.Prev=nil
                S.Velocity=Vector2.new(0,60)
                S.AI={State="Idle",Timer=2}
            else
                S.Perch.LastPoint=Point
                S.Position=Vector2.new(Point.X,Point.Y-RY)
                S.Velocity=Vector2.zero
                S.Ground=true
                S.Spin=0
                if not S.Down then
                    S.Angle=math.atan2(math.sin(S.Angle),math.cos(S.Angle))*math.exp(-13*D)
                end
                -- Long idle on a seat: lie down, later float Z's, eventually wake up by himself.
                if not S.Sleeping and not S.Down and Now-S.LastInteract > IDLE_TO_SLEEP then
                    S.Sleeping, S.SleepStart = true, Now
                    S.SleepWake = Now + 240 + math.random()*180
                    S.Down = true
                    S.DownSide = math.random() < 0.5 and -1 or 1
                elseif S.Sleeping and Now > S.SleepWake then
                    S.Sleeping = false
                    S.LastInteract = Now
                end
            end
        end
        if S.Grab then
            S.LastInteract = Now
            if S.Grab.UserInputType==Enum.UserInputType.MouseButton1 then
                trackPointer(nil)
                if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then Release(nil,true) end
            end
            if S.Grab then
                local Last=S.Position
                local free=Last:Lerp(S.Target,1-math.exp(-42*D))
                local left,right=SafeRange(Screen.L+RX,Screen.R-RX)
                local top,bottom=SafeRange(Screen.T+RY,Screen.B-RY)
                S.Position=Vector2.new(math.clamp(free.X,left,right),math.clamp(free.Y,top,bottom))
                local hitX=(free.X<left and Last.X>left+0.5) or (free.X>right and Last.X<right-0.5)
                local hitY=(free.Y<top and Last.Y>top+0.5) or (free.Y>bottom and Last.Y<bottom-0.5)
                if hitX or hitY then
                    local impulse=(S.Position-free)/D
                    if impulse.Magnitude>100 then Knock(ClampV(impulse,1100),0.7) end
                end
                S.Throw=(S.Throw or Vector2.zero):Lerp(ClampV((S.Position-Last)/D,2000),1-math.exp(-19*D))
                S.Velocity=S.Throw
                S.Ragdoll=math.max(S.Ragdoll,0.5)
                S.Spin=math.clamp(S.Spin+(S.Throw.X/110-S.Spin)*math.min(D*6,1),-13,13)
                S.Angle=S.Angle+S.Spin*D
                S.Angle=S.Angle+(math.clamp(S.Throw.X/480,-1.6,1.6)-S.Angle)*(1-math.exp(-5*D))
                local function DragContact(R,PrevR)
                    if InRect(S.Position,R,0) and not InRect(Last,PrevR,0) then
                        Knock(ClampV(S.Throw*-0.65,1000),0.65)
                    end
                end
                if UIOpen then
                    if Header.Visible then DragContact(H,S.Prev and S.Prev.H or H) end
                    if Rail.Visible then DragContact(N,S.Prev and S.Prev.N or N) end
                    if InRect(Last,C,0) ~= InRect(S.Position,C,0) then
                        Knock(ClampV(S.Throw*-0.45,900),0.55)
                    end
                end
            end
        end
        if not S.Grab and not S.Perch then
            if S.Cross then
                -- Hopping out through the side of the menu
                local Cr = S.Cross
                Cr.T = Cr.T + D/Cr.Dur
                local K = math.min(Cr.T, 1)
                S.Position = Cr.A:Lerp(Cr.B, K) - Vector2.new(0, math.sin(math.pi*K)*26*Scale)
                S.Velocity, S.WalkDir, S.Spin = Vector2.zero, Cr.Side, 0
                if K >= 1 then
                    S.Cross, S.Inside, S.Prev = nil, false, nil
                    S.Velocity = Vector2.new(Cr.Side*110,-70)
                    S.SoftUntil = Now + 3
                    S.AI = Cr.Then or {State="Idle", Timer=1.5}
                end
            elseif S.Climb then
                -- Scale the wall: gravity is off, he holds on to the edge and moves straight up.
                local Cl = S.Climb
                local Target
                for _, P in ipairs(Cl.Win and Outer or Plats) do if P.Gui == Cl.Gui then Target = P end end
                if not Target or (not Cl.Win and not (UIOpen and S.Inside)) then
                    S.Climb = nil
                    S.ClimbMoving = false
                else
                    local W = Cl.Win and Target.W or C
                    local Edge = Cl.Side == -1 and W.L or W.R
                    local Out = Cl.Win and Cl.Side or -Cl.Side -- from the wall towards him
                    -- The wall carries him along when its window is dragged
                    if Cl.Edge then
                        local DY = W.T-Cl.Top
                        S.Position = S.Position + Vector2.new(Edge-Cl.Edge, DY)
                        if Cl.SlipY then Cl.SlipY = Cl.SlipY + DY end
                    end
                    Cl.Edge, Cl.Top = Edge, W.T
                    local WallX = Edge + Out*RX*0.62
                    local Hands = S.Position.Y-RY
                    local Touching = Hands < W.B and S.Position.Y+RY > W.T-6 and math.abs(S.Position.X-WallX) < RX+14
                    if not Touching or (Cl.SlipY and S.Position.Y <= Cl.SlipY) or (Shared.Shaken and (Cl.Win == Main or not Cl.Win)) then
                        -- Lost his grip
                        S.Position = Vector2.new(Edge+Out*(RX+3), S.Position.Y)
                        S.Ground = false
                        Knock(Vector2.new(Out*170,-60),0.8)
                        S.Velocity = Vector2.new(Out*75,-50)
                        S.Spin = Out*3
                    else
                        S.Velocity = Vector2.zero
                        S.Ground = true
                        S.ClimbMoving = true
                        S.Position = Vector2.new(S.Position.X+(WallX-S.Position.X)*(1-math.exp(-14*D)), S.Position.Y - 62*Scale*D)
                        if S.Position.Y + RY <= Target.Y - 2 then
                            local InX = math.clamp(WallX - Cl.Side*(RX+10), Target.L+RX*0.3, Target.R-RX*0.3)
                            S.Position = Vector2.new(InX, Target.Y - RY)
                            S.Velocity = Vector2.new(-Cl.Side*110, -140)
                            S.Climb = nil
                            S.ClimbMoving = false
                            S.Ground = false
                            S.SoftUntil = Now + 2.2
                            S.AI = {State="Idle", Timer=1.5}
                        end
                    end
                end
            else
            local Old=S.Prev or Current
            local Steps=math.max(1,math.ceil(D*120))
            local Step=D/Steps
            local function Interpolate(A,B,T)
                return {L=A.L+(B.L-A.L)*T,T=A.T+(B.T-A.T)*T,R=A.R+(B.R-A.R)*T,B=A.B+(B.B-A.B)*T}
            end
            for I=1,Steps do
                local A,B=(I-1)/Steps,I/Steps
                S.Ground=false
                S.Before=S.Position
                S.Velocity=ClampV(S.Velocity+Vector2.new(0,900*Step),2200)
                S.Position=S.Position+S.Velocity*Step
                local NR=Interpolate(Old.N,N,B)
                local PriorN=Interpolate(Old.N,N,A)
                -- Give the rail top priority over the main rectangle when approached from above.
                local BeforeFeet=S.Before.Y+RY
                local AfterFeet=S.Position.Y+RY
                local RailV=(NR.T-PriorN.T)/Step
                local Approaching=S.Velocity.Y-RailV>=0 and BeforeFeet<=PriorN.T+5 and AfterFeet>=NR.T
                local WithinRail=S.Position.X>=NR.L-RX*0.35 and S.Position.X<=NR.R+RX*0.35
                local RailTopHit=false
                if UIOpen and Rail.Visible and Approaching and WithinRail and NR.R-NR.L>10 and NR.B-NR.T>10 then
                    local BeforeV=S.Velocity
                    local VY,Hit=Reflect(BeforeV.Y,RailV,false,0.30)
                    S.Position=Vector2.new(S.Position.X,NR.T-RY)
                    S.Velocity=Vector2.new(BeforeV.X,VY)
                    OnImpact(BeforeV,S.Velocity)
                    RailTopHit=true
                    if Hit==0 and math.abs(VY-RailV)<95 then
                        S.Ground=true
                        S.SupL,S.SupR=NR.L,NR.R
                        local Carry=math.clamp((NR.L-PriorN.L)/Step,-1900,1900)
                        S.GroundVX=Carry
                        S.Velocity=Vector2.new(Carry+(S.Velocity.X-Carry)*math.exp(-9*Step),RailV)
                        if math.abs(BeforeV.X)<180 then RailSeat(NR,RX,RY,false) end
                    end
                end
                local function LandOn(List)
                    local Feet2 = S.Position.Y+RY
                    for _, P in ipairs(List) do
                        if not P.Solid and S.Velocity.Y >= 0 and BeforeFeet <= P.Y+5 and Feet2 >= P.Y
                            and S.Position.X >= P.L-RX*0.2 and S.Position.X <= P.R+RX*0.2 then
                            local BeforeV=S.Velocity
                            local VY,Hit=Reflect(BeforeV.Y,0,false,0.28)
                            S.Position=Vector2.new(S.Position.X,P.Y-RY)
                            S.Velocity=Vector2.new(BeforeV.X,VY)
                            OnImpact(BeforeV,S.Velocity)
                            if Hit==0 then
                                S.Ground=true
                                S.SupL,S.SupR,S.SupGui,S.SupX,S.SupOther=P.L,P.R,P.Gui,P.L,P.Win ~= nil
                                S.GroundVX=0
                                S.Velocity=Vector2.new(S.Velocity.X*math.exp(-9*Step),0)
                            end
                            break
                        end
                    end
                end
                if not RailTopHit and UIOpen and S.Inside then
                    -- Groupboxes of the open tab are one-way platforms.
                    LandOn(Plats)
                    local Space = Interpolate(Old.C,C,B)
                    local PriorSpace = Interpolate(Old.C,C,A)
                    local function Overlaps(R)
                        return R.L < Space.R-2 and R.R > Space.L+2 and R.T < Space.B-2 and R.B > Space.T+2
                    end
                    local HR = Interpolate(Old.H,H,B)
                    if Header.Visible and Overlaps(HR) then Solid(HR,Interpolate(Old.H,H,A),Step,RX,RY) end
                    if Rail.Visible and Overlaps(NR) then Solid(NR,Interpolate(Old.N,N,A),Step,RX,RY) end
                    -- Standing on the uppermost groupboxes his head reaches up into the header
                    local Head = RY*2-4
                    Space.T, PriorSpace.T = Space.T-Head, PriorSpace.T-Head
                    Bounds(Space,PriorSpace,Step,RX,RY,0.37)
                    Space.T, PriorSpace.T = Space.T+Head, PriorSpace.T+Head
                    if S.Ground and math.abs(NR.T-Space.B)<=20 and math.abs(S.Velocity.X)<140 and not S.SupGui and S.Mode ~= "Walk" then
                        RailSeat(NR,RX,RY,false)
                    end
                elseif not RailTopHit then
                    if UIOpen and Rail.Visible then
                        local Side=Solid(NR,PriorN,Step,RX,RY)
                        if Side==3 and S.Ground and math.abs(S.Velocity.X)<180 and S.Mode ~= "Walk" then RailSeat(NR,RX,RY,false) end
                    end
                    if not S.Perch and UIOpen then
                        Solid(Interpolate(Old.M,M,B),Interpolate(Old.M,M,A),Step,RX,RY)
                        if Header.Visible then Solid(Interpolate(Old.H,H,B),Interpolate(Old.H,H,A),Step,RX,RY) end
                    end
                    if not S.Ground and not S.Perch then LandOn(Outer) end
                    if not S.SupGui then Bounds(Screen,Screen,Step,RX,RY,0.30) end
                end
                if S.Perch then
                    S.Position=Vector2.new(N.L+(N.R-N.L)*S.Perch.Fraction,N.T-RY)
                    S.Ground=true
                    break
                end
                S.Spin=math.clamp(S.Spin,-13,13)*math.exp(-(S.Ground and 10 or 1.6)*Step)
                S.Angle=S.Angle+S.Spin*Step
                if S.Ground and not S.Down then
                    S.Angle=math.atan2(math.sin(S.Angle),math.cos(S.Angle))*math.exp(-11*Step)
                end
            end
            end
        end
        S.OnMain = UIOpen and not S.Inside and not S.Climb and S.Ground and math.abs(S.Position.Y+RY-M.T) < 8

        -- Falling: scream once on a long drop, stop when he lands.
        if S.Ground or S.Perch or S.Climb or S.Grab or S.Cross then
            if S.ScreamSnd then S.ScreamSnd:Stop(); S.ScreamSnd = nil end
            S.FallY, S.Screamed = nil, false
        else
            if S.Velocity.Y > 120 then S.FallY = S.FallY or S.Position.Y else S.FallY = nil end
            if S.FallY and not S.Screamed and S.Position.Y-S.FallY > 200 and S.Velocity.Y > 600 then
                S.Screamed = true
                S.ScreamSnd = Play("Scream", 1, Pet)
            end
        end

        -- Behaviour
        if S.Initialized and not S.Grab and not S.Perch then
            AIStep(D, Ctx, Now)
        else
            S.Mode, S.WalkPx = nil, 0
        end
        S.LastSupGui = S.SupGui

        if S.SupL then Me.LastL, Me.LastR = S.SupL, S.SupR end

        -- Cursor grab: the mascot pins the real cursor to his hand while he runs around.
        if S.Hold then
            if not InteractOK() then
                S.Hold = nil
            else
                local Hand = S.Position + Vector2.new(S.WalkDir*RX*0.85, -RY*0.12)
                local Cur = InputPoint()
                local Dl = Hand - Cur
                if Dl.Magnitude > 0.5 then
                    pcall(mousemoverel, math.clamp(Dl.X,-400,400), math.clamp(Dl.Y,-400,400))
                end
            end
        end

        S.Prev=Current
        Pet.Size=UDim2.fromOffset(math.round(Size/1.22),math.round(Size/1.22))
        Pose(D)
        if S.Perch then
            local Point = S.Perch.Overview and S.Perch.LastPoint or (S.Perch.Fn and S.Perch.LastPoint) or
                Vector2.new(N.L+(N.R-N.L)*(S.Perch.Fraction or 0),N.T)
            if S.Down then
                S.Position = Point - Vector2.new(0, RY)
            else
                S.Position = Point - SeatOffset(math.round(Size/1.22)*1.22, RY)
            end
        end
        Pet.Position=UDim2.fromOffset(S.Position.X-RootPos.X,S.Position.Y-RootPos.Y)
        Pet.Visible=not S.Veil
        UpdateZ(D, RootPos, Now)
        if S.Veil then HideSigns() else UpdateSigns(D, Now, Ctx, RootPos) end
        Info.Visible = not S.Veil
        Info.X, Info.FeetY, Info.RX, Info.RY = S.Position.X, S.Position.Y+RY, RX, RY
        Info.Ground = S.Ground
        Info.Moving = S.Mode == "Walk"
        Info.Dir, Info.Velocity = S.WalkDir, S.Velocity
    end

    local function Hit(Velocity, Power)
        if S.Grab or not S.Initialized or not Pet.Visible then return end
        S.Inside = Main.Visible and (SeatInside() or InRect(S.Position, Rect(Content), 0))
        if S.Scene then EndScene(S.Scene) end
        S.Perch, S.Hold, S.Climb, S.Sleeping = nil, nil, nil, false
        S.Ground = false
        S.Position = S.Position + Vector2.new(0,-4)
        S.Velocity = ClampV(Velocity*0.6*Power + Vector2.new(0,-190*Power), 1500)
        S.Spin = math.clamp(Velocity.X/70, -12, 12)
        S.LastHit = os.clock()
        Play("Hit", 1, Pet)
        Knock(Velocity*0.8, 1.1)
    end
    Info.Hit = Hit
    Me.SeatInside, Me.WalkTo, Me.Hop, Me.SetEmote, Me.Slip = SeatInside, WalkTo, Hop, SetEmote, Slip
    Me.Step, Me.SetId = Step, SetId
    function Me.Say(Seconds)
        S.TalkUntil = os.clock()+Seconds
        SetEmote("Talk", Seconds)
        Play("Talk", 0.8, Pet)
    end
    -- Turns red for a while. The only place that plays an angry sound.
    function Me.Angry(Seconds, Group)
        S.AngryUntil = os.clock()+Seconds
        SetEmote("Rage", math.min(Seconds, 1.4))
        Play(Group, 1, Pet)
    end
    function Me.Shove(Dir)
        S.Position = S.Position + Vector2.new(0,-3)
        S.Ground = false
        Knock(Vector2.new(Dir*430,-160),0.75)
        S.Velocity = Vector2.new(Dir*330,-190)
    end
    -- Makes his way to the surface somebody else is on
    function Me.Visit(Other)
        local Ctx, O = S.Ctx, Other.S
        if not Ctx or S.AI.State == "Carry" then return end
        if Ctx.Inside and not (O.Inside or Other.SeatInside()) then
            local Side = ExitSide(Ctx)
            if Side then S.AI = {State="Exit", Side=Side, Timer=20} end
            return
        end
        if not Ctx.Inside and (O.Inside or Other.SeatInside()) then return end
        local Feet = O.Perch and O.Perch.LastPoint and O.Perch.LastPoint.Y or O.Position.Y+O.RY
        for _, P in ipairs(Ctx.Inside and Ctx.Plats or Ctx.Outer) do
            if math.abs(P.Y-Feet) < 14 and O.Position.X > P.L-O.RX and O.Position.X < P.R+O.RX then
                PlanPlatform(Ctx, P.Gui)
                return
            end
        end
        -- Down on the floor: step off the nearer end
        local L, R = SupRange(Ctx)
        local Left = L-Ctx.RX*2.2 > Ctx.Space.L and (R+Ctx.RX*2.2 >= Ctx.Space.R or S.Position.X-L < R-S.Position.X)
        local X = Left and L-Ctx.RX*2.2 or R+Ctx.RX*2.2
        if X > Ctx.Space.L and X < Ctx.Space.R then S.AI = {State="Walk", TargetX=X, Timer=9, LastX=S.Position.X, Stuck=0} end
    end
    function Me.Despawn()
        S.Dead = true
        if S.Scene then EndScene(S.Scene) end
        S.Generation = S.Generation+1
        DropBall(S)
        for _, Connection in ipairs(Signals) do Connection:Disconnect() end
        ClearZ()
        if Alert then Alert:Destroy() end
        if Bubble then Bubble:Destroy() end
        Pet:Destroy()
    end
    return Me
    end

    -- ======================================================================
    -- Who is around: one mascot by default, up to five with "More than one pet"
    -- ======================================================================
    local PetFile = "Obsidian/mascots.json"
    local Http = Library.FxServices.Http
    local function Trim(Text) return (tostring(Text or ""):match("^%s*(.-)%s*$")) end
    local function Tell(Text) Library:Notify({Title = "Mascot", Description = Text, Time = 4}) end
    local function Changed()
        if Shared.OnChange then Shared.OnChange() end
    end
    local function Names()
        local List = {}
        for _, P in ipairs(Shared.Pets) do List[#List+1] = P.Name end
        return List
    end
    local function Find(Name)
        for _, P in ipairs(Shared.Pets) do
            if P.Name:lower() == tostring(Name):lower() then return P end
        end
        return nil
    end
    local function Extras()
        local List = {}
        for _, P in ipairs(Shared.Pets) do
            if not P.Home then List[#List+1] = {Id=P.S.OverrideId, Name=P.Name} end
        end
        return List
    end
    local function Save()
        if not Shared.Multi or not writefile then return end
        pcall(function()
            if makefolder and isfolder and not isfolder("Obsidian") then makefolder("Obsidian") end
            writefile(PetFile, Http:JSONEncode(Extras()))
        end)
    end
    local function AddPet(Id, Name)
        local Home = true
        for _, P in ipairs(Shared.Pets) do
            if P.Home then Home = false end
        end
        local P = SpawnPet({UserId=Id, Name=Name, Home=Home})
        table.insert(Shared.Pets, P)
        Changed()
        return P
    end
    local function RemovePet(P)
        local Index = table.find(Shared.Pets, P)
        if not Index then return end
        table.remove(Shared.Pets, Index)
        P.Despawn()
        Changed()
    end
    -- Resolves a username, then calls Done(Id, Name) with its proper spelling
    local function Lookup(Name, Done)
        task.spawn(function()
            local OK, Id = pcall(function() return Players:GetUserIdFromNameAsync(Name) end)
            if Library.Unloaded then return end
            if not OK or not Id then
                Done(nil)
                Tell("No Roblox user named " .. Name)
                return
            end
            local Fine, Proper = pcall(function() return Players:GetNameFromUserIdAsync(Id) end)
            Done(Id, Fine and typeof(Proper) == "string" and Proper or Name)
        end)
    end
    -- The username box: replaces your mascot, or adds another one when several are allowed.
    -- Returns true when the box should be cleared.
    local function EnterUser(Name)
        Name = Trim(Name)
        if Shared.Multi then
            if Name == "" then return false end
            if #Shared.Pets+Shared.Pending >= MAX_PETS then
                Tell("You already have " .. MAX_PETS .. " mascots, remove one first")
                return true
            end
            if Find(Name) then
                Tell(Name .. " is already here")
                return true
            end
            Shared.Pending = Shared.Pending + 1
            Lookup(Name, function(Id, Proper)
                Shared.Pending = Shared.Pending - 1
                if Id and Shared.Multi and not Find(Proper) and #Shared.Pets < MAX_PETS then
                    AddPet(Id, Proper)
                    Save()
                end
            end)
            return true
        end
        local Main1 = Shared.Pets[1]
        if Name == "" then
            if not Main1 then
                AddPet(nil, Player.Name)
            elseif Main1.S.OverrideId then
                Main1.SetId(nil, Player.Name)
                Changed()
            end
            return false
        end
        Lookup(Name, function(Id, Proper)
            if not Id then return end
            local Now1 = Shared.Pets[1]
            if Now1 then
                Now1.SetId(Id, Proper)
                Changed()
            else
                AddPet(Id, Proper)
            end
        end)
        return false
    end
    local function SetMulti(Value)
        if Shared.Multi == Value then return end
        if Value then
            Shared.Multi = true
            local List = Shared.Stash
            if not List and readfile and isfile and isfile(PetFile) then
                local OK, Data = pcall(function() return Http:JSONDecode(readfile(PetFile)) end)
                List = OK and typeof(Data) == "table" and Data or nil
            end
            Shared.Stash = nil
            for _, Entry in ipairs(List or {}) do
                if typeof(Entry) == "table" and Entry.Id and Entry.Name and #Shared.Pets < MAX_PETS and not Find(Entry.Name) then
                    AddPet(Entry.Id, Entry.Name)
                end
            end
        else
            -- Only your own mascot stays; the others come back when it is switched on again
            Shared.Stash = Extras()
            Shared.Multi = false
            for I = #Shared.Pets, 1, -1 do
                if not Shared.Pets[I].Home then RemovePet(Shared.Pets[I]) end
            end
        end
        Changed()
    end
    local function Remove(Name)
        local P = Find(Name)
        if not P then return false end
        RemovePet(P)
        Save()
        return true
    end

    -- ======================================================================
    -- One step for everything, always in the same order
    -- ======================================================================
    local LastMain
    -- Dragging the window carries its passengers along. Only a real shake - several hard
    -- changes of direction in a row - throws them off.
    local function WatchWindow(D, Now, UIOpen, M)
        local Shake = Shared.Shake
        Shared.Moved, Shared.Shaken = Vector2.zero, nil
        if UIOpen and LastMain then
            Shared.Moved = Vector2.new(M.L-LastMain.L, M.T-LastMain.T)
            if Library.MascotWindowDragging then
                local V = Shared.Moved/math.max(D, 1/240)
                for _, Axis in ipairs({"X", "Y"}) do
                    if math.abs(V[Axis]) > 1100 then
                        local Sign = V[Axis] > 0 and 1 or -1
                        if Shake[Axis] == -Sign then
                            Shake.Count = Now-Shake.Last < 0.45 and Shake.Count+1 or 1
                            Shake.Last = Now
                        end
                        Shake[Axis] = Sign
                    end
                end
                if Shake.Count >= 5 and Now-Shake.Last < 0.1 then
                    Shake.Count = 0
                    Shared.Shaken = ClampV(V, 1300)
                end
            end
        end
        if not Library.MascotWindowDragging then Shake.Count, Shake.X, Shake.Y = 0, 0, 0 end
        LastMain = UIOpen and M or nil
    end
    Library:GiveSignal(RunService.RenderStepped:Connect(function(Dt)
        if Library.Unloaded or not ScreenGui.Parent then return end
        local Now = os.clock()
        local D = math.clamp(Dt,1/360,0.12)
        local UIOpen = Main.Visible and Library.Toggled ~= false
        local RootPos, RootSize = ScreenGui.AbsolutePosition, ScreenGui.AbsoluteSize
        local Screen = {L=RootPos.X,T=RootPos.Y,R=RootPos.X+RootSize.X,B=RootPos.Y+RootSize.Y}
        local C, M, H, N = Rect(Content), Rect(Main), Rect(Header), Rect(Rail)
        local Usable = RootSize.X >= 10 and RootSize.Y >= 10 and (not UIOpen or (C.R-C.L >= 10 and C.B-C.T >= 10))
        WatchWindow(D, Now, UIOpen, M)
        local World = {UIOpen=UIOpen, Usable=Usable, C=C, M=M, H=H, N=N, Screen=Screen,
            Plats=UIOpen and Usable and BuildPlatforms(C) or {}, Outer=Usable and BuildOuter(UIOpen, M, Screen, Now) or {},
            Scale=math.clamp(Library.DPIScale or 1,0.65,1.55)}
        Shared.Ctx = World
        for _, P in ipairs(table.clone(Shared.Pets)) do P.Step(Dt, World) end
        if not Usable then return end

        for _, Sc in ipairs(table.clone(Shared.Scenes)) do SceneStep(Sc, D, World, Now) end
        -- Two mascots on one spot edge apart
        for I, A in ipairs(Shared.Pets) do
            for J = I+1, #Shared.Pets do
                local B = Shared.Pets[J]
                local Dx = B.S.Position.X-A.S.Position.X
                if math.abs(Dx) < A.S.RX and Free(A) and Free(B) and SameSurface(A, B) then
                    local Off = (Dx >= 0 and 1 or -1)*14*D
                    A.S.Position = A.S.Position - Vector2.new(Off, 0)
                    B.S.Position = B.S.Position + Vector2.new(Off, 0)
                end
            end
        end
        if Now >= Shared.NextSocial then
            local Started = #Shared.Pets > 1 and #Shared.Scenes < 2 and Socialise()
            Shared.NextSocial = Now + (Started and Rand(9,20) or Rand(3,7))
        end
        BananaStep(D, World, Now)
        BallStep(D, World)
        CloudStep(D, World)
    end))

    function Library:AddMascotSurface(Frame)
        Library.MascotSurfaces = Library.MascotSurfaces or {}
        table.insert(Library.MascotSurfaces, Frame)
        NextScan = 0
    end
    -- Public handle used by the settings tab.
    Library.MascotApi = {
        SetUser = EnterUser,
        SetMulti = SetMulti,
        Remove = Remove,
        Names = Names,
        Max = MAX_PETS,
        OnChange = function(Callback) Shared.OnChange = Callback end,
        Social = Socialise,
        SpawnBanana = SpawnBanana,
        ClearBananas = ClearBananas,
        SpawnBall = SpawnBall,
        RemoveBall = RemoveBall,
        BallNames = BallNames,
    }
    AddPet(nil, Player.Name)
end

local function CreateSeasonalDecor(Main)
    local Decor = Instance.new("Frame")
    Decor.Name = "SeasonDecor"
    Decor.BackgroundTransparency = 1
    Decor.Size = UDim2.fromScale(1, 1)
    Decor.ZIndex = 9
    Decor.Active = false
    Decor.Parent = ScreenGui

    local State = Library.Seasonal
    local Dirty = true
    function Library:RefreshSeasonal() Dirty = true end

    local White = Color3.new(1, 1, 1)
    local Sprite, Tint = SeasonArt.Sprite, SeasonArt.Tint
    local function Rand(A, B) return A + math.random() * (B - A) end
    local function Smooth(T)
        T = math.clamp(T, 0, 1)
        return T * T * (3 - 2 * T)
    end

    local function Today()
        if typeof(getgenv) == "function" then
            local Debug = getgenv().MascotSeasonDebugDate -- {month=12, day=25} for testing
            if typeof(Debug) == "table" then return Debug.month or 1, Debug.day or 1 end
        end
        local T = os.date("*t")
        return T.month, T.day
    end
    local function AutoEvent()
        local Month, Day = Today()
        if Month == 1 and Day == 1 then return "New Year" end
        if Month == 10 then return "Halloween" end
        if Month == 11 then return "Thanksgiving" end
        if Month == 12 then return "Christmas" end
        return nil
    end
    local function Resolve()
        if not State.Enabled then return nil end
        if State.Keep and State.Pick and State.Pick ~= "None" then return State.Pick end
        return AutoEvent()
    end

    local function Put(Gui, X, Y, G)
        Gui.Position = UDim2.fromOffset(math.round(X - G.Root.X), math.round(Y - G.Root.Y))
    end
    -- Top edge of the window at X, following its rounded corners.
    local function Edge(X, G)
        local In = math.min(X - G.L, G.R - X)
        if In < 0 or G.Radius <= 0 or In >= G.Radius then return G.T end
        return G.T + G.Radius - math.sqrt(G.Radius ^ 2 - (G.Radius - In) ^ 2)
    end

    -- ------------------------------------------------------------------
    -- Winter: snowbank, snowballs, snowman, Santa
    -- ------------------------------------------------------------------
    local function Snow(Santa)
        local Obj = {}
        local Box = Instance.new("Folder")
        Box.Parent = Decor
        local Bank = Instance.new("Frame")
        Bank.Name = "Snowbank"
        Bank.BackgroundTransparency = 1
        Bank.Size = UDim2.fromOffset(0, 0)
        Bank.ZIndex = 2
        Bank.Parent = Box

        local CW, STEP = 3, 3 -- column width, columns per crest puff
        local Seed = math.random() * 1000
        local Cols, Puffs = {}, {}
        local Balls, Bits, Flakes = {}, {}, {}
        local Connections = {}

        local function Target(I, N, G)
            local X = I * CW
            local Drift = math.noise(X / 150, Seed) * 6 + math.noise(X / 46, Seed + 9) * 3 + math.noise(X / 13, Seed + 21) * 1.2
            local In = math.min(X, (N - I) * CW)
            return math.max(2, 11 + Drift) * G.Scale * (0.12 + 0.88 * Smooth(In / math.max(G.Radius * 1.7, 14)))
        end
        local function HeightAt(X, G)
            local Col = Cols[math.clamp(math.floor((X - G.L) / CW) + 1, 1, math.max(#Cols, 1))]
            return Col and Col.H or 0
        end
        local function Crest(X, G) return Edge(X, G) - HeightAt(X, G) end
        local function Dig(X, Reach, Amount, G)
            local Taken = 0
            for I = math.max(1, math.floor((X - Reach - G.L) / CW)), math.min(#Cols, math.ceil((X + Reach - G.L) / CW) + 1) do
                local Off = math.abs(G.L + (I - 0.5) * CW - X) / Reach
                if Off < 1 then
                    local Cut = math.min(Cols[I].H, Amount * (1 - Off * Off))
                    Cols[I].H -= Cut
                    Taken += Cut
                end
            end
            return Taken
        end

        -- Loose snow kicked up by the mascot, the sleigh and breaking snowballs
        for I = 1, 70 do
            local Gui = Sprite("clump" .. I % 4, Box, 6)
            Gui.Visible = false
            Bits[I] = { Gui = Gui, Life = 0 }
        end
        local function Spray(X, Y, Count, Power, Size, VX, VY)
            for _, Bit in Bits do
                if Count <= 0 then break end
                if Bit.Life <= 0 then
                    Count -= 1
                    local Angle, Speed = Rand(0, math.pi * 2), Rand(0.2, 1) * Power
                    local Out = math.sqrt(math.random()) * Size
                    Bit.X, Bit.Y = X + math.cos(Angle) * Out, Y + math.sin(Angle) * Out
                    Bit.VX, Bit.VY = math.cos(Angle) * Speed + (VX or 0), math.sin(Angle) * Speed - Power * 0.5 + (VY or 0)
                    Bit.Life, Bit.S, Bit.Spin = Rand(0.5, 1.3), Rand(3, 5) + Size * Rand(0.05, 0.4), Rand(-300, 300)
                end
            end
        end

        for I = 1, 64 do
            local Depth = (I % 4) / 3 -- 0 far, 1 near
            local Gui = Sprite(if I % 4 == 3 then "clump" .. I // 4 % 4 else "glow", Box, 1)
            Flakes[I] = { Gui = Gui, Depth = Depth, Phase = Rand(0, 6.28), Y = nil }
        end
        local function ResetFlake(F, G, Initial)
            F.X, F.Y = Rand(G.L - 30, G.R + 30), G.T - Rand(Initial and 0 or 170, 250) * G.Scale
            F.Born, F.V = F.Y, (24 + 38 * F.Depth) * Rand(0.8, 1.2)
            F.S = if F.Depth == 1 then Rand(4, 6.5) else Rand(3, 5) + F.Depth * 2
        end

        -- Snowman
        local Man = Sprite("snowman", Box, 3)
        local Fallen
        local function Topple(Dir)
            if not Fallen then Fallen = { T = 0, Dir = Dir } end
        end
        Library.SnowmanRestore = function() Fallen = nil end
        local ManW, ManH = 66, 93

        -- Snowballs
        local function RemoveBall(Ball)
            local Index = table.find(Balls, Ball)
            if Index then table.remove(Balls, Index) end
            Ball.Gui:Destroy()
        end
        local function Burst(Ball, G)
            local R = Ball.D / 2
            Spray(Ball.X, Ball.Y, math.clamp(math.floor(R * 1.1), 8, 40), 90 + R * 5, R * 0.7, Ball.VX * 0.25, Ball.VY * 0.15)
            -- The snow it was made of lands back on the bank
            if math.abs(Ball.Y + R - G.T) < R + 30 then
                for I, Col in Cols do
                    local Off = math.abs(G.L + I * CW - Ball.X) / (R * 1.8)
                    if Off < 1 then Col.H = math.min(Col.H + R * 0.35 * (1 - Off), 26 * G.Scale) end
                end
            end
            RemoveBall(Ball)
        end
        local function NewBall(X, D, G)
            if #Balls >= 6 then return nil end
            local Hit = Instance.new("TextButton")
            Hit.Name = "Snowball"
            Hit.Text = ""
            Hit.AutoButtonColor = false
            Hit.BackgroundTransparency = 1
            Hit.AnchorPoint = Vector2.new(0.5, 0.5)
            Hit.ZIndex = 5
            Hit.Parent = Box
            local Shape = Sprite("ball", Hit, 5)
            Shape.Size, Shape.Position = UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5)
            if Shape:IsA("ImageLabel") then
                -- The texture rolls, the shading stays put
                local Shade = Sprite("shade", Hit, 6)
                Shade.Size, Shade.Position = Shape.Size, Shape.Position
            end

            local Ball = { Gui = Hit, Shape = Shape, X = X, Y = Crest(X, G) - D / 2, VX = 0, VY = 0, D = D, Rot = Rand(0, 360), Idle = 0, Rest = true }
            table.insert(Balls, Ball)
            Hit.InputBegan:Connect(function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    Ball.Drag, Ball.Samples, Ball.Owned, Ball.Front = Input, {}, false, false
                end
            end)
            return Ball
        end
        table.insert(Connections, UserInputService.InputEnded:Connect(function(Input)
            for _, Ball in Balls do
                if Ball.Drag and (Input == Ball.Drag or Input.UserInputType == Enum.UserInputType.MouseButton1) then
                    local First, Last = Ball.Samples[1], Ball.Samples[#Ball.Samples]
                    Ball.Drag, Ball.Rest = nil, false
                    if First and Last.T - First.T > 0.01 then
                        local V = (Last.P - First.P) / (Last.T - First.T)
                        if V.Magnitude > 2000 then V = V.Unit * 2000 end
                        Ball.VX, Ball.VY = V.X, V.Y
                        -- Hurled downwards it flies in front of the window instead of landing on top
                        Ball.Front = V.Y > 300
                    end
                end
            end
        end))
        local function Roll(Ball, ToX, Growth, G)
            local DX = ToX - Ball.X
            if DX == 0 then return end
            Ball.X = math.clamp(ToX, G.L + 4, G.R - 4)
            Ball.Rot += DX / (Ball.D / 2) * 57.3
            local Taken = Dig(Ball.X, math.max(6, Ball.D * 0.45), math.abs(DX) * 0.06, G)
            Ball.D += math.min(math.abs(DX) * 0.045 * Growth, Taken * 0.5 * Growth) * G.Scale
            Ball.Idle = 0
        end

        local Rolled = 0

        -- Santa and his sleigh only fly on the real 25th of December
        local Sleigh = Sprite("sleigh", Box, 7)
        Sleigh.Visible = false
        local Flight
        local NextSanta = os.clock() + Rand(20, 120)

        function Obj.Update(D, G)
            local Sc = G.Scale
            local Breeze = math.noise(G.Now * 0.13, Seed) * 34

            -- Bank
            local N = math.max(8, math.floor((G.R - G.L) / CW))
            while #Cols < N do
                local Gui = Instance.new("Frame")
                Gui.BorderSizePixel = 0
                Gui.BackgroundColor3 = White
                local Shade = Instance.new("UIGradient")
                Shade.Rotation = 90
                Shade.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(251, 253, 255)),
                    ColorSequenceKeypoint.new(0.55, Color3.fromRGB(236, 243, 252)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(178, 198, 224)),
                })
                Shade.Parent = Gui
                Gui.Parent = Bank
                table.insert(Cols, { Gui = Gui, H = Target(#Cols + 1, N, G) })
            end
            while #Cols > N do table.remove(Cols).Gui:Destroy() end
            while #Puffs < math.floor(N / STEP) do
                local Under = Sprite("clump" .. math.random(0, 3), Bank, 2)
                Tint(Under, Color3.fromRGB(214, 226, 243), 0)
                table.insert(Puffs, { Gui = Sprite("clump" .. math.random(0, 3), Bank, 3), Under = Under, U = Rand(0.55, 1), S = Rand(0.8, 1.25), Rot = Rand(-16, 16) })
            end
            while #Puffs > math.floor(N / STEP) do
                local Puff = table.remove(Puffs)
                Puff.Gui:Destroy()
                Puff.Under:Destroy()
            end

            for _, Info in G.Infos do
                Info.OnSnow = Info.Visible and Info.Ground and math.abs(Info.FeetY - G.T) < 14 and Info.X > G.L - 6 and Info.X < G.R + 6
                if Info.OnSnow and Info.Moving then
                    if Dig(Info.X + Info.Dir * Info.RX * 0.4, Info.RX * 0.8, 30 * D, G) > 1.5 and math.random() < D * 16 then
                        Spray(Info.X + Info.Dir * Info.RX * 0.5, Info.FeetY - 4, 1, 60, 3, Info.Dir * 70)
                    end
                end
            end

            Put(Bank, G.L, G.T, G)
            local Before = Cols[1].H
            for I, Col in Cols do
                -- Steep walls slump, dug out parts slowly fill up again
                local After = Cols[I + 1] and Cols[I + 1].H or Col.H
                local Mine = Col.H
                Col.H += ((Before + After) / 2 - Mine) * math.min(1, 5 * D)
                Before = Mine
                local Want = Target(I, N, G)
                Col.H += math.clamp(Want - Col.H, -1.5 * D, 0.4 * D * Sc)

                local X = (I - 0.5) * CW
                local Y = Edge(G.L + X, G) - G.T
                local Lip = (1 + math.noise(X / 21, Seed + 40) * 1.6) * Sc
                local TopY, BottomY = math.round(Y - Col.H), math.round(Y + Lip)
                if Col.Top ~= TopY or Col.Bottom ~= BottomY then
                    Col.Top, Col.Bottom = TopY, BottomY
                    Col.Gui.Visible = Col.H > 0.8
                    Col.Gui.Position = UDim2.fromOffset((I - 1) * CW, TopY)
                    Col.Gui.Size = UDim2.fromOffset(CW, math.max(1, BottomY - TopY))
                end
            end
            for I, Puff in Puffs do
                local Index = (I - 1) * STEP + 2
                local Col = Cols[Index]
                local Full = math.clamp(Col.H / (6 * Sc), 0, 1)
                local W = math.round(20 * Sc * Puff.S * (0.4 + 0.6 * Full))
                local Tall = math.round(W * 0.6)
                -- Tilt with the slope so the crest reads as one surface
                local A, B = Cols[math.max(1, Index - 3)], Cols[math.min(N, Index + 3)]
                local Slope = math.deg(math.atan2(B.Top - A.Top, 6 * CW))
                local Y = Col.Top + math.round(Tall * 0.3)
                if Puff.Y ~= Y or Puff.W ~= W then
                    Puff.Y, Puff.W = Y, W
                    Puff.Gui.Visible = Full > 0.15
                    Puff.Gui.Size = UDim2.fromOffset(W, Tall)
                    Puff.Gui.Position = UDim2.fromOffset(math.round((Index - 0.5) * CW), Y)
                    Puff.Gui.Rotation = Puff.Rot + Slope
                    -- A second, shaded row hides the straight underside
                    local Low = math.round(W * Puff.U)
                    Puff.Under.Visible = Full > 0.15
                    Puff.Under.Size = UDim2.fromOffset(Low, math.round(Low * 0.6))
                    Puff.Under.Position = UDim2.fromOffset(math.round((Index + 0.5) * CW), Col.Bottom - math.round(Low * 0.16))
                    Puff.Under.Rotation = Puff.Rot * 2 + Slope
                end
            end

            -- Flakes
            for _, F in Flakes do
                if not F.Y then ResetFlake(F, G, true) end
                F.Y += F.V * D
                F.X += (Breeze * (0.4 + F.Depth) + math.sin(G.Now * 1.3 + F.Phase) * 14) * D
                local Over = F.X > G.L + 2 and F.X < G.R - 2
                if Over and F.Y >= Crest(F.X, G) then
                    local Col = Cols[math.clamp(math.floor((F.X - G.L) / CW) + 1, 1, N)]
                    Col.H += 0.35
                    ResetFlake(F, G)
                elseif F.Y > G.T + 40 then
                    ResetFlake(F, G)
                end
                local Fade = math.clamp((F.Y - F.Born) / 40, 0, 1) * (if F.Y > G.T then 1 - (F.Y - G.T) / 40 else 1)
                F.Gui.Size = UDim2.fromOffset(math.round(F.S * Sc), math.round(F.S * Sc))
                Tint(F.Gui, White, 1 - Fade * (0.45 + 0.5 * F.Depth))
                Put(F.Gui, F.X, F.Y, G)
            end

            -- Snowman: walking into him or hitting him with a snowball knocks him off until the window reopens
            local ManX = G.L + 58 * Sc
            for _, Info in G.Infos do
                if not Fallen and Info.OnSnow and Info.Moving and math.abs(Info.X - ManX) < Info.RX + 12 * Sc then Topple(Info.Dir) end
            end
            local T = 0
            if Fallen then
                Fallen.T += D
                T = Fallen.T
            end
            Man.Visible = T < 1.6
            Man.Size = UDim2.fromOffset(ManW * Sc, ManH * Sc)
            Man.Rotation = Fallen and Fallen.Dir * math.min(200, T * 190) or 0
            Put(Man, ManX + (Fallen and Fallen.Dir * T * 120 or 0),
                Edge(ManX, G) - 6 * Sc - ManH * Sc * 0.47 + (Fallen and 620 * T * T - 160 * T or 0), G)

            -- Rolling a snowball with the cursor
            local P, Step = G.Pointer, G.PointerDelta
            local Held = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
            local MaxD = ManH * Sc * 1.06
            local OnBank = P.X > G.L + 4 and P.X < G.R - 4 and P.Y > Crest(P.X, G) - 12 * Sc and P.Y < Edge(P.X, G) + 5
            if not Held and math.abs(Step.X) > 0.4 and math.abs(Step.X) < 160 then
                local Mine
                for _, Ball in Balls do
                    local Inside = (P - Vector2.new(Ball.X, Ball.Y)).Magnitude < Ball.D / 2
                    if Ball.Rest and not Ball.Owned and (Inside or (OnBank and math.abs(Ball.X - P.X) < Ball.D / 2 + 26 * Sc)) then Mine = Ball end
                end
                if Mine then
                    Roll(Mine, Mine.X + (P.X - Mine.X) * math.min(1, 14 * D), 1, G)
                elseif OnBank and HeightAt(P.X, G) > 3 * Sc then
                    Rolled += math.abs(Step.X)
                    Dig(P.X, 7 * Sc, math.abs(Step.X) * 0.03, G)
                    if Rolled > 90 then
                        Rolled = 0
                        NewBall(P.X, 9 * Sc, G)
                    end
                end
            elseif not OnBank then
                Rolled = 0
            end

            -- The mascot rolls his own while he walks along the snow, then tosses it
            for _, Info in G.Infos do
                if Info.Snowball and (not table.find(Balls, Info.Snowball) or not Info.Snowball.Owned) then Info.Snowball = nil end
                if Info.OnSnow and Info.Moving then
                    Info.Still = 0
                    if not Info.Snowball and G.Now > (Info.NextBall or 0) then
                        Info.NextBall = G.Now + Rand(12, 30)
                        Info.Snowball = NewBall(Info.X + Info.Dir * Info.RX, 10 * Sc, G)
                        if Info.Snowball then Info.Snowball.Owned = true end
                    elseif Info.Snowball then
                        Roll(Info.Snowball, Info.X + Info.Dir * (Info.RX * 0.8 + Info.Snowball.D / 2), 2.2, G)
                    end
                elseif Info.Snowball then
                    Info.Still = (Info.Still or 0) + D
                    if Info.Still > 0.35 or not Info.OnSnow then
                        local Ball = Info.Snowball
                        Info.Snowball = nil
                        Ball.Owned, Ball.Rest, Ball.Safe = false, false, G.Now + 1.2
                        if math.random() < 0.5 and Info.OnSnow then
                            -- A lob aimed at the cursor
                            local Time = 0.75
                            Ball.VX = math.clamp((P.X - Ball.X) / Time, -900, 900)
                            Ball.VY = math.clamp((P.Y - Ball.Y) / Time - 450 * Time, -1100, 200)
                        else
                            Ball.VX, Ball.VY = Info.Dir * Rand(160, 380), -Rand(200, 380)
                        end
                    end
                end
            end

            for Index = #Balls, 1, -1 do
                local Ball = Balls[Index]
                local R = Ball.D / 2
                local Speed = math.sqrt(Ball.VX ^ 2 + Ball.VY ^ 2)
                local Gone = false
                if Ball.Drag then
                    table.insert(Ball.Samples, { P = P, T = G.Now })
                    while #Ball.Samples > 2 and G.Now - Ball.Samples[1].T > 0.09 do table.remove(Ball.Samples, 1) end
                    Ball.X += (P.X - Ball.X) * (1 - math.exp(-30 * D))
                    Ball.Y += (P.Y - Ball.Y) * (1 - math.exp(-30 * D))
                    Ball.VX, Ball.VY, Ball.Idle, Ball.Rest = 0, 0, 0, false
                elseif Ball.Rest then
                    Ball.X += G.Moved.X
                    Ball.Y = Crest(Ball.X, G) - R + math.min(R * 0.25, 3 * Sc)
                    Ball.VX, Ball.VY = 0, 0
                    if not Ball.Owned then Ball.Idle += D end
                else
                    local OldBottom = Ball.Y + R
                    Ball.VY += 900 * D
                    Ball.X += Ball.VX * D
                    Ball.Y += Ball.VY * D
                    Ball.Rot += Ball.VX / R * D * 57.3
                    Ball.Idle += D

                    local Over = Ball.X > G.L and Ball.X < G.R and not Ball.Front
                    local Ground = Over and Crest(Ball.X, G) or math.huge
                    if Ball.VY > 0 and OldBottom <= Ground + 8 and Ball.Y + R >= Ground then
                        Ball.Y = Ground - R
                        if Ball.VY > 950 then
                            Gone = true
                        elseif Ball.VY > 160 then
                            Spray(Ball.X, Ground, 5, 70, R * 0.5)
                            Ball.VY *= -0.22
                        else
                            Ball.VY = 0
                            Ball.VX *= math.exp(-2.6 * D)
                            if math.abs(Ball.VX) < 14 then Ball.Rest = true end
                        end
                    end
                    if Ball.X < G.Screen.L + R or Ball.X > G.Screen.R - R then
                        Ball.X = math.clamp(Ball.X, G.Screen.L + R, G.Screen.R - R)
                        Gone = Gone or Speed > 500
                        Ball.VX *= -0.3
                    end
                    if Ball.Y + R > G.Screen.B then
                        Ball.Y = G.Screen.B - R
                        Gone = Gone or Ball.VY > 520
                        Ball.VY = if Ball.VY > 120 then -Ball.VY * 0.2 else 0
                        Ball.VX *= math.exp(-3 * D)
                    end

                    if Speed > 150 and G.Now > (Ball.Safe or 0) then
                        for _, Info in G.Infos do
                            local EX, EY = (Ball.X - Info.X) / (Info.RX + R), (Ball.Y - (Info.FeetY - Info.RY)) / (Info.RY + R)
                            if not Gone and Info.Visible and EX * EX + EY * EY < 1 then
                                Info.Hit(Vector2.new(Ball.VX, Ball.VY), math.clamp(Ball.D / (40 * Sc), 0.5, 1.6))
                                Gone = true
                            end
                        end
                    end
                    if not Fallen and Speed > 200 and math.abs(Ball.X - ManX) < R + 22 * Sc and Ball.Y + R > G.T - ManH * Sc and Ball.Y < G.T then
                        Topple(Ball.VX < 0 and -1 or 1)
                        Gone = true
                    end
                end
                if Ball.Idle > 45 then Ball.D -= 5 * D end

                if Gone or Ball.D > MaxD then
                    Burst(Ball, G)
                elseif Ball.D < 6 then
                    RemoveBall(Ball)
                else
                    Ball.Gui.Size = UDim2.fromOffset(math.round(Ball.D), math.round(Ball.D))
                    Ball.Shape.Rotation = Ball.Rot % 360
                    Put(Ball.Gui, Ball.X, Ball.Y, G)
                end
            end

            for _, Bit in Bits do
                if Bit.Life > 0 then
                    Bit.Life -= D
                    Bit.VY += 700 * D
                    Bit.X += Bit.VX * D
                    Bit.Y += Bit.VY * D
                    local Landed = Bit.VY > 0 and Bit.X > G.L and Bit.X < G.R and Bit.Y > Crest(Bit.X, G) and Bit.Y < G.T + 14
                    if Landed then Bit.Life = 0 end
                    Bit.Gui.Visible = Bit.Life > 0
                    Bit.Gui.Size = UDim2.fromOffset(math.round(Bit.S * Sc), math.round(Bit.S * Sc * 0.8))
                    Bit.Gui.Rotation = Bit.Spin * Bit.Life
                    Tint(Bit.Gui, White, 1 - math.clamp(Bit.Life * 3, 0, 1))
                    Put(Bit.Gui, Bit.X, Bit.Y, G)
                end
            end

            if Santa then
                if not Flight and G.Now >= NextSanta then
                    local Dir = math.random() < 0.5 and 1 or -1
                    Flight = { Dir = Dir, X = Dir == 1 and G.Screen.L - 180 or G.Screen.R + 180, T = 0 }
                    NextSanta = G.Now + Rand(300, 420)
                    Sleigh.Visible = true
                    if Sleigh:IsA("ImageLabel") and Dir == -1 then
                        Sleigh.ImageRectOffset = Vector2.new(400, 250)
                        Sleigh.ImageRectSize = Vector2.new(-400, 136)
                    elseif Sleigh:IsA("ImageLabel") then
                        Sleigh.ImageRectOffset = Vector2.new(0, 250)
                        Sleigh.ImageRectSize = Vector2.new(400, 136)
                    end
                end
                if Flight then
                    Flight.T += D
                    Flight.X += Flight.Dir * (G.Screen.R - G.Screen.L + 360) / 7 * D
                    local Y = G.T - 46 * Sc + math.sin(Flight.T * 2.4) * 8 * Sc
                    Sleigh.Size = UDim2.fromOffset(280 * Sc, 95 * Sc)
                    Sleigh.Rotation = math.cos(Flight.T * 2.4) * 3 * Flight.Dir
                    Put(Sleigh, Flight.X, Y, G)
                    local Tail = Flight.X - Flight.Dir * 60 * Sc
                    if Tail > G.L and Tail < G.R and Dig(Tail, 70 * Sc, 160 * D, G) > 4 then
                        Spray(Tail, G.T - 6, 2, 150, 8, Flight.Dir * 130)
                    end
                    if Flight.X < G.Screen.L - 200 or Flight.X > G.Screen.R + 200 then
                        Flight = nil
                        Sleigh.Visible = false
                    end
                end
            end
        end
        function Obj.Destroy()
            for _, Connection in Connections do Connection:Disconnect() end
            Box:Destroy()
        end
        return Obj
    end

    -- ------------------------------------------------------------------
    -- Autumn: leaves that pile up and can be pushed around
    -- ------------------------------------------------------------------
    local function Leaves(Box)
        local CELL, MAX = 6, 90
        local List, Settled, Pile, Centres = {}, {}, {}, {}
        local NextLeaf, NextStack = 0, 0
        for I = 1, 5 do Centres[I] = { X = Rand(0.05, 0.95), W = Rand(16, 60) } end

        local function PileAt(X, G) return Pile[math.floor((X - G.L) / CELL)] or 0 end
        local function Stack(G)
            table.clear(Pile)
            for _, Leaf in Settled do
                local C = math.floor((Leaf.X - G.L) / CELL)
                Leaf.Rest = Pile[C] or 0
                for I = -2, 2 do
                    Pile[C + I] = (Pile[C + I] or 0) + (3 - math.abs(I)) * 1.1 * G.Scale
                end
            end
        end
        local function Add(G, OnGround)
            local Centre = Centres[math.random(#Centres)]
            local X = if math.random() < 0.6 then G.L + (G.R - G.L) * Centre.X + (Rand(-1, 1) + Rand(-1, 1)) * Centre.W * 0.5 * G.Scale else Rand(G.L, G.R)
            X = math.clamp(X, G.L + 6, G.R - 6)
            local Leaf = {
                Gui = Sprite("leaf" .. math.random(1, 6), Box, math.random(3, 6)),
                X = X, Y = OnGround and G.T or G.T - Rand(150, 240) * G.Scale, VX = 0, VY = 20, Rot = Rand(0, 360), Spin = Rand(-120, 120),
                Phase = Rand(0, 6.28), S = Rand(19, 27), Age = 0, Fade = OnGround and 1 or 0,
            }
            table.insert(List, Leaf)
            if OnGround then
                Leaf.Down = true
                table.insert(Settled, Leaf)
            end
        end

        return function(D, G)
            local Sc = G.Scale
            if #List == 0 then
                for _ = 1, 26 do Add(G, true) end
                Stack(G)
            end
            NextLeaf -= D
            if NextLeaf <= 0 and #List < MAX then
                NextLeaf = Rand(0.35, 1.1)
                Add(G)
            end

            -- Everything that can shove a leaf: cursor, mascot, his ball
            local Pushers = {}
            local PV = G.PointerDelta / math.max(D, 1 / 240)
            if PV.Magnitude > 60 then table.insert(Pushers, { X = G.Pointer.X, Y = G.Pointer.Y, RX = 20 * Sc, RY = 20 * Sc, VX = PV.X, VY = PV.Y }) end
            for _, Info in G.Infos do
                local V = if Info.Moving then Vector2.new(Info.Dir * 170, -40) else Info.Velocity
                if Info.Visible and V.Magnitude > 60 then
                    table.insert(Pushers, { X = Info.X, Y = Info.FeetY - Info.RY * 0.6, RX = Info.RX * 0.8, RY = Info.RY * 0.7, VX = V.X, VY = V.Y })
                end
            end
            local Toy = G.Ball
            if Toy and Toy.Vel.Magnitude > 50 then
                table.insert(Pushers, { X = Toy.Pos.X, Y = Toy.Pos.Y, RX = Toy.R + 4, RY = Toy.R + 6, VX = Toy.Vel.X, VY = Toy.Vel.Y })
            end

            local Loose = false
            for I = #List, 1, -1 do
                local Leaf = List[I]
                for _, Push in Pushers do
                    local X, Y = (Leaf.X - Push.X) / (Push.RX + 8), (Leaf.Y - Push.Y) / (Push.RY + 8)
                    if X * X + Y * Y < 1 then
                        if Leaf.Down then
                            Leaf.Down, Loose = false, true
                            table.remove(Settled, table.find(Settled, Leaf))
                            Leaf.Spin = Rand(-420, 420)
                        end
                        Leaf.VX = math.clamp(Push.VX * Rand(0.35, 0.75) + Rand(-40, 40), -620, 620)
                        Leaf.VY = math.clamp(Push.VY * 0.35 - Rand(50, 110) - math.abs(Push.VX) * 0.16, -460, 260)
                    end
                end

                if Leaf.Down then
                    local Y = Edge(math.clamp(Leaf.X, G.L, G.R), G) - (Leaf.Rest or 0) - 3 * Sc
                    Leaf.Y += (Y - Leaf.Y) * (1 - math.exp(-12 * D))
                    if math.abs(Leaf.Y - Y) > 40 then Leaf.Y = Y end
                else
                    -- Light and draggy: quick shoves die off into a slow flutter
                    local Sway = math.sin(G.Now * 2.1 + Leaf.Phase)
                    local Drag = 1 - math.exp(-1.9 * D)
                    Leaf.VX += (Sway * 42 - Leaf.VX) * Drag
                    Leaf.VY += (46 + math.abs(Sway) * 26 - Leaf.VY) * Drag
                    Leaf.X += Leaf.VX * D
                    Leaf.Y += Leaf.VY * D
                    Leaf.Rot += (Leaf.Spin * math.min(1, math.abs(Leaf.VX) / 120) + Sway * 60) * D
                    local Over = Leaf.X > G.L + 3 and Leaf.X < G.R - 3
                    if Over and Leaf.VY > 0 then
                        local Ground = Edge(Leaf.X, G) - PileAt(Leaf.X, G) - 3 * Sc
                        if Leaf.Y >= Ground and Leaf.Y < G.T + 14 * Sc then
                            -- Slide off steep piles so they spread into heaps
                            for _ = 1, 6 do
                                local Here, A, B = PileAt(Leaf.X, G), PileAt(Leaf.X - CELL * 2, G), PileAt(Leaf.X + CELL * 2, G)
                                if Here - math.min(A, B) < 7 * Sc then break end
                                Leaf.X = math.clamp(Leaf.X + (A < B and -CELL * 2 or CELL * 2), G.L + 4, G.R - 4)
                            end
                            Leaf.Down, Loose = true, true
                            table.insert(Settled, Leaf)
                        end
                    end
                    if Leaf.Y > G.T + 30 then Leaf.Age += D end
                end

                Leaf.Fade = math.min(1, Leaf.Fade + D * 1.5)
                local Alpha = Leaf.Fade * math.clamp(4 - Leaf.Age, 0, 1)
                if Alpha <= 0 and Leaf.Age > 1 or Leaf.Y > G.Screen.B + 20 then
                    Leaf.Gui:Destroy()
                    table.remove(List, I)
                else
                    Leaf.Gui.Size = UDim2.fromOffset(math.round(Leaf.S * Sc), math.round(Leaf.S * Sc))
                    Leaf.Gui.Rotation = Leaf.Rot % 360
                    Tint(Leaf.Gui, White, 1 - Alpha)
                    Put(Leaf.Gui, Leaf.X, Leaf.Y, G)
                end
            end

            -- Leaves are stored by window position, so they travel with it
            NextStack -= D
            if Loose or NextStack <= 0 then
                NextStack = 0.4
                Stack(G)
            end
            if G.Moved.X ~= 0 or G.Moved.Y ~= 0 then
                for _, Leaf in Settled do
                    Leaf.X += G.Moved.X
                    Leaf.Y += G.Moved.Y
                end
            end
            for I = #Settled, 1, -1 do
                local Leaf = Settled[I]
                if Leaf.X < G.L or Leaf.X > G.R then
                    Leaf.Down = false
                    table.remove(Settled, I)
                end
            end
        end
    end

    local function Halloween()
        local Box = Instance.new("Folder")
        Box.Parent = Decor
        local Fall = Leaves(Box)
        local Patch = {}
        for I, At in { 0.07, 0.3, 0.38, 0.68, 0.92 } do
            local Lit = I % 2 == 1
            Patch[I] = {
                At = At + Rand(-0.02, 0.02), Size = Rand(38, 54), Seed = Rand(0, 100), Rot = Rand(-5, 5),
                Glow = Lit and Sprite("glow", Box, 2) or nil, Gui = Sprite(Lit and "jack" or "pumpkin", Box, 4),
            }
        end
        return {
            Update = function(D, G)
                Fall(D, G)
                for _, P in Patch do
                    local W = P.Size * G.Scale
                    local X = math.clamp(G.L + (G.R - G.L) * P.At, G.L + W / 2 + 4, G.R - W / 2 - 4)
                    P.Gui.Size = UDim2.fromOffset(math.round(W), math.round(W * 0.87))
                    P.Gui.Rotation = P.Rot
                    Put(P.Gui, X, Edge(X, G) - W * 0.38, G)
                    if P.Glow then
                        local Flicker = 0.55 + math.noise(G.Now * 3.1, P.Seed) * 0.4
                        P.Glow.Size = UDim2.fromOffset(math.round(W * 2.3), math.round(W * 1.9))
                        Tint(P.Glow, Color3.fromRGB(255, 150, 40), 1 - 0.6 * Flicker)
                        Put(P.Glow, X, G.T - W * 0.36, G)
                    end
                end
            end,
            Destroy = function() Box:Destroy() end,
        }
    end

    local function Thanksgiving()
        local Box = Instance.new("Folder")
        Box.Parent = Decor
        local Fall = Leaves(Box)
        local Hat = Sprite("hat", Box, 7)
        Hat.Rotation = 9
        return {
            Update = function(D, G)
                Fall(D, G)
                Hat.Size = UDim2.fromOffset(74 * G.Scale, 66 * G.Scale)
                Put(Hat, G.R - 26 * G.Scale, G.T - 16 * G.Scale, G)
            end,
            Destroy = function() Box:Destroy() end,
        }
    end

    -- ------------------------------------------------------------------
    -- New Year: rockets with trails, several burst shapes and fading embers
    -- ------------------------------------------------------------------
    local function NewYear()
        local Box = Instance.new("Folder")
        Box.Parent = Decor
        local Sparks, Rockets, Next = {}, {}, 0
        for I = 1, 260 do
            local Gui = Sprite("glow", Box, 2)
            Gui.Visible = false
            Sparks[I] = { Gui = Gui, Life = 0 }
        end
        local Cursor = 0
        local function Spark(X, Y, VX, VY, Life, Size, Color, Pull, Drag)
            Cursor = Cursor % #Sparks + 1
            local P = Sparks[Cursor]
            P.X, P.Y, P.VX, P.VY, P.Life, P.Max, P.S, P.Color, P.Pull, P.Drag = X, Y, VX, VY, Life, Life, Size, Color, Pull, Drag
            P.Gui.Visible = true
        end
        local Colors = {
            Color3.fromRGB(255, 92, 84), Color3.fromRGB(255, 205, 92), Color3.fromRGB(96, 190, 255),
            Color3.fromRGB(140, 255, 150), Color3.fromRGB(225, 130, 255), Color3.fromRGB(255, 240, 215),
        }
        local function Explode(X, Y, Sc)
            local A, B, Kind = Colors[math.random(#Colors)], Colors[math.random(#Colors)], math.random(3)
            Spark(X, Y, 0, 0, 0.28, 120, A, 0, 0)
            local Count = Kind == 2 and 34 or 58
            for I = 1, Count do
                local Angle = I / Count * math.pi * 2 + Rand(-0.06, 0.06)
                local Speed = (if Kind == 2 then 190 else 235 * math.sqrt(math.random())) * Sc
                local Willow = Kind == 3
                Spark(X, Y, math.cos(Angle) * Speed, math.sin(Angle) * Speed * (Kind == 2 and 0.55 or 1), Rand(0.9, 1.4) * (Willow and 1.7 or 1),
                    Rand(5, 9), if Willow then Colors[2] elseif I % 3 == 0 then B else A, Willow and 120 or 75, Willow and 2.2 or 1.7)
            end
        end
        return {
            Update = function(D, G)
                Next -= D
                if Next <= 0 then
                    Next = Rand(0.5, 1.9)
                    local X = Rand(G.L, G.R)
                    table.insert(Rockets, { X = X, Y = G.T - 4, VX = Rand(-40, 40), VY = -Rand(330, 480) * G.Scale, Fuse = Rand(0.5, 0.8) })
                end
                for I = #Rockets, 1, -1 do
                    local R = Rockets[I]
                    R.Fuse -= D
                    R.VY += 260 * D
                    R.X += R.VX * D
                    R.Y += R.VY * D
                    Spark(R.X, R.Y, Rand(-14, 14), Rand(20, 60), 0.35, 6, Color3.fromRGB(255, 214, 150), 60, 1)
                    if R.Fuse <= 0 or R.Y < G.Screen.T + 30 then
                        Explode(R.X, R.Y, G.Scale)
                        table.remove(Rockets, I)
                    end
                end
                for _, P in Sparks do
                    if P.Life > 0 then
                        P.Life -= D
                        local Slow = math.exp(-P.Drag * D)
                        P.VX, P.VY = P.VX * Slow, P.VY * Slow + P.Pull * D
                        P.X += P.VX * D
                        P.Y += P.VY * D
                        local Left = math.clamp(P.Life / P.Max, 0, 1)
                        local Twinkle = if Left < 0.45 and P.S < 20 then Rand(0.35, 1) else 1
                        local Size = math.max(1, math.round(P.S * G.Scale * (0.5 + 0.5 * Left)))
                        P.Gui.Size = UDim2.fromOffset(Size, Size)
                        Tint(P.Gui, White:Lerp(P.Color, math.clamp((1 - Left) * 5, 0, 1)), 1 - math.min(1, Left * 2) * Twinkle)
                        Put(P.Gui, P.X, P.Y, G)
                        if P.Life <= 0 then P.Gui.Visible = false end
                    end
                end
            end,
            Destroy = function() Box:Destroy() end,
        }
    end

    local Current, CurrentName
    local LastCheck, LastPointer, LastCorner = 0, nil, nil
    Library:GiveSignal(Main:GetPropertyChangedSignal("Visible"):Connect(function()
        if Main.Visible and Library.SnowmanRestore then Library.SnowmanRestore() end
    end))
    Library:OnUnload(function()
        if Current then Current.Destroy() end
        Current = nil
    end)
    Library:GiveSignal(RunService.RenderStepped:Connect(function(Dt)
        if Library.Unloaded then return end
        local Open = Main.Visible and Library.Toggled ~= false
        Decor.Visible = Open
        local Now = os.clock()
        if Dirty or Now - LastCheck > 5 then
            Dirty, LastCheck = false, Now
            local Want = Resolve()
            local Month, Day = Today()
            local Santa = Want == "Christmas" and Month == 12 and Day == 25
            local Key = tostring(Want) .. (Santa and "-santa" or "")
            if Key ~= CurrentName then
                if Current then Current.Destroy() end
                Current, CurrentName = nil, Key
                Library.SnowmanRestore = nil
                if Want == "Christmas" then Current = Snow(Santa)
                elseif Want == "Halloween" then Current = Halloween()
                elseif Want == "Thanksgiving" then Current = Thanksgiving()
                elseif Want == "New Year" then Current = NewYear() end
            end
        end
        if not Current or not Open then
            LastPointer, LastCorner = nil, nil
            return
        end
        local P, A = Main.AbsolutePosition, Main.AbsoluteSize
        if A.X < 60 then return end
        local Root, RS = ScreenGui.AbsolutePosition, ScreenGui.AbsoluteSize
        local Scale = math.clamp(Library.DPIScale or 1, 0.65, 1.55)
        local Pointer = Vector2.new(Mouse.X, Mouse.Y)
        local Moved = LastCorner and P - LastCorner or Vector2.zero
        local Mascots, Infos = Library.MascotWorld, {}
        for _, Pet in Mascots and Mascots.Pets or {} do
            if Pet.S.Initialized then table.insert(Infos, Pet.Info) end
        end
        local Toy = Mascots and Mascots.Ball
        Current.Update(math.min(Dt, 0.05), {
            L = P.X, T = P.Y, R = P.X + A.X, B = P.Y + A.Y, Root = Root, Scale = Scale,
            Radius = math.min((Library.CornerRadius or 0) * (Library.DPIScale or 1), A.X / 4),
            Infos = Infos, Ball = Toy and Toy.Gui.Visible and Toy or nil, Now = Now, Moved = Moved,
            Pointer = Pointer, PointerDelta = LastPointer and Pointer - LastPointer or Vector2.zero,
            Screen = { L = Root.X, T = Root.Y, R = Root.X + RS.X, B = Root.Y + RS.Y },
        })
        LastPointer, LastCorner = Pointer, P
    end))
end

function Library:CreateWindow(WindowInfo)
    -- The mascot waits for startup and the target groupbox before it appears.
    Library.MascotStartupReady = false
    Library.MascotOverviewHeader = nil
    Library.MascotWindowDragging = false
    Library.MascotApi = nil
    Library.MascotWorld = nil
    WindowInfo = Library:Validate(WindowInfo, Templates.Window)
    Library.Seasonal = {Enabled = WindowInfo.Seasonal ~= false, Keep = false, Pick = "Christmas"}
    local ViewportSize: Vector2 = workspace.CurrentCamera.ViewportSize
    if RunService:IsStudio() and ViewportSize.X <= 5 and ViewportSize.Y <= 5 then
        repeat
            ViewportSize = workspace.CurrentCamera.ViewportSize
            task.wait()
        until ViewportSize.X > 5 and ViewportSize.Y > 5
    end

    local MaxX = ViewportSize.X - 64
    local MaxY = ViewportSize.Y - 64

    Library.OriginalMinSize =
        Vector2.new(math.min(Library.OriginalMinSize.X, MaxX), math.min(Library.OriginalMinSize.Y, MaxY))
    Library.MinSize = Vector2.new(math.min(WindowInfo.MinContainerWidth, MaxX), Library.OriginalMinSize.Y)

    WindowInfo.Size = UDim2.fromOffset(
        math.clamp(WindowInfo.Size.X.Offset, Library.MinSize.X, MaxX),
        math.clamp(WindowInfo.Size.Y.Offset, Library.MinSize.Y, MaxY)
    )
    if typeof(WindowInfo.Font) == "EnumItem" then
        WindowInfo.Font = Font.fromEnum(WindowInfo.Font :: any)
    end
    WindowInfo.CornerRadius = math.min(WindowInfo.CornerRadius, 20)

    local TabButtonsStyle = WindowInfo.TabButtonsStyle

    --// Old Naming \\--
    if WindowInfo.Compact ~= nil then
        WindowInfo.SidebarCompacted = WindowInfo.Compact
    end
    if WindowInfo.SidebarMinWidth ~= nil then
        WindowInfo.MinSidebarWidth = WindowInfo.SidebarMinWidth
    end
    WindowInfo.MinSidebarWidth = math.max(64 + TabButtonsStyle.Padding * 2, WindowInfo.MinSidebarWidth)
    WindowInfo.SidebarCompactWidth = math.max(40 + TabButtonsStyle.Padding * 2, WindowInfo.SidebarCompactWidth)
    WindowInfo.SidebarCollapseThreshold = math.clamp(WindowInfo.SidebarCollapseThreshold, 0.1, 0.9)
    WindowInfo.CompactWidthActivation = math.max(40 + TabButtonsStyle.Padding * 2, WindowInfo.CompactWidthActivation)
    WindowInfo.SnapDistance = math.max(0, WindowInfo.SnapDistance)
    WindowInfo.SnapMargin = math.max(0, WindowInfo.SnapMargin)

    Library.CornerRadius = WindowInfo.CornerRadius
    Library:SetNotifySide(WindowInfo.NotifySide)
    Library.ShowCustomCursor = WindowInfo.ShowCustomCursor
    Library.Scheme.Font = WindowInfo.Font
    Library.ToggleKeybind = WindowInfo.ToggleKeybind
    Library.GlobalSearch = WindowInfo.GlobalSearch

    Library.Animations = WindowInfo.Animations
    Library.TabTransitionInfo = TweenInfo.new(
        math.max(0, WindowInfo.TabTransitionTime or 0.22),
        Enum.EasingStyle.Quad,
        Enum.EasingDirection.Out
    )
    Library.TabSwipeOffset = math.max(1, WindowInfo.TabSwipeOffset or 26)
    Library.TabSwipeFrom = WindowInfo.TabSwipeFrom or "right"

    local IsDefaultSearchbarSize = WindowInfo.SearchbarSize == UDim2.fromScale(1, 1)
    local MainFrame
    local DividerLine
    local TitleHolder
    local WindowTitle
    local WindowIcon
    local RightWrapper
    local SearchBox
    local CurrentTabInfo
    local CurrentTabLabel
    local CurrentTabDescription
    local ResizeButton
    local Tabs
    local Container
    local BackgroundImage
    local HasBackgroundImage = false
    local BottomBackground
    local BottomBackgroundCorner
    local FooterLabel
    local TopBar
    local WindowSnapConfig = {
        Enabled = WindowInfo.Snapping,
        Distance = WindowInfo.SnapDistance,
        Margin = WindowInfo.SnapMargin,
        AvoidCoreGui = WindowInfo.SnapAvoidCoreGui,
    }

    local InitialLeftWidth = math.ceil(WindowInfo.Size.X.Offset * 0.3)
    local IsCompact = WindowInfo.SidebarCompacted
    local LastExpandedWidth = InitialLeftWidth
    local RefreshWindowTitleSize

    do
        local KeybindFrame, KeybindContainer, _, KeybindDivider, KeybindLabelPadding = Library:AddDraggableMenu("Keybinds")
        KeybindFrame.AnchorPoint = Vector2.new(0, 0.5)
        KeybindFrame.Position = UDim2.new(0, 6, 0.5, 0)
        KeybindFrame.Visible = false
        KeybindLabelPadding.PaddingRight = UDim.new(0, 34)

        local HeaderButtons = New("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -8, 0, 17),
            Size = UDim2.fromOffset(0, 22),
            ZIndex = 2,
            Parent = KeybindFrame,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 4),
            Parent = HeaderButtons,
        })

        local SettingsButton = Library:CreateIcon(SettingsIcon, {
            ImageColor3 = "FontColor",
            LayoutOrder = 1,
            Size = UDim2.fromOffset(18, 18),
            Visible = false,
            ZIndex = 2,
            Parent = HeaderButtons,
        }, true)

        local CollapseButton = Library:CreateIcon(ArrowIcon, {
            ImageColor3 = "FontColor",
            LayoutOrder = 2,
            Rotation = 180,
            Size = UDim2.fromOffset(18, 18),
            ZIndex = 2,
            Parent = HeaderButtons,
        }, true)

        local SettingsFrame, SettingsContainer, _, _, SettingsLabelPadding = Library:AddDraggableMenu("Visible Keybinds")
        SettingsFrame.Visible = false
        SettingsLabelPadding.PaddingRight = UDim.new(0, 34)

        local CloseSettingsButton = Library:CreateIcon(CloseIcon, {
            AnchorPoint = Vector2.new(1, 0.5),
            ImageColor3 = "FontColor",
            Position = UDim2.new(1, -8, 0, 17),
            Size = UDim2.fromOffset(18, 18),
            ZIndex = 2,
            Parent = SettingsFrame,
        }, true)

        local KeybindMenu = {
            VisibilityControl = false,
            Collapsed = false,
            SettingsOpen = false,
            Frame = KeybindFrame,
            Container = KeybindContainer,
            SettingsFrame = SettingsFrame,
            SettingsContainer = SettingsContainer,
        }

        function KeybindMenu:RefreshSettings()
            for _, Child in SettingsContainer:GetChildren() do
                if Child:IsA("GuiObject") and not Child:IsA("UIListLayout") and not Child:IsA("UIPadding") then
                    Child:Destroy()
                end
            end

            for Idx, Option in Options do
                if Option.Type ~= "KeyPicker" or Option.NoUI == true then
                    continue
                end

                local Holder = New("TextButton", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 16),
                    Text = "",
                    Parent = SettingsContainer,
                })

                local Visible = Option.MenuVisible ~= false
                New("TextLabel", {
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(22, 0),
                    Size = UDim2.fromScale(0, 1),
                    Text = ("[%s] %s (%s)"):format(
                        Option.DisplayValue or Option.Value or "None",
                        Option.Text or tostring(Idx),
                        Option.Mode or "Toggle"
                    ),
                    TextSize = 14,
                    TextTransparency = Visible and 0 or 0.5,
                    Parent = Holder,
                })

                local Checkbox = New("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    BackgroundColor3 = "MainColor",
                    Position = UDim2.fromScale(0, 0.5),
                    Size = UDim2.fromOffset(14, 14),
                    Parent = Holder,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                        Parent = Checkbox,
                    })
                )
                New("UIStroke", {
                    Color = "OutlineColor",
                    Parent = Checkbox,
                })

                Library:CreateIcon(CheckIcon, {
                    ImageColor3 = "FontColor",
                    ImageTransparency = Visible and 0 or 1,
                    Position = UDim2.fromOffset(2, 2),
                    Size = UDim2.new(1, -4, 1, -4),
                    Parent = Checkbox,
                })

                Holder.MouseButton1Click:Connect(function()
                    local Picker = Options[Idx]
                    if not (Picker and Picker.Type == "KeyPicker" and Picker.SetMenuVisibility) then
                        return
                    end

                    Picker:SetMenuVisibility(Picker.MenuVisible == false)
                end)
            end
        end

        function KeybindMenu:SetCollapsed(Collapsed: boolean)
            Collapsed = Collapsed == true
            KeybindMenu.Collapsed = Collapsed

            KeybindContainer.Visible = not Collapsed
            KeybindDivider.Visible = not Collapsed

            if Collapsed then
                local Width = math.max(160, KeybindFrame.AbsoluteSize.X / Library.DPIScale)
                KeybindFrame.AutomaticSize = Enum.AutomaticSize.None
                KeybindFrame.Size = UDim2.fromOffset(Width, 34)
                CollapseButton.Rotation = 0
            else
                KeybindFrame.AutomaticSize = Enum.AutomaticSize.XY
                KeybindFrame.Size = UDim2.fromOffset(0, 0)
                CollapseButton.Rotation = 180
            end
        end

        function KeybindMenu:ToggleCollapsed()
            KeybindMenu:SetCollapsed(not KeybindMenu.Collapsed)
        end

        function KeybindMenu:SetSettingsOpen(Open: boolean)
            Open = Open == true
            if Open and not KeybindMenu.VisibilityControl then
                return
            end

            KeybindMenu.SettingsOpen = Open
            SettingsFrame.Visible = Open

            if Open then
                KeybindMenu:RefreshSettings()

                local Bounds = Floats.AbsoluteSize
                local Pos = KeybindFrame.AbsolutePosition - Floats.AbsolutePosition
                local Size = KeybindFrame.AbsoluteSize
                local SettingsSize = SettingsFrame.AbsoluteSize

                local X = Pos.X + Size.X + 8
                if X + SettingsSize.X > Bounds.X then
                    X = Pos.X - SettingsSize.X - 8
                end

                SettingsFrame.Position = UDim2.fromOffset(
                    math.clamp(X, 0, math.max(0, Bounds.X - SettingsSize.X)),
                    math.clamp(Pos.Y, 0, math.max(0, Bounds.Y - SettingsSize.Y))
                )
            end
        end

        function KeybindMenu:ToggleSettings()
            KeybindMenu:SetSettingsOpen(not KeybindMenu.SettingsOpen)
        end

        function KeybindMenu:SetVisibilityControl(Enabled: boolean)
            Enabled = Enabled == true
            KeybindMenu.VisibilityControl = Enabled
            SettingsButton.Visible = Enabled
            KeybindLabelPadding.PaddingRight = UDim.new(0, Enabled and 56 or 34)

            if not Enabled then
                KeybindMenu:SetSettingsOpen(false)
            end
        end

        function KeybindMenu:Destroy()
            local DraggableIndex = table.find(Library.DraggableElements, SettingsFrame)
            if DraggableIndex then
                table.remove(Library.DraggableElements, DraggableIndex)
            end

            SettingsFrame:Destroy()
            KeybindMenu.SettingsFrame = nil
            KeybindMenu.SettingsContainer = nil
            KeybindMenu.SettingsOpen = false
            Library.KeybindMenu = nil
        end

        SettingsButton.MouseButton1Click:Connect(function()
            KeybindMenu:ToggleSettings()
        end)
        CollapseButton.MouseButton1Click:Connect(function()
            KeybindMenu:ToggleCollapsed()
        end)
        CloseSettingsButton.MouseButton1Click:Connect(function()
            KeybindMenu:SetSettingsOpen(false)
        end)

        Library.KeybindFrame = KeybindFrame
        Library.KeybindContainer = KeybindContainer
        Library.KeybindMenu = KeybindMenu

        MainFrame = New("TextButton", {
            BackgroundColor3 = function()
                return Library:GetBetterColor(Library.Scheme.BackgroundColor, -1)
            end,
            Name = "Main",
            Text = "",
            Position = WindowInfo.Position,
            Size = WindowInfo.Size,
            Visible = false,
            Parent = ScreenGui,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = MainFrame,
            })
        )
        table.insert(
            Library.Scales,
            New("UIScale", {
                Parent = MainFrame,
            })
        )
        Library:AddOutline(MainFrame)
        Library:MakeLine(MainFrame, {
            Position = UDim2.fromOffset(0, 48),
            Size = UDim2.new(1, 0, 0, 1),
        })

        DividerLine = New("Frame", {
            BackgroundColor3 = "OutlineColor",
            Position = UDim2.fromOffset(InitialLeftWidth, 0),
            Size = UDim2.new(0, 1, 1, -21),
            Parent = MainFrame,
            ZIndex = 2
        })

        local BackgroundIcon = Library:GetCustomIcon(WindowInfo.BackgroundImage)
        HasBackgroundImage = BackgroundIcon ~= nil
        BackgroundImage = New("ImageLabel", {
            Active = false,
            Position = UDim2.fromScale(0, 0),
            Size = UDim2.fromScale(1, 1),
            ScaleType = Enum.ScaleType.Stretch,
            ZIndex = Overlay.ZIndex + 1,
            BackgroundTransparency = 1,
            ImageTransparency = 0.75,
            Visible = false,
            Parent = ScreenGui,
        })
        FillInstance(ImageContent(BackgroundIcon), BackgroundImage)

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = BackgroundImage,
            })
        )

        Library:GiveSignal(RunService.RenderStepped:Connect(function()
            if not (BackgroundImage and MainFrame) then
                return
            end

            local ShouldShow = HasBackgroundImage and MainFrame.Visible
            BackgroundImage.Visible = ShouldShow

            if not ShouldShow then
                return
            end

            BackgroundImage.Position = UDim2.fromOffset(
                MainFrame.AbsolutePosition.X,
                MainFrame.AbsolutePosition.Y
            )
            BackgroundImage.Size = UDim2.fromOffset(
                MainFrame.AbsoluteSize.X,
                MainFrame.AbsoluteSize.Y
            )
        end))

        if WindowInfo.Center then
            MainFrame.Position = UDim2.new(0.5, -MainFrame.Size.X.Offset / 2, 0.5, -MainFrame.Size.Y.Offset / 2)
        end

        --// Top Bar \\-
        TopBar = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 48),
            Parent = MainFrame,
        })
        Library:MakeDraggable(MainFrame, TopBar, false, true, WindowSnapConfig)

        --// Title \\--
        TitleHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(0, InitialLeftWidth, 1, 0),
            Parent = TopBar,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 6),
            Parent = TitleHolder,
        })

        if WindowInfo.Icon then
            WindowIcon = Library:CreateIcon(Library:GetCustomIcon(WindowInfo.Icon), {
                Size = WindowInfo.IconSize,
                Parent = TitleHolder,
            })
        else
            WindowIcon = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = WindowInfo.IconSize,
                Text = WindowInfo.Title:sub(1, 1),
                TextScaled = true,
                Visible = false,
                Parent = TitleHolder,
            })
        end

        WindowTitle = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(0, 0),
            Text = WindowInfo.Title,
            TextSize = 20,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            Parent = TitleHolder,
        })

        RefreshWindowTitleSize = function()
            local IconWidth = 0
            if WindowIcon and WindowIcon.Visible then
                IconWidth = WindowIcon.Size.X.Offset + 6
            end

            local MaxWidth = math.max(0, (TitleHolder.AbsoluteSize.X / Library.DPIScale) - IconWidth - 12)
            local NaturalWidth = Library:GetTextBounds(WindowTitle.Text, Library.Scheme.Font, WindowTitle.TextSize)
            WindowTitle.Size = UDim2.new(0, math.min(NaturalWidth, MaxWidth), 1, 0)
        end
        RefreshWindowTitleSize()

        --// Top Right Bar \\--
        RightWrapper = New("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -49, 0.5, 0),
            Size = UDim2.new(1, -InitialLeftWidth - 57 - 1, 1, -16),
            Parent = TopBar,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 8),
            Parent = RightWrapper,
        })

        CurrentTabInfo = New("Frame", {
            Size = UDim2.fromScale(WindowInfo.DisableSearch and 1 or 0.5, 1),
            Visible = false,
            BackgroundTransparency = 1,
            Parent = RightWrapper,
        })

        New("UIFlexItem", {
            FlexMode = Enum.UIFlexMode.Grow,
            Parent = CurrentTabInfo,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Parent = CurrentTabInfo,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 8),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 8),
            Parent = CurrentTabInfo,
        })

        CurrentTabLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = "",
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = CurrentTabInfo,
        })

        CurrentTabDescription = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = "",
            TextWrapped = true,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTransparency = 0.5,
            Parent = CurrentTabInfo,
        })

        SearchBox = New("TextBox", {
            BackgroundColor3 = "MainColor",
            PlaceholderText = "Search",
            Size = WindowInfo.SearchbarSize,
            TextScaled = true,
            Visible = not (WindowInfo.DisableSearch or false),
            Parent = RightWrapper,
        })
        New("UIFlexItem", {
            FlexMode = Enum.UIFlexMode.Shrink,
            Parent = SearchBox,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = SearchBox,
            })
        )
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 8),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 8),
            Parent = SearchBox,
        })
        local SearchBoxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = SearchBox,
        })

        Library:GiveSignal(SearchBox.Focused:Connect(function()
            Library.Registry[SearchBoxStroke].Color = "AccentColor"
            TweenService:Create(SearchBoxStroke, Library.TweenInfo, {
                Color = Library.Scheme.AccentColor,
            }):Play()
        end))

        Library:GiveSignal(SearchBox.FocusLost:Connect(function()
            Library.Registry[SearchBoxStroke].Color = "OutlineColor"
            TweenService:Create(SearchBoxStroke, Library.TweenInfo, {
                Color = Library.Scheme.OutlineColor,
            }):Play()
        end))

        local SearchIcon = Library:GetIcon("search")
        if SearchIcon then
            Library:CreateIcon(SearchIcon, {
                ImageColor3 = "FontColor",
                ImageTransparency = 0.5,
                Size = UDim2.fromScale(1, 1),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Parent = SearchBox,
            })
        end

        if MoveIcon then
            Library:CreateIcon(MoveIcon, {
                AnchorPoint = Vector2.new(1, 0.5),
                ImageColor3 = "OutlineColor",
                Position = UDim2.new(1, -10, 0.5, 0),
                Size = UDim2.fromOffset(28, 28),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Parent = TopBar,
            })
        end

        --// Bottom Bar \\--
        local BottomClip = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 20),
            ZIndex = 3,
            Parent = MainFrame,
        })

        BottomBackground = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = function()
                return Library:GetBetterColor(Library.Scheme.BackgroundColor, 4)
            end,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, math.max(20, WindowInfo.CornerRadius * 2)),
            ZIndex = 3,
            Parent = BottomClip,
        })
        Library:MakeLine(MainFrame, {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 0, 1, -20),
            Size = UDim2.new(1, 0, 0, 1),
            ZIndex = 3,
        })

        local BottomBar = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 20),
            ZIndex = 4,
            Parent = MainFrame,
        })
        BottomBackgroundCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, 0),
            TopRightRadius = UDim.new(0, 0),
            BottomLeftRadius = UDim.new(0, WindowInfo.CornerRadius),
            BottomRightRadius = UDim.new(0, WindowInfo.CornerRadius),
            Parent = BottomBackground,
        })

        --// Footer \\-
        FooterLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = WindowInfo.Footer,
            TextSize = 14,
            TextTransparency = 0.5,
            Parent = BottomBar,
        })

        --// Resize Button \\--
        if WindowInfo.Resizable then
            ResizeButton = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0),
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -WindowInfo.CornerRadius / 4, 0, 0),
                Size = UDim2.fromScale(1, 1),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Text = "",
                Parent = BottomBar,
            })

            Library:MakeResizable(MainFrame, ResizeButton, function()
                for _, Tab in Library.Tabs do
                    Tab:Resize(true)
                end
            end)
        end

        Library:CreateIcon(ResizeIcon, {
            ImageColor3 = "FontColor",
            ImageTransparency = 0.5,
            Position = UDim2.fromOffset(2, 2),
            Size = UDim2.new(1, -4, 1, -4),
            Parent = ResizeButton,
        })

        --// Tabs \\--
        Tabs = New("ScrollingFrame", {
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = "BackgroundColor",
            CanvasSize = UDim2.fromScale(0, 0),
            Position = UDim2.fromOffset(0, 49),
            ScrollBarImageTransparency = 1,
            ScrollBarThickness = 0,
            Size = UDim2.new(0, InitialLeftWidth, 1, -70),
            Parent = MainFrame,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, TabButtonsStyle.Gap),
            Parent = Tabs,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, TabButtonsStyle.Padding),
            PaddingLeft = UDim.new(0, TabButtonsStyle.Padding),
            PaddingRight = UDim.new(0, TabButtonsStyle.Padding),
            PaddingTop = UDim.new(0, TabButtonsStyle.Padding),
            Parent = Tabs,
        })

        --// Container \\--
        Container = New("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            BackgroundColor3 = function()
                return Library:GetBetterColor(Library.Scheme.BackgroundColor, 1)
            end,
            ClipsDescendants = true,
            Name = "Container",
            Position = UDim2.new(1, 0, 0, 49),
            Size = UDim2.new(1, -InitialLeftWidth - 1, 1, -70),
            Parent = MainFrame,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 0),
            PaddingLeft = UDim.new(0, 6),
            PaddingRight = UDim.new(0, 6),
            PaddingTop = UDim.new(0, 0),
            Parent = Container,
        })

        Library.WindowContainer = Container
    end

    --// Window Table \\--
    local Window = {}
    local Fading = false

    local function SetUICorner(UICorner, Corner, HalfValue)
        local Current = UICorner[Corner]
        if Current.Offset == 0 and Current.Scale == 0 then
            return
        end

        UICorner[Corner] = HalfValue
    end

    function Window:ChangeTitle(title)
        assert(typeof(title) == "string", "Expected string for title got: " .. typeof(title))

        WindowTitle.Text = title
        WindowInfo.Title = title
        RefreshWindowTitleSize()
    end

    function Window:RefreshTitleSize()
        RefreshWindowTitleSize()
    end

    function Window:SetBackgroundImage(Image: string)
        local ValidIcon = false

        if typeof(Image) == "string" then
            local BackgroundIcon = Library:GetCustomIcon(Image)

            if BackgroundIcon then
                ValidIcon = true

                FillInstance(ImageContent(BackgroundIcon), BackgroundImage)
            elseif Image:match("http://") or Image:match("https://") then
                local RawFileName = Image:match("(.+)%..+$")
                local _, Domain = Image:match("^(https?://)([^/]+)");

                if RawFileName and Domain then
                    local Extention = string.sub(Image, #RawFileName + 1, #Image)
                    local FileNamePos = RawFileName:gsub("\\", "/"):find("/[^/]*$")
                    local FileName = FileNamePos and Image:sub(FileNamePos + 1) or nil

                    if FileName then
                        ValidIcon = true

                        local AssetName = Domain .. FileName
                        if #AssetName > 255 then
                            local NewLength = 255 - #Domain - #Extention
                            if NewLength < 0 then
                                AssetName = Domain .. Extention
                            else
                                AssetName = Domain .. string.sub(FileName:sub(1, #FileName - #Extention), 1, NewLength) .. Extention
                            end
                        end

                        if CustomImageManagerAssets[FileName] == nil then
                            CustomImageManager.AddAsset(FileName, 0, Image)
                        else
                            CustomImageManager.DownloadAsset(FileName, true)
                        end

                        FillInstance(ImageContent({ Url = CustomImageManager.GetAsset(FileName) }), BackgroundImage)
                    end
                end
            end
        end

        if not ValidIcon then
            FillInstance(ImageContent(nil), BackgroundImage)
        end

        HasBackgroundImage = ValidIcon
        WindowInfo.BackgroundImage = Image
    end

    function Window:SetFooter(Footer: string)
        assert(typeof(Footer) == "string", "Expected string for footer got: " .. typeof(Footer))

        FooterLabel.Text = Footer
        WindowInfo.Footer = Footer
    end

    function Window:SetAlwaysOnTop(Enabled: boolean)
        WindowInfo.AlwaysOnTop = Enabled == true
        SetAlwaysOnTop(Library.ScreenGui, WindowInfo.AlwaysOnTop)
    end

    function Window:SetSnapping(Enabled: boolean, Distance: number?, Margin: number?, AvoidCoreGui: boolean?)
        WindowInfo.Snapping = Enabled == true
        WindowSnapConfig.Enabled = WindowInfo.Snapping

        if Distance then
            WindowInfo.SnapDistance = math.max(0, Distance)
            WindowSnapConfig.Distance = WindowInfo.SnapDistance
        end

        if Margin then
            WindowInfo.SnapMargin = math.max(0, Margin)
            WindowSnapConfig.Margin = WindowInfo.SnapMargin
        end

        if AvoidCoreGui ~= nil then
            WindowInfo.SnapAvoidCoreGui = AvoidCoreGui == true
            WindowSnapConfig.AvoidCoreGui = WindowInfo.SnapAvoidCoreGui
        end
    end

    function Window:SetCornerRadius(Radius: number)
        assert(typeof(Radius) == "number", "Expected number for Radius got: " .. typeof(Radius))
        Radius = math.min(Radius, 20)

        local RadiusHalf = UDim.new(0, Radius / 2)
        local RadiusUDim = UDim.new(0, Radius)
        local HalfCurrent = Library.CornerRadius / 2

        for _, UICorner in Library.Corners do
            if math.abs(UICorner.CornerRadius.Offset - HalfCurrent) < 0.001 then
                UICorner.CornerRadius = RadiusHalf
            else
                UICorner.CornerRadius = RadiusUDim
            end
        end

        for _, UICorner in Library.SpecificCorners do
            SetUICorner(UICorner, "TopRightRadius", RadiusHalf)
            SetUICorner(UICorner, "TopLeftRadius", RadiusHalf)
            SetUICorner(UICorner, "BottomRightRadius", RadiusHalf)
            SetUICorner(UICorner, "BottomLeftRadius", RadiusHalf)
        end

        Library.CornerRadius = Radius
        WindowInfo.CornerRadius = Radius

        if ResizeButton then
            ResizeButton.Position = UDim2.new(1, -Radius / 4, 0, 0)
        end
        if BottomBackgroundCorner then
            BottomBackground.Size = UDim2.new(1, 0, 0, math.max(20, Radius * 2))
            BottomBackgroundCorner.BottomLeftRadius = RadiusUDim
            BottomBackgroundCorner.BottomRightRadius = RadiusUDim
        end

        for _, Menu in Library.ContextMenus do
            if Menu.Destroyed then
                continue
            end

            if typeof(Menu.ActiveCallback) ~= "function" then
                continue
            end

            if not Menu.Active then
                local HolderActive = false
                for _, Other in Library.ContextMenus do
                    if Other == Menu then
                        continue
                    end

                    if Other.Active and Other.Holder == Menu.Holder then
                        HolderActive = true
                        break
                    end
                end

                if HolderActive then
                    continue
                end

                Menu.ActiveCallback(false)
                continue
            end

            Menu.ActiveCallback(true)
        end

        for _, Option in Options do
            if Option.Type == "Dropdown" and Option.RefreshPool then
                Option:RefreshPool()
            end
        end

        for _, Tab in Library.Tabs do
            if Tab.IsKeyTab then
                continue
            end

            for _, Tabbox in Tab.Tabboxes do
                Tabbox:UpdateCorners()
            end
        end
    end

    function Window:SetAnimations(Animations: { [string]: boolean }?, TabTransitionTime: number?, TabSwipeOffset: number?, TabSwipeFrom: ("left" | "right" | "top" | "bottom" | string)?)
        if typeof(Animations) == "table" then
            WindowInfo.Animations = Animations
            Library.Animations = Animations
        end

        if typeof(TabTransitionTime) == "number" then
            local TweenInfo = TweenInfo.new(
                math.max(0, TabTransitionTime or 0.22),
                Enum.EasingStyle.Quad,
                Enum.EasingDirection.Out
            )

            WindowInfo.TabTransitionInfo = TweenInfo
            Library.TabTransitionInfo = TweenInfo
        end

        if typeof(TabSwipeOffset) == "number" then
            TabSwipeOffset = math.max(1, TabSwipeOffset)

            WindowInfo.TabSwipeOffset = TabSwipeOffset
            Library.TabSwipeOffset = TabSwipeOffset
        end

        if typeof(TabSwipeFrom) == "string" then
            TabSwipeFrom = string.lower(TabSwipeFrom)

            WindowInfo.TabSwipeFrom = TabSwipeFrom
            Library.TabSwipeFrom = TabSwipeFrom
        end
    end

    local function ApplyCompact()
        IsCompact = Window:GetSidebarWidth() == WindowInfo.SidebarCompactWidth
        if WindowInfo.DisableCompactingSnap then
            IsCompact = Window:GetSidebarWidth() <= WindowInfo.CompactWidthActivation
        end

        WindowTitle.Visible = not IsCompact
        if not WindowInfo.Icon then
            WindowIcon.Visible = IsCompact
        end

        for _, Button in Library.TabButtons do
            if not Button.Icon then
                continue
            end

            Button.Label.Visible = not IsCompact
            Button.Padding.PaddingBottom = UDim.new(0, IsCompact and 6 or 11)
            Button.Padding.PaddingLeft = UDim.new(0, IsCompact and 6 or 12)
            Button.Padding.PaddingRight = UDim.new(0, IsCompact and 6 or 12)
            Button.Padding.PaddingTop = UDim.new(0, IsCompact and 6 or 11)
            Button.Icon.SizeConstraint = IsCompact and Enum.SizeConstraint.RelativeXY or Enum.SizeConstraint.RelativeYY
        end
    end

    function Window:IsSidebarCompacted()
        return IsCompact
    end

    function Window:SetCompact(State)
        Window:SetSidebarWidth(State and WindowInfo.SidebarCompactWidth or LastExpandedWidth)
    end

    function Window:GetSidebarWidth()
        return Tabs.Size.X.Offset
    end

    function Window:SetSidebarWidth(Width)
        Width = math.clamp(Width, 48, MainFrame.Size.X.Offset - WindowInfo.MinContainerWidth - 1)

        DividerLine.Position = UDim2.fromOffset(Width, 0)

        TitleHolder.Size = UDim2.new(0, Width, 1, 0)
        RightWrapper.Size = UDim2.new(1, -Width - 57 - 1, 1, -16)
        Tabs.Size = UDim2.new(0, Width, 1, -70)
        Container.Size = UDim2.new(1, -Width - 1, 1, -70)

        if WindowInfo.EnableCompacting then
            ApplyCompact()
        end

        RefreshWindowTitleSize()
        if not IsCompact then
            LastExpandedWidth = Width
        end
    end

    function Window:ShowTabInfo(Name, Description)
        CurrentTabLabel.Text = Name
        CurrentTabDescription.Text = Description or ""
        CurrentTabDescription.Visible = typeof(Description) == "string" and Description ~= ""

        if IsDefaultSearchbarSize then
            SearchBox.Size = UDim2.fromScale(0.5, 1)
        end
        CurrentTabInfo.Visible = true
    end

    function Window:HideTabInfo()
        CurrentTabInfo.Visible = false
        if IsDefaultSearchbarSize then
            SearchBox.Size = UDim2.fromScale(1, 1)
        end
    end

    local function CreateTab(ParentTab, ...)
        local Name = nil
        local Icon = nil
        local Description = nil
        local Tooltip = nil
        local Order = nil
        local HasSubTabs = false

        if select("#", ...) == 1 and typeof(...) == "table" then
            local Info = select(1, ...)
            Name = Info.Name or "Tab"
            Icon = Info.Icon
            Description = Info.Description
            Tooltip = Info.Tooltip
            Order = Info.Order
            HasSubTabs = Info.SubTabs == true and ParentTab == nil
        else
            Name = select(1, ...)
            Icon = select(2, ...)
            Description = select(3, ...)
            Order = select(4, ...)
        end

        if not tonumber(Order) then
            Order = if ParentTab then ParentTab.SubTabCount + 1 else #Tabs:GetChildren()
        end

        local TabKey = if ParentTab then ParentTab.Name .. "/" .. Name else Name

        local TabButton: TextButton
        local TabIndicator
        local TabStroke
        local TabLabel
        local TabIcon

        local TabContainer
        local TabLeft
        local TabRight

        local SubTabBar
        local SubTabHolder

        Icon = Library:GetCustomIcon(Icon)
        if ParentTab then
            TabButton = New("TextButton", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundColor3 = "MainColor",
                LayoutOrder = Order,
                Size = UDim2.fromScale(0, 1),
                Text = "",
                Parent = ParentTab.SubTabBar,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = TabButton,
                })
            )

            TabStroke = New("UIStroke", {
                Color = "OutlineColor",
                Parent = TabButton,
            })
            Library:AddToRegistry(TabStroke, {
                Color = function()
                    return if ParentTab.ActiveSubTab and ParentTab.ActiveSubTab.Button == TabButton then Library.Scheme.AccentColor else Library.Scheme.OutlineColor
                end,
            })

            New("UIPadding", {
                PaddingLeft = UDim.new(0, 8),
                PaddingRight = UDim.new(0, 8),
                Parent = TabButton,
            })
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                Padding = UDim.new(0, 6),
                SortOrder = Enum.SortOrder.LayoutOrder,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Parent = TabButton,
            })

            if Icon then
                TabIcon = Library:CreateIcon(Icon, {
                    ImageColor3 = Icon.Custom and "WhiteColor" or "AccentColor",
                    ImageTransparency = 0.5,
                    LayoutOrder = 1,
                    Size = UDim2.fromOffset(16, 16),
                    Parent = TabButton,
                })
            end

            TabLabel = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                LayoutOrder = 2,
                Size = UDim2.fromOffset(0, 16),
                Text = Name,
                TextSize = 14,
                TextTransparency = 0.5,
                Parent = TabButton,
            })
        else
            TabButton = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 40),
                Text = "",
                LayoutOrder = Order,
                Parent = Tabs,
            })
            New("UICorner", {
                CornerRadius = UDim.new(0, TabButtonsStyle.CornerRadius),
                Parent = TabButton,
            })

            if TabButtonsStyle.Indicator then
                TabIndicator = New("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    BackgroundColor3 = "AccentColor",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, -2, 0.5, 0),
                    Size = UDim2.fromOffset(TabButtonsStyle.IndicatorWidth, TabButtonsStyle.IndicatorHeight),
                    Parent = TabButton,
                })

                New("UICorner", {
                    CornerRadius = UDim.new(1, 0),
                    Parent = TabIndicator,
                })
            end

            local ButtonHolder = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Parent = TabButton,
            })
            local ButtonPadding = New("UIPadding", {
                PaddingBottom = UDim.new(0, IsCompact and 6 or 11),
                PaddingLeft = UDim.new(0, IsCompact and 6 or 12),
                PaddingRight = UDim.new(0, IsCompact and 6 or 12),
                PaddingTop = UDim.new(0, IsCompact and 6 or 11),
                Parent = ButtonHolder,
            })
            TabLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(30, 0),
                Size = UDim2.new(1, -30, 1, 0),
                Text = Name,
                TextSize = 16,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Left,
                Visible = not IsCompact,
                Parent = ButtonHolder,
            })

            if Icon then
                TabIcon = Library:CreateIcon(Icon, {
                    ImageColor3 = Icon.Custom and "WhiteColor" or "AccentColor",
                    ImageTransparency = 0.5,
                    Size = UDim2.fromScale(1, 1),
                    SizeConstraint = IsCompact and Enum.SizeConstraint.RelativeXY or Enum.SizeConstraint.RelativeYY,
                    Parent = ButtonHolder,
                })
            end

            table.insert(Library.TabButtons, {
                Label = TabLabel,
                Padding = ButtonPadding,
                Icon = TabIcon,
            })
        end

        --// Tab Container \\--
        TabContainer = New("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0, 0),
            Size = UDim2.fromScale(1, 1),
            Visible = false,
            Parent = if ParentTab then ParentTab.SubTabHolder else Container,
        })

        if HasSubTabs then
            SubTabBar = New("ScrollingFrame", {
                AutomaticCanvasSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                Position = UDim2.fromOffset(2, 5),
                ScrollBarThickness = 0,
                ScrollingDirection = Enum.ScrollingDirection.X,
                Size = UDim2.new(1, -4, 0, 30),
                Parent = TabContainer,
            })
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                Padding = UDim.new(0, 8),
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = SubTabBar,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 3),
                PaddingLeft = UDim.new(0, 1),
                PaddingRight = UDim.new(0, 1),
                PaddingTop = UDim.new(0, 3),
                Parent = SubTabBar,
            })

            Library:MakeLine(TabContainer, {
                Position = UDim2.fromOffset(-6, 40),
                Size = UDim2.new(1, 12, 0, 1),
            })

            SubTabHolder = New("Frame", {
                BackgroundTransparency = 1,
                ClipsDescendants = true,
                Position = UDim2.fromOffset(0, 41),
                Size = UDim2.new(1, 0, 1, -41),
                Parent = TabContainer,
            })
        else
            TabLeft = New("ScrollingFrame", {
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                ScrollBarImageTransparency = 1,
                ScrollBarThickness = 0,
                Size = UDim2.new(0.5, -3, 1, 0),
                Parent = TabContainer,
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 2),
                Parent = TabLeft,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 2),
                PaddingLeft = UDim.new(0, 2),
                PaddingRight = UDim.new(0, 2),
                PaddingTop = UDim.new(0, 2),
                Parent = TabLeft,
            })
            do
                New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = -1,
                    Parent = TabLeft,
                })
                New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = 1,
                    Parent = TabLeft,
                })
            end

            TabRight = New("ScrollingFrame", {
                AnchorPoint = Vector2.new(1, 0),
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                Position = UDim2.fromScale(1, 0),
                ScrollBarImageTransparency = 1,
                ScrollBarThickness = 0,
                Size = UDim2.new(0.5, -3, 1, 0),
                Parent = TabContainer,
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 2),
                Parent = TabRight,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 2),
                PaddingLeft = UDim.new(0, 2),
                PaddingRight = UDim.new(0, 2),
                PaddingTop = UDim.new(0, 2),
                Parent = TabRight,
            })
            do
                New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = -1,
                    Parent = TabRight,
                })
                New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = 1,
                    Parent = TabRight,
                })
            end
        end

        --// Tab Table \\--
        local Tab = {
            Name = Name,
            Description = Description,

            Tooltip = Tooltip,
            TooltipTable = nil,

            Connections = {},
            Destroyed = false,

            Window = Window,
            ParentTab = ParentTab,
            IsSubTab = ParentTab ~= nil,

            Button = TabButton,
            Container = TabContainer,
            Sides = {
                TabLeft,
                TabRight,
            },
            WarningBox = {
                IsNormal = false,
                LockSize = false,
                Visible = false,
                Title = "WARNING",
                Text = "",
            },

            Groupboxes = {},
            Tabboxes = {},
            DependencyGroupboxes = {},

            --// Sub Tabs \\--
            HasSubTabs = HasSubTabs,
            SubTabBar = SubTabBar,
            SubTabHolder = SubTabHolder,

            SubTabs = {},
            SubTabCount = 0,
            ActiveSubTab = nil,
            PreviousSubTab = nil,
        }

        --// Warning Box \\--
        local WarningBoxHolder = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(0, 7),
            Size = UDim2.fromScale(1, 0),
            Visible = false,
            Parent = TabContainer,
        })

        local WarningBox
        local WarningBoxOutline
        local WarningBoxShadowOutline
        local WarningBoxScrollingFrame
        local WarningTitle
        local WarningStroke
        local WarningText
        do
            WarningBox = New("Frame", {
                BackgroundColor3 = Color3.fromRGB(127, 0, 0),
                Position = UDim2.fromOffset(2, 0),
                Size = UDim2.new(1, -5, 0, 0),
                Parent = WarningBoxHolder,
            })
            Library:AddToRegistry(WarningBox, {
                BackgroundColor3 = function()
                    return Tab.WarningBox.IsNormal == true and Library.Scheme.BackgroundColor or Color3.fromRGB(127, 0, 0)
                end
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                    Parent = WarningBox,
                })
            )
            WarningBoxOutline, WarningBoxShadowOutline = Library:AddOutline(WarningBox)
            Library:AddToRegistry(WarningBoxOutline, {
                Color = function()
                    return Tab.WarningBox.IsNormal == true and Library.Scheme.OutlineColor or Color3.fromRGB(255, 50, 50)
                end
            })
            Library:AddToRegistry(WarningBoxShadowOutline, {
                Color = function()
                    return Tab.WarningBox.IsNormal == true and Library.Scheme.DarkColor or Color3.fromRGB(85, 0, 0)
                end
            })

            WarningBoxScrollingFrame = New("ScrollingFrame", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Size = UDim2.fromScale(1, 1),
                CanvasSize = UDim2.new(0, 0, 0, 0),
                ScrollBarThickness = 3,
                ScrollingDirection = Enum.ScrollingDirection.Y,
                Parent = WarningBox,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 4),
                PaddingLeft = UDim.new(0, 6),
                PaddingRight = UDim.new(0, 6),
                PaddingTop = UDim.new(0, 4),
                Parent = WarningBoxScrollingFrame,
            })

            WarningTitle = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -4, 0, 14),
                Text = "",
                TextColor3 = Color3.fromRGB(255, 50, 50),
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = WarningBoxScrollingFrame,
            })
            Library:AddToRegistry(WarningTitle, {
                TextColor3 = function()
                    return Tab.WarningBox.IsNormal == true and Library.Scheme.FontColor or Color3.fromRGB(255, 50, 50)
                end
            })

            WarningStroke = New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                Color = Color3.fromRGB(169, 0, 0),
                LineJoinMode = Enum.LineJoinMode.Miter,
                Parent = WarningTitle,
            })
            Library:AddToRegistry(WarningStroke, {
                Color = function()
                    return Tab.WarningBox.IsNormal == true and Library.Scheme.OutlineColor or Color3.fromRGB(169, 0, 0)
                end
            })

            WarningText = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(0, 16),
                Size = UDim2.new(1, -4, 0, 0),
                Text = "",
                TextSize = 14,
                TextWrapped = true,
                Parent = WarningBoxScrollingFrame,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
            })

            New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                Color = GetTextStrokeColor,
                LineJoinMode = Enum.LineJoinMode.Miter,
                Parent = WarningText,
            })
        end

        --// Tab Handlers \\--
        function Tab:UpdateWarningBox(Info)
            if HasSubTabs then
                error(string.format("Tab '%s' uses SubTabs, update the warning box of a subtab instead", Name))
            end

            if typeof(Info.IsNormal) == "boolean" then
                Tab.WarningBox.IsNormal = Info.IsNormal
            end
            if typeof(Info.LockSize) == "boolean" then
                Tab.WarningBox.LockSize = Info.LockSize
            end
            if typeof(Info.Visible) == "boolean" then
                Tab.WarningBox.Visible = Info.Visible
            end
            if typeof(Info.Title) == "string" then
                Tab.WarningBox.Title = Info.Title
            end
            if typeof(Info.Text) == "string" then
                Tab.WarningBox.Text = Info.Text
            end

            WarningBoxHolder.Visible = Tab.WarningBox.Visible
            WarningTitle.Text = Tab.WarningBox.Title
            WarningText.Text = Tab.WarningBox.Text
            Tab:Resize(true)

            WarningBox.BackgroundColor3 = Library.Registry[WarningBox].BackgroundColor3()
            WarningBoxShadowOutline.Color = Library.Registry[WarningBoxShadowOutline].Color()
            WarningBoxOutline.Color = Library.Registry[WarningBoxOutline].Color()
            WarningTitle.TextColor3 = Library.Registry[WarningTitle].TextColor3()
            WarningStroke.Color = Library.Registry[WarningStroke].Color()
        end

        function Tab:RefreshSides()
            if HasSubTabs then
                if Tab.ActiveSubTab then
                    Tab.ActiveSubTab:RefreshSides()
                end

                return
            end

            local Offset = WarningBoxHolder.Visible and WarningBox.Size.Y.Offset + 8 or 0
            local Width = TabContainer.AbsoluteSize.X / Library.DPIScale
            local LeftWidth = math.floor(Width / 2 - 3)

            TabLeft.Position = UDim2.fromOffset(0, Offset)
            TabLeft.Size = UDim2.new(0, LeftWidth, 1, -Offset)

            TabRight.Position = UDim2.new(1, 0, 0, Offset)
            TabRight.Size = UDim2.new(0, Width - LeftWidth - 6, 1, -Offset)
        end
        table.insert(Tab.Connections, TabContainer:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() Tab:RefreshSides() end))

        function Tab:Resize(ResizeWarningBox: boolean?)
            if ResizeWarningBox then
                local MaximumSize = math.floor((TabContainer.AbsoluteSize.Y / Library.DPIScale) / 3.25)
                local _, YText = Library:GetTextBounds(
                    WarningText.Text,
                    Library.Scheme.Font,
                    WarningText.TextSize,
                    WarningText.AbsoluteSize.X / Library.DPIScale
                )

                local YBox = 24 + YText
                if Tab.WarningBox.LockSize == true and YBox >= MaximumSize then
                    WarningBoxScrollingFrame.CanvasSize = UDim2.fromOffset(0, YBox)
                    YBox = MaximumSize
                else
                    WarningBoxScrollingFrame.CanvasSize = UDim2.fromOffset(0, 0)
                end

                WarningText.Size = UDim2.new(1, -4, 0, YText)
                WarningBox.Size = UDim2.new(1, -5, 0, YBox + 4)
            end

            Tab:RefreshSides()
        end

        local function AddTabbox(self, Info)
            Info = Library:Validate(Info, Templates.Tabbox)
            local ParentObj = self
            local IsNested = ParentObj.Type == "Groupbox" or ParentObj.Type == "SubTab"

            if typeof(Info.Side) == "string" then
                local lowerSide = string.lower(Info.Side)
                if not SideIndex[lowerSide] then
                    error(string.format("Invalid side: %s", Info.Side))
                end

                Info.Side = SideIndex[lowerSide]
            end

            local BoxHolder = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 0),
                Parent = if IsNested then ParentObj.Container else (Info.Side == 1 and TabLeft or TabRight),
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 6),
                Parent = BoxHolder,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 4),
                PaddingTop = UDim.new(0, 4),
                Parent = BoxHolder,
            })

            local TabboxHolder
            local TabboxButtons

            do
                TabboxHolder = New("Frame", {
                    BackgroundColor3 = "BackgroundColor",
                    Size = UDim2.fromScale(1, 0),
                    Parent = BoxHolder,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                        Parent = TabboxHolder,
                    })
                )
                Library:AddOutline(TabboxHolder)

                TabboxButtons = New("Frame", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 34),
                    Parent = TabboxHolder,
                })
                New("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalFlex = Enum.UIFlexAlignment.Fill,
                    Parent = TabboxButtons,
                })
            end

            local TotalTabs = 0
            local FirstTab
            local LastTab

            local Tabbox: any = {
                Type = "Tabbox",

                Connections = {},
                Destroyed = false,

                Visible = true,
                ActiveTab = nil,
                MaxHeight = Info.MaxHeight,

                BoxHolder = BoxHolder,
                Holder = TabboxHolder,
                Tabs = {},

                ParentBox = if IsNested then ParentObj else nil,
            }

            function Tabbox:UpdateCorners()
                for _, Tab in Tabbox.Tabs do
                    Tab:UpdateCorners()
                end
            end

            function Tabbox:Resize()
                if Tabbox.ActiveTab then
                    Tabbox.ActiveTab:Resize()
                end
            end

            function Tabbox:SetMaxHeight(MaxHeight: number?)
                if MaxHeight ~= nil then
                    assert(typeof(MaxHeight) == "number", "MaxHeight must be a number or nil")
                    assert(MaxHeight > 0, "MaxHeight must be higher than 0")
                end

                Tabbox.MaxHeight = MaxHeight
                Tabbox:Resize()
            end

            function Tabbox:AddTab(Name, IconName, MaxHeight)
                TotalTabs = TotalTabs + 1
                local TabIndex = TotalTabs

                LastTab = TabIndex
                if not FirstTab then
                    FirstTab = TabIndex
                end

                local IsNameEmpty = Name == nil or Trim(tostring(Name)) == ""
                local TabStoringIndex = IsNameEmpty and tostring(TabIndex) or Name

                local Button = New("TextButton", {
                    BackgroundColor3 = "MainColor",
                    BackgroundTransparency = 0,
                    Size = UDim2.fromOffset(0, 34),
                    Text = "",
                    Parent = TabboxButtons,
                })

                local ButtonCorner = New("UICorner", {
                    TopLeftRadius = UDim.new(0, WindowInfo.CornerRadius),
                    TopRightRadius = UDim.new(0, WindowInfo.CornerRadius),
                    BottomRightRadius = UDim.new(0, 0),
                    BottomLeftRadius = UDim.new(0, 0),
                    Parent = Button,
                }); table.insert(Library.SpecificCorners, ButtonCorner)

                local ButtonContent = New("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundTransparency = 1,
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromOffset(0, 16),
                    Parent = Button,
                })
                New("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalAlignment = Enum.HorizontalAlignment.Center,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    Padding = UDim.new(0, 8),
                    Parent = ButtonContent,
                })

                local ButtonIcon
                local BoxIcon = Library:GetCustomIcon(IconName)
                if BoxIcon then
                    ButtonIcon = Library:CreateIcon(BoxIcon, {
                        ImageColor3 = BoxIcon.Custom and "WhiteColor" or "AccentColor",
                        ImageTransparency = 0.5,
                        Size = IsNameEmpty and UDim2.fromOffset(16, 16) or UDim2.fromOffset(18, 18),
                        Parent = ButtonContent,
                    })
                end

                local ButtonLabel
                if not IsNameEmpty then
                    ButtonLabel = New("TextLabel", {
                        AutomaticSize = Enum.AutomaticSize.X,
                        BackgroundTransparency = 1,
                        Size = UDim2.fromOffset(0, 16),
                        Text = Name,
                        TextSize = 15,
                        TextTransparency = 0.5,
                        Parent = ButtonContent,
                    })
                end

                local Line = Library:MakeLine(Button, {
                    AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new(0, 0, 1, 1),
                    Size = UDim2.new(1, 0, 0, 1),
                })

                local Container = New("ScrollingFrame", {
                    AutomaticCanvasSize = Enum.AutomaticSize.None,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.fromOffset(0, 0),
                    Position = UDim2.fromOffset(0, 35),
                    ScrollBarImageTransparency = 1,
                    ScrollBarThickness = 0,
                    ScrollingEnabled = false,
                    Size = UDim2.new(1, 0, 1, -35),
                    Visible = false,
                    Parent = TabboxHolder,
                })
                local List = New("UIListLayout", {
                    Padding = UDim.new(0, 8),
                    Parent = Container,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 7),
                    PaddingLeft = UDim.new(0, 7),
                    PaddingRight = UDim.new(0, 7),
                    PaddingTop = UDim.new(0, 7),
                    Parent = Container,
                })

                local Tab = {
                    Type = "SubTab",
                    Name = Name,
                    MaxHeight = MaxHeight,

                    Connections = {},
                    Destroyed = false,

                    ButtonHolder = Button,
                    Container = Container,
                    ButtonCorner = ButtonCorner,

                    Tab = Tab,
                    Tabbox = Tabbox,

                    Elements = {},
                    DependencyBoxes = {},
                }

                function Tab:Show()
                    if Tabbox.ActiveTab then
                        Tabbox.ActiveTab:Hide()
                    end

                    Button.BackgroundTransparency = 1

                    if ButtonLabel then
                        ButtonLabel.TextTransparency = 0
                    end
                    if ButtonIcon then
                        SetIconProperties(ButtonIcon, { ImageTransparency = 0 })
                    end

                    Line.Visible = false

                    Container.Visible = true

                    Tabbox.ActiveTab = Tab
                    Tab:Resize()
                    Tabbox:RefreshPopOutPlaceholder()
                end

                function Tab:Hide()
                    Button.BackgroundTransparency = 0

                    if ButtonLabel then
                        ButtonLabel.TextTransparency = 0.5
                    end
                    if ButtonIcon then
                        SetIconProperties(ButtonIcon, { ImageTransparency = 0.5 })
                    end
                    Line.Visible = true
                    Container.Visible = false

                    Tabbox.ActiveTab = nil
                end

                function Tab:Resize()
                    if Tabbox.ActiveTab ~= Tab then
                        return
                    end

                    local ContentSize = (List.AbsoluteContentSize.Y / Library.DPIScale) + 14
                    local FrameSize = ContentSize
                    local TabMaxHeight = Tab.MaxHeight or Tabbox.MaxHeight
                    if Tabbox.PoppedOut then
                        FrameSize = math.min(ContentSize, GetPopOutBodyMaxHeight(Tabbox, 35))
                    elseif typeof(TabMaxHeight) == "number" then
                        FrameSize = math.min(ContentSize, math.max(TabMaxHeight - 35, 0))
                    end

                    local NeedsScroll = ContentSize > FrameSize + 1
                    Container.CanvasSize = UDim2.fromOffset(0, if NeedsScroll then ContentSize else 0)
                    Container.ScrollingEnabled = NeedsScroll
                    TabboxHolder.Size = UDim2.new(1, 0, 0, FrameSize + 35)

                    if IsNested then
                        ParentObj:Resize()
                    end
                end

                function Tab:SetMaxHeight(NewMaxHeight: number?)
                    if NewMaxHeight ~= nil then
                        assert(typeof(NewMaxHeight) == "number", "MaxHeight must be a number or nil")
                        assert(NewMaxHeight > 0, "MaxHeight must be higher than 0")
                    end

                    Tab.MaxHeight = NewMaxHeight
                    Tab:Resize()
                end

                function Tab:UpdateCorners()
                    local Radius = WindowInfo.CornerRadius

                    ButtonCorner.TopLeftRadius = UDim.new(0, TabIndex == FirstTab and Radius or 0)
                    ButtonCorner.TopRightRadius = UDim.new(0, TabIndex == LastTab and Radius or 0)
                end

                function Tab:Destroy()
                    Tab.Destroyed = true

                    if Tab.Connections then
                        for _, Connection in Tab.Connections do
                            Connection:Disconnect()
                        end
                    end

                    for _, Element in Tab.Elements do
                        if Element.Destroy then
                            Element:Destroy()
                        end
                    end

                    for _, SubDepbox in Tab.DependencyBoxes do
                        if SubDepbox.Destroy then
                            SubDepbox:Destroy()
                        end
                    end

                    if Container then
                        Container:Destroy()
                    end

                    if Button then
                        Button:Destroy()
                    end
                end

                --// Execution \\--
                if not Tabbox.ActiveTab then
                    Tab:Show()
                end

                Button.MouseButton1Click:Connect(Tab.Show)

                Tab.AddTabbox = AddTabbox
                setmetatable(Tab, BaseGroupbox)

                Tabbox.Tabs[TabStoringIndex] = Tab
                Tabbox:UpdateCorners()

                return Tab, TabStoringIndex
            end

            Library:MakeBoxPopOut(Tabbox, {
                Enabled = Info.PopOut ~= false,
                MaxPopOutHeight = Info.MaxPopOutHeight,
                PopOutWidth = Info.PopOutWidth,

                Header = TabboxButtons,
                Children = function()
                    return { TabboxHolder }
                end,

                After = function()
                    if Tabbox.ActiveTab then
                        Tabbox.ActiveTab:Resize()
                    end
                    if IsNested then
                        ParentObj:Resize()
                    end
                end,
            })

            function Tabbox:Destroy()
                if Tabbox.PoppedOut then
                    Tabbox:SetPoppedOut(false)
                end

                Tabbox.Destroyed = true

                if Tabbox.Connections then
                    for _, Connection in Tabbox.Connections do
                        Connection:Disconnect()
                    end
                end

                for _, Tab in Tabbox.Tabs do
                    if Tab.Destroy then
                        Tab:Destroy()
                    end
                end

                if TabboxHolder then
                    TabboxHolder:Destroy()
                end

                if BoxHolder then
                    BoxHolder:Destroy()
                end
            end

            if Info.Name then
                Tab.Tabboxes[Info.Name] = Tabbox
            else
                table.insert(Tab.Tabboxes, Tabbox)
            end

            return Tabbox
        end

        Tab.AddTabbox = function(self, Info)
            if HasSubTabs then
                error(string.format("Tab '%s' uses SubTabs, add tabboxes to a subtab instead", Name))
            end

            return AddTabbox(self, Info)
        end

        --// Deprecated - Use Tab:AddTabbox instead.
        function Tab:AddLeftTabbox(Name)
            return Tab:AddTabbox({ Side = 1, Name = Name })
        end

        --// Deprecated - Use Tab:AddTabbox instead.
        function Tab:AddRightTabbox(Name)
            return Tab:AddTabbox({ Side = 2, Name = Name })
        end

        function Tab:AddGroupbox(Info)
            if HasSubTabs then
                error(string.format("Tab '%s' uses SubTabs, add groupboxes to a subtab instead", Name))
            end

            Info = Library:Validate(Info, Templates.Groupbox)

            if typeof(Info.Side) == "string" then
                local lowerSide = string.lower(Info.Side)
                if not SideIndex[lowerSide] then
                    error(string.format("Invalid side: %s", Info.Side))
                end

                Info.Side = SideIndex[lowerSide]
            end

            local BoxHolder = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 0),
                Parent = (Info.Side == 1) and TabLeft or TabRight,
            })
            local BoxHolderList = New("UIListLayout", {
                Padding = UDim.new(0, 6),
                Parent = BoxHolder,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 4),
                PaddingTop = UDim.new(0, 4),
                Parent = BoxHolder,
            })

            local GroupboxHolder

            local GroupboxTop
            local GroupboxLabel
            local GroupboxDescription

            local GroupboxContainer
            local GroupboxList

            local GroupboxCollapseArrow
            local GroupboxLine

            do
                GroupboxHolder = New("Frame", {
                    BackgroundColor3 = "BackgroundColor",
                    Size = UDim2.fromScale(1, 0),
                    Parent = BoxHolder,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                        Parent = GroupboxHolder,
                    })
                )
                New("UIListLayout", {
                    Parent = GroupboxHolder,
                })
                Library:AddOutline(GroupboxHolder)

                GroupboxTop = New("Frame", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Size = UDim2.fromScale(1, 0),
                    Parent = GroupboxHolder,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 6),
                    PaddingLeft = UDim.new(0, 6),
                    PaddingRight = UDim.new(0, 6),
                    PaddingTop = UDim.new(0, 6),
                    Parent = GroupboxTop,
                })

                local BoxIcon = Library:GetCustomIcon(Info.IconName)
                if BoxIcon then
                    Library:CreateIcon(BoxIcon, {
                        AnchorPoint = Vector2.new(0, 0.5),
                        ImageColor3 = BoxIcon.Custom and "WhiteColor" or "AccentColor",
                        Position = UDim2.fromScale(0, 0.5),
                        Size = UDim2.fromOffset(22, 22),
                        Parent = GroupboxTop,
                    })
                end

                local RightInset = if Info.DisableCollapsing ~= true then 22 else 0
                local TextsFrame = New("Frame", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(BoxIcon and 24 or 0, 0),
                    Size = UDim2.new(1, -RightInset - (BoxIcon and 24 or 0), 0, 0),
                    Parent = GroupboxTop,
                })
                New("UIListLayout", {
                    Parent = TextsFrame,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 3),
                    PaddingLeft = UDim.new(0, 6),
                    PaddingRight = UDim.new(0, 6),
                    PaddingTop = UDim.new(0, 3),
                    Parent = TextsFrame,
                })

                GroupboxLabel = New("TextLabel", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Size = UDim2.fromScale(1, 0),
                    Text = Info.Name,
                    TextSize = 15,
                    TextWrapped = true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = TextsFrame,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 1),
                    Parent = GroupboxLabel,
                })

                GroupboxDescription = New("TextLabel", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Size = UDim2.fromScale(1, 0),
                    Text = Info.Description or "",
                    TextSize = 14,
                    TextTransparency = 0.5,
                    TextWrapped = true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Visible = (Info.Description ~= nil),
                    Parent = TextsFrame,
                })

                GroupboxCollapseArrow = Library:CreateIcon(ArrowIcon, {
                    Visible = Info.DisableCollapsing ~= true,
                    AnchorPoint = Vector2.new(1, 0.5),
                    ImageColor3 = "WhiteColor",
                    Position = UDim2.fromScale(1, 0.5),
                    Rotation = 180,
                    Size = UDim2.fromOffset(22, 22),
                    Parent = GroupboxTop,
                }, true)

                GroupboxLine = Library:MakeLine(GroupboxHolder, {
                    LayoutOrder = 1,
                    Size = UDim2.new(1, 0, 0, 1),
                })

                GroupboxContainer = New("ScrollingFrame", {
                    AutomaticCanvasSize = Enum.AutomaticSize.None,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.fromOffset(0, 0),
                    LayoutOrder = 2,
                    ScrollBarImageTransparency = 1,
                    ScrollBarThickness = 0,
                    ScrollingEnabled = false,
                    Size = UDim2.fromScale(1, 0),
                    Parent = GroupboxHolder,
                })

                GroupboxList = New("UIListLayout", {
                    Padding = UDim.new(0, 8),
                    Parent = GroupboxContainer,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 7),
                    PaddingLeft = UDim.new(0, 7),
                    PaddingRight = UDim.new(0, 7),
                    PaddingTop = UDim.new(0, 7),
                    Parent = GroupboxContainer,
                })
            end

            local Groupbox: any = {
                Type = "Groupbox",

                Name = Info.Name,
                Description = Info.Description,

                Connections = {},
                Destroyed = false,

                Visible = true,
                Collapsed = false,
                MaxHeight = Info.MaxHeight,

                BoxHolder = BoxHolder,
                Holder = GroupboxHolder,
                Container = GroupboxContainer,

                Tab = Tab,
                DependencyBoxes = {},
                Elements = {}
            }

            local ResizeTween
            local CollapseArrowTween

            local function RefreshBoxHolderLayout()
                BoxHolder.AutomaticSize = Enum.AutomaticSize.None
                BoxHolder.Size = UDim2.new(1, 0, 0, BoxHolderList.AbsoluteContentSize.Y / Library.DPIScale + 8)
                BoxHolder.AutomaticSize = Enum.AutomaticSize.Y
            end
            Groupbox.RefreshBoxHolderLayout = RefreshBoxHolderLayout

            function Groupbox:Resize(Instant: boolean?)
                if ResizeTween then
                    StopTween(ResizeTween, true)
                    ResizeTween = nil
                end

                local CanAnimate = not Instant and Groupbox.LaidOut and (Groupbox.PoppedOut or IsTabShown(Tab))
                Groupbox.LaidOut = true

                local TopSize = (GroupboxTop.AbsoluteSize.Y / Library.DPIScale)
                local ContentSize = (GroupboxList.AbsoluteContentSize.Y / Library.DPIScale) + 14
                local ContainerSize = ContentSize
                if Groupbox.PoppedOut then
                    ContainerSize = math.min(ContainerSize, GetPopOutBodyMaxHeight(Groupbox, TopSize + 1))
                elseif typeof(Groupbox.MaxHeight) == "number" then
                    ContainerSize = math.min(ContainerSize, math.max(Groupbox.MaxHeight - TopSize - 1, 0))
                end

                local NeedsScroll = ContentSize > ContainerSize + 1
                GroupboxContainer.CanvasSize = UDim2.fromOffset(0, if NeedsScroll then ContentSize else 0)
                GroupboxContainer.ScrollingEnabled = NeedsScroll

                local TargetSize = UDim2.new(1, 0, 0, if Groupbox.Collapsed then TopSize else (TopSize + 1 + ContainerSize))
                GroupboxContainer.Size = UDim2.new(1, 0, 0, ContainerSize)
                GroupboxLine.Visible = not Groupbox.Collapsed

                if CanAnimate and Library.Animations and Library.Animations.Groupbox and GroupboxHolder.Size ~= TargetSize then
                    local TweenInfo = Library.GroupboxTweenInfo or TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                    local Tween = TweenService:Create(GroupboxHolder, TweenInfo, { Size = TargetSize })
                    ResizeTween = Tween

                    Tween.Completed:Once(function()
                        if ResizeTween == Tween then
                            StopTween(ResizeTween, true)
                            ResizeTween = nil
                        end

                        RefreshBoxHolderLayout()
                    end)

                    Tween:Play()
                else
                    GroupboxHolder.Size = TargetSize
                    RefreshBoxHolderLayout()
                end
            end

            table.insert(Groupbox.Connections, GroupboxList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                if Groupbox.Visible == false or Groupbox.Destroyed then
                    return
                end

                QueueResize(Groupbox)
            end))

            function Groupbox:SetDescription(Description: string | nil)
                Groupbox.Description = Description
                GroupboxDescription.Text = Description or ""
                GroupboxDescription.Visible = (Description ~= nil)

                QueueResize(Groupbox)
            end

            function Groupbox:SetCollapsed(Collapsed: boolean)
                if Info.DisableCollapsing == true then return end
                Groupbox.Collapsed = Collapsed

                if CollapseArrowTween then
                    StopTween(CollapseArrowTween, true)
                    CollapseArrowTween = nil
                end

                local TargetRotation = if Collapsed then 0 else 180

                GroupboxContainer.Visible = not Collapsed
                if Library.Animations and Library.Animations.Groupbox then
                    local TweenInfo = Library.GroupboxTweenInfo or TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
                    local Tween = TweenService:Create(GroupboxCollapseArrow, TweenInfo, { Rotation = TargetRotation })
                    CollapseArrowTween = Tween

                    Tween.Completed:Once(function()
                        if CollapseArrowTween == Tween then
                            StopTween(CollapseArrowTween, true)
                            CollapseArrowTween = nil
                        end
                    end)

                    Tween:Play()
                else
                    GroupboxCollapseArrow.Rotation = TargetRotation
                end

                QueueResize(Groupbox)
            end

            function Groupbox:ToggleCollapsed()
                if Info.DisableCollapsing == true then return end
                Groupbox:SetCollapsed(not Groupbox.Collapsed)
            end

            function Groupbox:SetMaxHeight(MaxHeight: number?)
                if MaxHeight ~= nil then
                    assert(typeof(MaxHeight) == "number", "MaxHeight must be a number or nil")
                    assert(MaxHeight > 0, "MaxHeight must be higher than 0")
                end

                Groupbox.MaxHeight = MaxHeight
                QueueResize(Groupbox)
            end

            Library:MakeBoxPopOut(Groupbox, {
                Enabled = Info.PopOut ~= false,
                MaxPopOutHeight = Info.MaxPopOutHeight,
                PopOutWidth = Info.PopOutWidth,

                Header = GroupboxTop,
                Children = function()
                    local Children = {}
                    for _, Child in BoxHolder:GetChildren() do
                        if Child:IsA("GuiObject") and Child ~= Groupbox.PopOutPlaceholder then
                            table.insert(Children, Child)
                        end
                    end
                    return Children
                end,

                Before = function()
                    GroupboxCollapseArrow.Visible = false
                end,
                After = function()
                    GroupboxCollapseArrow.Visible = Info.DisableCollapsing ~= true
                    QueueResize(Groupbox)
                end
            })

            function Groupbox:Destroy()
                if Groupbox.PoppedOut then
                    Groupbox:SetPoppedOut(false)
                end

                Groupbox.Destroyed = true

                if ResizeTween then
                    StopTween(ResizeTween, true)
                    ResizeTween = nil
                end

                if CollapseArrowTween then
                    StopTween(CollapseArrowTween, true)
                    CollapseArrowTween = nil
                end

                if Groupbox.Connections then
                    for _, Connection in Groupbox.Connections do
                        Connection:Disconnect()
                    end
                end

                for _, Element in Groupbox.Elements do
                    if Element.Destroy then
                        Element:Destroy()
                    end
                end
                table.clear(Groupbox.Elements)

                for _, SubDepbox in Groupbox.DependencyBoxes do
                    if SubDepbox.Destroy then
                        SubDepbox:Destroy()
                    end
                end
                table.clear(Groupbox.DependencyBoxes)

                if GroupboxHolder then
                    GroupboxHolder:Destroy()
                end

                if BoxHolder then
                    BoxHolder:Destroy()
                end
            end

            function Groupbox:SetVisible(Visible: boolean)
                Groupbox.Visible = Visible
                BoxHolder.Visible = Visible
                SyncPopOutVisibility(Groupbox)

                if Visible == true and Library.Searching then
                    QueueSearchUpdate()
                end
            end

            function Groupbox:Show()
                Groupbox:SetVisible(true)
            end

            function Groupbox:Hide()
                Groupbox:SetVisible(false)
            end

            if Info.DisableCollapsing ~= true then
                GroupboxCollapseArrow.MouseButton1Click:Connect(function()
                    Groupbox:ToggleCollapsed()
                end)
            end

            Groupbox.AddTabbox = AddTabbox
            setmetatable(Groupbox, BaseGroupbox)

            QueueResize(Groupbox)
            Tab.Groupboxes[Info.Name] = Groupbox

            if WindowInfo.Mascot and typeof(Info.Name) == "string" and typeof(WindowInfo.MascotGroupbox) == "string" then
                local Plain = Info.Name:gsub("<[^>]+>", "")
                local Wanted = WindowInfo.MascotGroupbox:gsub("<[^>]+>", "")
                local Current = Library.MascotOverviewHeader
                if Plain == Wanted and (not Current or not Current.Parent) then
                    Library.MascotOverviewHeader = GroupboxTop
                end
            end

            if Info.Visible == false then
                Groupbox:Hide()
            end

            if Info.DisableCollapsing ~= true and Info.Collapsed == true then
                Groupbox:SetCollapsed(true)
            end

            return Groupbox
        end

        --// Deprecated - Use Tab:AddGroupbox instead.
        function Tab:AddLeftGroupbox(Name, IconName, Visible, Collapsed, DisableCollapsing)
            return Tab:AddGroupbox({ Side = 1, Name = Name, IconName = IconName, Visible = Visible, Collapsed = Collapsed, DisableCollapsing = DisableCollapsing })
        end

        --// Deprecated - Use Tab:AddGroupbox instead.
        function Tab:AddRightGroupbox(Name, IconName, Visible, Collapsed, DisableCollapsing)
            return Tab:AddGroupbox({ Side = 2, Name = Name, IconName = IconName, Visible = Visible, Collapsed = Collapsed, DisableCollapsing = DisableCollapsing })
        end

        local function IsActive()
            if ParentTab then
                return ParentTab.ActiveSubTab == Tab
            end

            return Library.ActiveTab == Tab
        end

        function Tab:Hover(Hovering)
            if IsActive() then
                return
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = Hovering and 0.25 or 0.5,
            }):Play()
            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = Hovering and 0.25 or 0.5 })
            end
        end

        function Tab:UpdateTabInfo()
            local SubTab = Tab.ActiveSubTab
            if SubTab then
                local Title = string.format('<font transparency="0.5">%s /</font> <b>%s</b>', Name, SubTab.Name)
                Window:ShowTabInfo(Title, SubTab.Description or Description)
            elseif Description then
                Window:ShowTabInfo(Name, Description)
            else
                Window:HideTabInfo()
            end
        end

        local function SetButtonActive(Active: boolean)
            if TabStroke then
                local StrokeTween = TweenService:Create(TabStroke, Library.TweenInfo, {
                    Color = Active and Library.Scheme.AccentColor or Library.Scheme.OutlineColor,
                })

                local Connection; Connection = StrokeTween.Completed:Connect(function(PlaybackState)
                    Connection:Disconnect()
                    if PlaybackState ~= Enum.PlaybackState.Completed or not Library.Registry[TabStroke] then
                        return
                    end

                    TabStroke.Color = Library.Registry[TabStroke].Color()
                end)

                StrokeTween:Play()
            else
                TweenService:Create(TabButton, Library.TweenInfo, {
                    BackgroundTransparency = Active and 0 or 1,
                }):Play()
            end
            if TabIndicator then
                TweenService:Create(TabIndicator, Library.TweenInfo, {
                    BackgroundTransparency = Active and 0 or 1,
                }):Play()
            end
            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = Active and 0 or 0.5,
            }):Play()
            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = Active and 0 or 0.5 })
            end
        end

        function Tab:Show(KeepParent: boolean?)
            if ParentTab then
                if ParentTab.ActiveSubTab == Tab then
                    if not KeepParent and Library.ActiveTab ~= ParentTab then
                        ParentTab:Show()
                    end

                    return
                end

                local ParentActive = Library.ActiveTab == ParentTab
                if ParentTab.ActiveSubTab then
                    ParentTab.ActiveSubTab:Hide()
                end

                ParentTab.ActiveSubTab = Tab
                ParentTab.Sides = Tab.Sides
                SetButtonActive(true)

                if ParentActive then
                    FlushTabLayout(Tab)
                    Library:PlayTabAnimation(Tab, true, nil, ParentTab.PreviousSubTab)
                    Tab:RefreshSides()
                    ParentTab:UpdateTabInfo()

                    if Library.Searching then
                        Library:UpdateSearch(Library.SearchText)
                    end
                else
                    TabContainer.Position = UDim2.fromScale(0, 0)
                    TabContainer.Visible = true
                    Tab:RefreshSides()

                    if not KeepParent then
                        ParentTab:Show()
                    end
                end

                return
            end

            if Library.ActiveTab == Tab then
                return
            end

            if Library.ActiveTab then
                Library.ActiveTab:Hide()
            end

            SetButtonActive(true)
            Tab:UpdateTabInfo()

            Library.ActiveTab = Tab
            FlushTabLayout(Tab)

            Library:PlayTabAnimation(Tab, true)
            Tab:RefreshSides()

            if Library.Searching then
                Library:UpdateSearch(Library.SearchText)
            end
        end

        function Tab:Hide()
            SetButtonActive(false)

            if ParentTab then
                Library:PlayTabAnimation(Tab, false)

                ParentTab.PreviousSubTab = Tab
                if ParentTab.ActiveSubTab == Tab then
                    ParentTab.ActiveSubTab = nil
                    ParentTab.Sides = {}
                end

                return
            end

            Library:PlayTabAnimation(Tab, false)
            Window:HideTabInfo()

            Library.PreviousTab = Tab
            Library.ActiveTab = nil
        end

        function Tab:SetVisible(Visible: boolean)
            TabButton.Visible = Visible

            if Visible or not IsActive() then
                return
            end

            Tab:Hide()

            if ParentTab then
                for _, SubTab in ParentTab.SubTabs do
                    if SubTab ~= Tab and SubTab.Button.Visible then
                        SubTab:Show()
                        break
                    end
                end
            end
        end

        function Tab:AddSubTab(...)
            if not HasSubTabs then
                error(string.format("Tab '%s' was not created with SubTabs = true", Name))
            end

            local SubTab = CreateTab(Tab, ...)
            Tab.SubTabCount += 1
            table.insert(Tab.SubTabs, SubTab)

            if not Tab.ActiveSubTab then
                SubTab:Show(true)
            end

            return SubTab
        end

        function Tab:SetOrder(NewOrder: number)
            Order = NewOrder
            TabButton.LayoutOrder = Order
        end

        function Tab:SetTooltip(Text: string?)
            Tab.Tooltip = Text

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            if typeof(Text) == "string" then
                Tab.TooltipTable = Library:AddTooltip(Text, nil, TabButton)
            end
        end

        function Tab:Destroy()
            Tab.Destroyed = true

            if Tab.Connections then
                for _, Connection in Tab.Connections do
                    Connection:Disconnect()
                end
            end

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            for _, Groupbox in Tab.Groupboxes do
                if Groupbox.Destroy then
                    Groupbox:Destroy()
                end
            end
            table.clear(Tab.Groupboxes)

            for _, Tabbox in Tab.Tabboxes do
                if Tabbox.Destroy then
                    Tabbox:Destroy()
                end
            end
            table.clear(Tab.Tabboxes)

            for _, DepGroupbox in Tab.DependencyGroupboxes do
                if DepGroupbox.Destroy then
                    DepGroupbox:Destroy()
                end
            end

            for Index = #Tab.SubTabs, 1, -1 do
                local SubTab = Tab.SubTabs[Index]
                if SubTab and not SubTab.Destroyed then
                    SubTab:Destroy()
                end
            end
            table.clear(Tab.SubTabs)

            if ParentTab then
                local SubIndex = table.find(ParentTab.SubTabs, Tab)
                if SubIndex then
                    table.remove(ParentTab.SubTabs, SubIndex)
                end

                if ParentTab.ActiveSubTab == Tab then
                    ParentTab.ActiveSubTab = nil
                    ParentTab.Sides = {}

                    local NextSubTab = ParentTab.SubTabs[1]
                    if NextSubTab then
                        NextSubTab:Show(true)
                    end

                    if Library.ActiveTab == ParentTab then
                        ParentTab:UpdateTabInfo()
                    end
                end
            end

            if TabContainer then
                TabContainer:Destroy()
            end

            if TabButton then
                for Index, Entry in Library.TabButtons do
                    if typeof(Entry) == "table" and Entry.Button == TabButton then
                        table.remove(Library.TabButtons, Index)
                        break
                    end
                end

                TabButton:Destroy()
            end

            Library.Tabs[TabKey] = nil
        end

        --// Execution \\--
        if typeof(Tooltip) == "string" then
            Tab.TooltipTable = Library:AddTooltip(Tooltip, nil, TabButton)
        end

        if not ParentTab and not Library.ActiveTab then
            Tab:Show()
        end

        TabButton.MouseEnter:Connect(function()
            Tab:Hover(true)
        end)
        TabButton.MouseLeave:Connect(function()
            Tab:Hover(false)
        end)
        TabButton.MouseButton1Click:Connect(function()
            Tab:Show()
        end)

        Library.Tabs[TabKey] = Tab

        return Tab
    end

    function Window:AddTab(...)
        return CreateTab(nil, ...)
    end

    function Window:AddKeyTab(...)
        local Name = nil
        local Icon = nil
        local Description = nil
        local Tooltip = nil
        local Order = nil

        if select("#", ...) == 1 and typeof(...) == "table" then
            local Info = select(1, ...)
            Name = Info.Name or "Tab"
            Icon = Info.Icon
            Description = Info.Description
            Tooltip = Info.Tooltip
            Order = Info.Order
        else
            Name = select(1, ...) or "Tab"
            Icon = select(2, ...)
            Description = select(3, ...)
            Order = select(4, ...)
        end

        if not tonumber(Order) then
            Order = #Tabs:GetChildren()
        end

        Icon = Icon or "key"

        local TabButton: TextButton
        local TabIndicator
        local TabLabel
        local TabIcon

        local TabContainer

        Icon = if Icon == "key" then KeyIcon else Library:GetCustomIcon(Icon)
        do
            TabButton = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 40),
                Text = "",
                LayoutOrder = Order,
                Parent = Tabs,
            })
            New("UICorner", {
                CornerRadius = UDim.new(0, TabButtonsStyle.CornerRadius),
                Parent = TabButton,
            })

            if TabButtonsStyle.Indicator then
                TabIndicator = New("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    BackgroundColor3 = "AccentColor",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, -2, 0.5, 0),
                    Size = UDim2.fromOffset(TabButtonsStyle.IndicatorWidth, TabButtonsStyle.IndicatorHeight),
                    Parent = TabButton,
                })

                New("UICorner", {
                    CornerRadius = UDim.new(1, 0),
                    Parent = TabIndicator,
                })
            end

            local ButtonHolder = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Parent = TabButton,
            })
            local ButtonPadding = New("UIPadding", {
                PaddingBottom = UDim.new(0, IsCompact and 6 or 11),
                PaddingLeft = UDim.new(0, IsCompact and 6 or 12),
                PaddingRight = UDim.new(0, IsCompact and 6 or 12),
                PaddingTop = UDim.new(0, IsCompact and 6 or 11),
                Parent = ButtonHolder,
            })

            TabLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(30, 0),
                Size = UDim2.new(1, -30, 1, 0),
                Text = Name,
                TextSize = 16,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Left,
                Visible = not IsCompact,
                Parent = ButtonHolder,
            })

            if Icon then
                TabIcon = Library:CreateIcon(Icon, {
                    ImageColor3 = Icon.Custom and "WhiteColor" or "AccentColor",
                    ImageTransparency = 0.5,
                    Size = UDim2.fromScale(1, 1),
                    SizeConstraint = IsCompact and Enum.SizeConstraint.RelativeXY or Enum.SizeConstraint.RelativeYY,
                    Parent = ButtonHolder,
                })
            end

            table.insert(Library.TabButtons, {
                Label = TabLabel,
                Padding = ButtonPadding,
                Icon = TabIcon,
            })

            --// Tab Container \\--
            TabContainer = New("ScrollingFrame", {
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                ScrollBarThickness = 0,
                Position = UDim2.fromScale(0, 0),
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                Parent = Container,
            })
            New("UIListLayout", {
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                Padding = UDim.new(0, 8),
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Parent = TabContainer,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 1),
                PaddingRight = UDim.new(0, 1),
                Parent = TabContainer,
            })
        end

        --// Tab Table \\--
        local Tab = {
            Description = Description,
            IsKeyTab = true,

            Tooltip = Tooltip,
            TooltipTable = nil,

            Elements = {},

            Window = Window,
            Button = TabButton,
            Container = TabContainer
        }

        function Tab:AddKeyBox(Callback)
            assert(typeof(Callback) == "function", "Callback must be a function")

            local Holder = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(0.75, 0, 0, 21),
                Parent = TabContainer,
            })

            local Box = New("TextBox", {
                BackgroundColor3 = "MainColor",
                PlaceholderText = "Key",
                Size = UDim2.new(1, -71, 1, 0),
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Holder,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 8),
                PaddingRight = UDim.new(0, 8),
                Parent = Box,
            })
            local BoxStroke = New("UIStroke", {
                Color = "OutlineColor",
                Parent = Box,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Box,
                })
            )

            Box.Focused:Connect(function()
                Library.Registry[BoxStroke].Color = "AccentColor"
                TweenService:Create(BoxStroke, Library.TweenInfo, {
                    Color = Library.Scheme.AccentColor,
                }):Play()
            end)

            Box.FocusLost:Connect(function()
                Library.Registry[BoxStroke].Color = "OutlineColor"
                TweenService:Create(BoxStroke, Library.TweenInfo, {
                    Color = Library.Scheme.OutlineColor,
                }):Play()
            end)

            local Button = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0),
                BackgroundColor3 = "MainColor",
                Position = UDim2.fromScale(1, 0),
                Size = UDim2.new(0, 63, 1, 0),
                Text = "Execute",
                TextSize = 14,
                TextTransparency = 0.4,
                Parent = Holder,
            })
            New("UIStroke", {
                Color = "OutlineColor",
                Parent = Button,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Button,
                })
            )

            Button.MouseEnter:Connect(function()
                TweenService:Create(Button, Library.TweenInfo, {
                    TextTransparency = 0,
                }):Play()
            end)

            Button.MouseLeave:Connect(function()
                TweenService:Create(Button, Library.TweenInfo, {
                    TextTransparency = 0.4,
                }):Play()
            end)

            Button.InputBegan:Connect(function(Input)
                if not IsClickInput(Input) then
                    return
                end

                if not Library:MouseIsOverFrame(Button, Input.Position) then
                    return
                end

                Callback(Box.Text)
            end)
        end

        function Tab:Destroy()
            if TabContainer then
                TabContainer:Destroy()
            end

            if TabButton then
                for Index, Entry in Library.TabButtons do
                    if typeof(Entry) == "table" and Entry.Button == TabButton then
                        table.remove(Library.TabButtons, Index)
                        break
                    end
                end

                TabButton:Destroy()
            end

            Library.Tabs[Name] = nil
        end

        function Tab:SetOrder(NewOrder: number)
            Order = NewOrder
            TabButton.LayoutOrder = Order
        end

        function Tab:RefreshSides() end
        function Tab:Resize() end
        function Tab:UpdateCorners() end

        function Tab:Hover(Hovering)
            if Library.ActiveTab == Tab then
                return
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = Hovering and 0.25 or 0.5,
            }):Play()
            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = Hovering and 0.25 or 0.5 })
            end
        end

        function Tab:Show()
            if Library.ActiveTab == Tab then
                return
            end

            if Library.ActiveTab then
                Library.ActiveTab:Hide()
            end

            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 0,
            }):Play()

            if TabIndicator then
                TweenService:Create(TabIndicator, Library.TweenInfo, {
                    BackgroundTransparency = 0,
                }):Play()
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0,
            }):Play()

            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = 0 })
            end

            Library:PlayTabAnimation(Tab, true)

            if Description then
                Window:ShowTabInfo(Name, Description)
            end

            Tab:RefreshSides()

            Library.ActiveTab = Tab

            if Library.Searching then
                Library:UpdateSearch(Library.SearchText)
            end
        end

        function Tab:Hide()
            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 1,
            }):Play()

            if TabIndicator then
                TweenService:Create(TabIndicator, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                }):Play()
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0.5,
            }):Play()

            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = 0.5 })
            end

            Library:PlayTabAnimation(Tab, false)
            Window:HideTabInfo()

            Library.PreviousTab = Tab
            Library.ActiveTab = nil
        end

        function Tab:SetVisible(Visible: boolean)
            TabButton.Visible = Visible

            if not Visible and Library.ActiveTab == Tab then
                Tab:Hide()
            end
        end

        function Tab:SetTooltip(Text: string?)
            Tab.Tooltip = Text

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            if typeof(Text) == "string" then
                Tab.TooltipTable = Library:AddTooltip(Text, nil, TabButton)
            end
        end

        --// Execution \\--
        if typeof(Tooltip) == "string" then
            Tab.TooltipTable = Library:AddTooltip(Tooltip, nil, TabButton)
        end

        if not Library.ActiveTab then
            Tab:Show()
        end

        TabButton.MouseEnter:Connect(function()
            Tab:Hover(true)
        end)
        TabButton.MouseLeave:Connect(function()
            Tab:Hover(false)
        end)
        TabButton.MouseButton1Click:Connect(Tab.Show)

        Tab.Container = TabContainer
        setmetatable(Tab, BaseGroupbox)

        Library.Tabs[Name] = Tab

        return Tab
    end

    function Window:AddCustomTab(...)
        local Name = nil
        local Icon = nil
        local Description = nil
        local Tooltip = nil
        local Order = nil

        if select("#", ...) == 1 and typeof(...) == "table" then
            local Info = select(1, ...)
            Name = Info.Name or "Tab"
            Icon = Info.Icon
            Description = Info.Description
            Tooltip = Info.Tooltip
            Order = Info.Order
        else
            Name = select(1, ...) or "Tab"
            Icon = select(2, ...)
            Description = select(3, ...)
            Order = select(4, ...)
        end

        if not tonumber(Order) then
            Order = #Tabs:GetChildren()
        end

        local TabButton: TextButton
        local TabIndicator
        local TabLabel
        local TabIcon

        local TabContainer

        Icon = Library:GetCustomIcon(Icon)
        do
            TabButton = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 40),
                Text = "",
                LayoutOrder = Order,
                Parent = Tabs,
            })
            New("UICorner", {
                CornerRadius = UDim.new(0, TabButtonsStyle.CornerRadius),
                Parent = TabButton,
            })

            if TabButtonsStyle.Indicator then
                TabIndicator = New("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    BackgroundColor3 = "AccentColor",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, -2, 0.5, 0),
                    Size = UDim2.fromOffset(TabButtonsStyle.IndicatorWidth, TabButtonsStyle.IndicatorHeight),
                    Parent = TabButton,
                })

                New("UICorner", {
                    CornerRadius = UDim.new(1, 0),
                    Parent = TabIndicator,
                })
            end

            local ButtonHolder = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Parent = TabButton,
            })
            local ButtonPadding = New("UIPadding", {
                PaddingBottom = UDim.new(0, IsCompact and 6 or 11),
                PaddingLeft = UDim.new(0, IsCompact and 6 or 12),
                PaddingRight = UDim.new(0, IsCompact and 6 or 12),
                PaddingTop = UDim.new(0, IsCompact and 6 or 11),
                Parent = ButtonHolder,
            })

            TabLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(30, 0),
                Size = UDim2.new(1, -30, 1, 0),
                Text = Name,
                TextSize = 16,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Left,
                Visible = not IsCompact,
                Parent = ButtonHolder,
            })

            if Icon then
                TabIcon = Library:CreateIcon(Icon, {
                    ImageColor3 = Icon.Custom and "WhiteColor" or "AccentColor",
                    ImageTransparency = 0.5,
                    Size = UDim2.fromScale(1, 1),
                    SizeConstraint = IsCompact and Enum.SizeConstraint.RelativeXY or Enum.SizeConstraint.RelativeYY,
                    Parent = ButtonHolder,
                })
            end

            table.insert(Library.TabButtons, {
                Label = TabLabel,
                Padding = ButtonPadding,
                Icon = TabIcon,
            })

            --// Tab Container \\--
            TabContainer = New("Frame", {
                BackgroundTransparency = 1,
                Position = UDim2.fromScale(0, 0),
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                Parent = Container,
            })
        end

        --// Tab Table \\--
        local Tab = {
            Name = Name,
            Description = Description,
            IsCustomTab = true,

            Tooltip = Tooltip,
            TooltipTable = nil,

            Connections = {},
            Destroyed = false,

            Window = Window,
            Button = TabButton,
            Container = TabContainer,
            Sides = {},

            Groupboxes = {},
            Tabboxes = {},
            DependencyGroupboxes = {},
        }

        function Tab:RefreshSides() end
        function Tab:Resize() end
        function Tab:UpdateCorners() end

        function Tab:Hover(Hovering)
            if Library.ActiveTab == Tab then
                return
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = Hovering and 0.25 or 0.5,
            }):Play()
            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = Hovering and 0.25 or 0.5 })
            end
        end

        function Tab:Show()
            if Library.ActiveTab == Tab then
                return
            end

            if Library.ActiveTab then
                Library.ActiveTab:Hide()
            end

            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 0,
            }):Play()

            if TabIndicator then
                TweenService:Create(TabIndicator, Library.TweenInfo, {
                    BackgroundTransparency = 0,
                }):Play()
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0,
            }):Play()

            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = 0 })
            end

            Library:PlayTabAnimation(Tab, true)

            if Description then
                Window:ShowTabInfo(Name, Description)
            end

            Library.ActiveTab = Tab

            if Library.Searching then
                Library:UpdateSearch(Library.SearchText)
            end
        end

        function Tab:Hide()
            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 1,
            }):Play()

            if TabIndicator then
                TweenService:Create(TabIndicator, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                }):Play()
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0.5,
            }):Play()

            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = 0.5 })
            end

            Library:PlayTabAnimation(Tab, false)
            Window:HideTabInfo()

            Library.PreviousTab = Tab
            Library.ActiveTab = nil
        end

        function Tab:SetVisible(Visible: boolean)
            TabButton.Visible = Visible

            if not Visible and Library.ActiveTab == Tab then
                Tab:Hide()
            end
        end

        function Tab:SetOrder(NewOrder: number)
            Order = NewOrder
            TabButton.LayoutOrder = Order
        end

        function Tab:SetTooltip(Text: string?)
            Tab.Tooltip = Text

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            if typeof(Text) == "string" then
                Tab.TooltipTable = Library:AddTooltip(Text, nil, TabButton)
            end
        end

        function Tab:Destroy()
            Tab.Destroyed = true

            if Tab.Connections then
                for _, Connection in Tab.Connections do
                    Connection:Disconnect()
                end
            end

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            if Library.ActiveTab == Tab then
                Tab:Hide()
            end

            if TabContainer then
                TabContainer:Destroy()
            end

            if TabButton then
                for Index, Entry in Library.TabButtons do
                    if typeof(Entry) == "table" and Entry.Button == TabButton then
                        table.remove(Library.TabButtons, Index)
                        break
                    end
                end

                TabButton:Destroy()
            end

            Library.Tabs[Name] = nil
        end

        --// Execution \\--
        if typeof(Tooltip) == "string" then
            Tab.TooltipTable = Library:AddTooltip(Tooltip, nil, TabButton)
        end

        if not Library.ActiveTab then
            Tab:Show()
        end

        table.insert(Tab.Connections, TabButton.MouseEnter:Connect(function()
            Tab:Hover(true)
        end))
        table.insert(Tab.Connections, TabButton.MouseLeave:Connect(function()
            Tab:Hover(false)
        end))
        table.insert(Tab.Connections, TabButton.MouseButton1Click:Connect(Tab.Show))

        Library.Tabs[Name] = Tab

        return TabContainer, Tab
    end

    function Window:AddDialog(Idx, Info)
        Info = Library:Validate(Info, Templates.Dialog)

        local DialogFrame
        local DialogOverlay
        local DialogContainer
        local ButtonsHolder
        local FooterButtonsList = {}

        DialogOverlay = New("TextButton", {
            AutoButtonColor = false,
            BackgroundColor3 = "DarkColor",
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = "",
            Active = false,
            ZIndex = 9000,
            Visible = true,
            Parent = MainFrame,
        })
        TweenService:Create(DialogOverlay, Library.TweenInfo, {
            BackgroundTransparency = 0.5,
        }):Play()

        DialogFrame = New("TextButton", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = "BackgroundColor",
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(300, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 1,
            Parent = DialogOverlay,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = DialogFrame,
            })
        )
        Library:AddOutline(DialogFrame)

        local InnerContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            ZIndex = 2,
            Parent = DialogFrame,
        })
        local DialogScale = New("UIScale", {
            Scale = 0.95,
            Parent = DialogFrame,
        })
        TweenService:Create(DialogScale, Library.TweenInfo, {
            Scale = 1
        }):Play()
        local _InnerPadding = New("UIPadding", {
            PaddingBottom = UDim.new(0, 15),
            PaddingLeft = UDim.new(0, 15),
            PaddingRight = UDim.new(0, 15),
            PaddingTop = UDim.new(0, 15),
            Parent = InnerContainer,
        })
        local _InnerLayout = New("UIListLayout", {
            Padding = UDim.new(0, 10),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = InnerContainer,
        })

        local HeaderContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 1,
            ZIndex = 2,
            Parent = InnerContainer,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = HeaderContainer,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 5),
            Parent = HeaderContainer,
        })

        local TitleRow = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 20),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 1,
            ZIndex = 2,
            Parent = HeaderContainer,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 6),
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = TitleRow,
        })

        if Info.Icon then
            local ParsedIcon = Library:GetCustomIcon(Info.Icon)
            if ParsedIcon then
                Library:CreateIcon(ParsedIcon, {
                    Size = UDim2.fromOffset(16, 16),
                    ImageColor3 = Info.TitleColor or "FontColor",
                    LayoutOrder = 1,
                    ZIndex = 2,
                    Parent = TitleRow,
                })
            end
        end

        local TitleLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = Info.Title,
            TextSize = 18,
            TextColor3 = Info.TitleColor or "FontColor",
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = 2,
            ZIndex = 2,
            Parent = TitleRow,
        })

        local DescriptionLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 14),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = Info.Description,
            TextSize = 14,
            TextTransparency = Info.DescriptionColor and 0 or 0.2,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = Info.DescriptionColor or "FontColor",
            TextWrapped = true,
            LayoutOrder = 2,
            ZIndex = 2,
            Parent = HeaderContainer,
        })

        DialogContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 4,
            ZIndex = 2,
            Parent = InnerContainer,
        })
        local _DialogContainerLayout = New("UIListLayout", {
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = DialogContainer,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 5),
            Parent = DialogContainer,
        })

        local _Sep2 = New("Frame", {
            BackgroundColor3 = "OutlineColor",
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 1),
            LayoutOrder = 5,
            ZIndex = 2,
            Parent = InnerContainer,
        })

        ButtonsHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 6,
            ZIndex = 2,
            Parent = InnerContainer,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            Wraps = true,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = ButtonsHolder,
        })
        New("UIPadding", {
            PaddingTop = UDim.new(0, 5),
            Parent = ButtonsHolder,
        })

        local Dialog = {
            Destroyed = false,
            Elements = {},
            Container = DialogContainer,
            OutsideClickDismiss = Info.OutsideClickDismiss,
        }

        function Dialog:Resize()
            local MaxWidth = (MainFrame.AbsoluteSize.X / Library.DPIScale) * 0.75
            local MinWidth = 400

            local TotalButtonWidth = 0
            local ButtonCount = 0
            local HasButtons = false

            for _, BtnWrap in FooterButtonsList do
                HasButtons = true
                ButtonCount = ButtonCount + 1
                TotalButtonWidth = TotalButtonWidth + BtnWrap.Container.Size.X.Offset
            end

            local TargetWidth = MinWidth
            if HasButtons then
                local RequiredWidth = TotalButtonWidth + ((ButtonCount - 1) * 8) + 30
                TargetWidth = math.max(MinWidth, math.min(RequiredWidth, MaxWidth))
            end

            DialogFrame.Size = UDim2.fromOffset(TargetWidth, 0)

            local _DescX, DescY = Library:GetTextBounds(DescriptionLabel.Text, Library.Scheme.Font, 14, TargetWidth - 30)
            DescriptionLabel.Size = UDim2.new(1, 0, 0, DescY)

            local HasElements = false
            for _, v in DialogContainer:GetChildren() do
                if not v:IsA("UIListLayout") and not v:IsA("UIPadding") then
                    HasElements = true
                    break
                end
            end
            DialogContainer.Visible = HasElements

            ButtonsHolder.Visible = HasButtons
            _Sep2.Visible = HasButtons
        end

        function Dialog:SetTitle(Title)
            TitleLabel.Text = Title
            Dialog:Resize()
        end

        function Dialog:SetDescription(Description)
            DescriptionLabel.Text = Description
            Dialog:Resize()
        end

        function Dialog:Dismiss()
            if Dialog.Destroyed then
                return
            end

            Dialog.Destroyed = true

            if Library.ActiveDialog == Dialog then
                Library.ActiveDialog = nil
            end

            for Index = #Dialog.Elements, 1, -1 do
                local Element = Dialog.Elements[Index]
                if Element and Element.Destroy then
                    Element:Destroy()
                end
            end
            table.clear(Dialog.Elements)

            local CloseTween = TweenService:Create(DialogScale, Library.TweenInfo, { Scale = 0.95 })
            TweenService:Create(DialogOverlay, Library.TweenInfo, { BackgroundTransparency = 1 }):Play()
            CloseTween:Play()

            task.delay(Library.TweenInfo.Time, function()
                DialogOverlay:Destroy()
            end)
            Library.Dialogues[Idx] = nil
        end

        DialogOverlay.MouseButton1Click:Connect(function()
            if Info.OutsideClickDismiss then
                Dialog:Dismiss()
            end
        end)

        function Dialog:RemoveFooterButton(ButtonIdx)
            if FooterButtonsList[ButtonIdx] then
                FooterButtonsList[ButtonIdx].Container:Destroy()
                FooterButtonsList[ButtonIdx] = nil
            end
        end

        function Dialog:SetButtonDisabled(ButtonIdx, Disabled)
            if FooterButtonsList[ButtonIdx] and type(FooterButtonsList[ButtonIdx].SetDisabled) == "function" then
                FooterButtonsList[ButtonIdx]:SetDisabled(Disabled)
            end
        end

        function Dialog:SetButtonOrder(ButtonIdx, Order)
            if FooterButtonsList[ButtonIdx] and FooterButtonsList[ButtonIdx].Container then
                FooterButtonsList[ButtonIdx].Container.LayoutOrder = Order
            end
        end

        function Dialog:AddFooterButton(ButtonIdx, ButtonInfo)
            Dialog:RemoveFooterButton(ButtonIdx)

            local WaitTime = ButtonInfo.WaitTime or 0

            local ButtonContainer = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromOffset(0, 26),
                LayoutOrder = ButtonInfo.Order or 0,
                ZIndex = 2,
                Parent = ButtonsHolder,
            })

            local BtnColor = "MainColor"
            local BtnOutline = "OutlineColor"
            local Variant = ButtonInfo.Variant or "Primary"

            if Variant == "Primary" then
                BtnColor = "FontColor"
                BtnOutline = "FontColor"
            elseif Variant == "Secondary" then
                BtnColor = "MainColor"
                BtnOutline = "OutlineColor"
            elseif Variant == "Destructive" then
                BtnColor = "DestructiveColor"
                BtnOutline = "DestructiveColor"
            elseif Variant == "Ghost" then
                BtnColor = "BackgroundColor"
                BtnOutline = "BackgroundColor"
            end

            local TextBtn = New("TextButton", {
                BackgroundColor3 = BtnColor,
                BorderColor3 = BtnOutline,
                BackgroundTransparency = WaitTime > 0 and 0.5 or 0,
                Size = UDim2.fromOffset(0, 26),
                Text = "",
                AutoButtonColor = false,
                ZIndex = 2,
                Parent = ButtonContainer,
            })
            Library:AddOutline(TextBtn)
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = TextBtn
                })
            )

            local _BtnPadding = New("UIPadding", {
                PaddingLeft = UDim.new(0, 15),
                PaddingRight = UDim.new(0, 15),
                Parent = TextBtn,
            })

            local TextColor = Library.Scheme.FontColor
            if Variant == "Primary" then
                TextColor = Library.Scheme.BackgroundColor
            elseif Variant == "Destructive" then
                TextColor = Color3.new(1, 1, 1)
            end

            local BtnLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = ButtonInfo.Title or ButtonIdx,
                TextColor3 = TextColor,
                TextTransparency = WaitTime > 0 and 0.5 or 0,
                TextSize = 14,
                ZIndex = 2,
                Parent = TextBtn,
            })

            local LabelX, _ = Library:GetTextBounds(BtnLabel.Text, Library.Scheme.Font, 14, 250)
            ButtonContainer.Size = UDim2.fromOffset(LabelX + 30, 26)
            TextBtn.Size = UDim2.fromOffset(LabelX + 30, 26)

            local ProgressBar
            if WaitTime > 0 then
                ProgressBar = New("Frame", {
                    BackgroundColor3 = "AccentColor",
                    BorderSizePixel = 0,
                    Position = UDim2.new(0, 0, 1, -2),
                    Size = UDim2.new(0, 0, 0, 2),
                    ZIndex = 2,
                    Parent = TextBtn,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, Library.CornerRadius),
                        Parent = ProgressBar
                    })
                )
            end

            local IsActive = WaitTime <= 0

            local ButtonWrap = {
                Container = ButtonContainer,
                SetDisabled = function(self, Disabled)
                    IsActive = not Disabled
                    if Disabled then
                        TweenService:Create(TextBtn, Library.TweenInfo, { BackgroundTransparency = 0.5 }):Play()
                        TweenService:Create(BtnLabel, Library.TweenInfo, { TextTransparency = 0.5 }):Play()
                    else
                        TweenService:Create(TextBtn, Library.TweenInfo, { BackgroundTransparency = 0 }):Play()
                        TweenService:Create(BtnLabel, Library.TweenInfo, { TextTransparency = 0 }):Play()
                    end
                end
            }

            local ActiveColor = typeof(BtnColor) == "Color3" and BtnColor or Library.Scheme[BtnColor]
            local HoverColor = Variant == "Ghost" and Library.Scheme.MainColor or Library:GetBetterColor(ActiveColor, 10)

            TextBtn.MouseEnter:Connect(function()
                if not IsActive then return end
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = HoverColor
                }):Play()
            end)
            TextBtn.MouseLeave:Connect(function()
                if not IsActive then return end
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = ActiveColor
                }):Play()
            end)

            TextBtn.MouseButton1Click:Connect(function()
                if not IsActive then return end
                if ButtonInfo.Callback then
                    ButtonInfo.Callback(Dialog)
                end
                if Info.AutoDismiss then
                    Dialog:Dismiss()
                end
            end)

            if WaitTime > 0 then
                TweenService:Create(ProgressBar, TweenInfo.new(WaitTime, Enum.EasingStyle.Linear), {
                    Size = UDim2.new(1, 0, 0, 2)
                }):Play()

                task.delay(WaitTime, function()
                    ButtonWrap:SetDisabled(false)
                    if ProgressBar then
                        TweenService:Create(ProgressBar, Library.TweenInfo, {
                            BackgroundTransparency = 1
                        }):Play()
                    end
                end)
            end

            FooterButtonsList[ButtonIdx] = ButtonWrap
        end

        for BIdx, BInfo in Info.FooterButtons do
            if type(BIdx) == "number" and BInfo.Id then BIdx = BInfo.Id end
            Dialog:AddFooterButton(BIdx, BInfo)
        end

        setmetatable(Dialog, BaseGroupbox)
        Library.Dialogues[Idx] = Dialog

        Dialog:Resize()

        Library.ActiveDialog = Dialog
        return Dialog
    end

    function Window:Toggle(Value: boolean?)
        if Fading then
            return
        end

        if Library.ActiveLoading then
            if Value == true then
                return
            end

            if not Library.Toggled then
                return
            end
        end

        if typeof(Value) == "boolean" then
            Library.Toggled = Value
        else
            Library.Toggled = not Library.Toggled
        end

        if Library.Animations and Library.Animations.ToggleWindow == true then
            local Toggled = Library.Toggled
            Fading = true

            local FadeGroup = New("CanvasGroup", {
                BackgroundTransparency = 1,
                GroupTransparency = Toggled and 1 or 0,
                Name = "MainFade",
                Size = UDim2.fromScale(1, 1),
                ZIndex = MainFrame.ZIndex,
                Parent = ScreenGui,
            })

            MainFrame.Visible = true
            MainFrame.Parent = FadeGroup

            task.spawn(function()
                RunService.Heartbeat:Wait()
                RunService.Heartbeat:Wait()

                TweenService:Create(FadeGroup, Library.WindowAnimationInfo, { GroupTransparency = Toggled and 0 or 1 }):Play()
                task.wait(Library.WindowAnimationInfo.Time)

                Fading = false
                if Library.Unloaded then
                    return
                end

                MainFrame.Visible = Library.Toggled
                MainFrame.Parent = ScreenGui
                FadeGroup:Destroy()
            end)
        else
            MainFrame.Visible = Library.Toggled
        end

        if WindowInfo.UnlockMouseWhileOpen then
            ModalElement.Modal = Library.Toggled
        end

        if Library.Toggled and not Library.IsMobile then
            local ShowCursorBinding = Library.ShowCursorBinding
            Library.OriginalMouseIconEnabled = UserInputService.MouseIconEnabled

            pcall(function() RunService:UnbindFromRenderStep(ShowCursorBinding) end)
            RunService:BindToRenderStep(ShowCursorBinding, Enum.RenderPriority.Last.Value, function()
                UserInputService.MouseIconEnabled = not Library.ShowCustomCursor

                Cursor.Position = UDim2.fromOffset(Mouse.X, Mouse.Y)
                Cursor.Visible = Library.ShowCustomCursor

                if Library.Unloaded == true or not (Library.Toggled and ScreenGui and ScreenGui.Parent) then
                    RestoreMouseIcon()
                end
            end)
        elseif not Library.Toggled then
            RestoreMouseIcon()
            TooltipLabel.Visible = false

            CloseMenus()
        end
    end

    function Library:Toggle(Value: boolean?)
        return Window:Toggle(Value)
    end

    if WindowInfo.EnableSidebarResize then
        local Threshold = (WindowInfo.MinSidebarWidth + WindowInfo.SidebarCompactWidth) * WindowInfo.SidebarCollapseThreshold
        local StartPos, StartWidth
        local Dragging = false
        local Changed

        local SidebarGrabber = New("TextButton", {
            AnchorPoint = Vector2.new(0.5, 0),
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0.5, 0),
            Size = UDim2.new(0, 8, 1, 0),
            Text = "",
            Parent = DividerLine,
        })
        SidebarGrabber.MouseEnter:Connect(function()
            TweenService:Create(DividerLine, Library.TweenInfo, {
                BackgroundColor3 = Library:GetLighterColor(Library.Scheme.OutlineColor),
            }):Play()
        end)
        SidebarGrabber.MouseLeave:Connect(function()
            if Dragging then
                return
            end
            TweenService:Create(DividerLine, Library.TweenInfo, {
                BackgroundColor3 = Library.Scheme.OutlineColor,
            }):Play()
        end)

        SidebarGrabber.InputBegan:Connect(function(Input: InputObject)
            if not IsClickInput(Input) then
                return
            end

            Library.CantDragForced = true

            StartPos = Input.Position
            StartWidth = Window:GetSidebarWidth()
            Dragging = true

            Changed = Input.Changed:Connect(function()
                if Input.UserInputState ~= Enum.UserInputState.End then
                    return
                end

                Library.CantDragForced = false
                TweenService:Create(DividerLine, Library.TweenInfo, {
                    BackgroundColor3 = Library.Scheme.OutlineColor,
                }):Play()

                Dragging = false
                if Changed and Changed.Connected then
                    Changed:Disconnect()
                    Changed = nil
                end
            end)
        end)

        Library:GiveSignal(UserInputService.InputChanged:Connect(function(Input: InputObject)
            if not Library.Toggled or not (ScreenGui and ScreenGui.Parent) then
                Dragging = false
                if Changed and Changed.Connected then
                    Changed:Disconnect()
                    Changed = nil
                end

                return
            end

            if Dragging and IsHoverInput(Input) then
                local Delta = Input.Position - StartPos
                local Width = StartWidth + Delta.X

                if WindowInfo.DisableCompactingSnap then
                    Window:SetSidebarWidth(Width)
                    return
                end

                if Width > Threshold then
                    Window:SetSidebarWidth(math.max(Width, WindowInfo.MinSidebarWidth))
                else
                    Window:SetSidebarWidth(WindowInfo.SidebarCompactWidth)
                end
            end
        end))
    end

    Window:SetAlwaysOnTop(WindowInfo.AlwaysOnTop)
    if WindowInfo.EnableCompacting and WindowInfo.SidebarCompacted then
        Window:SetSidebarWidth(WindowInfo.SidebarCompactWidth)
    end
    if WindowInfo.AutoShow and not Library.ActiveLoading then
        task.spawn(Library.Toggle)
    end

    if Library.IsMobile then
        local ToggleButton = Library:AddDraggableButton("Toggle", function()
            Library:Toggle()
        end, true)

        local LockButton = Library:AddDraggableButton("Lock", function(self)
            Library.CantDragForced = not Library.CantDragForced
            self:SetText(Library.CantDragForced and "Unlock" or "Lock")
        end, true)

        if WindowInfo.MobileButtonsSide == "Right" then
            ToggleButton.Button.AnchorPoint = Vector2.new(1, 0)
            ToggleButton.Button.Position = UDim2.new(1, -6, 0, 6)

            LockButton.Button.AnchorPoint = Vector2.new(1, 0)
            LockButton.Button.Position = UDim2.new(1, -(ToggleButton.Button.Size.X.Offset + 12), 0, 6)
        else
            ToggleButton.Button.AnchorPoint = Vector2.new(0, 0)
            ToggleButton.Button.Position = UDim2.fromOffset(6, 6)

            LockButton.Button.AnchorPoint = Vector2.new(0, 0)
            LockButton.Button.Position = UDim2.fromOffset(ToggleButton.Button.Size.X.Offset + 12, 6)
        end

        if WindowInfo.ShowMobileButtons == false then
            ToggleButton.Button.Visible = false
            LockButton.Button.Visible = false
        end
    end

    --// Execution \\--
    Library:GiveSignal(SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        Library:UpdateSearch(SearchBox.Text)
    end))

    Library:GiveSignal(UserInputService.InputBegan:Connect(function(Input: InputObject)
        if Library.Unloaded then
            return
        end

        if Input.KeyCode == Enum.KeyCode.Escape then
            -- Releasing focus from a text input takes priority and never toggles the window --
            local FocusedBox = UserInputService:GetFocusedTextBox()
            if FocusedBox then
                FocusedBox:ReleaseFocus()
                return
            end

            -- Dismiss the topmost dialog before closing any open menu --
            if Library.ActiveDialog and Library.ActiveDialog.OutsideClickDismiss ~= false then
                Library.ActiveDialog:Dismiss()
                return
            end

            if CurrentMenu then
                CurrentMenu:Close()
                return
            end

            return
        end

        if UserInputService:GetFocusedTextBox() then
            return
        end

        if Input.KeyCode == Library.ToggleKeybind then
            Library:Toggle()
        end
    end))

    Library:GiveSignal(UserInputService.WindowFocused:Connect(function()
        Library.IsRobloxFocused = true
    end))
    Library:GiveSignal(UserInputService.WindowFocusReleased:Connect(function()
        Library.IsRobloxFocused = false
    end))

    Window.MainFrame = MainFrame
    Library.Window = Window
    Library:SetupExtras({
        Window = Window,
        MainFrame = MainFrame,
        Tabs = Tabs,
        Container = Container,
        DividerLine = DividerLine,
        TitleHolder = TitleHolder,
    })

    if WindowInfo.Seasonal ~= false then
        CreateSeasonalDecor(MainFrame)
    end

    if WindowInfo.Mascot then
        -- Option names are matched case-insensitively (MascotScream / Mascotscream ...).
        local function Opt(Name)
            local Want = Name:lower()
            for Key, Value in pairs(WindowInfo) do
                if typeof(Key) == "string" and Key:lower() == Want and Value ~= "" and Value ~= nil then
                    return Value
                end
            end
            return nil
        end
        local Interact = Opt("MascotInteract")
        Library.MascotInteract = (Interact == true or Interact == "true")
        CreateMascots(MainFrame, Container, TopBar, Tabs, {
            Scream = Opt("MascotScream"), Hit = Opt("MascotHit"), Slip = Opt("MascotSlipSound"),
            Talk = Opt("MascotTalkSound"), Fight = Opt("MascotFightSound"),
            BallAngry = Opt("MascotBallAngrySound"), FightAngry = Opt("MascotFightAngrySound"),
        })
        task.spawn(function()
            repeat task.wait(0.1) until MainFrame.Visible or Library.Unloaded
            task.wait(0.75)
            Library.MascotStartupReady = true
        end)
    end

    return Window
end

function Library:CreateLoading(LoadingInfo)
    if Library.ActiveLoading then
        warn("Loading GUI already exists, you cannot create multiple Loading GUIs.")
        return Library.ActiveLoading
    end

    LoadingInfo = Library:Validate(LoadingInfo, Templates.Loading)

    local Loading = {
        CurrentStep = LoadingInfo.CurrentStep,
        TotalSteps = LoadingInfo.TotalSteps,

        ShowSidebar = LoadingInfo.ShowSidebar,
        AutoResizeHeight = LoadingInfo.AutoResizeHeight,
        AlwaysOnTop = LoadingInfo.AlwaysOnTop,

        IsError = false,
        Destroyed = false,

        WindowWidth = LoadingInfo.WindowWidth,
        WindowHeight = LoadingInfo.WindowHeight,
        BaseWindowHeight = LoadingInfo.WindowHeight,
        WindowErrorHeight = LoadingInfo.WindowHeight,

        ContentWidth = LoadingInfo.ContentWidth,
        SidebarWidth = LoadingInfo.SidebarWidth,
    }

    --// ScreenGui \\--
    local ScreenGui = New("ScreenGui", {
        Name = "ObsidianLoading",
        DisplayOrder = 999,
        ResetOnSpawn = false
    })
    ParentUI(ScreenGui)
    Loading.ScreenGui = ScreenGui
    SetAlwaysOnTop(ScreenGui, LoadingInfo.AlwaysOnTop)

    ScreenGui.DescendantRemoving:Connect(function(Instance)
        task.defer(function()
            if Instance.Parent and Instance:IsDescendantOf(ScreenGui) then
                return
            end

            Library:RemoveFromRegistry(Instance)
        end)
    end)

    --// Main Frame \\--
    local MainFrame = New("TextButton", {
        Name = "Main",
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = function()
            return Library:GetBetterColor(Library.Scheme.BackgroundColor, -1)
        end,
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(Loading.ShowSidebar and (Loading.ContentWidth + Loading.SidebarWidth) or Loading.WindowWidth, Loading.WindowHeight),
        ClipsDescendants = true,
        Text = "",
        AutoButtonColor = false,
        Parent = ScreenGui,
    })
    Library:AddOutline(MainFrame)
    table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius), Parent = MainFrame }))

    local MainScale = New("UIScale", {
        Scale = Library.IsMobile and 0.8 or 1,
        Parent = MainFrame
    })
    table.insert(Library.Scales, MainScale)
    Library.ScalesOffset[MainScale] = Library.IsMobile and 0.2 or 0

    --// Layout Containers \\--
    local Container = New("Frame", {
        Name = "Content",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(0, Loading.ContentWidth, 1, 0),
        Parent = MainFrame,
    })

    local SideBar = New("Frame", {
        Name = "SideBar",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(Loading.ContentWidth, 0),
        Size = UDim2.new(0, Loading.ShowSidebar and Loading.SidebarWidth or 0, 1, 0),
        ClipsDescendants = true,
        Visible = Loading.ShowSidebar,
        Parent = MainFrame,
    })
    local SidebarCorner = New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius), Parent = SideBar })
    table.insert(Library.Corners, SidebarCorner)

    Library:AddOutline(SideBar)

    local SidebarDivider = New("Frame", {
        BackgroundColor3 = "OutlineColor",
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(0, 1, 1, 0),
        Visible = Loading.ShowSidebar,
        Parent = SideBar,
    })

    --// Top Bar \\--
    local TopBar = New("Frame", {
        Name = "TopBar",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 48),
        ZIndex = 2,
        Parent = Container,
    })
    Library:MakeDraggable(MainFrame, TopBar, true, true)

    local TitleHolder = New("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0),
        Parent = TopBar,
    })
    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 6),
        Parent = TitleHolder,
    })
    New("UIPadding", {
        PaddingLeft = UDim.new(0, 12),
        Parent = TitleHolder,
    })

    if LoadingInfo.Icon then
        Library:CreateIcon(Library:GetCustomIcon(LoadingInfo.Icon), {
            Size = LoadingInfo.IconSize,
            Parent = TitleHolder,
        })
    else
        New("TextLabel", {
            BackgroundTransparency = 1,
            Size = LoadingInfo.IconSize,
            Text = LoadingInfo.Title:sub(1, 1),
            TextScaled = true,
            Visible = false,
            Parent = TitleHolder,
        })
    end

    local LoadingIconWidth = LoadingInfo.Icon and (LoadingInfo.IconSize.X.Offset + 6) or 0
    local LoadingMaxWidth = math.max(0, (TitleHolder.AbsoluteSize.X / Library.DPIScale) - LoadingIconWidth - 12)
    local LoadingTitleWidth = math.min(
        Library:GetTextBounds(LoadingInfo.Title, Library.Scheme.Font, 20),
        LoadingMaxWidth
    )
    local _WindowTitle = New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(0, LoadingTitleWidth, 1, 0),
        Text = LoadingInfo.Title,
        TextSize = 20,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        Parent = TitleHolder,
    })

    Library:MakeLine(Container, {
        Position = UDim2.fromOffset(0, 48),
        Size = UDim2.new(1, 0, 0, 1),
    })

    --// Loading Content Elements \\--
    local InnerContent = New("Frame", {
        Name = "InnerContent",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 49),
        Size = UDim2.new(1, 0, 1, -49),
        Parent = Container,
    })

    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 12),
        Parent = InnerContent,
    })

    local IconHolder = New("Frame", {
        Name = "IconHolder",
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(64, 64),
        Parent = InnerContent,
    })

    local LoadingIcon = Library:CreateIcon(Library:GetCustomIcon(LoadingInfo.LoadingIcon), {
        Name = "LoaderIcon",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
        ImageColor3 = LoadingInfo.LoadingIconColor or ((LoadingInfo.LoadingIcon == Templates.Loading.LoadingIcon) and "AccentColor" or "WhiteColor"),
        Parent = IconHolder,
    })

    local RotationTween
    if LoadingInfo.LoadingIconTweenTime > 0 then
        RotationTween = TweenService:Create(
            LoadingIcon,
            TweenInfo.new(LoadingInfo.LoadingIconTweenTime, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1),
            { Rotation = 360 }
        )
        RotationTween:Play()
    end

    local MessageLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        AutomaticSize = Loading.AutoResizeHeight and Enum.AutomaticSize.Y or Enum.AutomaticSize.XY,
        Size = Loading.AutoResizeHeight and UDim2.new(1, -60, 0, 0) or UDim2.fromOffset(0, 0),
        Text = "",
        TextSize = 18,
        TextWrapped = Loading.AutoResizeHeight,
        Parent = InnerContent,
    })

    local DescriptionLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        AutomaticSize = Loading.AutoResizeHeight and Enum.AutomaticSize.Y or Enum.AutomaticSize.XY,
        Size = Loading.AutoResizeHeight and UDim2.new(1, -60, 0, 0) or UDim2.fromOffset(0, 0),
        Text = "",
        TextSize = 14,
        TextTransparency = 0.5,
        TextWrapped = Loading.AutoResizeHeight,
        Parent = InnerContent,
    })

    --// Progress Bar \\--
    local SliderBar = New("Frame", {
        BackgroundColor3 = "MainColor",
        Size = UDim2.new(0.7, 0, 0, 15),
        Parent = InnerContent,
    })
    Library:AddOutline(SliderBar)
    table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius / 2), Parent = SliderBar }))

    local SliderFill = New("Frame", {
        BackgroundColor3 = "AccentColor",
        BorderSizePixel = 0,
        Size = UDim2.fromScale(0, 1),
        Parent = SliderBar,
    })
    table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius / 2), Parent = SliderFill }))

    local ProgressLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Text = "",
        TextSize = 14,
        ZIndex = 2,
        Parent = SliderBar,
    })
    New("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
        Color = GetTextStrokeColor,
        LineJoinMode = Enum.LineJoinMode.Miter,
        Parent = ProgressLabel,
    })

    --// Sidebar Object \\--
    local SidebarScrolling = New("ScrollingFrame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Size = UDim2.fromScale(1, 1),
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = "OutlineColor",
        Parent = SideBar,
    })
    local SidebarList = New("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = SidebarScrolling,
    })
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 12),
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        PaddingTop = UDim.new(0, 12),
        Parent = SidebarScrolling,
    })

    local SidebarObject = {
        Elements = {},
        DependencyBoxes = {},
        Tabboxes = {},

        BoxHolder = SidebarScrolling,
        Container = SidebarScrolling,

        Resize = function(self)
            SidebarScrolling.CanvasSize = UDim2.fromOffset(0, SidebarList.AbsoluteContentSize.Y + 24)
        end,
        Tab = {
            Elements = {},
            DependencyBoxes = {},
            DependencyGroupboxes = {},
            Tabboxes = {},
        },
    }

    SidebarList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        SidebarObject:Resize()
    end)

    setmetatable(SidebarObject, BaseGroupbox)
    Loading.Sidebar = SidebarObject

    --// Error Frame \\--
    local ErrorFrame = New("Frame", {
        Name = "Error",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 49),
        Size = UDim2.new(1, 0, 1, -49),
        ClipsDescendants = true,
        Visible = false,
        Parent = Container,
    })

    local _ErrorTitle = New("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(15, 15),
        Size = UDim2.new(1, -30, 0, 18),
        Text = "Error",
        TextColor3 = "RedColor",
        TextSize = 18,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = ErrorFrame,
    })

    local ErrorLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(15, 39),
        Size = UDim2.new(1, -30, 1, -90),
        Text = "Error Message",
        TextSize = 14,
        TextTransparency = 0.2,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        Parent = ErrorFrame,
    })

    local ErrorButtonsDivider = New("Frame", {
        BackgroundColor3 = "OutlineColor",
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 1, -48),
        Size = UDim2.new(1, -30, 0, 1),
        Visible = false,
        Parent = ErrorFrame,
    })

    local ErrorButtonsHolder = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 1),
        BackgroundTransparency = 1,
        Position = UDim2.new(0.5, 0, 1, 0),
        Size = UDim2.new(1, 0, 0, 42),
        Visible = false,
        Parent = ErrorFrame,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 8),
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = ErrorButtonsHolder,
    })
    New("UIPadding", {
        PaddingTop = UDim.new(0, 5),
        PaddingBottom = UDim.new(0, 15),
        PaddingRight = UDim.new(0, 15),
        Parent = ErrorButtonsHolder,
    })

    function Loading:UpdateLayout()
        if Loading.IsError then
            Loading:RecalculateErrorHeight()
        end

        local ShowSidebar = Loading.ShowSidebar
        local FinalWidth = ShowSidebar and (Loading.ContentWidth + Loading.SidebarWidth) or Loading.WindowWidth
        local FinalHeight = Loading.IsError and Loading.WindowErrorHeight or Loading.WindowHeight

        if ShowSidebar then
            SideBar.Visible = true
            SidebarDivider.Visible = true
        end

        TweenService:Create(MainFrame, Library.TweenInfo, { Size = UDim2.fromOffset(FinalWidth, FinalHeight) }):Play()
        TweenService:Create(SideBar, Library.TweenInfo, { Position = UDim2.fromOffset(Loading.ContentWidth, 0), Size = UDim2.new(0, ShowSidebar and Loading.SidebarWidth or 0, 1, 0) }):Play()
        TweenService:Create(Container, Library.TweenInfo, { Size = UDim2.new(0, ShowSidebar and Loading.ContentWidth or Loading.WindowWidth, 1, 0) }):Play()

        if not ShowSidebar then
            task.delay(Library.TweenInfo.Time, function()
                if not Loading.ShowSidebar then
                    SideBar.Visible = false
                    SidebarDivider.Visible = false
                end
            end)
        end
    end

    --// Content Page \\--
    function Loading:RecalculateLoadingHeight()
        if not Loading.AutoResizeHeight then
            return
        end

        local RequiredHeight =
              49 -- TopBar
            + 48 -- Padding
            + InnerContent.UIListLayout.AbsoluteContentSize.Y

        Loading.WindowHeight = math.max(Loading.BaseWindowHeight, RequiredHeight)
    end

    function Loading:SetMessage(Text)
        MessageLabel.Text = Text

        if Loading.AutoResizeHeight then
            Loading:RecalculateLoadingHeight()
            Loading:UpdateLayout()
        end
    end

    function Loading:SetDescription(Text)
        DescriptionLabel.Text = Text

        if Loading.AutoResizeHeight then
            Loading:RecalculateLoadingHeight()
            Loading:UpdateLayout()
        end
    end

    function Loading:SetLoadingIcon(Icon)
        local IconData = Library:GetCustomIcon(Icon)
        assert(IconData, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

        local Replacement = Library:ApplyIcon(LoadingIcon, IconData)
        if Replacement ~= LoadingIcon then
            LoadingIcon = Replacement
            Loading:SetLoadingIconTweenTime(LoadingInfo.LoadingIconTweenTime)
        end
    end

    function Loading:SetLoadingIconTweenTime(TweenTime)
        LoadingInfo.LoadingIconTweenTime = TweenTime

        if RotationTween then
            StopTween(RotationTween, true)
            RotationTween = nil
        end

        if TweenTime > 0 then
            RotationTween = TweenService:Create(
                LoadingIcon,
                TweenInfo.new(TweenTime, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1),
                { Rotation = 360 }
            )
            RotationTween:Play()
        else
            LoadingIcon.Rotation = 0
        end
    end

    function Loading:SetLoadingIconColor(Color)
        SetIconProperties(LoadingIcon, { ImageColor3 = Color })
    end

    function Loading:SetCurrentStep(Step)
        Loading.CurrentStep = math.clamp(Step, 0, Loading.TotalSteps)

        local Progress = Loading.CurrentStep / Loading.TotalSteps
        TweenService:Create(SliderFill, Library.TweenInfo, { Size = UDim2.fromScale(Progress, 1) }):Play()

        ProgressLabel.Text = string.format("%d/%d", Loading.CurrentStep, Loading.TotalSteps)
    end

    function Loading:SetTotalSteps(Steps)
        Loading.TotalSteps = Steps
        Loading:SetCurrentStep(Loading.CurrentStep)
    end

    --// Size \\--
    function Loading:SetWindowHeight(Height)
        Loading.WindowHeight = Height
        Loading:UpdateLayout()
    end

    function Loading:SetWindowWidth(Width)
        Loading.WindowWidth = Width
        Loading:UpdateLayout()
    end

    function Loading:SetContentWidth(Width)
        Loading.ContentWidth = Width
        Loading:UpdateLayout()
    end

    function Loading:SetSidebarWidth(Width)
        Loading.SidebarWidth = Width
        Loading:UpdateLayout()
    end

    --// Sidebar \\--
    function Loading:ShowSidebarPage(Bool)
        Loading.ShowSidebar = Bool
        Loading:UpdateLayout()
    end

    --// Error Page \\--
    function Loading:ShowErrorPage(Enabled)
        Loading.IsError = Enabled
        InnerContent.Visible = not Enabled
        ErrorFrame.Visible = Enabled

        if Loading.ShowSidebar then
            Loading:ShowSidebarPage(not Enabled)
        else
            Loading:UpdateLayout()
        end
    end

    function Loading:RecalculateErrorHeight()
        local TargetWidth = (Loading.ShowSidebar and Loading.ContentWidth or Loading.WindowWidth) - 30
        local _, ErrorY = Library:GetTextBounds(ErrorLabel.Text, Library.Scheme.Font, 14, TargetWidth)

        ErrorLabel.Size = UDim2.new(1, -30, 0, ErrorY)

        local HasButtons = ErrorButtonsHolder.Visible
        local RequiredHeight =
              49                        -- TopBar
            + 15                        -- Padding Top
            + 18                        -- Title Height
            + 6                         -- Padding between Title and Label
            + ErrorY                    -- Label Height
            + 15                        -- Padding between Label and Buttons
            + (HasButtons and 48 or 0)  -- Buttons Area

        Loading.WindowErrorHeight = RequiredHeight -- math.max(Loading.WindowHeight, RequiredHeight)
    end

    function Loading:SetErrorMessage(Text)
        ErrorLabel.Text = Text
        Loading:UpdateLayout()
    end

    function Loading:SetErrorButtons(Buttons)
        assert(typeof(Buttons) == "table", "Buttons must be a table")

        for _, button in ErrorButtonsHolder:GetChildren() do
            if button:IsA("Frame") then
                button:Destroy()
            end
        end

        local HasButtons = GetTableSize(Buttons) > 0
        ErrorButtonsHolder.Visible = HasButtons
        ErrorButtonsDivider.Visible = HasButtons

        for Idx, ButtonInfo in Buttons do
            local ButtonContainer = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromOffset(0, 26),
                Parent = ErrorButtonsHolder,
            })

            local BtnColor = "MainColor"
            local BtnOutline = "OutlineColor"
            local Variant = ButtonInfo.Variant or "Primary"

            if Variant == "Primary" then
                BtnColor = "FontColor"
                BtnOutline = "FontColor"
            elseif Variant == "Secondary" then
                BtnColor = "MainColor"
                BtnOutline = "OutlineColor"
            elseif Variant == "Destructive" then
                BtnColor = "DestructiveColor"
                BtnOutline = "DestructiveColor"
            elseif Variant == "Ghost" then
                BtnColor = "BackgroundColor"
                BtnOutline = "BackgroundColor"
            end

            local TextBtn = New("TextButton", {
                BackgroundColor3 = BtnColor,
                BorderColor3 = BtnOutline,
                Size = UDim2.fromOffset(0, 26),
                Text = "",
                AutoButtonColor = false,
                Parent = ButtonContainer,
            })
            Library:AddOutline(TextBtn)
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = TextBtn
                })
            )

            New("UIPadding", {
                PaddingLeft = UDim.new(0, 15),
                PaddingRight = UDim.new(0, 15),
                Parent = TextBtn,
            })

            local TextColor = Library.Scheme.FontColor
            if Variant == "Primary" then
                TextColor = Library.Scheme.BackgroundColor
            elseif Variant == "Destructive" then
                TextColor = Color3.new(1, 1, 1)
            end

            local BtnLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = ButtonInfo.Title or Idx,
                TextColor3 = TextColor,
                TextSize = 14,
                Parent = TextBtn,
            })

            local LabelX, _ = Library:GetTextBounds(BtnLabel.Text, Library.Scheme.Font, 14, 250)
            ButtonContainer.Size = UDim2.fromOffset(LabelX + 30, 26)
            TextBtn.Size = UDim2.fromOffset(LabelX + 30, 26)

            local ActiveColor = typeof(BtnColor) == "Color3" and BtnColor or Library.Scheme[BtnColor]
            local HoverColor = Variant == "Ghost" and Library.Scheme.MainColor or Library:GetBetterColor(ActiveColor, 10)

            TextBtn.MouseEnter:Connect(function()
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = HoverColor
                }):Play()
            end)
            TextBtn.MouseLeave:Connect(function()
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = ActiveColor
                }):Play()
            end)

            TextBtn.MouseButton1Click:Connect(function()
                if ButtonInfo.Callback then
                    ButtonInfo.Callback(Loading)
                end
            end)
        end

        Loading:UpdateLayout()
    end

    --// Destroy/Continue \\--
    function Loading:Destroy()
        if RotationTween then
            StopTween(RotationTween, true)
            RotationTween = nil
        end

        ScreenGui:Destroy()
        Loading.Destroyed = true
        Library.ActiveLoading = nil

        if Library.Toggle and Library.Toggled == false and Library.Unloaded ~= true then
            Library:Toggle(true)
        end
    end

    Loading.Continue = Loading.Destroy;

    if Library.Toggle and Library.Toggled and Library.Unloaded ~= true then
        Library:Toggle(false)
    end

    Loading:SetCurrentStep(Loading.CurrentStep)

    Library.ActiveLoading = Loading
    return Loading
end

local function OnPlayerChange()
    if Library.Unloaded then
        return
    end

    local PlayerList, ExcludedPlayerList = GetPlayers(), GetPlayers(true)
    for _, Dropdown in Options do
        if Dropdown.Type == "Dropdown" and Dropdown.SpecialType == "Player" then
            Dropdown:SetValues(Dropdown.ExcludeLocalPlayer and ExcludedPlayerList or PlayerList)
        end
    end
end

local function OnTeamChange()
    if Library.Unloaded then
        return
    end

    local TeamList = GetTeams()
    for _, Dropdown in Options do
        if Dropdown.Type == "Dropdown" and Dropdown.SpecialType == "Team" then
            Dropdown:SetValues(TeamList)
        end
    end
end

Library:GiveSignal(Players.PlayerAdded:Connect(OnPlayerChange))
Library:GiveSignal(Players.PlayerRemoving:Connect(OnPlayerChange))

Library:GiveSignal(Teams.ChildAdded:Connect(OnTeamChange))
Library:GiveSignal(Teams.ChildRemoved:Connect(OnTeamChange))

function Library:Unload()
    Library.Unloaded = true

    --// Disconnect connections
    for Index = #Library.Signals, 1, -1 do
        local Connection = table.remove(Library.Signals, Index)

        if Connection and Connection.Connected then
            Connection:Disconnect()
        end
    end

    --// Run Unload Callbacks
    for _ = 1, #Library.UnloadSignals do
        local Callback = table.remove(Library.UnloadSignals, 1)

        if Callback then
            Library:SafeCallback(Callback)
        end
    end

    --// Destroy elements
    for Index = #Library.Tabs, 1, -1 do
        local Tab = table.remove(Library.Tabs, Index)

        if Tab and Tab.Destroy then
            Library:SafeCallback(Tab.Destroy, Tab)
        end
    end

    for Index = #Tooltips, 1, -1 do
        local Tooltip = table.remove(Tooltips, Index)

        if Tooltip and Tooltip.Destroy then
            Library:SafeCallback(Tooltip.Destroy, Tooltip)
        end
    end

    if Library.ActiveLoading then
        Library.ActiveLoading:Destroy()
    end

    if Library.KeybindMenu then
        Library.KeybindMenu:Destroy()
    end

    if ScreenGui then
        ScreenGui:Destroy()
    end

    --// Clear tables
    table.clear(Library.Registry)

    table.clear(Options)
    table.clear(Toggles)
    table.clear(Buttons)
    table.clear(Labels)
    table.clear(Tooltips)

    table.clear(Library.Tabs)
    table.clear(Library.TabButtons)

    table.clear(Library.Scales)
    table.clear(Library.ScalesOffset)

    table.clear(Library.Corners)
    table.clear(Library.SpecificCorners)
    table.clear(Library.ContextMenus)

    table.clear(Library.Notifications)
    table.clear(Library.Dialogues)
    table.clear(Library.DraggableElements)
    table.clear(Library.KeybindToggles)
    table.clear(Library.DependencyBoxes)

    table.clear(ActiveTabTweens)

    Library.Toggle = function(...) end
    Library.ScreenGui = nil
    Library.Floats = nil
    Library.Overlay = nil
    Library.WindowContainer = nil
    Library.KeybindFrame = nil
    Library.KeybindContainer = nil
    Library.KeybindMenu = nil

    getgenv().Library = nil
end

getgenv().Library = Library
return Library
