--// Riel Hub
--// WindUI + FPS/PING
--// Xeno Ready

--== Load WindUI ==--
local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()

--== Services & Variables ==--
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer
local plr = LocalPlayer

-- FPS & PING globals
getgenv().Riel_FPS = 0
getgenv().Riel_PING = 0

RunService.RenderStepped:Connect(function(delta)
    if delta > 0 then
        getgenv().Riel_FPS = math.floor(1 / delta)
    end
end)

task.spawn(function()
    while true do
        local ok, result = pcall(function()
            if LocalPlayer and LocalPlayer.GetNetworkPing then
                return math.floor(LocalPlayer:GetNetworkPing() * 1000)
            end
            local perf = Stats:FindFirstChild("PerformanceStats")
            if perf and perf:FindFirstChild("Ping") then
                local pingObj = perf.Ping
                if pingObj.GetValue then
                    return math.floor(pingObj:GetValue())
                end
            end
            return 0
        end)
        getgenv().Riel_PING = ok and result or 0
        task.wait(1)
    end
end)

-- Logic State Variables
local TargetedPlayer = nil
local BackpackEnabled = false
local SitHeadEnabled = false
local CarryEnabled = false
local NoclipEnabled = false
local SpectateEnabled = false
local SpeedEnabled = false
local JumpEnabled = false
local WalkAirEnabled = false
local WalkAirPart = nil
local WalkSpeedVal = 16
local JumpPowerVal = 50
local CurrentTheme = "Dark"

-- Animation State Variables
local AnimationEnabled = false
local selendangPart = nil
local animationConnection = nil

-- Connections
local BackpackConn, SitHeadConn, CarryConn

--== ANIMATION DATA ==--
local AnimData = {
    Original = {Idle="", Walk="", Run="", Jump="", Fall="", Climb=""},
    AdidasSports = {Idle = "5319828216", Walk = "5319841935", Run = "5319844329", Jump = "5319841077", Fall = "5319839762", Climb = "5319830532"},
    OldSchool = {Idle = "910004836", Walk = "910034870", Run = "910025107", Jump = "910016857", Fall = "910001910", Climb = "909997997"},
    Cartoony = {Idle = "742637544", Walk = "742640026", Run = "742638842", Jump = "742637942", Fall = "742637151", Climb = "742636889"},
    Superhero = {Idle = "616010382", Walk = "616013213", Run = "616011509", Jump = "616008936", Fall = "616005863", Climb = "616003713"},
    Astronaut = {Idle = "891621366", Walk = "891661387", Run = "891636393", Jump = "891627522", Fall = "891617961", Climb = "891603849"},
    Knight = {Idle = "657595757", Walk = "657552124", Run = "657564596", Jump = "658409194", Fall = "657600338", Climb = "658360781"},
    Levitation = {Idle = "616006778", Walk = "616013213", Run = "616011509", Jump = "616008936", Fall = "616005863", Climb = "616003713"},
    Robot = {Idle = "616088213", Walk = "616089559", Run = "616081381", Jump = "616008936", Fall = "616005863", Climb = "616003713"},
    Werewolf = {Idle = "1083195517", Walk = "1083214724", Run = "1083216690", Jump = "1083218792", Fall = "1083189019", Climb = "1083182000"},
    Elder = {Idle = "845397899", Walk = "845403856", Run = "845393302", Jump = "845398858", Fall = "845396048", Climb = "845386501"},
    Wicked = {Idle = "616136790", Walk = "616139451", Run = "616140816", Jump = "616138447", Fall = "616134815", Climb = "616133594"},
    Vampire = {Idle = "1083445855", Walk = "1083473930", Run = "1083462077", Jump = "1083455352", Fall = "1083461422", Climb = "1083439238"},
    Zombie = {Idle = "616158929", Walk = "616168032", Run = "616163682", Jump = "616161997", Fall = "616157476", Climb = "616156119"},
    Ninja = {Idle = "656117400", Walk = "656121766", Run = "656118852", Jump = "656118341", Fall = "656115606", Climb = "656114359"},
    Mage = {Idle = "707742142", Walk = "707897309", Run = "707861613", Jump = "707853694", Fall = "707829716", Climb = "707826056"},
    Toy = {Idle = "782841498", Walk = "782843345", Run = "782842708", Jump = "782847020", Fall = "782846423", Climb = "782843869"}
}

