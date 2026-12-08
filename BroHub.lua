--[[
    BroHub | Universal (работает в большинстве игр)
    Меню: кнопка "B" на экране или RightShift
]]

if getgenv and getgenv().BroHub then pcall(getgenv().BroHub) end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local VirtualUser = game:GetService("VirtualUser")
local LP = Players.LocalPlayer
local Cam = workspace.CurrentCamera

---------------------------------------------------------------- THEME
local T = {
    Bg = Color3.fromRGB(18, 12, 30), Panel = Color3.fromRGB(28, 19, 46),
    Item = Color3.fromRGB(40, 28, 64), Accent = Color3.fromRGB(150, 80, 255),
    Accent2 = Color3.fromRGB(205, 150, 255), Text = Color3.fromRGB(242, 235, 255),
    Sub = Color3.fromRGB(160, 145, 190),
}

local function make(class, props, par)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    if par then o.Parent = par end
    return o
end
local function round(o, r) make("UICorner", {CornerRadius = UDim.new(0, r or 8)}, o) end
local function stroke(o, th) make("UIStroke", {Color = T.Accent, Thickness = th or 1, Transparency = 0.45}, o) end

local function guiParent()
    local ok, h = pcall(function() return gethui and gethui() end)
    if ok and h then return h end
    local ok2, c = pcall(function() return game:GetService("CoreGui") end)
    if ok2 then return c end
    return LP:WaitForChild("PlayerGui")
end

---------------------------------------------------------------- STATE
local S = {
    speed = false, speedVal = 50, jump = false, jumpVal = 100, infjump = false,
    noclip = false, fly = false, flySpeed = 60, esp = false, fullbright = false,
    fov = 70, fovOn = false, spin = false, spinSpeed = 10,
}
local Conns, ESP = {}, {}
local flyBV, flyBG
local origLight = {
    Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime,
    GlobalShadows = Lighting.GlobalShadows, Ambient = Lighting.Ambient,
    FogEnd = Lighting.FogEnd,
}
local origGravity = workspace.Gravity
local origFOV = Cam.FieldOfView

local function hum() return LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") end
local function root() return LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") end

---------------------------------------------------------------- GUI
local Gui = make("ScreenGui", {Name = "BroHub", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling}, guiParent())

local Main = make("Frame", {
    Size = UDim2.fromOffset(500, 320), Position = UDim2.fromScale(0.5, 0.5),
    AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = T.Bg, ClipsDescendants = true,
}, Gui)
round(Main, 12) stroke(Main, 2)
local MainScale = make("UIScale", {Scale = 1}, Main)

local Title = make("Frame", {Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = T.Panel}, Main)
make("UIGradient", {Color = ColorSequence.new(Color3.fromRGB(120, 50, 230), Color3.fromRGB(60, 25, 120)), Rotation = 0}, Title)
make("TextLabel", {
    Text = "  BroHub  •  Universal", Size = UDim2.new(1, -50, 1, 0), BackgroundTransparency = 1,
    TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left,
}, Title)
local CloseBtn = make("TextButton", {
    Text = "–", Size = UDim2.fromOffset(30, 26), Position = UDim2.new(1, -36, 0, 6),
    BackgroundColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 0.6, TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold, TextSize = 18,
}, Title)
round(CloseBtn, 6)

-- перетаскивание окна
do
    local dragging, start, startPos
    Title.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, start, startPos = true, i.Position, Main.Position
            i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then dragging = false end end)
        end
    end)
    table.insert(Conns, UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - start
            Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end))
end

-- кнопка-открывашка (для телефона)
local Toggle = make("TextButton", {
    Text = "B", Size = UDim2.fromOffset(42, 42), Position = UDim2.new(0, 12, 0.5, -21),
    BackgroundColor3 = T.Accent, TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBlack, TextSize = 22,
}, Gui)
round(Toggle, 21) stroke(Toggle, 2)
local MenuKey = Enum.KeyCode.RightShift
local function toggleMenu() Main.Visible = not Main.Visible end
Toggle.MouseButton1Click:Connect(toggleMenu)
CloseBtn.MouseButton1Click:Connect(toggleMenu)
table.insert(Conns, UIS.InputBegan:Connect(function(i, gp)
    if not gp and i.KeyCode == MenuKey then toggleMenu() end
end))

local TabBar = make("ScrollingFrame", {
    Size = UDim2.new(0, 112, 1, -46), Position = UDim2.fromOffset(6, 42), BackgroundColor3 = T.Panel,
    BorderSizePixel = 0, ScrollBarThickness = 0, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
}, Main)
round(TabBar, 10)
make("UIListLayout", {Padding = UDim.new(0, 5), HorizontalAlignment = Enum.HorizontalAlignment.Center}, TabBar)
make("UIPadding", {PaddingTop = UDim.new(0, 6)}, TabBar)

local Pages, TabBtns = {}, {}
local function selectTab(name)
    for n, p in pairs(Pages) do p.Visible = (n == name) end
    for n, b in pairs(TabBtns) do
        TweenService:Create(b, TweenInfo.new(0.2), {BackgroundColor3 = (n == name) and T.Accent or T.Item}):Play()
    end
end

local function newTab(name)
    local b = make("TextButton", {
        Text = name, Size = UDim2.new(1, -12, 0, 32), BackgroundColor3 = T.Item, TextColor3 = T.Text,
        Font = Enum.Font.GothamSemibold, TextSize = 13,
    }, TabBar)
    round(b, 8)
    local page = make("ScrollingFrame", {
        Size = UDim2.new(1, -132, 1, -50), Position = UDim2.fromOffset(124, 44), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = T.Accent,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Visible = false,
    }, Main)
    make("UIListLayout", {Padding = UDim.new(0, 6)}, page)
    make("UIPadding", {PaddingRight = UDim.new(0, 6)}, page)
    Pages[name], TabBtns[name] = page, b
    b.MouseButton1Click:Connect(function() selectTab(name) end)

    local api = {}
    local function row(h)
        local f = make("Frame", {Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = T.Item}, page)
        round(f, 8)
        return f
    end
    local function label(parent, text, size)
        return make("TextLabel", {
            Text = text, Size = size or UDim2.new(1, -60, 1, 0), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1,
            TextColor3 = T.Text, Font = Enum.Font.Gotham, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
        }, parent)
    end

    function api.Toggle(text, default, cb)
        local f = row(34) label(f, text)
        local box = make("Frame", {Size = UDim2.fromOffset(38, 18), Position = UDim2.new(1, -48, 0.5, -9), BackgroundColor3 = T.Panel}, f)
        round(box, 9)
        local dot = make("Frame", {Size = UDim2.fromOffset(14, 14), Position = UDim2.fromOffset(2, 2), BackgroundColor3 = T.Sub}, box)
        round(dot, 7)
        local state = false
        local function set(v)
            state = v
            TweenService:Create(dot, TweenInfo.new(0.15), {
                Position = v and UDim2.fromOffset(22, 2) or UDim2.fromOffset(2, 2),
                BackgroundColor3 = v and T.Accent2 or T.Sub,
            }):Play()
            TweenService:Create(box, TweenInfo.new(0.15), {BackgroundColor3 = v and T.Accent or T.Panel}):Play()
            task.spawn(cb, v)
        end
        local click = make("TextButton", {Text = "", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1}, f)
        click.MouseButton1Click:Connect(function() set(not state) end)
        if default then set(true) end
        return set
    end

    function api.Button(text, cb)
        local b = make("TextButton", {
            Text = text, Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = T.Accent, TextColor3 = Color3.new(1, 1, 1),
            Font = Enum.Font.GothamSemibold, TextSize = 13,
        }, page)
        round(b, 8)
        b.MouseButton1Click:Connect(function() task.spawn(cb) end)
    end

    function api.Slider(text, min, max, default, cb)
        local f = row(48)
        local lbl = label(f, text .. ": " .. default, UDim2.new(1, -20, 0, 24))
        local bar = make("Frame", {Size = UDim2.new(1, -20, 0, 6), Position = UDim2.new(0, 10, 0, 33), BackgroundColor3 = T.Panel}, f)
        round(bar, 3)
        local fill = make("Frame", {Size = UDim2.fromScale((default - min) / (max - min), 1), BackgroundColor3 = T.Accent}, bar)
        round(fill, 3)
        local dragging = false
        local function update(x)
            local a = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
            local v = math.floor(min + (max - min) * a + 0.5)
            fill.Size = UDim2.fromScale(a, 1)
            lbl.Text = text .. ": " .. v
            cb(v)
        end
        bar.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                dragging = true update(i.Position.X)
            end
        end)
        table.insert(Conns, UIS.InputChanged:Connect(function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then update(i.Position.X) end
        end))
        table.insert(Conns, UIS.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
        end))
    end

    function api.Input(text, placeholder, cb)
        local f = row(34) label(f, text, UDim2.new(0.4, 0, 1, 0))
        local tb = make("TextBox", {
            Text = "", PlaceholderText = placeholder, Size = UDim2.new(0.55, -10, 0, 24), Position = UDim2.new(0.45, 0, 0.5, -12),
            BackgroundColor3 = T.Panel, TextColor3 = T.Text, PlaceholderColor3 = T.Sub, Font = Enum.Font.Gotham, TextSize = 12,
            ClearTextOnFocus = false,
        }, f)
        round(tb, 6)
        tb.FocusLost:Connect(function(enter) if enter then cb(tb.Text) end end)
    end

    function api.Label(text)
        local f = row(30)
        local l = label(f, text, UDim2.new(1, -20, 1, 0))
        l.TextColor3 = T.Accent2
        l.TextTruncate = Enum.TextTruncate.AtEnd
        return function(t) l.Text = t end
    end

    function api.Frame(h) return row(h) end
    return api
