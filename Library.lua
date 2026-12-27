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
            if Library.MascotWatchWindowGesture then
                Library.MascotWatchWindowGesture(Input)
            end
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
            Groupbox:AddInput(Prefix .. "MascotUser", {
                Text = "Mascot username",
                Placeholder = "Roblox username, press enter",
                Finished = true,
                ClearTextOnFocus = false,
                Callback = function(Value) Api.SetUser(Value) end,
            })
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
        leaf1 = { 252, 518, 72, 72 },
        leaf2 = { 326, 518, 72, 72 },
        leaf3 = { 400, 518, 72, 72 },
        leaf4 = { 0, 628, 72, 72 },
        leaf5 = { 74, 628, 72, 72 },
        leaf6 = { 148, 628, 72, 72 },
        banana = { 288, 628, 80, 56 },
        clump0 = { 370, 628, 56, 40 },
        clump1 = { 428, 628, 56, 40 },
        clump2 = { 0, 702, 56, 40 },
        clump3 = { 58, 702, 56, 40 },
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
                local Path = "Obsidian/assets/season_" .. Name .. "_151df3.png"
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
local function CreateAvatarMascot(Main, Content, Header, Rail, Config)
    local REST_SECONDS = 0.85
    local IDLE_TO_SLEEP = 90   -- seconds seated without interaction before he lies down
    local ZZZ_AFTER = 60       -- seconds asleep before the Z's start floating
    Library.MascotInfo = {Visible=false, X=0, FeetY=0, RX=10, RY=20, Ground=false, Moving=false, Dir=1, Velocity=Vector2.zero}
    local RISE_SECONDS = 0.27
    local Player = Players.LocalPlayer
    if not Player then return end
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
        Hold = nil, Ctx = nil, Ball = nil, Bananas = {}, OverrideId = nil}
    local Rig, Joints, Focus, Distance, RigHeight = nil, {}, Vector3.zero, 10, 5
    local SeatMarker
    local Cfg = Config or {}
    local StartRevenge
    local R15Anims = {Walk="rbxassetid://507777826", Climb="rbxassetid://507765644"}
    local R6Anims = {Walk="rbxassetid://180426354", Climb="rbxassetid://180436334"}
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
    local ScreamIds, HitIds, SlipIds = IdList(Cfg.Scream), IdList(Cfg.Hit), IdList(Cfg.Slip)
    -- Picks one id from the list at random; an empty list plays nothing.
    local function PlayFrom(List, Volume)
        if #List == 0 then return nil end
        local Snd = Instance.new("Sound")
        Snd.SoundId = List[math.random(#List)]
        Snd.Volume = Volume or 1
        Snd.Parent = Pet
        Snd:Play()
        Snd.Ended:Once(function() Snd:Destroy() end)
        task.delay(12, function() if Snd.Parent then Snd:Destroy() end end)
        return Snd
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
    local function SetEmote(Kind, Dur, Extra)
        local E = {Kind=Kind, T=0, Dur=Dur}
        if Extra then for K, V in pairs(Extra) do E[K] = V end end
        S.Emote = E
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
    -- A viewport rig is not stepped by Workspace physics. Each motor has its own
    -- damped angular state, driven by screen-space impulses and drag acceleration.
    local function Knock(Impulse, Strength)
        S.Ragdoll = math.max(S.Ragdoll, Strength or 0.65)
        S.Still = 0
        S.Sleeping = false
        S.Climb, S.ClimbMoving, S.Mode, S.Emote, S.SoftUntil = nil, false, nil, nil, nil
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
        local Change = After-Before
        local Now = os.clock()
        -- Planned hops and wall steps land softly instead of ragdolling him.
        if S.SoftUntil and Now < S.SoftUntil and Change.Magnitude < 1100 then
            if Change.Magnitude > 60 then S.SoftUntil = nil end
            return
        end
        if Change.Magnitude > 260 and Now-(S.LastHit or 0) > 0.35 then
            S.LastHit = Now
            PlayFrom(HitIds, 1)
        end
        if Change.Magnitude > 115 then
            Knock(Change, math.clamp(0.35+Change.Magnitude/900,0.45,1.25))
        end
    end
    local function RailSeat(R, RX, RY, Force)
        if not Rail.Visible or R.R-R.L < 10 or R.B-R.T < 10 or (S.Down and not Force) then return false end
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
                if node.ClipsDescendants and not InRect(point, Rect(node)) then return nil end
            end
            node = node.Parent
        end
        if node == ScreenGui and InRect(point, Rect(ScreenGui), 0) then return point end
        return nil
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
    local function InputPoint(Input)
        if Input and Input.UserInputType == Enum.UserInputType.Touch then
            return Vector2.new(Input.Position.X, Input.Position.Y)
        end
        -- GetMouseLocation counts the top bar, gui positions do not
        return Vector2.new(Mouse.X, Mouse.Y)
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
    Rebuild(Player.Character)
    Library:GiveSignal(Player.CharacterAdded:Connect(function(Character)
        task.delay(0.45, function() if Pet.Parent and Player.Character == Character and not S.OverrideId then Rebuild(Character) end end)
    end))
    Library:GiveSignal(Player.CharacterAppearanceLoaded:Connect(function(Character)
        if Character == Player.Character and Pet.Parent and not S.OverrideId then Rebuild(Character) end
    end))

    -- A rail or header gesture is the only window motion that can shake a seated avatar loose.
    -- Track the initiating pointer so another finger or a late config restore cannot throw him.
    local Gesture
    local function WatchHandle(Input)
        if Gesture or S.Grab or not S.Perch then return end
        if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then return end
        Gesture = {Input=Input, Last=InputPoint(Input), Delta=Vector2.zero}
    end
    -- The window controller explicitly registers window moves, never dock or resize gestures.
    Library.MascotWatchWindowGesture = WatchHandle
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
        Gesture = nil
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
    -- Switch the mascot to any Roblox user (empty = your own avatar).
    local function SetUser(Name)
        Name = tostring(Name or ""):match("^%s*(.-)%s*$")
        if Name == "" then
            S.OverrideId = nil
            Rebuild(Player.Character)
            return
        end
        task.spawn(function()
            local OK, Id = pcall(function() return Players:GetUserIdFromNameAsync(Name) end)
            if not OK or not Id then
                Library:Notify({Title = "Mascot", Description = "No Roblox user named " .. Name, Time = 4})
                return
            end
            S.OverrideId = Id
            Rebuild(nil)
        end)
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
        local Point = overviewSeatPoint()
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
            local point = overviewSeatPoint()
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
    Library:GiveSignal(Pet.InputBegan:Connect(Begin))
    Library:GiveSignal(Pet.MouseEnter:Connect(function() S.LastInteract = os.clock() end))
    Library:GiveSignal(UserInputService.InputChanged:Connect(function(Input)
        if Gesture then
            local IsPointer = Gesture.Input == Input or
                (Gesture.Input.UserInputType == Enum.UserInputType.MouseButton1 and Input.UserInputType == Enum.UserInputType.MouseMovement)
            if IsPointer then
                local P = InputPoint(Input)
                Gesture.Delta = Gesture.Delta + P - Gesture.Last
                Gesture.Last = P
            end
        end
        if S.Grab and (Input == S.Grab or (S.Grab.UserInputType == Enum.UserInputType.MouseButton1 and
                Input.UserInputType == Enum.UserInputType.MouseMovement)) then
            trackPointer(Input)
        end
    end))
    Library:GiveSignal(UserInputService.InputEnded:Connect(function(Input)
        if Gesture and (Input == Gesture.Input or
            (Input.UserInputType == Enum.UserInputType.MouseButton1 and Gesture.Input.UserInputType == Enum.UserInputType.MouseButton1)) then
            Gesture = nil
        end
        Release(Input, true)
    end))
    Library:GiveSignal(UserInputService.WindowFocusReleased:Connect(function()
        Gesture = nil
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
        local Walking = S.Mode == "Walk" and S.Ground and not S.Grab and not S.Down and not S.Rise
            and S.Ragdoll <= 0.05 and S.Perch == nil
        local TargetFacing=Speed*0.55 + math.sin(S.Clock*1.5)*0.055
        if Walking then TargetFacing = S.WalkDir*1.25
        elseif S.Climb then TargetFacing = 0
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
            if E and Shoulder and (E.Kind == "Wave" or E.Kind == "Point" or E.Kind == "Cheer") then ZMax = 3.0 end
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
    -- Ball (soccer, basketball, beach ball ...) with its own screen-space physics
    -- ======================================================================
    local BallKinds = {
        ["Soccer ball"] = {Emoji="⚽"}, ["Basketball"] = {Emoji="🏀"}, ["Volleyball"] = {Emoji="🏐"},
        ["Tennis ball"] = {Emoji="🎾"}, ["Football"] = {Emoji="🏈"}, ["Baseball"] = {Emoji="⚾"},
        ["Bowling ball"] = {Emoji="🎳"}, ["Eight ball"] = {Emoji="🎱"}, ["Beach ball"] = {Beach=true},
    }
    local BallNames = {"Soccer ball","Basketball","Volleyball","Tennis ball","Football","Baseball","Bowling ball","Eight ball","Beach ball"}
    local function RemoveBall()
        if S.Ball then
            if S.Ball.Gui then S.Ball.Gui:Destroy() end
            S.Ball = nil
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
        local Ctx = S.Ctx
        local Spawn = S.Position + Vector2.new((math.random()<0.5 and -1 or 1)*90, -80)
        S.Ball = {Gui=Gui, Pos=Spawn, Vel=Vector2.new(0,-120), Rot=0, R=15,
            Inside = Ctx ~= nil and Ctx.UIOpen and InRect(Spawn, Rect(Content), 0)}
        Gui.InputBegan:Connect(function(Input)
            local B = S.Ball
            if not B or B.Gui ~= Gui or B.Drag then return end
            if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then return end
            B.Drag = Input
            B.Samples = {{P=InputPoint(Input), T=os.clock()}}
        end)
    end
    Library:GiveSignal(UserInputService.InputEnded:Connect(function(Input)
        local B = S.Ball
        if not B or not B.Drag then return end
        if Input ~= B.Drag and not (B.Drag.UserInputType == Enum.UserInputType.MouseButton1 and Input.UserInputType == Enum.UserInputType.MouseButton1) then return end
        local First, Last = B.Samples[1], B.Samples[#B.Samples]
        local V = Vector2.zero
        if First and Last and Last.T-First.T > 0.01 then V = (Last.P-First.P)/(Last.T-First.T) end
        B.Vel = ClampV(V, 1800)
        B.Drag = nil
        B.Inside = S.Ctx ~= nil and S.Ctx.UIOpen and InRect(B.Pos, Rect(Content), 0)
    end))
    local function BallStep(D, Ctx, Scale)
        local B = S.Ball
        if not B then return end
        if not B.Gui.Parent then S.Ball = nil return end
        B.R = 15*Scale
        B.Gui.Size = UDim2.fromOffset(B.R*2, B.R*2)
        B.Gui.TextSize = math.floor(B.R*1.7)
        if B.Inside and not Ctx.UIOpen then B.Gui.Visible = false return end
        B.Gui.Visible = true
        local Root = ScreenGui.AbsolutePosition
        if B.Drag then
            local P = InputPoint(B.Drag)
            local Now = os.clock()
            B.Samples[#B.Samples+1] = {P=P, T=Now}
            while #B.Samples > 1 and Now-B.Samples[1].T > 0.1 do table.remove(B.Samples,1) end
            B.Pos = B.Pos:Lerp(P, 1-math.exp(-40*D))
            B.Vel = Vector2.zero
        else
            local Steps = 3
            local Step = D/Steps
            for _=1,Steps do
                local Before = B.Pos
                B.Vel = ClampV(B.Vel + Vector2.new(0,900*Step), 2400)
                B.Pos = B.Pos + B.Vel*Step
                local Rest = 0.72
                local function FloorHit(Y)
                    B.Pos = Vector2.new(B.Pos.X, Y-B.R)
                    if B.Vel.Y > 90 then B.Vel = Vector2.new(B.Vel.X*0.985, -B.Vel.Y*Rest) else B.Vel = Vector2.new(B.Vel.X*math.exp(-0.9*Step), 0) end
                end
                local function Top(R)
                    if B.Vel.Y >= 0 and Before.Y+B.R <= R.T+5 and B.Pos.Y+B.R >= R.T and B.Pos.X >= R.L and B.Pos.X <= R.R then FloorHit(R.T) end
                end
                if B.Inside and Ctx.UIOpen then
                    local Sp = Ctx.C
                    if B.Pos.X < Sp.L+B.R then B.Pos = Vector2.new(Sp.L+B.R,B.Pos.Y); B.Vel = Vector2.new(math.abs(B.Vel.X)*Rest,B.Vel.Y) end
                    if B.Pos.X > Sp.R-B.R then B.Pos = Vector2.new(Sp.R-B.R,B.Pos.Y); B.Vel = Vector2.new(-math.abs(B.Vel.X)*Rest,B.Vel.Y) end
                    if B.Pos.Y < Sp.T+B.R then B.Pos = Vector2.new(B.Pos.X,Sp.T+B.R); B.Vel = Vector2.new(B.Vel.X,math.abs(B.Vel.Y)*Rest) end
                    if B.Pos.Y+B.R >= Sp.B then FloorHit(Sp.B) end
                    for _, P in ipairs(Ctx.Plats) do Top({L=P.L,R=P.R,T=P.Y}) end
                else
                    local Sc = Ctx.Screen
                    if B.Pos.X < Sc.L+B.R then B.Pos = Vector2.new(Sc.L+B.R,B.Pos.Y); B.Vel = Vector2.new(math.abs(B.Vel.X)*Rest,B.Vel.Y) end
                    if B.Pos.X > Sc.R-B.R then B.Pos = Vector2.new(Sc.R-B.R,B.Pos.Y); B.Vel = Vector2.new(-math.abs(B.Vel.X)*Rest,B.Vel.Y) end
                    if B.Pos.Y+B.R >= Sc.B then FloorHit(Sc.B) end
                    if Ctx.UIOpen and Rail.Visible then Top(Ctx.N) end
                    for _, P in ipairs(Ctx.Outer) do Top({L=P.L,R=P.R,T=P.Y}) end
                end
                -- The mascot is a soft ellipse; the ball bounces off it.
                local Ex = (B.Pos.X-S.Position.X)/(Ctx.RX+B.R)
                local Ey = (B.Pos.Y-S.Position.Y)/(Ctx.RY+B.R)
                local Len2 = Ex*Ex+Ey*Ey
                if Len2 < 1 and not S.Perch then
                    local Nrm = Len2 > 1e-4 and Vector2.new(Ex,Ey).Unit or Vector2.new(0,-1)
                    B.Pos = S.Position + Vector2.new(Nrm.X*(Ctx.RX+B.R), Nrm.Y*(Ctx.RY+B.R))
                    local Rv = B.Vel - S.Velocity
                    local Dn = Rv:Dot(Nrm)
                    if Dn < 0 then B.Vel = B.Vel - Nrm*(Dn*1.7) + Vector2.new(S.WalkDir*S.WalkPx*0.5,0) end
                end
            end
            B.Vel = Vector2.new(B.Vel.X, B.Vel.Y)
        end
        B.Rot = B.Rot + (B.Vel.X/B.R)*D*57.3
        B.Gui.Rotation = B.Rot % 360
        B.Gui.Position = UDim2.fromOffset(B.Pos.X-Root.X, B.Pos.Y-Root.Y)
    end
    -- ======================================================================
    -- Behaviour: idle, walking, jumping, climbing, ball play, banana, begging, cursor grab
    -- ======================================================================
    local function Walkable()
        return S.Ground and not S.Grab and not S.Perch and not S.Down and S.Ragdoll <= 0.05 and not S.Rise and not S.Climb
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
    local MAX_BANANAS, BANANA_LIFE = 10, 600
    -- Drops a banana at X; it falls onto whatever is below. Returns false when ten are out already.
    local function DropBanana(X, Y, Inside, Scale)
        if #S.Bananas >= MAX_BANANAS then return false end
        local Gui = SeasonArt.Sprite("banana", ScreenGui, 14)
        Gui.Name = "MascotBanana"
        Gui.Size = UDim2.fromOffset(34*Scale, 24*Scale)
        table.insert(S.Bananas, {Gui=Gui, X=X, Y=Y, VY=0, Inside=Inside, Born=os.clock()})
        return true
    end
    local function ClearBananas()
        for _, B in ipairs(S.Bananas) do B.Gui:Destroy() end
        table.clear(S.Bananas)
    end
    local function SpawnBanana()
        local Ctx = S.Ctx
        if not Ctx or not S.Initialized then return false end
        local Sp = Ctx.Inside and Ctx.C or Ctx.Screen
        local Dir = S.Mode == "Walk" and S.WalkDir or (math.random() < 0.5 and -1 or 1)
        local X = S.Position.X + Dir*(50+math.random()*150)*Ctx.Scale
        if X < Sp.L+20 or X > Sp.R-20 then X = S.Position.X*2 - X end
        X = math.clamp(X, Sp.L+20, math.max(Sp.L+20, Sp.R-20))
        if DropBanana(X, S.Position.Y - Ctx.RY, Ctx.Inside, Ctx.Scale) then return true end
        Library:Notify({Title = "Mascot", Description = "10 bananas are already out", Time = 3})
        return false
    end
    local function Slip(Index)
        local Dir = (S.WalkDir ~= 0) and S.WalkDir or 1
        table.remove(S.Bananas, Index).Gui:Destroy()
        PlayFrom(SlipIds, 1.2)
        S.Mode, S.Climb = nil, nil
        S.Position = S.Position + Vector2.new(0,-6)
        S.Ground = false
        S.Velocity = Vector2.new(Dir*520, -1150)
        S.Spin = Dir*13
        Knock(Vector2.new(Dir*700, -1100), 1.3)
        S.AI = {State="Idle", Timer=3}
    end
    local function BananaStep(D, Ctx, Now)
        local Root = ScreenGui.AbsolutePosition
        for I = #S.Bananas, 1, -1 do
            local B = S.Bananas[I]
            local Hidden = B.Inside and not Ctx.UIOpen
            if not B.Gui.Parent or Now-B.Born > BANANA_LIFE then
                B.Gui:Destroy()
                table.remove(S.Bananas, I)
            elseif Hidden then
                B.Gui.Visible = false
            else
                -- Nearest surface at or below it, checked every frame so it rides moving windows
                local Sp = B.Inside and Ctx.C or Ctx.Screen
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
                B.Gui.Position = UDim2.fromOffset(B.X-Root.X, B.Y-10*Ctx.Scale-Root.Y)
                if S.Ground and not S.Down and not S.Grab and not S.Perch and not S.Climb and (B.Inside == true) == (Ctx.Inside == true)
                    and math.abs(S.Position.X-B.X) < Ctx.RX*0.7 and math.abs((S.Position.Y+Ctx.RY)-B.Y) < 16 then
                    Slip(I)
                end
            end
        end
    end
    local function PlanPlatform(Ctx)
        local FeetY = S.Position.Y + Ctx.RY
        local WL, WR = SupRange(Ctx)
        local Cands = {}
        for _, P in ipairs(Ctx.Inside and Ctx.Plats or Ctx.Outer) do
            local H = FeetY - P.Y
            local Plan = {P=P, H=H}
            if P.Gui == S.SupGui or (P.Solid and math.abs(H) < 14) then
                Plan = nil
            elseif not Ctx.Inside and H > 12 and (P.Solid or H > 260*Ctx.Scale) then
                -- Outside he scales the side of a window, if he can get to it from where he stands
                Plan = nil
                local W = P.W
                if P.Top and FeetY - W.B < 300*Ctx.Scale then
                    for _, Side in ipairs(math.random() < 0.5 and {-1,1} or {1,-1}) do
                        local X = Side == -1 and W.L-Ctx.RX-2 or W.R+Ctx.RX+2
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
        if S.Ball and S.Ball.Gui.Parent and R < 0.40 then
            S.AI = {State="Play", Timer=14, Kicks=0, NextKick=0}
            return
        end
        if #S.Bananas > 0 and math.random() < 0.35 then
            -- He never learns: stroll right across a banana lying on the same surface
            for _, B in ipairs(S.Bananas) do
                if math.abs(B.Y-(S.Position.Y+Ctx.RY)) < 10 and B.X > L and B.X < Rr then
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
            if math.random() < 0.2 and #S.Bananas == 0 then
                local BX = S.Position.X + Dir*(90+math.random()*110)
                if BX > L+10 and BX < Rr-10 then DropBanana(BX, S.Position.Y+Ctx.RY-30, Ctx.Inside, Ctx.Scale) end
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
    local function AIStep(D, Ctx, Now)
        local A = S.AI
        if S.Climb then S.Mode = nil; return end
        if not Walkable() then
            S.Mode, S.WalkPx = nil, 0
            if A.State ~= "Idle" and A.State ~= "Chase" and A.State ~= "Hold" and A.State ~= "Beg" then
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
            local Done = WalkTo(A.TargetX, 1, D, Ctx)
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
                Wx = A.Wall == -1 and W.L-Ctx.RX-2 or W.R+Ctx.RX+2
            end
            if WalkTo(Wx, 1.1, D, Ctx) then
                S.Climb = {Side=A.Wall, Gui=A.Target.Gui, Win=Win}
                S.AI = {State="Idle", Timer=1}
            elseif A.Timer <= 0 then S.AI = {State="Idle", Timer=1} end
        elseif St == "Play" then
            local B = S.Ball
            if not B or not B.Gui.Parent then S.AI = {State="Idle", Timer=1}; return end
            A.Timer = A.Timer - D
            local Dx = B.Pos.X - S.Position.X
            local Reach = Ctx.RX + B.R + 6
            if math.abs(Dx) > Reach then
                WalkTo(B.Pos.X - (Dx > 0 and 1 or -1)*(Reach-4), 1.5, D, Ctx)
            else
                S.Mode, S.WalkPx = nil, 0
                S.WalkDir = Dx >= 0 and 1 or -1
                if Now >= A.NextKick and math.abs(B.Pos.Y-S.Position.Y) < Ctx.RY+B.R then
                    local Dir = Dx >= 0 and 1 or -1
                    B.Vel = Vector2.new(Dir*(330+math.random()*320), -(180+math.random()*320))
                    SetEmote("Kick", 0.3)
                    A.NextKick = Now + 1.0
                    A.Kicks = A.Kicks + 1
                end
            end
            if A.Timer <= 0 or A.Kicks > 5 then S.Mode = nil; S.AI = {State="Idle", Timer=2} end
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
        S.RevengeCD = Now + 120
        S.Sleeping = false
        S.AI = {State="Chase", Timer=6.5}
        SetEmote("Cheer", 0.6)
    end

    -- ======================================================================
    -- Per-frame driver
    -- ======================================================================
    local function BuildPlatforms(C)
        local List, Seen = {}, {}
        local Tab = Library.ActiveTab
        if not Tab then return List end
        local function Add(Box)
            local Holder = Box and Box.BoxHolder
            if not Holder or Seen[Holder] or not Holder.Parent or not Shown(Holder) then return end
            Seen[Holder] = true
            local R = Rect(Holder)
            if R.R-R.L < 24 or R.T < C.T+14 or R.T > C.B-26 or R.R < C.L or R.L > C.R then return end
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
    local function HideAll(Info)
        Gesture = nil
        Pet.Visible = false
        S.Prev = nil
        Release(nil, false)
        Info.Visible = false
        ClearZ()
    end
    Library:GiveSignal(RunService.RenderStepped:Connect(function(FrameDt)
        if not Pet.Parent or Library.Unloaded then return end
        local Now = os.clock()
        local Info = Library.MascotInfo
        local UIOpen = Main.Visible and Library.Toggled ~= false
        if not S.Ready then Pet.Visible = false; Info.Visible = false; return end
        local D=math.clamp(FrameDt,1/360,0.12)
        local Scale=math.clamp(Library.DPIScale or 1,0.65,1.55)
        local Size=math.floor(102*Scale+0.5)
        local RX,RY=radii(Size)
        local RootPos,RootSize=ScreenGui.AbsolutePosition,ScreenGui.AbsoluteSize
        local Screen={L=RootPos.X,T=RootPos.Y,R=RootPos.X+RootSize.X,B=RootPos.Y+RootSize.Y}
        local C=Rect(Content)
        local M=Rect(Main)
        local H=Rect(Header)
        local N=Rect(Rail)
        if not UIOpen then
            -- Closing the window takes the mascot with it only while he is inside or perched on it.
            local InUI = (S.Perch ~= nil and not S.Perch.Screen) or S.Inside
                or (InRect(S.Position, M, 0) and not S.SupOther and not (S.Perch and S.Perch.Screen))
            if InUI or not S.Initialized then
                if not S.Initialized then S.StartupPoint,S.StartupMain,S.StartupStable=nil,nil,0 end
                HideAll(Info)
                return
            end
        elseif C.R-C.L<10 or C.B-C.T<10 or RootSize.X<10 or RootSize.Y<10 then
            if not S.Initialized then S.StartupPoint,S.StartupMain,S.StartupStable=nil,nil,0 end
            S.Prev=nil
            Pet.Visible=false
            Info.Visible=false
            return
        end
        local Current={C=C,M=M,H=H,N=N}
        if not S.Initialized then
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
        local Plats = UIOpen and BuildPlatforms(C) or {}
        local Outer = BuildOuter(UIOpen, M, Screen, Now)
        local Ctx = {UIOpen=UIOpen, Inside=UIOpen and S.Inside, Plats=Plats, Outer=Outer, C=C, M=M, N=N, H=H, Screen=Screen,
            Space=(UIOpen and S.Inside) and C or Screen, RX=RX, RY=RY, Scale=Scale}
        S.Ctx = Ctx
        if S.Ground and not S.Perch and not S.Grab and S.LastRadiusY then
            -- Keep contact with the floor as the body becomes flatter or taller.
            S.Position = S.Position + Vector2.new(0, S.LastRadiusY-RY)
        end
        S.LastRadiusY = RY
        -- Follow the groupbox he stands on while the tab scrolls or resizes.
        if S.Ground and S.SupGui and not S.Perch and not S.Grab then
            for _, P in ipairs(S.Inside and Plats or Outer) do
                if P.Gui == S.SupGui and math.abs(P.Y-(S.Position.Y+RY)) < 40 then
                    -- Other windows also carry him sideways
                    local Shift = (P.Win and S.SupX) and P.L-S.SupX or 0
                    S.Position = Vector2.new(S.Position.X+Shift, P.Y-RY)
                end
            end
        end
        S.Ground=false
        S.SupL, S.SupR, S.SupGui, S.SupX, S.SupOther = nil, nil, nil, nil, nil
        if S.Perch and not S.Grab then
            local OldRail=S.Prev and S.Prev.N or N
            local Point, OldPoint
            if S.Perch.Overview then
                Point=overviewSeatPoint()
                OldPoint=S.Perch.LastPoint or Point
            elseif S.Perch.Fn then
                Point=S.Perch.Fn()
                OldPoint=S.Perch.LastPoint or Point
            else
                local F=S.Perch.Fraction
                Point=Vector2.new(N.L+(N.R-N.L)*F,N.T)
                OldPoint=Vector2.new(OldRail.L+(OldRail.R-OldRail.L)*F,OldRail.T)
            end
            if not Point then
                -- The seat disappeared (tab switch / scroll): he falls to the next surface below.
                S.Perch=nil
                S.Sleeping=false
                S.Down=false
                S.Prev=nil
                S.Inside = UIOpen and InRect(S.Position, C, 30)
                S.Velocity=Vector2.new(0,60)
                Gesture=nil
                S.AI={State="Idle",Timer=2}
            else
                S.Perch.LastPoint=Point
                local Move=Point-OldPoint
                local SurfaceV=Move/math.max(FrameDt,1/240)
                if Gesture then Gesture.Delta=Vector2.zero end
                local UserMove=Library.MascotWindowDragging == true and Gesture ~= nil and Move.Magnitude>1
                local Jolt=(SurfaceV-S.Perch.Velocity).Magnitude
                local Shake=UserMove and (Library.MascotLayoutPending or 0)==0 and (SurfaceV.Magnitude>650 or Jolt>420)
                local lostRail = not S.Perch.Overview and not S.Perch.Fn and (not Rail.Visible or N.R-N.L<10 or N.B-N.T<10)
                if lostRail or Shake then
                    S.Inside=SeatInside() or InRect(S.Position,C,0)
                    S.Perch=nil
                    S.Sleeping=false
                    S.Velocity=ClampV(SurfaceV*0.75+Vector2.new(0,-160),1200)
                    S.Spin=math.clamp(S.Velocity.X/90,-12,12)
                    Knock(S.Velocity,0.9)
                else
                    S.Perch.Velocity=SurfaceV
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
            if S.Climb then
                -- Scale the wall: gravity is off, he moves straight up the side of the window.
                local Cl = S.Climb
                local Target
                for _, P in ipairs(Cl.Win and Outer or Plats) do if P.Gui == Cl.Gui then Target = P end end
                if not Target or (not Cl.Win and not (UIOpen and S.Inside)) then
                    S.Climb = nil
                    S.ClimbMoving = false
                else
                    local WallX = Cl.Side == -1 and (C.L+RX*0.9) or (C.R-RX*0.9)
                    local Rate = 62
                    if Cl.Win then
                        WallX = Cl.Side == -1 and Target.W.L-RX-2 or Target.W.R+RX+2
                        -- Below the window there is no wall yet, so he leaps up to it
                        if S.Position.Y-RY > Target.W.B then Rate = 420 end
                    end
                    S.Velocity = Vector2.zero
                    S.Ground = true
                    S.ClimbMoving = true
                    S.Position = Vector2.new(WallX, S.Position.Y - Rate*Scale*D)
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
                    Bounds(Space,PriorSpace,Step,RX,RY,0.37)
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
        if S.Perch and S.Perch.Fraction and (S.Position.X < Screen.L or S.Position.X > Screen.R or S.Position.Y < Screen.T) then
            S.Perch=nil; S.Inside=false; S.Ground=false
            S.Position=Vector2.new(math.clamp(S.Position.X,Screen.L+RX,math.max(Screen.L+RX,Screen.R-RX)),math.max(Screen.T+RY,S.Position.Y))
        end

        -- Falling: scream once on a long drop, stop when he lands.
        if S.Ground or S.Perch or S.Climb or S.Grab then
            if S.ScreamSnd then S.ScreamSnd:Stop(); S.ScreamSnd = nil end
            S.FallY, S.Screamed = nil, false
        else
            if S.Velocity.Y > 120 then S.FallY = S.FallY or S.Position.Y else S.FallY = nil end
            if S.FallY and not S.Screamed and S.Position.Y-S.FallY > 200 and S.Velocity.Y > 600 then
                S.Screamed = true
                S.ScreamSnd = PlayFrom(ScreamIds, 1)
            end
        end

        -- Behaviour
        if S.Initialized and not S.Grab and not S.Perch then
            AIStep(D, Ctx, Now)
        else
            S.Mode, S.WalkPx = nil, 0
        end
        S.LastSupGui = S.SupGui

        BananaStep(D, Ctx, Now)
        BallStep(D, Ctx, Scale)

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
        Pet.Visible=true
        UpdateZ(D, RootPos, Now)
        Info.Visible = true
        Info.X, Info.FeetY, Info.RX, Info.RY = S.Position.X, S.Position.Y+RY, RX, RY
        Info.Ground = S.Ground
        Info.Moving = S.Mode == "Walk"
        Info.Dir, Info.Velocity = S.WalkDir, S.Velocity
        Info.Ball = S.Ball and S.Ball.Gui.Visible and S.Ball or nil
    end))

    -- Public handle used by the settings tab.
    local function Hit(Velocity, Power)
        if S.Grab or not S.Initialized or not Pet.Visible then return end
        S.Inside = Main.Visible and (SeatInside() or InRect(S.Position, Rect(Content), 0))
        S.Perch, S.Hold, S.Climb, S.Sleeping = nil, nil, nil, false
        S.Ground = false
        S.Position = S.Position + Vector2.new(0,-4)
        S.Velocity = ClampV(Velocity*0.6*Power + Vector2.new(0,-190*Power), 1500)
        S.Spin = math.clamp(Velocity.X/70, -12, 12)
        S.LastHit = os.clock()
        PlayFrom(HitIds, 1)
        Knock(Velocity*0.8, 1.1)
    end
    function Library:AddMascotSurface(Frame)
        Library.MascotSurfaces = Library.MascotSurfaces or {}
        table.insert(Library.MascotSurfaces, Frame)
        NextScan = 0
    end
    Library.MascotApi = {
        SetUser = SetUser,
        Hit = Hit,
        SpawnBanana = SpawnBanana,
        ClearBananas = ClearBananas,
        SpawnBall = SpawnBall,
        RemoveBall = RemoveBall,
        BallNames = BallNames,
    }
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

        local Rolled, MascotBall, MascotStill, NextMascotBall = 0, nil, 0, 0

        -- Santa and his sleigh only fly on the real 25th of December
        local Sleigh = Sprite("sleigh", Box, 7)
        Sleigh.Visible = false
        local Flight
        local NextSanta = os.clock() + Rand(20, 120)

        function Obj.Update(D, G)
            local Sc, Info = G.Scale, G.Info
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

            local Standing = Info and Info.Visible and Info.Ground and math.abs(Info.FeetY - G.T) < 14
                and Info.X > G.L - 6 and Info.X < G.R + 6
            if Standing and Info.Moving then
                if Dig(Info.X + Info.Dir * Info.RX * 0.4, Info.RX * 0.8, 30 * D, G) > 1.5 and math.random() < D * 16 then
                    Spray(Info.X + Info.Dir * Info.RX * 0.5, Info.FeetY - 4, 1, 60, 3, Info.Dir * 70)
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
            if not Fallen and Standing and Info.Moving and math.abs(Info.X - ManX) < Info.RX + 12 * Sc then Topple(Info.Dir) end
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
            if MascotBall and (not table.find(Balls, MascotBall) or not MascotBall.Owned) then MascotBall = nil end
            if Standing and Info.Moving then
                MascotStill = 0
                if not MascotBall and G.Now > NextMascotBall then
                    NextMascotBall = G.Now + Rand(12, 30)
                    MascotBall = NewBall(Info.X + Info.Dir * Info.RX, 10 * Sc, G)
                    if MascotBall then MascotBall.Owned = true end
                elseif MascotBall then
                    Roll(MascotBall, Info.X + Info.Dir * (Info.RX * 0.8 + MascotBall.D / 2), 2.2, G)
                end
            elseif MascotBall then
                MascotStill += D
                if MascotStill > 0.35 or not Standing then
                    local Ball = MascotBall
                    MascotBall = nil
                    Ball.Owned, Ball.Rest, Ball.Safe = false, false, G.Now + 1.2
                    if math.random() < 0.5 and Standing then
                        -- A lob aimed at the cursor
                        local Time = 0.75
                        Ball.VX = math.clamp((P.X - Ball.X) / Time, -900, 900)
                        Ball.VY = math.clamp((P.Y - Ball.Y) / Time - 450 * Time, -1100, 200)
                    else
                        Ball.VX, Ball.VY = Info.Dir * Rand(160, 380), -Rand(200, 380)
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

                    if Info and Info.Visible and Speed > 150 and G.Now > (Ball.Safe or 0) then
                        local EX, EY = (Ball.X - Info.X) / (Info.RX + R), (Ball.Y - (Info.FeetY - Info.RY)) / (Info.RY + R)
                        if EX * EX + EY * EY < 1 and Library.MascotApi then
                            Library.MascotApi.Hit(Vector2.new(Ball.VX, Ball.VY), math.clamp(Ball.D / (40 * Sc), 0.5, 1.6))
                            Gone = true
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
            local Sc, Info = G.Scale, G.Info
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
            if Info and Info.Visible then
                local V = if Info.Moving then Vector2.new(Info.Dir * 170, -40) else Info.Velocity
                if V.Magnitude > 60 then table.insert(Pushers, { X = Info.X, Y = Info.FeetY - Info.RY * 0.6, RX = Info.RX * 0.8, RY = Info.RY * 0.7, VX = V.X, VY = V.Y }) end
                local Ball = Info.Ball
                if Ball and Ball.Vel.Magnitude > 50 then
                    table.insert(Pushers, { X = Ball.Pos.X, Y = Ball.Pos.Y, RX = Ball.R + 4, RY = Ball.R + 6, VX = Ball.Vel.X, VY = Ball.Vel.Y })
                end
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
        Current.Update(math.min(Dt, 0.05), {
            L = P.X, T = P.Y, R = P.X + A.X, B = P.Y + A.Y, Root = Root, Scale = Scale,
            Radius = math.min((Library.CornerRadius or 0) * (Library.DPIScale or 1), A.X / 4),
            Info = Library.MascotInfo, Now = Now, Moved = Moved,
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
    Library.MascotWatchWindowGesture = nil
    Library.MascotApi = nil
    Library.MascotInfo = nil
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
        CreateAvatarMascot(MainFrame, Container, TopBar, Tabs, {
            Scream = Opt("MascotScream"), Hit = Opt("MascotHit"), Slip = Opt("MascotSlipSound"),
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