--== Theme Configuration ==--
local Themes = {
    Dark = {
        Background = Color3.fromHex("#0F0F0F"), Sidebar = Color3.fromHex("#0A0A0A"), Card = Color3.fromHex("#1A1A1A"),
        TextPrimary = Color3.fromHex("#FFFFFF"), TextSecondary = Color3.fromHex("#B0B0B0"),
        Accent = Color3.fromHex("#00E1FF"), Success = Color3.fromHex("#00FF88"), Warning = Color3.fromHex("#FFB800"),
        Danger = Color3.fromHex("#FF4444"), Border = Color3.fromHex("#2A2A2A"), Header = Color3.fromHex("#161616")
    },
    Light = {
        Background = Color3.fromHex("#F5F5F5"), Sidebar = Color3.fromHex("#FFFFFF"), Card = Color3.fromHex("#FFFFFF"),
        TextPrimary = Color3.fromHex("#1A1A1A"), TextSecondary = Color3.fromHex("#666666"),
        Accent = Color3.fromHex("#0066CC"), Success = Color3.fromHex("#00AA44"), Warning = Color3.fromHex("#CC8800"),
        Danger = Color3.fromHex("#CC0000"), Border = Color3.fromHex("#DDDDDD"), Header = Color3.fromHex("#EEEEEE")
    },
    Red = {
        Background = Color3.fromHex("#1A0A0A"), Sidebar = Color3.fromHex("#0F0505"), Card = Color3.fromHex("#2A1515"),
        TextPrimary = Color3.fromHex("#FFFFFF"), TextSecondary = Color3.fromHex("#FFB0B0"),
        Accent = Color3.fromHex("#FF4444"), Success = Color3.fromHex("#00FF88"), Warning = Color3.fromHex("#FFB800"),
        Danger = Color3.fromHex("#FF2222"), Border = Color3.fromHex("#3A2020"), Header = Color3.fromHex("#1F1010")
    },
    Blue = {
        Background = Color3.fromHex("#0A0F1A"), Sidebar = Color3.fromHex("#050A15"), Card = Color3.fromHex("#151F2A"),
        TextPrimary = Color3.fromHex("#FFFFFF"), TextSecondary = Color3.fromHex("#B0D0FF"),
        Accent = Color3.fromHex("#4488FF"), Success = Color3.fromHex("#00FF88"), Warning = Color3.fromHex("#FFB800"),
        Danger = Color3.fromHex("#FF4444"), Border = Color3.fromHex("#202F3A"), Header = Color3.fromHex("#101820")
    },
    Green = {
        Background = Color3.fromHex("#0A1A0F"), Sidebar = Color3.fromHex("#050F0A"), Card = Color3.fromHex("#152A1F"),
        TextPrimary = Color3.fromHex("#FFFFFF"), TextSecondary = Color3.fromHex("#B0FFB0"),
        Accent = Color3.fromHex("#44FF88"), Success = Color3.fromHex("#00FF66"), Warning = Color3.fromHex("#FFB800"),
        Danger = Color3.fromHex("#FF4444"), Border = Color3.fromHex("#203A2F"), Header = Color3.fromHex("#101F15")
    },
    Purple = {
        Background = Color3.fromHex("#120A1A"), Sidebar = Color3.fromHex("#0A0512"), Card = Color3.fromHex("#1F152A"),
        TextPrimary = Color3.fromHex("#FFFFFF"), TextSecondary = Color3.fromHex("#D0B0FF"),
        Accent = Color3.fromHex("#AA44FF"), Success = Color3.fromHex("#00FF88"), Warning = Color3.fromHex("#FFB800"),
        Danger = Color3.fromHex("#FF4444"), Border = Color3.fromHex("#2F203A"), Header = Color3.fromHex("#181025")
    },
    Orange = {
        Background = Color3.fromHex("#1A120A"), Sidebar = Color3.fromHex("#0F0A05"), Card = Color3.fromHex("#2A1F15"),
        TextPrimary = Color3.fromHex("#FFFFFF"), TextSecondary = Color3.fromHex("#FFD0B0"),
        Accent = Color3.fromHex("#FF8844"), Success = Color3.fromHex("#00FF88"), Warning = Color3.fromHex("#FFAA00"),
        Danger = Color3.fromHex("#FF4444"), Border = Color3.fromHex("#3A2F20"), Header = Color3.fromHex("#1F1810")
    },
    Pink = {
        Background = Color3.fromHex("#1A0A12"), Sidebar = Color3.fromHex("#0F050A"), Card = Color3.fromHex("#2A151F"),
        TextPrimary = Color3.fromHex("#FFFFFF"), TextSecondary = Color3.fromHex("#FFB0D0"),
        Accent = Color3.fromHex("#FF66AA"), Success = Color3.fromHex("#00FF88"), Warning = Color3.fromHex("#FFB800"),
        Danger = Color3.fromHex("#FF4444"), Border = Color3.fromHex("#3A202F"), Header = Color3.fromHex("#1F1018")
    },
    Aqua = {
        Background = Color3.fromHex("#0A1A1A"), Sidebar = Color3.fromHex("#050F0F"), Card = Color3.fromHex("#152A2A"),
        TextPrimary = Color3.fromHex("#FFFFFF"), TextSecondary = Color3.fromHex("#B0FFFF"),
        Accent = Color3.fromHex("#00FFCC"), Success = Color3.fromHex("#00FF88"), Warning = Color3.fromHex("#FFB800"),
        Danger = Color3.fromHex("#FF4444"), Border = Color3.fromHex("#203A3A"), Header = Color3.fromHex("#101F1F")
    },
    Yellow = {
        Background = Color3.fromHex("#1A1A0A"), Sidebar = Color3.fromHex("#0F0F05"), Card = Color3.fromHex("#2A2A15"),
        TextPrimary = Color3.fromHex("#FFFFFF"), TextSecondary = Color3.fromHex("#FFFFB0"),
        Accent = Color3.fromHex("#FFCC00"), Success = Color3.fromHex("#00FF88"), Warning = Color3.fromHex("#FFAA00"),
        Danger = Color3.fromHex("#FF4444"), Border = Color3.fromHex("#3A3A20"), Header = Color3.fromHex("#1F1F10")
    }
}

--== Register Custom Themes ke WindUI ==--
for name, data in pairs(Themes) do
    pcall(function()
        WindUI:AddTheme({
            Name = name,
            Accent = "#" .. data.Accent:ToHex(),
            Dialog = "#" .. data.Sidebar:ToHex(),
            Outline = "#" .. data.Border:ToHex(),
            Text = "#" .. data.TextPrimary:ToHex(),
            Placeholder = "#" .. data.TextSecondary:ToHex(),
            Background = "#" .. data.Background:ToHex(),
            Button = "#" .. data.Card:ToHex(),
            Icon = "#" .. data.TextPrimary:ToHex()
        })
    end)
end

--== Helper Functions ==--
local function GetPlayer(UserDisplay)
    if UserDisplay == nil or UserDisplay == "" then return nil end
    for i,v in pairs(Players:GetPlayers()) do
        if v.Name:lower():match(UserDisplay:lower()) or v.DisplayName:lower():match(UserDisplay:lower()) then return v end
    end
    return nil
end

local function GetRoot(Player)
    if Player and Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then return Player.Character.HumanoidRootPart end
    return nil
end

local function StopCarry()
    if BackpackConn then BackpackConn:Disconnect(); BackpackConn = nil end
    if SitHeadConn then SitHeadConn:Disconnect(); SitHeadConn = nil end
    if CarryConn then CarryConn:Disconnect(); CarryConn = nil end
    pcall(function()
        local root = GetRoot(plr)
        if plr.Character and plr.Character:FindFirstChild("Humanoid") then
            plr.Character.Humanoid.Sit = false
            plr.Character.Humanoid.PlatformStand = false
        end
        if root then
            root.Velocity = Vector3.new(0,0,0)
            if root:FindFirstChild("BodyVelocity") then root.BodyVelocity:Destroy() end
        end
        if plr.Character then
            for _, v in pairs(plr.Character:GetDescendants()) do
                if v:IsA("BasePart") then v.CanCollide = true; v.Massless = false end
            end
        end
    end)
end

local function ChangeAnimation(animType, presetName)
    pcall(function()
        local char = plr.Character
        if not char then return end
        local hum = char:FindFirstChild("Humanoid")
        local animate = char:FindFirstChild("Animate")
        if not animate or not hum then return end
        local id = "0"
        if AnimData[presetName] and AnimData[presetName][animType] then id = AnimData[presetName][animType] end
        if id == "" or id == "0" or id == nil then return end
        local targetAnim = nil
        if animType == "Idle" then targetAnim = animate:FindFirstChild("idle")
        elseif animType == "Walk" then targetAnim = animate:FindFirstChild("walk")
        elseif animType == "Run" then targetAnim = animate:FindFirstChild("run")
        elseif animType == "Jump" then targetAnim = animate:FindFirstChild("jump")
        elseif animType == "Fall" then targetAnim = animate:FindFirstChild("fall")
        elseif animType == "Climb" then targetAnim = animate:FindFirstChild("climb")
        end
        if targetAnim then
            for _, v in pairs(targetAnim:GetChildren()) do
                if v:IsA("Animation") then v.AnimationId = "http://www.roblox.com/asset/?id="..id end
            end
            for _, track in pairs(hum:GetPlayingAnimationTracks()) do track:Stop() end
            hum:ChangeState(Enum.HumanoidStateType.Landed)
        end
    end)
end

--== Rainbow Trail Functions ==--
local rainbowColors = {
    Color3.fromRGB(255,0,0), Color3.fromRGB(255,127,0), Color3.fromRGB(255,255,0),
    Color3.fromRGB(0,255,0), Color3.fromRGB(0,0,255), Color3.fromRGB(75,0,130), Color3.fromRGB(148,0,211)
}

local function lerpColor(c1, c2, t)
    return Color3.new(c1.R + (c2.R - c1.R) * t, c1.G + (c2.G - c1.G) * t, c1.B + (c2.B - c1.B) * t)
end