end

---------------------------------------------------------------- ЛОГИКА
local function noclipStep()
    if not S.noclip or not LP.Character then return end
    for _, p in ipairs(LP.Character:GetDescendants()) do
        if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
    end
end

local function stopFly()
    if flyBV then flyBV:Destroy() flyBV = nil end
    if flyBG then flyBG:Destroy() flyBG = nil end
    local h = hum() if h then h.PlatformStand = false end
end
local function startFly()
    local r, h = root(), hum()
    if not r or not h then return end
    stopFly()
    flyBV = make("BodyVelocity", {MaxForce = Vector3.new(1e9, 1e9, 1e9), Velocity = Vector3.zero}, r)
    flyBG = make("BodyGyro", {MaxTorque = Vector3.new(1e9, 1e9, 1e9), P = 9e4, CFrame = r.CFrame}, r)
    h.PlatformStand = true
end

local function flyStep()
    if not S.fly or not flyBV then return end
    local h = hum()
    if not h then return end
    local look = Cam.CFrame.LookVector
    local right = Cam.CFrame.RightVector
    local flat = Vector3.new(look.X, 0, look.Z)
    flat = flat.Magnitude > 0 and flat.Unit or Vector3.zero
    local md = h.MoveDirection
    local fwd = md:Dot(flat)
    local side = md:Dot(Vector3.new(right.X, 0, right.Z))
    local vel = look * fwd + right * side
    if UIS:IsKeyDown(Enum.KeyCode.E) or UIS:IsKeyDown(Enum.KeyCode.Space) then vel += Vector3.yAxis end
    if UIS:IsKeyDown(Enum.KeyCode.Q) or UIS:IsKeyDown(Enum.KeyCode.LeftControl) then vel -= Vector3.yAxis end
    flyBV.Velocity = vel * S.flySpeed
    flyBG.CFrame = Cam.CFrame
end

local function clearESP(p)
    if ESP[p] then for _, o in pairs(ESP[p]) do o:Destroy() end ESP[p] = nil end
end
local function addESP(p)
    clearESP(p)
    if p == LP or not S.esp or not p.Character then return end
    local c = p.Character
    local hl = make("Highlight", {
        Adornee = c, FillColor = T.Accent, OutlineColor = Color3.new(1, 1, 1), FillTransparency = 0.5,
        DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
    }, Gui)
    local objs = {hl}
    local head = c:FindFirstChild("Head")
    if head then
        local bb = make("BillboardGui", {Adornee = head, Size = UDim2.fromOffset(110, 20), StudsOffset = Vector3.new(0, 2, 0), AlwaysOnTop = true}, Gui)
        make("TextLabel", {
            Text = p.DisplayName, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, TextColor3 = T.Accent2,
            TextStrokeTransparency = 0.3, Font = Enum.Font.GothamBold, TextSize = 13,
        }, bb)
        table.insert(objs, bb)
    end
    ESP[p] = objs
end
local function refreshESP() for _, p in ipairs(Players:GetPlayers()) do addESP(p) end end
local function hookPlayer(p)
    p.CharacterAdded:Connect(function() task.wait(0.5) addESP(p) end)
end
for _, p in ipairs(Players:GetPlayers()) do hookPlayer(p) end
table.insert(Conns, Players.PlayerAdded:Connect(hookPlayer))
table.insert(Conns, Players.PlayerRemoving:Connect(clearESP))

local function setFullbright(v)
    if v then
        Lighting.Brightness, Lighting.ClockTime, Lighting.GlobalShadows = 2, 14, false
        Lighting.Ambient, Lighting.FogEnd = Color3.fromRGB(200, 190, 230), 1e6
    else
        for k, val in pairs(origLight) do Lighting[k] = val end
    end
end

table.insert(Conns, RunService.Stepped:Connect(noclipStep))
table.insert(Conns, RunService.Heartbeat:Connect(function()
    local h = hum()
    if h then
        if S.speed then h.WalkSpeed = S.speedVal end
        if S.jump then h.UseJumpPower = true h.JumpPower = S.jumpVal end
    end
    if S.spin and root() and not S.fly then root().CFrame *= CFrame.Angles(0, math.rad(S.spinSpeed), 0) end
    flyStep()
end))
table.insert(Conns, RunService.RenderStepped:Connect(function()
    if S.fovOn then Cam.FieldOfView = S.fov end
end))
table.insert(Conns, UIS.JumpRequest:Connect(function()
    local h = hum() if S.infjump and h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
end))
table.insert(Conns, LP.CharacterAdded:Connect(function()
    task.wait(0.6) if S.fly then startFly() end
end))
table.insert(Conns, LP.Idled:Connect(function()
    VirtualUser:CaptureController() VirtualUser:ClickButton2(Vector2.new())
end))

---------------------------------------------------------------- ВКЛАДКИ
local P = newTab("Игрок")
local setSpeed = P.Toggle("Скорость", false, function(v) S.speed = v if not v and hum() then hum().WalkSpeed = 16 end end)
P.Slider("Значение скорости", 16, 300, 50, function(v) S.speedVal = v end)
P.Toggle("Прыжок", false, function(v) S.jump = v if not v and hum() then hum().JumpPower = 50 end end)
P.Slider("Сила прыжка", 50, 300, 100, function(v) S.jumpVal = v end)
local setInfJ = P.Toggle("Бесконечный прыжок", false, function(v) S.infjump = v end)
local setNoclip = P.Toggle("Noclip (сквозь стены)", false, function(v) S.noclip = v end)
local setFly = P.Toggle("Полёт (E/Q или камера)", false, function(v) S.fly = v if v then startFly() else stopFly() end end)
P.Slider("Скорость полёта", 20, 300, 60, function(v) S.flySpeed = v end)
P.Toggle("Вращение", false, function(v) S.spin = v end)
P.Button("Сбросить персонажа", function() local h = hum() if h then h.Health = 0 end end)

local V = newTab("Визуал")
local setESP = V.Toggle("ESP игроков", false, function(v)
    S.esp = v
    if v then refreshESP() else for p in pairs(ESP) do clearESP(p) end end
end)
local setFB = V.Toggle("Fullbright", false, function(v) S.fullbright = v setFullbright(v) end)
V.Toggle("Свой FOV", false, function(v)
    S.fovOn = v if not v then Cam.FieldOfView = origFOV end
end)
V.Slider("Значение FOV", 40, 120, 70, function(v) S.fov = v end)
V.Button("Убрать туман", function() Lighting.FogEnd = 1e6 for _, e in ipairs(Lighting:GetChildren()) do if e:IsA("Atmosphere") then e.Density = 0 end end end)

local W = newTab("Мир")
W.Slider("Гравитация", 0, 300, math.floor(origGravity), function(v) workspace.Gravity = v end)
W.Button("Сброс гравитации", function() workspace.Gravity = origGravity end)
W.Button("Сменить сервер", function()
    local ok, res = pcall(function()
        return HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"))
    end)
    if ok and res and res.data then
        for _, s in ipairs(res.data) do
            if s.id ~= game.JobId and s.playing < s.maxPlayers then
                TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, LP) return
            end
        end
    end
end)
W.Button("Перезайти (Rejoin)", function() TeleportService:Teleport(game.PlaceId, LP) end)

local Pl = newTab("Игроки")
Pl.Input("ТП к игроку", "ник...", function(name)
    name = name:lower()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and (p.Name:lower():find(name, 1, true) or p.DisplayName:lower():find(name, 1, true)) then
            local tr, mr = p.Character and p.Character:FindFirstChild("HumanoidRootPart"), root()
            if tr and mr then mr.CFrame = tr.CFrame * CFrame.new(0, 0, 3) end
            return
        end
    end
end)
Pl.Button("ТП к случайному игроку", function()
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then table.insert(list, p) end
    end
    if #list > 0 and root() then root().CFrame = list[math.random(#list)].Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3) end
end)

local M = newTab("Настройки")
M.Button("Скопировать ID игры", function() if setclipboard then setclipboard(tostring(game.PlaceId)) end end)
M.Button("Закрыть BroHub", function() if getgenv then getgenv().BroHub() end end)

---------------------------------------------------------------- МУЗЫКА
local SoundService = game:GetService("SoundService")
local Mu = newTab("Музыка")
local MU = {token = "", scId = "", vol = 0.5, loop = false, sound = nil, file = nil, status = "Ничего не играет"}
local setStatusRaw = Mu.Label("Ничего не играет")
local function setStatus(t) MU.status = t setStatusRaw(t) end

local function httpReq(opts)
    local f = request or http_request or (syn and syn.request) or (http and http.request)
    if not f then setStatus("Executor не поддерживает request") return end
    local ok, res = pcall(f, opts)
    if ok then return res end
    setStatus("Ошибка сети")
end
local function decode(body)
    local ok, d = pcall(HttpService.JSONDecode, HttpService, body)
    return ok and d or nil
end