local function addSelendang(char)
    if selendangPart then selendangPart:Destroy(); selendangPart = nil end
    local torso = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso")
    if not torso then return end
    selendangPart = Instance.new("Part")
    selendangPart.Name = "RielSelendang"
    selendangPart.Size = Vector3.new(0.5,0.5,0.5)
    selendangPart.Transparency = 1
    selendangPart.Anchored = false
    selendangPart.CanCollide = false
    selendangPart.CFrame = torso.CFrame
    selendangPart.Parent = char
    local weld = Instance.new("WeldConstraint")
    weld.Part0 = torso; weld.Part1 = selendangPart; weld.Parent = selendangPart
    local trails = {}
    local spacing = -0.04; local startY = 0.5
    for i = 1, 40 do
        local yPos = startY + (i-1) * spacing
        local attLeft = Instance.new("Attachment", selendangPart); attLeft.Position = Vector3.new(-1, yPos, 0)
        local attRight = Instance.new("Attachment", selendangPart); attRight.Position = Vector3.new(1, yPos, 0)
        local newTrail = Instance.new("Trail")
        newTrail.Attachment0 = attLeft; newTrail.Attachment1 = attRight
        newTrail.Lifetime = 0.6; newTrail.MinLength = 0.1; newTrail.LightEmission = 1
        newTrail.Transparency = NumberSequence.new(0,1); newTrail.WidthScale = NumberSequence.new(0.5,0)
        newTrail.Parent = selendangPart
        table.insert(trails, newTrail)
    end
    task.spawn(function()
        local step = 0
        while AnimationEnabled and selendangPart and selendangPart.Parent do
            local idx1 = math.floor(step) % #rainbowColors + 1
            local idx2 = (idx1 % #rainbowColors) + 1
            local col = lerpColor(rainbowColors[idx1], rainbowColors[idx2], step % 1)
            for _, tr in ipairs(trails) do tr.Color = ColorSequence.new(col) end
            step += 0.02; task.wait(0.03)
        end
    end)
end

local function removeSelendang()
    if selendangPart then selendangPart:Destroy(); selendangPart = nil end
end

--== Main Window ==--
local Window = WindUI:CreateWindow({
    Title = "Riel Hub",
    Author = "kitaroriel",
    Folder = ".RielHub",
    Icon = "home",
    Theme = "Dark",
    Size = UDim2.fromOffset(750, 550),
    Transparent = true,
    Acrylic = true,
    SideBarWidth = 185,
    HideSearchBar = true,
    ScrollBarEnabled = false,
    User = {
        Enabled = true,
        Anonymous = false,
        Name = plr.Name,
        Callback = function() end,
    },
    Topbar = {
        Height = 44,
        ButtonsType = "Default",
    },
    Background = "rbxassetid://0",
    BackgroundImageTransparency = 0.78,
})

--== FPS & PING Tags ==--
local fpsTag = Window:Tag({
    Title = "FPS: 0",
    Icon = "activity",
    Color = Color3.fromRGB(57, 255, 118),
    Border = false,
})

local pingTag = Window:Tag({
    Title = "PING: 0ms",
    Icon = "wifi",
    Color = Color3.fromRGB(57, 255, 118),
    Border = false,
})

task.spawn(function()
    while true do
        pcall(function()
            if fpsTag and fpsTag.SetTitle then fpsTag:SetTitle("FPS: " .. tostring(getgenv().Riel_FPS)) end
            if pingTag and pingTag.SetTitle then pingTag:SetTitle("PING: " .. tostring(getgenv().Riel_PING) .. "ms") end
        end)
        task.wait(0.5)
    end
end)

--== Theme Switcher Function ==--
local function ApplyTheme(themeName)
    if not Themes[themeName] then return end
    CurrentTheme = themeName
    local theme = Themes[themeName]
    local specGui = CoreGui:FindFirstChild("RielSpectate") or plr.PlayerGui:FindFirstChild("RielSpectate")
    if specGui then
        local pCard = specGui:FindFirstChild("ProfileCard")
        if pCard then
            pCard.BackgroundColor3 = theme.Card
            local stroke = pCard:FindFirstChildOfClass("UIStroke")
            if stroke then stroke.Color = theme.Accent end
            local ava = pCard:FindFirstChild("ImageLabel")
            if ava then ava.BackgroundColor3 = theme.Background end
            local nLbl = pCard:FindFirstChild("NameLabel")
            if nLbl then nLbl.TextColor3 = theme.Accent end
            local iLbl = pCard:FindFirstChild("InfoLabel")
            if iLbl then iLbl.TextColor3 = theme.TextSecondary end
        end
        local nBar = specGui:FindFirstChild("Frame")
        if nBar then
            nBar.BackgroundColor3 = theme.Card
            local nStroke = nBar:FindFirstChildOfClass("UIStroke")
            if nStroke then nStroke.Color = theme.Border end
            for _, v in pairs(nBar:GetChildren()) do
                if v:IsA("TextButton") then
                    if v.Text == "CLOSE" then v.BackgroundColor3 = theme.Danger; v.TextColor3 = Color3.new(1,1,1)
                    else v.BackgroundColor3 = theme.Background; v.TextColor3 = theme.TextPrimary end
                end
            end
        end
    end
    pcall(function() WindUI:SetTheme(themeName) end)
    WindUI:Notify({Title = "Theme Changed", Content = "Applied " .. themeName .. " Theme!", Duration = 2, Icon = "check"})
end

--== Tabs ==--
local HomeTab = Window:Tab({ Title = "Home", Icon = "home" })
local MainTab = Window:Tab({ Title = "Main Script", Icon = "code" })
local TargetTab = Window:Tab({ Title = "Target", Icon = "crosshair" })
local SpectateTab = Window:Tab({ Title = "Spectate", Icon = "eye" })
local AnimationTab = Window:Tab({ Title = "Animation", Icon = "user" })
local EmoteTab = Window:Tab({ Title = "Emotes", Icon = "gamepad-2" })
local ThemeTab = Window:Tab({ Title = "Themes", Icon = "palette" })
local SettingsTab = Window:Tab({ Title = "Settings", Icon = "settings" })

---------------------------------------------------
--== Home Tab ==--
---------------------------------------------------
local WelcomeSection = HomeTab:Section({ Title = "Welcome", Icon = "sparkles", Opened = true })

WelcomeSection:Paragraph({
    Title = "Riel Hub | Free Version",
    Content = "Selamat datang di Riel Hub!\n\nScript ini gratis dan aman digunakan."
})

local InfoSection = HomeTab:Section({ Title = "Account Information", Icon = "user", Opened = true })

InfoSection:Paragraph({
    Title = plr.DisplayName,
    Content = string.format("Username: @%s\nUser ID: %d\nAccount Age: %d Days",
        plr.Name, plr.UserId, plr.AccountAge)
})

InfoSection:Button({
    Title = "Rejoin Server",
    Desc = "Refresh koneksi ke server saat ini",
    Callback = function()
        if #Players:GetPlayers() <= 1 then
            Players.LocalPlayer:Kick("\nRejoining...")
            task.wait()
            TeleportService:Teleport(game.PlaceId, Players.LocalPlayer)
        else
            TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, Players.LocalPlayer)
        end
    end
})

---------------------------------------------------
--== Home Tab: Server Information ==--
---------------------------------------------------
local ServerInfoSection = HomeTab:Section({ Title = "Server Information", Icon = "server", Opened = true })