local function playSound(id, title)
    if MU.sound then MU.sound:Destroy() end
    MU.sound = make("Sound", {SoundId = id, Volume = MU.vol, Looped = MU.loop}, SoundService)
    MU.sound:Play()
    setStatus("▶ " .. title)
end
local function playUrl(url, title)
    if not (writefile and getcustomasset) then setStatus("Executor без writefile/getcustomasset") return end
    setStatus("Загрузка...")
    local res = httpReq({Url = url, Method = "GET"})
    if not res or res.StatusCode ~= 200 then setStatus("Не удалось скачать трек") return end
    if MU.file and delfile then pcall(delfile, MU.file) end
    MU.file = "brohub_" .. os.time() .. ".mp3"
    writefile(MU.file, res.Body)
    playSound(getcustomasset(MU.file), title)
end

-- прямая ссылка на mp3 или Roblox ID
Mu.Input("URL / ID", "mp3-ссылка или ID", function(t)
    t = t:gsub("%s", "")
    if t:match("^%d+$") then playSound("rbxassetid://" .. t, "ID " .. t)
    elseif t:match("^https?://") then playUrl(t, "трек по ссылке") end
end)

-- SoundCloud
local function scGet(url)
    local res = httpReq({Url = url, Method = "GET"})
    if res and res.StatusCode == 200 then return decode(res.Body) end
end
Mu.Input("SC client_id", "client_id", function(t) MU.scId = t:gsub("%s", "") setStatus("client_id сохранён") end)
Mu.Input("SoundCloud", "ссылка или название", function(q)
    if MU.scId == "" then setStatus("Сначала вставь client_id") return end
    setStatus("Ищу...")
    local track
    if q:match("^https?://") then
        track = scGet("https://api-v2.soundcloud.com/resolve?url=" .. HttpService:UrlEncode(q) .. "&client_id=" .. MU.scId)
    else
        local d = scGet("https://api-v2.soundcloud.com/search/tracks?q=" .. HttpService:UrlEncode(q) .. "&limit=1&client_id=" .. MU.scId)
        track = d and d.collection and d.collection[1]
    end
    if not track or not track.media then setStatus("Трек не найден") return end
    for _, tc in ipairs(track.media.transcodings) do
        if tc.format and tc.format.protocol == "progressive" then
            local s = scGet(tc.url .. "?client_id=" .. MU.scId)
            if s and s.url then playUrl(s.url, track.title or "трек") return end
        end
    end
    setStatus("Нет доступного потока")
end)

-- Spotify (пульт для твоего приложения Spotify, нужен Premium)
local function spot(method, path, body)
    if MU.token == "" then setStatus("Сначала вставь Spotify токен") return end
    local res = httpReq({
        Url = "https://api.spotify.com/v1" .. path, Method = method,
        Headers = {Authorization = "Bearer " .. MU.token, ["Content-Type"] = "application/json"},
        Body = body and HttpService:JSONEncode(body) or nil,
    })
    if not res then return end
    if res.StatusCode == 401 then setStatus("Токен истёк — вставь новый")
    elseif res.StatusCode == 403 then setStatus("Нужен Spotify Premium")
    elseif res.StatusCode == 404 then setStatus("Открой Spotify на устройстве") end
    return res
end
Mu.Input("Spotify токен", "access token", function(t) MU.token = t:gsub("%s", "") setStatus("Spotify токен сохранён") end)
Mu.Input("Spotify поиск", "название трека", function(q)
    local r = spot("GET", "/search?type=track&limit=1&q=" .. HttpService:UrlEncode(q))
    local d = r and r.StatusCode == 200 and decode(r.Body)
    local it = d and d.tracks and d.tracks.items[1]
    if not it then setStatus("Не найдено") return end
    local p = spot("PUT", "/me/player/play", {uris = {it.uri}})
    if p and (p.StatusCode == 200 or p.StatusCode == 204) then setStatus("Spotify ▶ " .. it.name) end
end)
Mu.Button("Spotify: что играет", function()
    local r = spot("GET", "/me/player/currently-playing")
    if not r then return end
    local d = r.StatusCode == 200 and decode(r.Body)
    if d and d.item then setStatus("Spotify: " .. d.item.artists[1].name .. " — " .. d.item.name)
    elseif r.StatusCode == 204 then setStatus("Spotify: ничего не играет") end
end)
Mu.Button("Spotify ▶ Играть", function() spot("PUT", "/me/player/play") end)
Mu.Button("Spotify ⏸ Пауза", function() spot("PUT", "/me/player/pause") end)
Mu.Button("Spotify ⏭ Следующий", function() spot("POST", "/me/player/next") end)
Mu.Button("Spotify ⏮ Предыдущий", function() spot("POST", "/me/player/previous") end)

-- управление локальным плеером
Mu.Button("⏯ Пауза / Продолжить", function()
    if not MU.sound then return end
    if MU.sound.IsPlaying then MU.sound:Pause() else MU.sound:Resume() end
end)
Mu.Button("⏹ Стоп", function()
    if MU.sound then MU.sound:Destroy() MU.sound = nil end
    setStatus("Остановлено")
end)
Mu.Toggle("Повтор", false, function(v) MU.loop = v if MU.sound then MU.sound.Looped = v end end)
Mu.Slider("Громкость", 0, 100, 50, function(v) MU.vol = v / 100 if MU.sound then MU.sound.Volume = MU.vol end end)

---------------------------------------------------------------- ОБЩЕЕ ДЛЯ НОВЫХ ВКЛАДОК
local Cleanups = {}
local StarterGui = game:GetService("StarterGui")
local Mouse = LP:GetMouse()
local Binds = {}
table.insert(Conns, UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    local f = Binds[i.KeyCode]
    if f then task.spawn(f) end
end))

---------------------------------------------------------------- КАМЕРА И ТП
do
    local C = newTab("Камера и ТП")
    local free = {on = false, pos = Vector3.zero, rx = 0, ry = 0, speed = 60}

    local function stopFree()
        if not free.on then return end
        free.on = false
        Cam.CameraType = Enum.CameraType.Custom
        if root() then root().Anchored = false end
    end
    local function startFree()
        local r = root()
        local cf = Cam.CFrame
        free.on, free.pos = true, cf.Position
        free.rx, free.ry = cf:ToOrientation()
        Cam.CameraType = Enum.CameraType.Scriptable
        if r then r.Anchored = true end
    end
    table.insert(Cleanups, stopFree)

    table.insert(Conns, RunService.RenderStepped:Connect(function(dt)
        if not free.on then return end
        local h = hum()
        local cf = CFrame.fromOrientation(free.rx, free.ry, 0)
        local md = h and h.MoveDirection or Vector3.zero
        local look, right = cf.LookVector, cf.RightVector
        local flat = Vector3.new(look.X, 0, look.Z)
        flat = flat.Magnitude > 0 and flat.Unit or Vector3.zero
        local vel = look * md:Dot(flat) + right * md:Dot(Vector3.new(right.X, 0, right.Z))
        if UIS:IsKeyDown(Enum.KeyCode.E) then vel += Vector3.yAxis end
        if UIS:IsKeyDown(Enum.KeyCode.Q) then vel -= Vector3.yAxis end
        free.pos += vel * free.speed * dt
        Cam.CFrame = CFrame.new(free.pos) * cf
    end))
    table.insert(Conns, UIS.InputChanged:Connect(function(i, gp)
        if not free.on then return end
        if i.UserInputType == Enum.UserInputType.MouseMovement and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
            free.ry -= i.Delta.X * 0.004
            free.rx = math.clamp(free.rx - i.Delta.Y * 0.004, -1.5, 1.5)
        elseif i.UserInputType == Enum.UserInputType.Touch and not gp then
            free.ry -= i.Delta.X * 0.006
            free.rx = math.clamp(free.rx - i.Delta.Y * 0.006, -1.5, 1.5)
        end
    end))

    C.Toggle("Фрикам (WASD/E/Q, ПКМ)", false, function(v) if v then startFree() else stopFree() end end)
    C.Slider("Скорость фрикама", 10, 300, 60, function(v) free.speed = v end)
    C.Toggle("Снять лимит зума", false, function(v)
        LP.CameraMaxZoomDistance = v and 100000 or 128
        LP.CameraMinZoomDistance = v and 0 or 0.5
    end)
    C.Toggle("Только первое лицо", false, function(v)
        LP.CameraMode = v and Enum.CameraMode.LockFirstPerson or Enum.CameraMode.Classic
    end)
    C.Input("Следить за игроком", "ник", function(name)
        name = name:lower()
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and (p.Name:lower():find(name, 1, true) or p.DisplayName:lower():find(name, 1, true)) then
                local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
                if h then stopFree() Cam.CameraSubject = h end
                return
            end
        end
    end)
    C.Button("Вернуть камеру", function()
        stopFree()
        Cam.CameraType = Enum.CameraType.Custom
        Cam.CameraSubject = hum()
        Cam.FieldOfView = S.fovOn and S.fov or origFOV
    end)

    -- телепорты
    local points, lastPos = {}, nil
    local setPts = C.Label("Точек: 0")
    local function updatePts()
        local n = {}
        for k in pairs(points) do table.insert(n, k) end
        table.sort(n)
        setPts("Точек: " .. #n .. (#n > 0 and (" | " .. table.concat(n, ", ")) or ""))
    end
    C.Input("Сохранить точку", "имя", function(n) if n ~= "" and root() then points[n] = root().CFrame updatePts() end end)
    C.Input("ТП к точке", "имя", function(n) if points[n] and root() then root().CFrame = points[n] end end)
    C.Input("Удалить точку", "имя", function(n) points[n] = nil updatePts() end)
    C.Button("Запомнить позицию", function() if root() then lastPos = root().CFrame end end)
    C.Button("ТП к запомненной", function() if lastPos and root() then root().CFrame = lastPos end end)
    C.Button("ТП на спавн", function()
        for _, v in ipairs(workspace:GetDescendants()) do
            if v:IsA("SpawnLocation") and root() then root().CFrame = v.CFrame * CFrame.new(0, 5, 0) return end
        end
    end)

    local clickTP = false
    local function tpToMouse()
        local r = root()
        if r and Mouse.Hit then r.CFrame = CFrame.new(Mouse.Hit.Position + Vector3.new(0, 3, 0)) end
    end
    C.Toggle("ТП по клику (Ctrl+ЛКМ / тап)", false, function(v) clickTP = v end)
    table.insert(Conns, UIS.InputBegan:Connect(function(i, gp)
        if clickTP and not gp and i.UserInputType == Enum.UserInputType.MouseButton1 and UIS:IsKeyDown(Enum.KeyCode.LeftControl) then tpToMouse() end
    end))
    table.insert(Conns, UIS.TouchTap:Connect(function(_, gp) if clickTP and not gp then tpToMouse() end end))
end

---------------------------------------------------------------- УТИЛИТЫ
do
    local U = newTab("Утилиты")

    -- FPS / пинг
    local hud = make("TextLabel", {
        Text = "", Size = UDim2.fromOffset(160, 22), Position = UDim2.new(1, -170, 0, 6), BackgroundColor3 = T.Bg,
        BackgroundTransparency = 0.25, TextColor3 = T.Accent2, Font = Enum.Font.GothamBold, TextSize = 13, Visible = false,
    }, Gui)
    round(hud, 6) stroke(hud)
    local frames, lastT = 0, tick()
    table.insert(Conns, RunService.RenderStepped:Connect(function()
        if not hud.Visible then return end
        frames += 1
        local now = tick()
        if now - lastT >= 0.5 then
            local ping = 0
            pcall(function() ping = math.floor(LP:GetNetworkPing() * 1000) end)
            hud.Text = "FPS " .. math.floor(frames / (now - lastT)) .. " | Ping " .. ping .. "ms"
            frames, lastT = 0, now
        end
    end))
    U.Toggle("Показать FPS и пинг", false, function(v) hud.Visible = v end)

    local setInfo = U.Label("Инфо сервера: нажми кнопку")
    U.Button("Обновить инфо сервера", function()
        setInfo(#Players:GetPlayers() .. "/" .. Players.MaxPlayers .. " игроков | PlaceId " .. game.PlaceId)
    end)
    U.Slider("Лимит FPS", 30, 360, 60, function(v) if setfpscap then pcall(setfpscap, v) end end)

    -- FPS-буст (с возможностью вернуть)
    local saved = {}
    U.Toggle("FPS-буст (эффекты и тени выкл.)", false, function(on)
        if on then
            saved = {}
            for _, d in ipairs(game:GetDescendants()) do
                if d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Fire")
                    or d:IsA("Smoke") or d:IsA("Sparkles") or d:IsA("PostEffect") then
                    pcall(function() table.insert(saved, {d, "Enabled", d.Enabled}) d.Enabled = false end)
                end
            end
            table.insert(saved, {Lighting, "GlobalShadows", Lighting.GlobalShadows})
            Lighting.GlobalShadows = false
            pcall(function()
                local r = settings().Rendering
                table.insert(saved, {r, "QualityLevel", r.QualityLevel})
                r.QualityLevel = Enum.QualityLevel.Level01
            end)
        else
            for _, s in ipairs(saved) do pcall(function() s[1][s[2]] = s[3] end) end
            saved = {}
        end
    end)
    table.insert(Cleanups, function() for _, s in ipairs(saved) do pcall(function() s[1][s[2]] = s[3] end) end end)

    -- защита от падения в бездну
    local antiVoid, safe = false, nil
    table.insert(Conns, RunService.Heartbeat:Connect(function()
        local r, h = root(), hum()
        if not r or not h then return end
        if h.FloorMaterial ~= Enum.Material.Air then safe = r.CFrame end
        if antiVoid and safe and r.Position.Y < workspace.FallenPartsDestroyHeight + 30 then
            r.AssemblyLinearVelocity = Vector3.zero
            r.CFrame = safe + Vector3.new(0, 5, 0)
        end
    end))
    U.Toggle("Анти-бездна (возврат на землю)", false, function(v) antiVoid = v end)

    -- автокликер
    local acOn, cps = false, 10
    U.Toggle("Автокликер", false, function(v)
        acOn = v
        if v then
            task.spawn(function()
                while acOn do
                    if mouse1click then pcall(mouse1click) else pcall(function() VirtualUser:ClickButton1(Vector2.new(0, 0)) end) end
                    task.wait(1 / cps)
                end
            end)
        end
    end)
    U.Slider("Кликов в секунду", 1, 30, 10, function(v) cps = v end)
    table.insert(Cleanups, function() acOn = false end)

    -- респавн на месте
    local backPos
    U.Button("Респавн на этом месте", function()
        local r, h = root(), hum()
        if r and h then backPos = r.CFrame h.Health = 0 end
    end)
    table.insert(Conns, LP.CharacterAdded:Connect(function(c)
        if not backPos then return end
        local r = c:WaitForChild("HumanoidRootPart", 5)
        if r then task.wait(0.3) r.CFrame = backPos end
        backPos = nil
    end))

    -- скрыть других игроков
    local hideOthers, hideAcc = false, 0
    local function setHidden(val)
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and p.Character then
                for _, d in ipairs(p.Character:GetDescendants()) do
                    if d:IsA("BasePart") then d.LocalTransparencyModifier = val end
                end
            end
        end
    end
    U.Toggle("Скрыть других игроков", false, function(v)
        hideOthers = v
        if not v then setHidden(0) end
    end)
    table.insert(Conns, RunService.Heartbeat:Connect(function(dt)
        if not hideOthers then return end
        hideAcc += dt
        if hideAcc < 0.5 then return end
        hideAcc = 0
        setHidden(1)
    end))
    table.insert(Cleanups, function() hideOthers = false setHidden(0) end)

    -- уведомления
    local notif = false
    local function note(t) pcall(function() StarterGui:SetCore("SendNotification", {Title = "BroHub", Text = t, Duration = 4}) end) end
    U.Toggle("Уведомления о входе/выходе", false, function(v) notif = v end)
    table.insert(Conns, Players.PlayerAdded:Connect(function(p) if notif then note(p.DisplayName .. " зашёл") end end))
    table.insert(Conns, Players.PlayerRemoving:Connect(function(p) if notif then note(p.DisplayName .. " вышел") end end))

    -- прочее
    U.Button("Сесть", function() local h = hum() if h then h.Sit = true end end)
    U.Button("Копировать координаты", function()
        local r = root()
        if r and setclipboard then local p = r.Position setclipboard(string.format("%.1f, %.1f, %.1f", p.X, p.Y, p.Z)) end
    end)
    U.Button("Копировать JobId", function() if setclipboard then setclipboard(game.JobId) end end)
    U.Button("Копировать скрипт входа на сервер", function()
        if setclipboard then
            setclipboard('game:GetService("TeleportService"):TeleportToPlaceInstance(' .. game.PlaceId .. ', "' .. game.JobId .. '", game.Players.LocalPlayer)')
        end
    end)
end

---------------------------------------------------------------- НЕБО И СВЕТ
do
    local K = newTab("Небо")
    local c = Color3.fromRGB
    local base, skies, tval, freezeT = {}, {}, Lighting.ClockTime, false
    for _, p in ipairs({"Ambient", "OutdoorAmbient", "ColorShift_Top", "ColorShift_Bottom", "FogColor", "FogStart", "FogEnd",
        "Brightness", "ClockTime", "ExposureCompensation", "GeographicLatitude", "GlobalShadows",
        "EnvironmentDiffuseScale", "EnvironmentSpecularScale"}) do
        pcall(function() base[p] = Lighting[p] end)
    end

    local function setFx(name, class, props, on)
        local o = Lighting:FindFirstChild(name)
        if on then
            if not o then props.Name = name o = make(class, props, Lighting) end
            return o
        elseif o then o:Destroy() end
    end
    local function fxProp(name, prop, val)
        local o = Lighting:FindFirstChild(name)
        if o then o[prop] = val end
    end
    local function cc(prop, val) setFx("BroCC", "ColorCorrectionEffect", {}, true)[prop] = val end

    local function resetSky()
        for p, v in pairs(base) do pcall(function() Lighting[p] = v end) end
        for _, n in ipairs({"BroAtmo", "BroBloom", "BroBlur", "BroRays", "BroCC"}) do
            local o = Lighting:FindFirstChild(n) if o then o:Destroy() end
        end
        for _, s in ipairs(skies) do s.Parent = Lighting end
        skies, freezeT = {}, false
    end
    table.insert(Cleanups, resetSky)

    -- время
    K.Slider("Время суток", 0, 24, math.floor(tval), function(v) tval = v Lighting.ClockTime = v end)
    K.Toggle("Заморозить время", false, function(v) freezeT = v end)
    table.insert(Conns, RunService.Heartbeat:Connect(function() if freezeT then Lighting.ClockTime = tval end end))
    K.Slider("Широта солнца", 0, 90, math.clamp(math.floor(base.GeographicLatitude or 41), 0, 90), function(v) Lighting.GeographicLatitude = v end)

    -- свет
    K.Slider("Яркость", 0, 10, math.clamp(math.floor((base.Brightness or 2) + 0.5), 0, 10), function(v) Lighting.Brightness = v end)
    K.Slider("Экспозиция", -5, 5, 0, function(v) Lighting.ExposureCompensation = v end)
    K.Toggle("Выключить тени", false, function(v) Lighting.GlobalShadows = not v end)
    K.Slider("Отражения окружения %", 0, 100, 100, function(v) pcall(function() Lighting.EnvironmentDiffuseScale = v / 100 end) end)
    K.Slider("Блеск окружения %", 0, 100, 100, function(v) pcall(function() Lighting.EnvironmentSpecularScale = v / 100 end) end)

    -- пресеты
    local function preset(amb, out, top, clock)
        Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.ColorShift_Top = amb, out, top
        if clock then Lighting.ClockTime = clock tval = clock end
    end
    K.Button("Пресет: фиолетовая ночь", function() preset(c(60, 30, 100), c(90, 50, 140), c(150, 80, 255), 0) end)
    K.Button("Пресет: закат", function() preset(c(120, 70, 60), c(200, 120, 90), c(255, 130, 70), 18.3) end)
    K.Button("Пресет: неон", function() preset(c(40, 20, 90), c(80, 40, 160), c(255, 60, 200), 22) end)

    -- атмосфера и туман
    K.Toggle("Фиолетовая атмосфера", false, function(v)
        setFx("BroAtmo", "Atmosphere", {Color = c(170, 110, 255), Decay = c(120, 60, 220), Density = 0.35, Haze = 1.5, Glare = 0.5, Offset = 0.25}, v)
    end)
    K.Slider("Плотность атмосферы %", 0, 100, 35, function(v) fxProp("BroAtmo", "Density", v / 100) end)
    K.Slider("Дальность тумана", 50, 5000, 1000, function(v) Lighting.FogStart = 0 Lighting.FogEnd = v end)
    K.Button("Фиолетовый туман", function() Lighting.FogColor = c(120, 60, 200) end)

    -- эффекты
    K.Toggle("Bloom (свечение)", false, function(v) setFx("BroBloom", "BloomEffect", {Intensity = 1, Size = 40, Threshold = 0.8}, v) end)
    K.Slider("Сила Bloom %", 0, 300, 100, function(v) setFx("BroBloom", "BloomEffect", {Intensity = 1, Size = 40, Threshold = 0.8}, true).Intensity = v / 100 end)
    K.Toggle("Размытие", false, function(v) setFx("BroBlur", "BlurEffect", {Size = 12}, v) end)
    K.Slider("Сила размытия", 0, 56, 12, function(v) setFx("BroBlur", "BlurEffect", {Size = 12}, true).Size = v end)
    K.Toggle("Лучи солнца", false, function(v) setFx("BroRays", "SunRaysEffect", {Intensity = 0.25, Spread = 1}, v) end)
    K.Slider("Насыщенность %", -100, 100, 0, function(v) cc("Saturation", v / 100) end)
    K.Slider("Контраст %", -100, 100, 0, function(v) cc("Contrast", v / 100) end)
    K.Slider("Яркость картинки %", -100, 100, 0, function(v) cc("Brightness", v / 100) end)
    K.Toggle("Фиолетовый оттенок экрана", false, function(v) cc("TintColor", v and c(225, 195, 255) or c(255, 255, 255)) end)

    -- прочее
    K.Toggle("Убрать скайбокс", false, function(v)
        if v then
            for _, s in ipairs(Lighting:GetChildren()) do
                if s:IsA("Sky") then table.insert(skies, s) s.Parent = nil end
            end
        else
            for _, s in ipairs(skies) do s.Parent = Lighting end
            skies = {}
        end
    end)
    local waterOrig
    K.Toggle("Спокойная вода", false, function(v)
        local t = workspace:FindFirstChildOfClass("Terrain")
        if not t then return end
        if v then
            waterOrig = {t.WaterWaveSize, t.WaterWaveSpeed}
            t.WaterWaveSize, t.WaterWaveSpeed = 0, 0
        elseif waterOrig then
            t.WaterWaveSize, t.WaterWaveSpeed = waterOrig[1], waterOrig[2]
        end
    end)
    K.Button("Сбросить небо и свет", resetSky)
end

---------------------------------------------------------------- ТЕМЫ, БИНДЫ, НАСТРОЙКИ
do
    local Th = newTab("Темы")
    local c = Color3.fromRGB
    local Themes = {
        ["Фиолетовый"] = {Bg = c(18, 12, 30), Panel = c(28, 19, 46), Item = c(40, 28, 64), Accent = c(150, 80, 255), Accent2 = c(205, 150, 255), G1 = c(120, 50, 230), G2 = c(60, 25, 120)},
        ["Тёмно-фиолетовый"] = {Bg = c(10, 6, 18), Panel = c(18, 10, 30), Item = c(28, 16, 46), Accent = c(110, 40, 200), Accent2 = c(170, 110, 240), G1 = c(90, 30, 170), G2 = c(40, 12, 80)},
        ["Розовый неон"] = {Bg = c(28, 10, 24), Panel = c(44, 16, 38), Item = c(64, 24, 56), Accent = c(255, 70, 180), Accent2 = c(255, 150, 215), G1 = c(230, 40, 150), G2 = c(120, 20, 80)},
        ["Индиго"] = {Bg = c(10, 12, 32), Panel = c(16, 20, 50), Item = c(26, 32, 76), Accent = c(90, 110, 255), Accent2 = c(160, 175, 255), G1 = c(60, 80, 230), G2 = c(25, 35, 120)},
        ["Лаванда"] = {Bg = c(30, 26, 40), Panel = c(44, 38, 58), Item = c(62, 54, 80), Accent = c(185, 160, 240), Accent2 = c(225, 210, 255), G1 = c(150, 125, 210), G2 = c(80, 65, 120)},
    }
    local order = {"Фиолетовый", "Тёмно-фиолетовый", "Розовый неон", "Индиго", "Лаванда"}
    local keys = {"Bg", "Panel", "Item", "Accent", "Accent2"}
    local colorProps = {"BackgroundColor3", "TextColor3", "Color", "ScrollBarImageColor3", "FillColor"}
    local CFG = "BroHub_config.json"
    local cfg = {theme = "Фиолетовый", scale = 100, key = "RightShift", btn = true}
    local setInfo = Th.Label("Настройки BroHub")

    local function applyTheme(th)
        local function fix(inst)
            for _, prop in ipairs(colorProps) do
                local ok, val = pcall(function() return inst[prop] end)
                if ok and typeof(val) == "Color3" then
                    for _, k in ipairs(keys) do
                        if val == T[k] then pcall(function() inst[prop] = th[k] end) break end
                    end
                end
            end
        end
        fix(Gui)
        for _, d in ipairs(Gui:GetDescendants()) do fix(d) end
        local g = Title:FindFirstChildOfClass("UIGradient")
        if g then g.Color = ColorSequence.new(th.G1, th.G2) end
        for _, k in ipairs(keys) do T[k] = th[k] end
    end
    local function fromAccent(a)
        local W, B = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
        return {Accent = a, Accent2 = a:Lerp(W, 0.4), Bg = a:Lerp(B, 0.9), Panel = a:Lerp(B, 0.84),
            Item = a:Lerp(B, 0.72), G1 = a:Lerp(B, 0.15), G2 = a:Lerp(B, 0.6)}
    end

    for _, name in ipairs(order) do
        Th.Button("Тема: " .. name, function() applyTheme(Themes[name]) cfg.theme, cfg.custom = name, nil end)
    end
    Th.Input("Свой цвет", "R,G,B  (150,80,255)", function(t)
        local r, g, b = t:match("(%d+)%D+(%d+)%D+(%d+)")
        if not r then setInfo("Формат: 150,80,255") return end
        r, g, b = math.clamp(tonumber(r), 0, 255), math.clamp(tonumber(g), 0, 255), math.clamp(tonumber(b), 0, 255)
        applyTheme(fromAccent(c(r, g, b)))
        cfg.custom = {r, g, b}
        setInfo("Свой цвет применён")
    end)

    Th.Slider("Размер меню %", 60, 140, 100, function(v) MainScale.Scale = v / 100 cfg.scale = v end)
    Th.Input("Клавиша меню", "RightShift, F4...", function(t)
        t = t:gsub("%s", "")
        local ok, kc = pcall(function() return Enum.KeyCode[t] end)
        if ok and kc then MenuKey = kc cfg.key = t setInfo("Клавиша меню: " .. t) else setInfo("Нет такой клавиши") end
    end)
    Th.Toggle("Скрыть кнопку B", false, function(v) Toggle.Visible = not v cfg.btn = not v end)
    Th.Button("Окно в центр", function() Main.Position = UDim2.fromScale(0.5, 0.5) end)

    -- бинды на функции
    local bound = {}
    local function bind(name, fn)
        Th.Input("Бинд: " .. name, "клавиша (F, X, G...)", function(t)
            t = t:gsub("%s", "")
            if #t == 1 then t = t:upper() end
            if bound[name] then Binds[bound[name]] = nil bound[name] = nil end
            if t == "" then setInfo("Бинд «" .. name .. "» снят") return end
            local ok, kc = pcall(function() return Enum.KeyCode[t] end)
            if ok and kc then Binds[kc] = fn bound[name] = kc setInfo(name .. ": " .. t) else setInfo("Нет такой клавиши") end
        end)
    end
    bind("полёт", function() setFly(not S.fly) end)
    bind("noclip", function() setNoclip(not S.noclip) end)
    bind("скорость", function() setSpeed(not S.speed) end)
    bind("беск. прыжок", function() setInfJ(not S.infjump) end)
    bind("ESP", function() setESP(not S.esp) end)
    bind("fullbright", function() setFB(not S.fullbright) end)

    -- сохранение настроек интерфейса
    local function load()
        if not (isfile and readfile and isfile(CFG)) then return end
        local ok, d = pcall(function() return HttpService:JSONDecode(readfile(CFG)) end)
        if not ok or type(d) ~= "table" then return end
        if d.custom then
            applyTheme(fromAccent(c(d.custom[1], d.custom[2], d.custom[3]))) cfg.custom = d.custom
        elseif d.theme and Themes[d.theme] then
            applyTheme(Themes[d.theme]) cfg.theme = d.theme
        end
        if d.scale then MainScale.Scale = d.scale / 100 cfg.scale = d.scale end
        if d.key then
            local ok2, kc = pcall(function() return Enum.KeyCode[d.key] end)
            if ok2 and kc then MenuKey = kc cfg.key = d.key end
        end
        if d.btn == false then Toggle.Visible = false cfg.btn = false end
    end
    Th.Button("Сохранить настройки", function()
        if writefile then pcall(writefile, CFG, HttpService:JSONEncode(cfg)) setInfo("Сохранено") else setInfo("Нет writefile") end
    end)
    Th.Button("Загрузить настройки", function() load() setInfo("Загружено") end)
    load()
end

---------------------------------------------------------------- ЭФФЕКТЫ ПЕРСОНАЖА (видны только тебе)
local Flags = {}
local GuiService = game:GetService("GuiService")

do
    local FX = newTab("Эффекты")

    local function newPart(size)
        return make("Part", {
            Size = size, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
            Material = Enum.Material.Neon, Color = T.Accent2, CastShadow = false,
        }, Cam)
    end

    -- свечение
    local glow = {on = false, rainbow = false}
    local hl = make("Highlight", {
        FillColor = T.Accent, OutlineColor = Color3.new(1, 1, 1), FillTransparency = 0.5,
        DepthMode = Enum.HighlightDepthMode.Occluded, Enabled = false,
    }, Gui)
    table.insert(Conns, RunService.RenderStepped:Connect(function()
        hl.Enabled = glow.on
        if glow.on then
            hl.Adornee = LP.Character
            if glow.rainbow then hl.FillColor = Color3.fromHSV((tick() * 0.2) % 1, 0.7, 1) end
        end
    end))
    FX.Toggle("Свечение персонажа", false, function(v) glow.on = v Flags["Свечение"] = v end)
    FX.Toggle("Радужное свечение", false, function(v) glow.rainbow = v if not v then hl.FillColor = T.Accent end end)
    FX.Slider("Прозрачность свечения %", 0, 100, 50, function(v) hl.FillTransparency = v / 100 end)

    -- неон и цвет тела
    local origMat, neonOn = {}, false
    local function setNeon(on)
        local ch = LP.Character
        if not ch then return end
        for _, d in ipairs(ch:GetDescendants()) do
            if d:IsA("BasePart") then
                if on then
                    if origMat[d] == nil then origMat[d] = d.Material end
                    d.Material = Enum.Material.Neon
                elseif origMat[d] ~= nil then
                    d.Material = origMat[d]
                end
            end
        end
        if not on then origMat = {} end
    end
    FX.Toggle("Неоновое тело", false, function(v) neonOn = v Flags["Неон"] = v setNeon(v) end)

    local origCol = {}
    FX.Input("Цвет тела", "R,G,B", function(t)
        local r, g, b = t:match("(%d+)%D+(%d+)%D+(%d+)")
        local ch = LP.Character
        if not (r and ch) then return end
        local col = Color3.fromRGB(math.clamp(tonumber(r), 0, 255), math.clamp(tonumber(g), 0, 255), math.clamp(tonumber(b), 0, 255))
        for _, d in ipairs(ch:GetDescendants()) do
            if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
                if origCol[d] == nil then origCol[d] = d.Color end
                d.Color = col
            end
        end
    end)
    FX.Button("Вернуть цвет тела", function()
        for d, col in pairs(origCol) do if d.Parent then d.Color = col end end
        origCol = {}
    end)

    -- ауры
    local aura = {mode = "off", n = 24, radius = 4, speed = 2, height = 5, rainbow = false, parts = {}}
    local function clearAura() for _, p in ipairs(aura.parts) do p:Destroy() end aura.parts = {} end
    local function setAura(mode)
        clearAura()
        aura.mode = mode
        Flags["Аура"] = mode ~= "off"
        if mode == "off" then return end
        local count = mode == "halo" and 16 or aura.n
        for _ = 1, count do table.insert(aura.parts, newPart(Vector3.new(0.35, 0.35, 0.35))) end
    end
    table.insert(Cleanups, clearAura)
    table.insert(Conns, RunService.RenderStepped:Connect(function()
        local mode = aura.mode
        if mode == "off" then return end
        local r = root()
        if not r then return end
        local t, n = tick() * aura.speed, #aura.parts
        for i, p in ipairs(aura.parts) do
            local a = t + (i / n) * math.pi * 2
            local off
            if mode == "ring" then
                off = Vector3.new(math.cos(a) * aura.radius, -1.5 + math.sin(t * 2) * 0.3, math.sin(a) * aura.radius)
            elseif mode == "spiral" then
                off = Vector3.new(math.cos(a * 2) * aura.radius * 0.7, -2.5 + (i / n) * aura.height, math.sin(a * 2) * aura.radius * 0.7)
            elseif mode == "orbit" then
                off = Vector3.new(math.cos(a) * aura.radius, math.sin(a) * aura.radius * 0.5, math.sin(a) * aura.radius * 0.8)
            else
                off = Vector3.new(math.cos(a) * 1.2, 3.2, math.sin(a) * 1.2)
            end
            p.Position = r.Position + off
            p.Color = aura.rainbow and Color3.fromHSV((i / n + tick() * 0.2) % 1, 0.6, 1) or T.Accent2
        end
    end))
    FX.Button("Аура: кольцо", function() setAura("ring") end)
    FX.Button("Аура: спираль", function() setAura("spiral") end)
    FX.Button("Аура: орбита", function() setAura("orbit") end)
    FX.Button("Нимб над головой", function() setAura("halo") end)
    FX.Button("Выключить ауру", function() setAura("off") end)
    FX.Toggle("Радужная аура", false, function(v) aura.rainbow = v end)
    FX.Slider("Радиус ауры", 2, 12, 4, function(v) aura.radius = v end)
    FX.Slider("Скорость ауры", 1, 10, 2, function(v) aura.speed = v end)
    FX.Slider("Высота спирали", 2, 10, 5, function(v) aura.height = v end)
    FX.Slider("Кол-во частиц ауры", 6, 60, 24, function(v)
        aura.n = v
        if aura.mode ~= "off" and aura.mode ~= "halo" then setAura(aura.mode) end
    end)

    -- частицы, след, свет
    local on = {particles = false, trail = false, light = false, invis = false, jump = false}
    local pe, tr, a0, a1, pl
    local function setParticles(v)
        if pe then pe:Destroy() pe = nil end
        local r = root()
        if v and r then
            pe = make("ParticleEmitter", {
                Texture = "rbxasset://textures/particles/sparkles_main.dds", Rate = 20, Lifetime = NumberRange.new(1, 2),
                Speed = NumberRange.new(1, 3), SpreadAngle = Vector2.new(180, 180), LightEmission = 1,
                Color = ColorSequence.new(T.Accent, T.Accent2),
                Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0)}),
                Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)}),
            }, r)
        end
    end
    local trailLife = 1
    local function setTrail(v)
        if tr then tr:Destroy() tr = nil end
        if a0 then a0:Destroy() a0 = nil end
        if a1 then a1:Destroy() a1 = nil end
        local r = root()
        if v and r then
            a0 = make("Attachment", {Position = Vector3.new(0, 1, 0)}, r)
            a1 = make("Attachment", {Position = Vector3.new(0, -1, 0)}, r)
            tr = make("Trail", {
                Attachment0 = a0, Attachment1 = a1, Lifetime = trailLife, LightEmission = 1, FaceCamera = true,
                Color = ColorSequence.new(T.Accent, T.Accent2), Transparency = NumberSequence.new(0, 1),
            }, r)
        end
    end
    local lightRange = 16
    local function setLight(v)
        if pl then pl:Destroy() pl = nil end
        local r = root()
        if v and r then pl = make("PointLight", {Color = T.Accent2, Range = lightRange, Brightness = 2}, r) end
    end
    FX.Toggle("Частицы вокруг", false, function(v) on.particles = v Flags["Частицы"] = v setParticles(v) end)
    FX.Slider("Плотность частиц", 5, 100, 20, function(v) if pe then pe.Rate = v end end)
    FX.Toggle("След за персонажем", false, function(v) on.trail = v Flags["След"] = v setTrail(v) end)
    FX.Slider("Длина следа", 1, 20, 10, function(v) trailLife = v / 10 if tr then tr.Lifetime = trailLife end end)
    FX.Toggle("Свет вокруг игрока", false, function(v) on.light = v Flags["Свет"] = v setLight(v) end)
    FX.Slider("Радиус света", 4, 60, 16, function(v) lightRange = v if pl then pl.Range = v end end)

    table.insert(Conns, LP.CharacterAdded:Connect(function()
        task.wait(0.8)
        setParticles(on.particles) setTrail(on.trail) setLight(on.light)
        if neonOn then setNeon(true) end
    end))

    -- невидимость (локально)
    table.insert(Conns, RunService.RenderStepped:Connect(function()
        if not on.invis or not LP.Character then return end
        for _, d in ipairs(LP.Character:GetDescendants()) do
            if d:IsA("BasePart") then d.LocalTransparencyModifier = 1 end
        end
    end))
    FX.Toggle("Скрыть своего персонажа", false, function(v)
        on.invis = v
        if not v and LP.Character then
            for _, d in ipairs(LP.Character:GetDescendants()) do
                if d:IsA("BasePart") then d.LocalTransparencyModifier = 0 end
            end
        end
    end)

    -- кольцо при прыжке
    local function spawnRing()
        local r, h = root(), hum()
        if not r or not h then return end
        local p = make("Part", {
            Size = Vector3.new(0.2, 3, 3), Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
            Material = Enum.Material.Neon, Color = T.Accent2, Shape = Enum.PartType.Cylinder, Transparency = 0.2,
            CFrame = CFrame.new(r.Position - Vector3.new(0, h.HipHeight + r.Size.Y / 2 - 0.1, 0)) * CFrame.Angles(0, 0, math.pi / 2),
        }, Cam)
        TweenService:Create(p, TweenInfo.new(0.6), {Size = Vector3.new(0.2, 16, 16), Transparency = 1}):Play()
        task.delay(0.7, function() p:Destroy() end)
    end
    table.insert(Conns, UIS.JumpRequest:Connect(function() if on.jump then spawnRing() end end))
    FX.Toggle("Кольцо при прыжке", false, function(v) on.jump = v Flags["Кольцо прыжка"] = v end)

    table.insert(Cleanups, function()
        setParticles(false) setTrail(false) setLight(false) setNeon(false) on.invis = false glow.on = false
        for d, col in pairs(origCol) do if d.Parent then d.Color = col end end
    end)