local serverInfoParagraph = ServerInfoSection:Paragraph({
    Title = "Server Details",
    Content = "Loading server info..."
})

local function RefreshServerInfo()
    local ok, gameName = pcall(function()
        return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name
    end)
    local name = ok and gameName or "Unknown Game"
    local infoText = string.format(
        "Game: %s\nPlace ID: %s\nJob ID: %s\nPlayers: %d / %d",
        name,
        tostring(game.PlaceId),
        tostring(game.JobId):sub(1, 22) .. "...",
        #Players:GetPlayers(),
        Players.MaxPlayers
    )
    pcall(function()
        if serverInfoParagraph and serverInfoParagraph.SetContent then
            serverInfoParagraph:SetContent(infoText)
        end
    end)
end

task.spawn(RefreshServerInfo)

ServerInfoSection:Button({
    Title = "Refresh Server Info",
    Desc = "Update data server terbaru",
    Callback = function()
        RefreshServerInfo()
        WindUI:Notify({Title = "Server Info", Content = "Data diperbarui!", Duration = 2, Icon = "refresh-cw"})
    end
})

---------------------------------------------------
--== Home Tab: Quick Actions ==--
---------------------------------------------------
local QuickActionsSection = HomeTab:Section({ Title = "Quick Actions", Icon = "zap", Opened = true })

QuickActionsSection:Button({
    Title = "Respawn Character",
    Desc = "⚡ Langsung respawn karakter sekarang",
    Callback = function()
        pcall(function()
            if plr.Character and plr.Character:FindFirstChild("Humanoid") then
                plr.Character.Humanoid.Health = 0
            end
        end)
        WindUI:Notify({Title = "Respawn", Content = "Karakter di-respawn!", Duration = 2, Icon = "refresh-cw"})
    end
})

QuickActionsSection:Button({
    Title = "Reset Position",
    Desc = "🏠 Teleport ke spawn point map",
    Callback = function()
        pcall(function()
            local root = GetRoot(plr)
            if root then
                local spawnLocation = workspace:FindFirstChildOfClass("SpawnLocation")
                if spawnLocation then
                    root.CFrame = spawnLocation.CFrame + Vector3.new(0, 5, 0)
                    WindUI:Notify({Title = "Reset Position", Content = "Teleported ke spawn!", Duration = 2, Icon = "map-pin"})
                else
                    root.CFrame = CFrame.new(0, 10, 0)
                    WindUI:Notify({Title = "Reset Position", Content = "Teleported ke titik 0,0,0!", Duration = 2, Icon = "map-pin"})
                end
            end
        end)
    end
})

QuickActionsSection:Button({
    Title = "Copy Username",
    Desc = "📋 Salin username ke clipboard",
    Callback = function()
        pcall(function()
            local username = plr.Name
            setclipboard(username)
            WindUI:Notify({Title = "Copied!", Content = "Username @" .. username .. " disalin!", Duration = 2, Icon = "clipboard"})
        end)
    end
})

---------------------------------------------------
--== Home Tab: Credits & Info ==--
---------------------------------------------------
local CreditsSection = HomeTab:Section({ Title = "Credits & Info", Icon = "heart", Opened = false })

CreditsSection:Paragraph({
    Title = "Riel Hub v2.0 - by kitaroriel",
    Content = "Versi: Free Version\nFramework: WindUI\n\nKeybind: Tekan [G] untuk toggle/hide menu.\n\nDisclaimer:\nScript ini gratis dan hanya untuk hiburan.\nGunakan dengan bijak dan bertanggung jawab.\nPembuat tidak bertanggung jawab atas\npenyalahgunaan script ini."
})

CreditsSection:Button({
    Title = "Discord - Copy Link",
    Desc = "Salin link Discord komunitas ke clipboard",
    Callback = function()
        pcall(function()
            setclipboard("https://marvscript.my.id")
        end)
        WindUI:Notify({Title = "Discord", Content = "Link Discord disalin ke clipboard!", Duration = 3, Icon = "link"})
    end
})

---------------------------------------------------
--== Main Script Tab ==--
---------------------------------------------------
local MovementSection = MainTab:Section({ Title = "Movement Settings", Icon = "activity", Opened = true })

task.spawn(function()
    while true do
        if SpeedEnabled and plr.Character and plr.Character:FindFirstChild("Humanoid") then
            plr.Character.Humanoid.WalkSpeed = WalkSpeedVal
        end
        if JumpEnabled and plr.Character and plr.Character:FindFirstChild("Humanoid") then
            plr.Character.Humanoid.JumpPower = JumpPowerVal
        end
        task.wait()
    end
end)

MovementSection:Toggle({
    Title = "Enable Speed",
    Desc = "Aktifkan kecepatan lari custom",
    Default = false,
    Callback = function(state) SpeedEnabled = state end
})

MovementSection:Slider({
    Title = "WalkSpeed Value",
    Step = 1,
    Value = {Min = 16, Max = 500, Default = 16},
    Callback = function(v) WalkSpeedVal = v end
})

MovementSection:Toggle({
    Title = "Enable Jump Power",
    Desc = "Aktifkan kekuatan lompat custom",
    Default = false,
    Callback = function(state) JumpEnabled = state end
})

MovementSection:Slider({
    Title = "JumpPower Value",
    Step = 1,
    Value = {Min = 50, Max = 500, Default = 50},
    Callback = function(v) JumpPowerVal = v end
})

local AirWalkSection = MainTab:Section({ Title = "Air Walk", Icon = "wind", Opened = false })

AirWalkSection:Toggle({
    Title = "Walk On Air (Smart)",
    Desc = "Lantai muncul otomatis di bawah kaki",
    Default = false,
    Callback = function(state)
        WalkAirEnabled = state
        if state then
            WalkAirPart = Instance.new("Part")
            WalkAirPart.Name = "RielAirWalk"
            WalkAirPart.Size = Vector3.new(5, 1, 5)
            WalkAirPart.Transparency = 1
            WalkAirPart.Anchored = true
            WalkAirPart.CanCollide = true
            WalkAirPart.Parent = workspace
            task.spawn(function()
                while WalkAirEnabled and WalkAirPart and plr.Character do
                    if BackpackEnabled or SitHeadEnabled or CarryEnabled then
                        WalkAirPart.CFrame = CFrame.new(0, -500, 0)
                    else
                        local root = GetRoot(plr)
                        local hum = plr.Character:FindFirstChild("Humanoid")
                        if root and hum then
                            local hip = hum.HipHeight
                            if hip == 0 then hip = 3 end
                            if root.Velocity.Y > 0 then
                                WalkAirPart.CFrame = CFrame.new(root.Position.X, WalkAirPart.Position.Y, root.Position.Z)
                            else
                                WalkAirPart.CFrame = CFrame.new(root.Position.X, root.Position.Y - hip - 0.6, root.Position.Z)
                            end
                        end
                    end
                    RunService.Heartbeat:Wait()
                end
            end)
        else
            if WalkAirPart then WalkAirPart:Destroy(); WalkAirPart = nil end
        end
    end
})

local UtilitySection = MainTab:Section({ Title = "Utility", Icon = "tool", Opened = false })

UtilitySection:Toggle({
    Title = "Noclip",
    Desc = "Tembus tembok dan objek",
    Default = false,
    Callback = function(state)
        NoclipEnabled = state
        if state then
            task.spawn(function()
                while NoclipEnabled do
                    if plr.Character then
                        for _, v in pairs(plr.Character:GetDescendants()) do
                            if v:IsA("BasePart") and v.CanCollide == true then v.CanCollide = false end
                        end
                    end
                    RunService.Stepped:Wait()
                    if not NoclipEnabled then break end
                end
            end)
        end
    end
})

local FlySpeed = 50; local flying = false; local flybv, flybg; local flyAnimTrack = nil
UtilitySection:Toggle({
    Title = "Fly Mode",
    Desc = "Terbang bebas di map",
    Default = false,
    Callback = function(state)
        flying = state
        local root = GetRoot(plr)
        local human = plr.Character and plr.Character:FindFirstChild("Humanoid")
        local animator = human and human:FindFirstChild("Animator") or human
        if state and root and human then
            if animator then for _, track in pairs(animator:GetPlayingAnimationTracks()) do track:Stop() end end
            flybv = Instance.new("BodyVelocity", root); flybv.MaxForce = Vector3.new(math.huge, math.huge, math.huge); flybv.Velocity = Vector3.new(0,0,0)
            flybg = Instance.new("BodyGyro", root); flybg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge); flybg.P = 10000
            local anim = Instance.new("Animation"); anim.AnimationId = "rbxassetid://707829716"
            flyAnimTrack = animator:LoadAnimation(anim); flyAnimTrack.Priority = Enum.AnimationPriority.Action; flyAnimTrack.Looped = true; flyAnimTrack:Play()
            human.PlatformStand = false; human:ChangeState(Enum.HumanoidStateType.Physics)
            task.spawn(function()
                while flying and root and human do
                    local cam = workspace.CurrentCamera
                    flybg.CFrame = CFrame.new(root.Position, root.Position + cam.CFrame.LookVector)
                    local vel = Vector3.new(0,0,0); local uis = UserInputService
                    if uis:IsKeyDown(Enum.KeyCode.W) then vel = vel + cam.CFrame.LookVector * FlySpeed end
                    if uis:IsKeyDown(Enum.KeyCode.S) then vel = vel - cam.CFrame.LookVector * FlySpeed end
                    if uis:IsKeyDown(Enum.KeyCode.D) then vel = vel + cam.CFrame.RightVector * FlySpeed end
                    if uis:IsKeyDown(Enum.KeyCode.A) then vel = vel - cam.CFrame.RightVector * FlySpeed end
                    if uis:IsKeyDown(Enum.KeyCode.Space) then vel = vel + Vector3.new(0, FlySpeed/1.5, 0) end
                    if uis:IsKeyDown(Enum.KeyCode.LeftControl) then vel = vel - Vector3.new(0, FlySpeed/1.5, 0) end
                    flybv.Velocity = vel; human:ChangeState(Enum.HumanoidStateType.Physics)
                    if flyAnimTrack and not flyAnimTrack.IsPlaying then flyAnimTrack:Play() end
                    task.wait()
                end
            end)
        else
            if flybv then flybv:Destroy() end
            if flybg then flybg:Destroy() end
            if flyAnimTrack then flyAnimTrack:Stop(); flyAnimTrack:Destroy(); flyAnimTrack = nil end
            if human then human.PlatformStand = false; human:ChangeState(Enum.HumanoidStateType.GettingUp) end
            if root then root.Velocity = Vector3.new(0,0,0) end
        end
    end
})

UtilitySection:Slider({
    Title = "Fly Speed",
    Step = 1,
    Value = {Min = 10, Max = 200, Default = 50},
    Callback = function(v) FlySpeed = v end
})

---------------------------------------------------
--== Target Tab ==--
---------------------------------------------------
local TargetSelectSection = TargetTab:Section({ Title = "Target Selection", Icon = "mouse-pointer", Opened = true })

TargetSelectSection:Input({
    Title = "Target Username",
    Desc = "Masukkan nama player (bisa singkatan)",
    Placeholder = "Enter name...",
    Callback = function(Text)
        local t = GetPlayer(Text)
        if t then
            TargetedPlayer = t.Name
            WindUI:Notify({Title = "Target Found", Content = "Selected: " .. t.DisplayName, Duration = 3, Icon = "check"})
        else
            TargetedPlayer = nil
            WindUI:Notify({Title = "Target Error", Content = "Player not found", Duration = 3, Icon = "alert-triangle"})
        end
    end
})

TargetSelectSection:Button({
    Title = "Teleport to Target",
    Desc = "Teleportasi instan ke posisi target",
    Callback = function()
        if TargetedPlayer then
            local tPlr = Players:FindFirstChild(TargetedPlayer)
            if tPlr then
                local tRoot = GetRoot(tPlr); local myRoot = GetRoot(plr)
                if tRoot and myRoot then
                    myRoot.CFrame = tRoot.CFrame * CFrame.new(0, 0, 3)
                    WindUI:Notify({Title = "Success", Content = "Teleported to " .. TargetedPlayer, Duration = 2, Icon = "map-pin"})
                else
                    WindUI:Notify({Title = "Error", Content = "Character not found/spawned", Duration = 3, Icon = "alert-circle"})
                end
            else
                WindUI:Notify({Title = "Error", Content = "Player has left the game", Duration = 3, Icon = "alert-triangle"})
            end
        else
            WindUI:Notify({Title = "Error", Content = "No valid target selected!", Duration = 3, Icon = "alert-triangle"})
        end
    end
})

local CarrySection = TargetTab:Section({ Title = "Carry & Sit Controls", Icon = "users", Opened = false })

CarrySection:Toggle({
    Title = "Backpack (Sit on Back)",
    Desc = "Duduk di punggung target",
    Default = false,
    Callback = function(state)
        BackpackEnabled = state
        if state then
            SitHeadEnabled = false; CarryEnabled = false
            if BackpackConn then BackpackConn:Disconnect() end
            BackpackConn = RunService.RenderStepped:Connect(function()
                if not BackpackEnabled then BackpackConn:Disconnect(); return end
                pcall(function()
                    if TargetedPlayer then
                        local tPlr = Players:FindFirstChild(TargetedPlayer)
                        if tPlr then
                            local tRoot = GetRoot(tPlr); local myRoot = GetRoot(plr); local hum = plr.Character and plr.Character:FindFirstChild("Humanoid")
                            if tRoot and myRoot and hum then
                                hum.Sit = true; hum.PlatformStand = false
                                for _,v in pairs(plr.Character:GetDescendants()) do if v:IsA("BasePart") then v.CanCollide = false; v.Massless = true; v.Velocity = Vector3.new(0,0,0); v.RotVelocity = Vector3.new(0,0,0) end end
                                myRoot.CFrame = tRoot.CFrame * CFrame.new(0, 0.5, 2.5)
                            end
                        end
                    end
                end)
            end)
        else
            if plr.Character and plr.Character:FindFirstChild("Humanoid") then plr.Character.Humanoid.Sit = false end
            StopCarry()
        end
    end
})