end

---------------------------------------------------------------- ESP+ (боксы, здоровье, дистанция, трейсеры)
do
    local E = newTab("ESP+")
    local c = Color3.fromRGB
    local cfg = {on = false, hl = true, box = true, name = true, health = true, dist = true, tracer = false, team = false, max = 1500, fill = 0.6, color = nil}
    local objs, refs = {}, {}

    local function colorFor(p)
        if cfg.team and p.Team then return p.TeamColor.Color end
        return cfg.color or T.Accent
    end
    local function clear(p)
        local o = objs[p]
        if o then
            for _, i in pairs(o) do
                pcall(function() if typeof(i) == "Instance" then i:Destroy() else i:Remove() end end)
            end
        end
        objs[p], refs[p] = nil, nil
    end
    local function build(p)
        clear(p)
        if p == LP or not cfg.on then return end
        local ch = p.Character
        local hd = ch and ch:FindFirstChild("Head")
        local hm = ch and ch:FindFirstChildOfClass("Humanoid")
        if not (ch and hd and hm) then return end
        local o = {}
        o.hl = make("Highlight", {Adornee = ch, FillTransparency = cfg.fill, OutlineColor = Color3.new(1, 1, 1),
            DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, Enabled = cfg.hl}, Gui)
        o.box = make("SelectionBox", {Adornee = ch, LineThickness = 0.03, SurfaceTransparency = 1, Visible = cfg.box}, Gui)
        o.bb = make("BillboardGui", {Adornee = hd, Size = UDim2.fromOffset(140, 46), StudsOffset = Vector3.new(0, 2.6, 0),
            AlwaysOnTop = true, ResetOnSpawn = false}, Gui)
        o.name = make("TextLabel", {Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Font = Enum.Font.GothamBold,
            TextSize = 13, TextStrokeTransparency = 0.4, Text = p.DisplayName}, o.bb)
        o.hbg = make("Frame", {Size = UDim2.new(0.8, 0, 0, 6), Position = UDim2.new(0.1, 0, 0, 20),
            BackgroundColor3 = c(20, 20, 20), BorderSizePixel = 0}, o.bb)
        round(o.hbg, 3)
        o.hfill = make("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = c(80, 255, 120), BorderSizePixel = 0}, o.hbg)
        round(o.hfill, 3)
        o.dist = make("TextLabel", {Size = UDim2.new(1, 0, 0, 14), Position = UDim2.fromOffset(0, 28), BackgroundTransparency = 1,
            Font = Enum.Font.Gotham, TextSize = 11, TextStrokeTransparency = 0.5, TextColor3 = Color3.new(1, 1, 1), Text = ""}, o.bb)
        if Drawing and Drawing.new then
            local ok, ln = pcall(function()
                local l = Drawing.new("Line") l.Thickness = 1 l.Visible = false return l
            end)
            if ok then o.line = ln end
        end
        objs[p], refs[p] = o, {ch = ch, hm = hm}
    end
    local function refresh() for _, p in ipairs(Players:GetPlayers()) do build(p) end end
    local function clearAll() for p in pairs(objs) do clear(p) end end
    local function hook(p) p.CharacterAdded:Connect(function() task.wait(0.7) build(p) end) end
    for _, p in ipairs(Players:GetPlayers()) do hook(p) end
    table.insert(Conns, Players.PlayerAdded:Connect(hook))
    table.insert(Conns, Players.PlayerRemoving:Connect(clear))
    table.insert(Cleanups, clearAll)

    local acc = 0
    table.insert(Conns, RunService.RenderStepped:Connect(function(dt)
        if not cfg.on then return end
        acc += dt
        local slow = acc >= 0.1
        if slow then acc = 0 end
        for p, o in pairs(objs) do
            local rf = refs[p]
            local hr = rf and rf.ch and rf.ch:FindFirstChild("HumanoidRootPart")
            if hr then
                local d = (hr.Position - Cam.CFrame.Position).Magnitude
                local vis = d <= cfg.max
                local col = colorFor(p)
                if slow then
                    o.hl.Enabled = cfg.hl and vis o.hl.FillColor = col o.hl.FillTransparency = cfg.fill
                    o.box.Visible = cfg.box and vis o.box.Color3 = col
                    o.bb.Enabled = vis
                    o.name.Visible = cfg.name o.name.TextColor3 = col
                    local hm = rf.hm
                    local frac = hm.MaxHealth > 0 and math.clamp(hm.Health / hm.MaxHealth, 0, 1) or 0
                    o.hbg.Visible = cfg.health
                    o.hfill.Size = UDim2.fromScale(frac, 1)
                    o.hfill.BackgroundColor3 = Color3.fromHSV(frac * 0.33, 0.8, 1)
                    o.dist.Visible = cfg.dist o.dist.Text = math.floor(d) .. " studs"
                end
                if o.line then
                    if cfg.tracer and vis then
                        local v, onScreen = Cam:WorldToViewportPoint(hr.Position)
                        o.line.Visible = onScreen
                        if onScreen then
                            o.line.From = Vector2.new(Cam.ViewportSize.X / 2, Cam.ViewportSize.Y)
                            o.line.To = Vector2.new(v.X, v.Y)
                            o.line.Color = col
                        end
                    else
                        o.line.Visible = false
                    end
                end
            end
        end
    end))

    E.Toggle("ESP+ включить", false, function(v)
        cfg.on = v Flags["ESP+"] = v
        if v then refresh() else clearAll() end
    end)
    E.Toggle("Подсветка (chams)", true, function(v) cfg.hl = v end)
    E.Toggle("Боксы", true, function(v) cfg.box = v end)
    E.Toggle("Имена", true, function(v) cfg.name = v end)
    E.Toggle("Полоска здоровья", true, function(v) cfg.health = v end)
    E.Toggle("Дистанция", true, function(v) cfg.dist = v end)
    E.Toggle("Трейсеры (нужен Drawing)", false, function(v) cfg.tracer = v end)
    E.Toggle("Цвета команд", false, function(v) cfg.team = v end)
    E.Slider("Макс. дистанция", 100, 5000, 1500, function(v) cfg.max = v end)
    E.Slider("Прозрачность заливки %", 0, 100, 60, function(v) cfg.fill = v / 100 end)
    E.Button("Цвет: как у темы", function() cfg.color = nil end)
    E.Button("Цвет: красный", function() cfg.color = c(255, 70, 70) end)
    E.Button("Цвет: зелёный", function() cfg.color = c(80, 255, 120) end)
    E.Button("Цвет: голубой", function() cfg.color = c(80, 200, 255) end)
    E.Button("Цвет: белый", function() cfg.color = c(255, 255, 255) end)
end

---------------------------------------------------------------- HUD
do
    local H = newTab("HUD")

    -- статус-бар сверху
    local bar = make("Frame", {Size = UDim2.fromOffset(360, 26), Position = UDim2.new(0.5, -180, 0, 6),
        BackgroundColor3 = T.Bg, BackgroundTransparency = 0.15, Visible = false}, Gui)
    round(bar, 8) stroke(bar)
    local barLbl = make("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, TextColor3 = T.Text,
        Font = Enum.Font.GothamSemibold, TextSize = 12, Text = ""}, bar)

    -- колонка виджетов слева
    local colF = make("Frame", {Size = UDim2.fromOffset(190, 0), AutomaticSize = Enum.AutomaticSize.Y,
        Position = UDim2.fromOffset(10, 70), BackgroundTransparency = 1}, Gui)
    make("UIListLayout", {Padding = UDim.new(0, 6)}, colF)
    local function panel(title)
        local f = make("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = T.Bg, BackgroundTransparency = 0.15, Visible = false}, colF)
        round(f, 8) stroke(f)
        make("UIPadding", {PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6),
            PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)}, f)
        make("UIListLayout", {Padding = UDim.new(0, 2)}, f)
        make("TextLabel", {Text = title, Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1, TextColor3 = T.Accent2,
            Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left}, f)
        local body = make("TextLabel", {Text = "", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1, TextColor3 = T.Text, Font = Enum.Font.Gotham, TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true}, f)
        return f, body
    end
    local activeF, activeBody = panel("Активные функции")
    local musicF, musicBody = panel("♪ Сейчас играет")

    local fps = 60
    table.insert(Conns, RunService.RenderStepped:Connect(function(dt) fps = fps * 0.95 + (1 / math.max(dt, 0.001)) * 0.05 end))
    local acc = 0
    table.insert(Conns, RunService.Heartbeat:Connect(function(dt)
        acc += dt
        if acc < 0.4 then return end
        acc = 0
        if bar.Visible then
            local ping = 0
            pcall(function() ping = math.floor(LP:GetNetworkPing() * 1000) end)
            barLbl.Text = "BroHub  |  " .. LP.DisplayName .. "  |  " .. math.floor(fps) .. " FPS  |  " .. ping .. " ms  |  " .. os.date("%H:%M")
        end
        if activeF.Visible then
            local t = {}
            if S.fly then t[#t + 1] = "Полёт" end
            if S.noclip then t[#t + 1] = "Noclip" end
            if S.speed then t[#t + 1] = "Скорость" end
            if S.infjump then t[#t + 1] = "Беск. прыжок" end
            if S.esp then t[#t + 1] = "ESP" end
            if S.fullbright then t[#t + 1] = "Fullbright" end
            for k, v in pairs(Flags) do if v then t[#t + 1] = k end end
            table.sort(t)
            activeBody.Text = #t > 0 and ("● " .. table.concat(t, "\n● ")) or "—"
        end
        if musicF.Visible then musicBody.Text = MU.status end
    end))
    H.Toggle("Статус-бар (ник, FPS, пинг, время)", false, function(v) bar.Visible = v end)
    H.Toggle("Список активных функций", false, function(v) activeF.Visible = v end)
    H.Toggle("Виджет «Сейчас играет»", false, function(v) musicF.Visible = v end)

    -- прицел
    local ch = {style = "cross", size = 10, thick = 2, gap = 3, color = nil}
    local cf = make("Frame", {Size = UDim2.fromOffset(60, 60), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, -GuiService:GetGuiInset().Y / 2), BackgroundTransparency = 1, Visible = false}, Gui)
    local function drawCH()
        cf:ClearAllChildren()
        local cl = ch.color or T.Accent2
        local mid = {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5)}
        if ch.style == "dot" then
            local d = make("Frame", {Size = UDim2.fromOffset(ch.thick * 2, ch.thick * 2), AnchorPoint = mid.AnchorPoint,
                Position = mid.Position, BackgroundColor3 = cl, BorderSizePixel = 0}, cf)
            round(d, 99)
        elseif ch.style == "circle" then
            local f = make("Frame", {Size = UDim2.fromOffset(ch.size * 2, ch.size * 2), AnchorPoint = mid.AnchorPoint,
                Position = mid.Position, BackgroundTransparency = 1}, cf)
            round(f, 99)
            make("UIStroke", {Color = cl, Thickness = ch.thick}, f)
        else
            local g, s, t = ch.gap, ch.size, ch.thick
            local function bar2(w, h, x, y)
                make("Frame", {Size = UDim2.fromOffset(w, h), AnchorPoint = mid.AnchorPoint, Position = UDim2.new(0.5, x, 0.5, y),
                    BackgroundColor3 = cl, BorderSizePixel = 0}, cf)
            end
            bar2(t, s, 0, -(g + s / 2)) bar2(t, s, 0, g + s / 2) bar2(s, t, -(g + s / 2), 0) bar2(s, t, g + s / 2, 0)
        end
    end
    drawCH()
    H.Toggle("Свой прицел", false, function(v) cf.Visible = v end)
    H.Button("Прицел: крест", function() ch.style = "cross" drawCH() end)
    H.Button("Прицел: точка", function() ch.style = "dot" drawCH() end)
    H.Button("Прицел: круг", function() ch.style = "circle" drawCH() end)
    H.Slider("Размер прицела", 4, 30, 10, function(v) ch.size = v drawCH() end)
    H.Slider("Толщина прицела", 1, 5, 2, function(v) ch.thick = v drawCH() end)
    H.Slider("Зазор прицела", 0, 12, 3, function(v) ch.gap = v drawCH() end)
    H.Button("Цвет прицела: тема", function() ch.color = nil drawCH() end)
    H.Button("Цвет прицела: белый", function() ch.color = Color3.new(1, 1, 1) drawCH() end)
    H.Button("Цвет прицела: красный", function() ch.color = Color3.fromRGB(255, 70, 70) drawCH() end)
    H.Button("Цвет прицела: зелёный", function() ch.color = Color3.fromRGB(80, 255, 120) drawCH() end)
end

---------------------------------------------------------------- ПРЕВЬЮ ПЕРСОНАЖА
do
    local Pv = newTab("Превью")
    local f = Pv.Frame(200)
    local vp = make("ViewportFrame", {Size = UDim2.new(1, -12, 1, -12), Position = UDim2.fromOffset(6, 6),
        BackgroundColor3 = T.Bg, BorderSizePixel = 0, Ambient = Color3.fromRGB(180, 160, 220), LightColor = Color3.new(1, 1, 1)}, f)
    round(vp, 8)
    local vcam = make("Camera", {FieldOfView = 40}, vp)
    vp.CurrentCamera = vcam
    local clone, spin, ang = nil, true, 0

    local function show(ch)
        if clone then clone:Destroy() clone = nil end
        if not ch then return end
        local was = ch.Archivable
        ch.Archivable = true
        local cl = ch:Clone()
        ch.Archivable = was
        if not cl then return end
        for _, d in ipairs(cl:GetDescendants()) do
            if d:IsA("BaseScript") or d:IsA("Sound") then
                d:Destroy()
            elseif d:IsA("BasePart") then
                d.Anchored = true
            end
        end
        local h = cl:FindFirstChildOfClass("Humanoid")
        if h then h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end
        cl.Parent = vp
        cl:PivotTo(CFrame.new(0, 0, 0))
        local _, size = cl:GetBoundingBox()
        vcam.CFrame = CFrame.new(Vector3.new(0, size.Y * 0.1, size.Y * 1.9), Vector3.new(0, 0, 0))
        clone = cl
    end

    table.insert(Conns, RunService.Heartbeat:Connect(function(dt)
        if not (clone and spin and Main.Visible and Pages["Превью"].Visible) then return end
        ang += dt * 1.2
        clone:PivotTo(CFrame.Angles(0, ang, 0))
    end))

    Pv.Button("Обновить превью (я)", function() show(LP.Character) end)
    Pv.Input("Превью игрока", "ник", function(name)
        name = name:lower()
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Name:lower():find(name, 1, true) or p.DisplayName:lower():find(name, 1, true) then show(p.Character) return end
        end
    end)
    Pv.Toggle("Вращение", true, function(v) spin = v end)
    table.insert(Conns, LP.CharacterAdded:Connect(function(ch) task.wait(1.5) show(ch) end))
    task.spawn(function() task.wait(0.5) show(LP.Character) end)
end

selectTab("Игрок")

---------------------------------------------------------------- УНИЧТОЖЕНИЕ
local function destroy()
    S.fly, S.noclip, S.speed, S.jump = false, false, false, false
    stopFly()
    for p in pairs(ESP) do clearESP(p) end
    setFullbright(false)
    Cam.FieldOfView = origFOV
    workspace.Gravity = origGravity
    if MU.sound then MU.sound:Destroy() end
    for _, f in ipairs(Cleanups) do pcall(f) end
    for _, c in ipairs(Conns) do pcall(function() c:Disconnect() end) end
    Gui:Destroy()
end
if getgenv then getgenv().BroHub = destroy end