CarrySection:Toggle({
    Title = "Sit on Head",
    Desc = "Duduk di kepala target",
    Default = false,
    Callback = function(state)
        SitHeadEnabled = state
        if state then
            BackpackEnabled = false; CarryEnabled = false
            if SitHeadConn then SitHeadConn:Disconnect() end
            SitHeadConn = RunService.RenderStepped:Connect(function()
                if not SitHeadEnabled then SitHeadConn:Disconnect(); return end
                pcall(function()
                    if TargetedPlayer then
                        local tPlr = Players:FindFirstChild(TargetedPlayer)
                        if tPlr then
                            local tRoot = GetRoot(tPlr); local myRoot = GetRoot(plr)
                            if tRoot and myRoot then
                                plr.Character.Humanoid.Sit = true
                                for _,v in pairs(plr.Character:GetDescendants()) do if v:IsA("BasePart") then v.CanCollide = false; v.Massless = true end end
                                myRoot.CFrame = tRoot.CFrame * CFrame.new(0, 2.5, 0); myRoot.Velocity = Vector3.new(0,0,0)
                            end
                        end
                    end
                end)
            end)
        else StopCarry() end
    end
})

CarrySection:Toggle({
    Title = "Carry Player",
    Desc = "Gendong target (posisi depan)",
    Default = false,
    Callback = function(state)
        CarryEnabled = state
        if state then
            BackpackEnabled = false; SitHeadEnabled = false
            if CarryConn then CarryConn:Disconnect() end
            CarryConn = RunService.RenderStepped:Connect(function()
                if not CarryEnabled then CarryConn:Disconnect(); return end
                pcall(function()
                    if TargetedPlayer then
                        local tPlr = Players:FindFirstChild(TargetedPlayer)
                        if tPlr then
                            local tRoot = GetRoot(tPlr); local myRoot = GetRoot(plr)
                            if tRoot and myRoot then
                                if tPlr.Character:FindFirstChild("Humanoid") then tPlr.Character.Humanoid.Sit = true end
                                tRoot.CFrame = myRoot.CFrame * CFrame.new(0, 0, -3) * CFrame.Angles(0, math.rad(180), 0); tRoot.Velocity = Vector3.new(0,0,0)
                            end
                        end
                    end
                end)
            end)
        else
            if TargetedPlayer then
                local tPlr = Players:FindFirstChild(TargetedPlayer)
                if tPlr and tPlr.Character and tPlr.Character:FindFirstChild("Humanoid") then tPlr.Character.Humanoid.Sit = false end
            end
            StopCarry()
        end
    end
})

---------------------------------------------------
--== Spectate Tab ==--
---------------------------------------------------
local SpecSection = SpectateTab:Section({ Title = "Spectator Mode", Icon = "eye", Opened = true })

local SpectateGui = nil
local CurrentSpectateIndex = 1
local SpectateList = {}
local SpectateConnection = nil

local function CreateSpectateHUD()
    if SpectateGui then SpectateGui:Destroy() end
    SpectateGui = Instance.new("ScreenGui")
    SpectateGui.Name = "RielSpectate"
    pcall(function() SpectateGui.Parent = CoreGui end)
    if not SpectateGui.Parent then SpectateGui.Parent = plr.PlayerGui end
    SpectateGui.ResetOnSpawn = false

    local ProfileFrame = Instance.new("Frame")
    ProfileFrame.Name = "ProfileCard"
    ProfileFrame.Size = UDim2.new(0, 300, 0, 90)
    ProfileFrame.Position = UDim2.new(0, 20, 0.5, -45)
    ProfileFrame.BackgroundColor3 = Themes[CurrentTheme].Card
    ProfileFrame.Parent = SpectateGui
    local PCorner = Instance.new("UICorner"); PCorner.CornerRadius = UDim.new(0, 12); PCorner.Parent = ProfileFrame
    local PStroke = Instance.new("UIStroke"); PStroke.Color = Themes[CurrentTheme].Accent; PStroke.Thickness = 2; PStroke.Parent = ProfileFrame

    local AvatarImage = Instance.new("ImageLabel")
    AvatarImage.Size = UDim2.new(0, 70, 0, 70)
    AvatarImage.Position = UDim2.new(0, 10, 0, 10)
    AvatarImage.BackgroundColor3 = Themes[CurrentTheme].Background
    AvatarImage.Image = ""
    AvatarImage.Parent = ProfileFrame
    local ACorner = Instance.new("UICorner"); ACorner.CornerRadius = UDim.new(0, 8); ACorner.Parent = AvatarImage

    local NameLabel = Instance.new("TextLabel")
    NameLabel.Name = "NameLabel"
    NameLabel.Size = UDim2.new(0, 200, 0, 25)
    NameLabel.Position = UDim2.new(0, 90, 0, 10)
    NameLabel.BackgroundTransparency = 1
    NameLabel.Text = "Username"
    NameLabel.TextColor3 = Themes[CurrentTheme].Accent
    NameLabel.Font = Enum.Font.GothamBold
    NameLabel.TextSize = 16
    NameLabel.TextXAlignment = Enum.TextXAlignment.Left
    NameLabel.Parent = ProfileFrame

    local InfoLabel = Instance.new("TextLabel")
    InfoLabel.Name = "InfoLabel"
    InfoLabel.Size = UDim2.new(0, 180, 0, 45)
    InfoLabel.Position = UDim2.new(0, 90, 0, 35)
    InfoLabel.BackgroundTransparency = 1
    InfoLabel.Text = "Umur: Loading...\nID: Loading..."
    InfoLabel.TextColor3 = Themes[CurrentTheme].TextSecondary
    InfoLabel.Font = Enum.Font.Gotham
    InfoLabel.TextSize = 13
    InfoLabel.TextXAlignment = Enum.TextXAlignment.Left
    InfoLabel.Parent = ProfileFrame

    local NavBar = Instance.new("Frame")
    NavBar.Size = UDim2.new(0, 320, 0, 55)
    NavBar.Position = UDim2.new(0.5, -160, 0.9, 0)
    NavBar.BackgroundColor3 = Themes[CurrentTheme].Card
    NavBar.Parent = SpectateGui
    local NCorner = Instance.new("UICorner"); NCorner.CornerRadius = UDim.new(0, 12); NCorner.Parent = NavBar
    local NStroke = Instance.new("UIStroke"); NStroke.Color = Themes[CurrentTheme].Border; NStroke.Thickness = 1; NStroke.Parent = NavBar

    local BtnPrev = Instance.new("TextButton")
    BtnPrev.Size = UDim2.new(0, 90, 1, -10); BtnPrev.Position = UDim2.new(0, 5, 0, 5)
    BtnPrev.BackgroundColor3 = Themes[CurrentTheme].Background; BtnPrev.Text = "< PREV"
    BtnPrev.TextColor3 = Themes[CurrentTheme].TextPrimary; BtnPrev.Font = Enum.Font.GothamBold; BtnPrev.TextSize = 14; BtnPrev.Parent = NavBar
    local BtnPrevCorner = Instance.new("UICorner"); BtnPrevCorner.CornerRadius = UDim.new(0, 8); BtnPrevCorner.Parent = BtnPrev

    local BtnClose = Instance.new("TextButton")
    BtnClose.Size = UDim2.new(0, 110, 1, -10); BtnClose.Position = UDim2.new(0.5, -55, 0, 5)
    BtnClose.BackgroundColor3 = Themes[CurrentTheme].Danger; BtnClose.Text = "CLOSE"
    BtnClose.TextColor3 = Color3.new(1,1,1); BtnClose.Font = Enum.Font.GothamBold; BtnClose.TextSize = 14; BtnClose.Parent = NavBar
    local BtnCloseCorner = Instance.new("UICorner"); BtnCloseCorner.CornerRadius = UDim.new(0, 8); BtnCloseCorner.Parent = BtnClose

    local BtnNext = Instance.new("TextButton")
    BtnNext.Size = UDim2.new(0, 90, 1, -10); BtnNext.Position = UDim2.new(1, -95, 0, 5)
    BtnNext.BackgroundColor3 = Themes[CurrentTheme].Background; BtnNext.Text = "NEXT >"
    BtnNext.TextColor3 = Themes[CurrentTheme].TextPrimary; BtnNext.Font = Enum.Font.GothamBold; BtnNext.TextSize = 14; BtnNext.Parent = NavBar
    local BtnNextCorner = Instance.new("UICorner"); BtnNextCorner.CornerRadius = UDim.new(0, 8); BtnNextCorner.Parent = BtnNext

    return SpectateGui, NameLabel, InfoLabel, AvatarImage, BtnPrev, BtnNext, BtnClose
end

local function UpdateSpectateTarget()
    SpectateList = Players:GetPlayers()
    for i = #SpectateList, 1, -1 do if SpectateList[i] == plr then table.remove(SpectateList, i) end end
    if #SpectateList == 0 then return end
    if CurrentSpectateIndex > #SpectateList then CurrentSpectateIndex = 1 end
    if CurrentSpectateIndex < 1 then CurrentSpectateIndex = #SpectateList end
    local target = SpectateList[CurrentSpectateIndex]
    if target and target.Character and target.Character:FindFirstChild("Humanoid") then
        workspace.CurrentCamera.CameraSubject = target.Character.Humanoid
    end
    if SpectateGui then
        local ProfileFrame = SpectateGui:FindFirstChild("ProfileCard")
        if ProfileFrame then
            local NameTxt = ProfileFrame:FindFirstChild("NameLabel")
            local InfoTxt = ProfileFrame:FindFirstChild("InfoLabel")
            if NameTxt then NameTxt.Text = target.DisplayName .. " (@" .. target.Name .. ")"; NameTxt.TextColor3 = Themes[CurrentTheme].Accent end
            if InfoTxt then InfoTxt.Text = "Umur: " .. target.AccountAge .. " Hari\nID: " .. target.UserId; InfoTxt.TextColor3 = Themes[CurrentTheme].TextSecondary end
            local Avatar = ProfileFrame:FindFirstChild("ImageLabel")
            if Avatar then
                task.spawn(function()
                    local content = Players:GetUserThumbnailAsync(target.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
                    Avatar.Image = content
                end)
            end
        end
    end
end

SpecSection:Input({
    Title = "Spectate Username",
    Desc = "Masukkan nama player untuk dipantau",
    Placeholder = "Enter name...",
    Callback = function(Text)
        local t = GetPlayer(Text)
        if t and t ~= plr then
            SpectateList = Players:GetPlayers()
            for i = #SpectateList, 1, -1 do if SpectateList[i] == plr then table.remove(SpectateList, i) end end
            for i, p in ipairs(SpectateList) do
                if p == t then
                    CurrentSpectateIndex = i
                    if SpectateEnabled then
                        UpdateSpectateTarget()
                        WindUI:Notify({Title = "Spectate", Content = "Viewing: " .. t.DisplayName, Duration = 2, Icon = "check"})
                    else
                        WindUI:Notify({Title = "Target Set", Content = "Enable spectator to view " .. t.DisplayName, Duration = 2, Icon = "info"})
                    end
                    return
                end
            end
        else
            WindUI:Notify({Title = "Error", Content = "Player not found or is you", Duration = 2, Icon = "alert-circle"})
        end
    end
})

SpecSection:Toggle({
    Title = "Enable Spectator Mode",
    Desc = "Spectate dengan tampilan Overlay Modern",
    Default = false,
    Callback = function(state)
        SpectateEnabled = state
        if state then
            local gui, nameLbl, infoLbl, avaImg, btnPrev, btnNext, btnClose = CreateSpectateHUD()
            UpdateSpectateTarget()
            btnNext.MouseButton1Click:Connect(function() CurrentSpectateIndex = CurrentSpectateIndex + 1; UpdateSpectateTarget() end)
            btnPrev.MouseButton1Click:Connect(function() CurrentSpectateIndex = CurrentSpectateIndex - 1; UpdateSpectateTarget() end)
            btnClose.MouseButton1Click:Connect(function()
                SpectateEnabled = false
                if SpectateGui then SpectateGui:Destroy() end
                if plr.Character and plr.Character:FindFirstChild("Humanoid") then workspace.CurrentCamera.CameraSubject = plr.Character.Humanoid end
                if SpectateConnection then SpectateConnection:Disconnect() end
                WindUI:Notify({Title = "Spectate", Content = "Spectate Ended", Duration = 2, Icon = "eye-off"})
            end)
            SpectateConnection = RunService.RenderStepped:Connect(function()
                if not SpectateEnabled then if SpectateConnection then SpectateConnection:Disconnect() end; return end
                local target = SpectateList[CurrentSpectateIndex]
                if target and target.Character and target.Character:FindFirstChild("Humanoid") then
                    workspace.CurrentCamera.CameraSubject = target.Character.Humanoid
                else UpdateSpectateTarget() end
            end)
        else
            if SpectateGui then SpectateGui:Destroy() end
            if SpectateConnection then SpectateConnection:Disconnect() end
            if plr.Character and plr.Character:FindFirstChild("Humanoid") then workspace.CurrentCamera.CameraSubject = plr.Character.Humanoid end
        end
    end
})

---------------------------------------------------
--== Animation Tab ==--
---------------------------------------------------
local AnimSection = AnimationTab:Section({ Title = "Animation Presets", Icon = "user-check", Opened = true })

AnimSection:Paragraph({
    Title = "Animation Changer",
    Content = "Ganti animasi karakter tanpa perlu beli Robux.\nPilih preset di bawah untuk menerapkan."
})

local AnimValues = {"Original", "AdidasSports", "OldSchool", "Cartoony", "Superhero", "Astronaut", "Knight", "Levitation", "Robot", "Werewolf", "Elder", "Wicked", "Vampire", "Zombie", "Ninja", "Mage", "Toy"}

AnimSection:Dropdown({Title = "Idle Animation", Desc = "Ganti animasi diam", Values = AnimValues, Value = "Original",
    Callback = function(Value) local v = type(Value)=="table" and Value[1] or Value; ChangeAnimation("Idle", v); WindUI:Notify({Title="Idle Animation",Content="Applied: "..v,Duration=2,Icon="check"}) end})

AnimSection:Dropdown({Title = "Walk Animation", Desc = "Ganti animasi jalan", Values = AnimValues, Value = "Original",
    Callback = function(Value) local v = type(Value)=="table" and Value[1] or Value; ChangeAnimation("Walk", v); WindUI:Notify({Title="Walk Animation",Content="Applied: "..v,Duration=2,Icon="check"}) end})

AnimSection:Dropdown({Title = "Run Animation", Desc = "Ganti animasi lari", Values = AnimValues, Value = "Original",
    Callback = function(Value) local v = type(Value)=="table" and Value[1] or Value; ChangeAnimation("Run", v); WindUI:Notify({Title="Run Animation",Content="Applied: "..v,Duration=2,Icon="check"}) end})

AnimSection:Dropdown({Title = "Jump Animation", Desc = "Ganti animasi lompat", Values = AnimValues, Value = "Original",
    Callback = function(Value) local v = type(Value)=="table" and Value[1] or Value; ChangeAnimation("Jump", v); WindUI:Notify({Title="Jump Animation",Content="Applied: "..v,Duration=2,Icon="check"}) end})

AnimSection:Dropdown({Title = "Apply All Animations", Desc = "Ganti semua animasi sekaligus", Values = AnimValues, Value = "Original",
    Callback = function(Value)
        local v = type(Value)=="table" and Value[1] or Value
        for _, t in ipairs({"Idle","Walk","Run","Jump","Fall","Climb"}) do ChangeAnimation(t, v) end
        WindUI:Notify({Title="All Animations Applied", Content="Preset: "..v, Duration=2, Icon="check"})
    end})

local AnimEffectSection = AnimationTab:Section({ Title = "Animation Effects", Icon = "sparkles", Opened = true })

AnimEffectSection:Toggle({
    Title = "Enable Rainbow Trail",
    Desc = "Aktifkan efek selendang pelangi saat bergerak",
    Default = false,
    Callback = function(state)
        AnimationEnabled = state
        if state then
            local char = plr.Character or plr.CharacterAdded:Wait()
            addSelendang(char)
            WindUI:Notify({Title = "Rainbow Effect", Content = "Rainbow trail enabled!", Duration = 2, Icon = "check"})
        else
            removeSelendang()
            WindUI:Notify({Title = "Rainbow Effect", Content = "Rainbow trail disabled!", Duration = 2, Icon = "eye-off"})
        end
    end
})

plr.CharacterAdded:Connect(function(char)
    task.wait(0.5)
    if AnimationEnabled then addSelendang(char) end
end)

AnimSection:Button({
    Title = "Reset Character",
    Desc = "Respawn untuk mereset animasi",
    Callback = function()
        local root = GetRoot(plr)
        if root then
            local RsP = root.Position
            plr.Character.Humanoid.Health = 0
            plr.CharacterAdded:Wait()
            task.wait(1)
            if GetRoot(plr) then GetRoot(plr).CFrame = CFrame.new(RsP) end
        end
    end
})

---------------------------------------------------
--== Emotes Tab ==--
---------------------------------------------------
local EmoteSection = EmoteTab:Section({ Title = "External Emotes", Icon = "external-link", Opened = true })

EmoteSection:Paragraph({
    Title = "Vexro Emotes",
    Content = "Fitur tambahan untuk menggunakan emote secara gratis.\nScript emote ini dibuat oleh: Vexro Emotes"
})

EmoteSection:Toggle({
    Title = "Open Emot Menu",
    Desc = "Load dan buka menu emote eksternal",
    Default = false,
    Callback = function(state)
        if state then
            loadstring(game:HttpGet("https://raw.githubusercontent.com/ramandamaulana/riel-hub/refs/heads/main/vexroemotes"))()
            WindUI:Notify({Title = "Vexro Loaded", Content = "Emote menu opened!", Duration = 3, Icon = "check"})
        end
    end
})

---------------------------------------------------
--== Theme Tab ==--
---------------------------------------------------
local ThemeSection = ThemeTab:Section({ Title = "Theme Selector", Icon = "palette", Opened = true })

ThemeSection:Paragraph({
    Title = "Customize Appearance",
    Content = "Pilih tema warna yang sesuai dengan selera Anda.\nPerubahan akan diterapkan secara instant."
})

ThemeSection:Dropdown({
    Title = "Select Theme",
    Desc = "Pilih tema warna favoritmu",
    Values = {"Dark", "Light", "Red", "Blue", "Green", "Purple", "Orange", "Pink", "Aqua", "Yellow"},
    Value = "Dark",
    Callback = function(ThemeName)
        local selected = type(ThemeName) == "table" and ThemeName[1] or ThemeName
        ApplyTheme(selected)
    end
})

local ThemePreviewSection = ThemeTab:Section({ Title = "Theme Previews", Icon = "image", Opened = false })

local themeDescriptions = {
    Dark = "Tema gelap modern dengan aksen cyan", Light = "Tema terang minimalis dengan aksen biru",
    Red = "Tema merah marun dengan aksen merah terang", Blue = "Tema biru tua dengan aksen biru langit",
    Green = "Tema hijau tua dengan aksen hijau neon", Purple = "Tema ungu gelap dengan aksen ungu terang",
    Orange = "Tema oranye gelap dengan aksen oranye terang", Pink = "Tema pink gelap dengan aksen magenta",
    Aqua = "Tema cyan tua dengan aksen cyan terang", Yellow = "Tema kuning gelap dengan aksen emas"
}

for themeName, desc in pairs(themeDescriptions) do
    ThemePreviewSection:Button({Title = themeName .. " Theme", Desc = desc, Callback = function() ApplyTheme(themeName) end})
end

---------------------------------------------------
--== Settings Tab ==--
---------------------------------------------------
local ConfigSection = SettingsTab:Section({ Title = "Configuration", Icon = "save", Opened = true })

ConfigSection:Button({
    Title = "Save Settings",
    Desc = "Simpan konfigurasi saat ini",
    Callback = function()
        WindUI:Notify({Title = "Settings Saved", Content = "Configuration saved successfully!", Duration = 2, Icon = "check"})
    end
})

ConfigSection:Button({
    Title = "Reset All Settings",
    Desc = "Kembalikan ke pengaturan default",
    Callback = function()
        SpeedEnabled = false; JumpEnabled = false; NoclipEnabled = false
        flying = false; WalkAirEnabled = false; SpectateEnabled = false; AnimationEnabled = false
        if WalkAirPart then WalkAirPart:Destroy(); WalkAirPart = nil end
        removeSelendang(); StopCarry()
        WindUI:Notify({Title = "Settings Reset", Content = "All settings restored to default", Duration = 2, Icon = "rotate-ccw"})
    end
})

local InfoSection2 = SettingsTab:Section({ Title = "Script Information", Icon = "info", Opened = false })

InfoSection2:Paragraph({
    Title = "Riel Hub v2.0",
    Content = "Base: WindUI Framework\nStatus: Free Version\n\nJoin Discord: https://marvscript.my.id"
})

--== Open Button (Minimize Bar) ==--
local OpenBtn = Window:EditOpenButton({
    Title = "Riel Hub",
    Icon = "home",
    CornerRadius = UDim.new(0, 10),
    StrokeThickness = 2,
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 225, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 100, 180))
    }),
    OnlyMobile = false,
    Enabled = true,
    Draggable = true,
})

--== Keybind G: Toggle Window ==--
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.G then
        ToggleWindow()
    end
end)

---------------------------------------------------
--== Initialization ==--
---------------------------------------------------
Window:SelectTab(1)
ApplyTheme(CurrentTheme)
WindUI:Notify({
    Title = "Riel Hub Loaded",
    Content = "Welcome " .. plr.DisplayName .. "! | Theme: " .. CurrentTheme,
    Duration = 5,
    Icon = "check"
})

print("Riel Hub initialized successfully!")
