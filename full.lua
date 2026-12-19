-- [[ DELTA VISUALS v4.5 | FULL.LUA — PART 1 (State, Lighting, Weather, Hat & 3rd Person) ]] --
local Lighting, Players, RunService, TweenService, Workspace =
    game:GetService("Lighting"), game:GetService("Players"),
    game:GetService("RunService"), game:GetService("TweenService"), game:GetService("Workspace")
local Camera, LocalPlayer = Workspace.CurrentCamera, Players.LocalPlayer

getgenv().DV45 = {
    Settings = {
        ShaderMode = "Закат", BloomPreset = "Яркий", WeatherMode = "Искры",
        NeonAura = true, FloatingSparks = true, TornadoRing = true,
        CrystalChar = false, RainbowRGB = false, HighlightPlayers = true,
        HighlightProps = false, MotionBlur = true, DynamicFOV = true, ShowHUD = true,
        ThirdPerson = true, CameraDistance = 12, ChineseHat = true, HatRGB = true
    },
    DefaultFOV = Camera.FieldOfView,
    DefaultMinZoom = LocalPlayer.CameraMinZoomDistance,
    DefaultMaxZoom = LocalPlayer.CameraMaxZoomDistance,
    DefaultCamMode = LocalPlayer.CameraMode,
    BaseFOV = 88, IsClosing = false, Minimized = false,
    SavedMaterials = {}, Connections = {}
}
local D, S = getgenv().DV45, getgenv().DV45.Settings
function D.Track(c) table.insert(D.Connections, c) return c end

-- Погода вокруг камеры
local WP = Workspace:FindFirstChild("Delta_WeatherPart") or Instance.new("Part")
WP.Name, WP.Anchored, WP.CanCollide, WP.Transparency, WP.Size, WP.Parent =
    "Delta_WeatherPart", true, false, 1, Vector3.new(1, 1, 1), Workspace
local WE = WP:FindFirstChild("Delta_WeatherEmitter") or Instance.new("ParticleEmitter", WP)
WE.Name, WE.LockedToPart, D.WP = "Delta_WeatherEmitter", false, WP

function D.ApplyWeather(mode)
    WE.Enabled = (mode ~= "Выкл")
    if mode == "Снег" then
        WE.Texture, WE.LightEmission, WE.Size = "rbxassetid://241685484", 0.35, NumberSequence.new(0.45)
        WE.Color, WE.Rate, WE.Acceleration = ColorSequence.new(Color3.fromRGB(235, 245, 255)), 70, Vector3.new(0, -6, 0)
    elseif mode == "Дождь" then
        WE.Texture, WE.LightEmission = "rbxassetid://243660364", 0.9
        WE.Color, WE.Size, WE.Rate, WE.Acceleration =
            ColorSequence.new(Color3.fromRGB(110, 220, 255), Color3.fromRGB(210, 110, 255)),
            NumberSequence.new({NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 0.72)}), 115, Vector3.new(0, -45, 0)
    elseif mode == "Искры" then
        WE.Texture, WE.LightEmission = "rbxassetid://243660364", 1
        WE.Color, WE.Size, WE.Rate, WE.Acceleration =
            ColorSequence.new(Color3.fromRGB(0, 235, 255), Color3.fromRGB(255, 95, 210)),
            NumberSequence.new({NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 0)}), 38, Vector3.new(0, 2.5, 0)
    end
end

-- Шейдеры и атмосфера
function D.ApplyShaders(mode)
    for _, v in ipairs(Lighting:GetChildren()) do if v.Name:match("^Delta_") then v:Destroy() end end
    if mode == "Выкл" then Lighting.ClockTime, Lighting.Brightness = 14, 2 return end
    local bloom, cc, atmo, rays =
        Instance.new("BloomEffect", Lighting), Instance.new("ColorCorrectionEffect", Lighting),
        Instance.new("Atmosphere", Lighting), Instance.new("SunRaysEffect", Lighting)
    bloom.Name, cc.Name, atmo.Name, rays.Name = "Delta_Bloom", "Delta_Color", "Delta_Atmo", "Delta_SunRays"
    bloom.Intensity = S.BloomPreset == "Мягкий" and 0.4 or S.BloomPreset == "Ультра" and 1.15 or 0.72
    bloom.Size = S.BloomPreset == "Мягкий" and 18 or S.BloomPreset == "Ультра" and 38 or 26
    bloom.Threshold = S.BloomPreset == "Мягкий" and 1.3 or S.BloomPreset == "Ультра" and 0.7 or 1.0
    Lighting.GlobalShadows, Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale = true, 0.85, 1
    if mode == "Закат" then
        Lighting.ClockTime, Lighting.Brightness = 17.6, 2.4
        cc.Saturation, cc.Contrast, cc.TintColor = 0.35, 0.12, Color3.fromRGB(255, 225, 245)
        atmo.Density, atmo.Offset, atmo.Glare, atmo.Haze = 0.28, 0.2, 0.4, 1.5
        atmo.Color, atmo.Decay, rays.Intensity, rays.Spread = Color3.fromRGB(210, 175, 255), Color3.fromRGB(255, 160, 110), 0.22, 0.8
    elseif mode == "Киберпанк" then
        Lighting.ClockTime, Lighting.Brightness = 0.5, 1.65
        cc.Saturation, cc.Contrast, cc.TintColor = 0.52, 0.22, Color3.fromRGB(190, 210, 255)
        atmo.Density, atmo.Offset, atmo.Glare, atmo.Haze = 0.36, 0.1, 0.65, 2.3
        atmo.Color, atmo.Decay, rays.Intensity, rays.Spread = Color3.fromRGB(80, 30, 180), Color3.fromRGB(0, 220, 255), 0.06, 0.5
    elseif mode == "Космос" then
        Lighting.ClockTime, Lighting.Brightness = 23.2, 1.15
        cc.Saturation, cc.Contrast, cc.TintColor = 0.4, 0.28, Color3.fromRGB(175, 195, 255)
        atmo.Density, atmo.Offset, atmo.Glare, atmo.Haze = 0.42, 0, 0.25, 2.8
        atmo.Color, atmo.Decay, rays.Intensity, rays.Spread = Color3.fromRGB(28, 18, 68), Color3.fromRGB(130, 70, 255), 0, 0.2
    else
        Lighting.ClockTime, Lighting.Brightness = 11.2, 2.7
        cc.Saturation, cc.Contrast, cc.TintColor = 0.45, 0.14, Color3.fromRGB(220, 245, 255)
        atmo.Density, atmo.Offset, atmo.Glare, atmo.Haze = 0.22, 0.25, 0.5, 1.1
        atmo.Color, atmo.Decay, rays.Intensity, rays.Spread = Color3.fromRGB(115, 235, 255), Color3.fromRGB(215, 120, 255), 0.28, 0.9
    end
end

function D.UpdateBlur()
    local old = Lighting:FindFirstChild("Delta_DOF") if old then old:Destroy() end
    if S.MotionBlur then
        local dof = Instance.new("DepthOfFieldEffect", Lighting)
        dof.Name, dof.FarIntensity, dof.FocusDistance, dof.InFocusRadius, dof.NearIntensity = "Delta_DOF", 0.14, 48, 62, 0
    end
end

-- Вид от третьего лица
function D.ApplyCamera()
    if S.ThirdPerson then
        LocalPlayer.CameraMode = Enum.CameraMode.Classic
        LocalPlayer.CameraMinZoomDistance = S.CameraDistance
        LocalPlayer.CameraMaxZoomDistance = math.max(S.CameraDistance + 8, 25)
    else
        LocalPlayer.CameraMode = D.DefaultCamMode
        LocalPlayer.CameraMinZoomDistance = D.DefaultMinZoom
        LocalPlayer.CameraMaxZoomDistance = D.DefaultMaxZoom
    end
end

-- Китайская шляпа
function D.ApplyChineseHat(char)
    if not char then return end
    local old = char:FindFirstChild("Delta_ChineseHat") if old then old:Destroy() end
    if not S.ChineseHat then return end
    local head = char:WaitForChild("Head", 5) if not head then return end

    local hat = Instance.new("Part")
    hat.Name, hat.Size, hat.CanCollide, hat.Massless = "Delta_ChineseHat", Vector3.new(1, 1, 1), false, true
    hat.Material, hat.Color, hat.Parent = Enum.Material.Wood, Color3.fromRGB(225, 190, 125), char

    local mesh = Instance.new("SpecialMesh", hat)
    mesh.MeshType, mesh.MeshId, mesh.Scale = Enum.MeshType.FileMesh, "rbxassetid://1033714", Vector3.new(2.2, 0.9, 2.2)

    local weld = Instance.new("Weld", hat)
    weld.Part0, weld.Part1, weld.C0 = head, hat, CFrame.new(0, 0.75, 0)

    local ring = Instance.new("Part", hat)
    ring.Name, ring.Shape, ring.Size = "Delta_HatRim", Enum.PartType.Cylinder, Vector3.new(0.08, 3.8, 3.8)
    ring.CanCollide, ring.Massless, ring.Material = false, true, Enum.Material.Neon
    ring.Color = Color3.fromRGB(0, 225, 255)
    local rw = Instance.new("Weld", ring)
    rw.Part0, rw.Part1, rw.C0 = hat, ring, CFrame.new(0, -0.32, 0) * CFrame.Angles(0, 0, math.rad(90))
end
-- [[ DELTA VISUALS v4.5 | FULL.LUA — PART 2 (Character FX & ESP) ]] --
function D.ApplyCrystal(char, enabled)
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" and not p.Name:match("^Delta_") then
            if enabled then
                D.SavedMaterials[p] = D.SavedMaterials[p] or {p.Material, p.Transparency}
                p.Material, p.Transparency = Enum.Material.Glass, math.clamp(D.SavedMaterials[p][2] + 0.22, 0.22, 0.75)
            elseif D.SavedMaterials[p] then
                p.Material, p.Transparency = D.SavedMaterials[p][1], D.SavedMaterials[p][2]
            end
        end
    end
end

function D.ApplyCharacterVisuals(char)
    local hrp = char and char:WaitForChild("HumanoidRootPart", 5) if not hrp then return end
    for _, o in ipairs(char:GetDescendants()) do if o.Name:match("^DeltaVis_") then o:Destroy() end end
    if S.NeonAura then
        local a0, a1 = Instance.new("Attachment", hrp), Instance.new("Attachment", hrp)
        a0.Name, a0.Position, a1.Name, a1.Position = "DeltaVis_A0", Vector3.new(0, 1.6, 0), "DeltaVis_A1", Vector3.new(0, -1.6, 0)
        local tr = Instance.new("Trail", hrp)
        tr.Name, tr.Attachment0, tr.Attachment1, tr.Lifetime, tr.FaceCamera, tr.LightEmission = "DeltaVis_Trail", a0, a1, 0.7, true, 1
        tr.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 225, 255)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(190, 70, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 80, 180))
        })
        tr.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.18), NumberSequenceKeypoint.new(1, 1)})
        local pl = Instance.new("PointLight", hrp)
        pl.Name, pl.Color, pl.Brightness, pl.Range = "DeltaVis_Light", Color3.fromRGB(120, 200, 255), 2.8, 17
    end
    if S.FloatingSparks then
        local pe = Instance.new("ParticleEmitter", hrp)
        pe.Name, pe.Texture, pe.LightEmission, pe.Rate = "DeltaVis_Sparks", "rbxassetid://243660364", 1, 22
        pe.Color = ColorSequence.new(Color3.fromRGB(110, 235, 255), Color3.fromRGB(220, 100, 255))
        pe.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.38), NumberSequenceKeypoint.new(1, 0)})
        pe.Lifetime, pe.Speed, pe.SpreadAngle = NumberRange.new(0.6, 1.2), NumberRange.new(2, 5.5), Vector2.new(360, 360)
    end
    if S.TornadoRing then
        local ring = Instance.new("Part", char)
        ring.Name, ring.Size, ring.Transparency, ring.CanCollide, ring.Massless, ring.CFrame =
            "DeltaVis_Tornado", Vector3.new(6, 0.15, 6), 1, false, true, hrp.CFrame * CFrame.new(0, -2.5, 0)
        local w = Instance.new("WeldConstraint", ring) w.Part0, w.Part1 = hrp, ring
        local vx = Instance.new("ParticleEmitter", Instance.new("Attachment", ring))
        vx.Name, vx.Texture, vx.LightEmission, vx.Rate = "DeltaVis_Vortex", "rbxassetid://243098098", 1, 30
        vx.Color = ColorSequence.new(Color3.fromRGB(0, 230, 255), Color3.fromRGB(200, 80, 255))
        vx.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.8), NumberSequenceKeypoint.new(1, 2.3)})
        vx.RotSpeed, vx.SpreadAngle = NumberRange.new(140, 280), Vector2.new(360, 20)
    end
    D.ApplyCrystal(char, S.CrystalChar)
    D.ApplyChineseHat(char)
end

function D.UpdateHighlights()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local hl = plr.Character:FindFirstChild("DeltaVis_HL")
            if S.HighlightPlayers and not hl then
                hl = Instance.new("Highlight", plr.Character)
                hl.Name, hl.FillTransparency, hl.OutlineTransparency = "DeltaVis_HL", 0.8, 0.15
                hl.FillColor, hl.OutlineColor = Color3.fromRGB(140, 80, 255), Color3.fromRGB(80, 235, 255)
            elseif not S.HighlightPlayers and hl then hl:Destroy() end
        end
    end
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and obj:FindFirstChildWhichIsA("BasePart") and not Players:GetPlayerFromCharacter(obj) then
            local hl = obj:FindFirstChild("DeltaVis_PropHL")
            local pn = obj.Parent and obj.Parent.Name:lower() or ""
            local isProp = pn:find("toy") or pn:find("prop") or obj.Name:lower():find("box")
            if S.HighlightProps and isProp and not hl then
                hl = Instance.new("Highlight", obj)
                hl.Name, hl.FillTransparency, hl.OutlineTransparency = "DeltaVis_PropHL", 0.88, 0.25
                hl.FillColor, hl.OutlineColor = Color3.fromRGB(0, 210, 255), Color3.fromRGB(255, 110, 220)
            elseif (not S.HighlightProps or not isProp) and hl then hl:Destroy() end
        end
    end
end
-- [[ DELTA VISUALS v4.5 | FULL.LUA — PART 3 (UI, Animations & Loop) ]] --
local GuiParent = LocalPlayer:WaitForChild("PlayerGui")
if GuiParent:FindFirstChild("DeltaVisualsUI") then GuiParent.DeltaVisualsUI:Destroy() end

local Gui = Instance.new("ScreenGui", GuiParent)
Gui.Name, Gui.ResetOnSpawn, Gui.IgnoreGuiInset = "DeltaVisualsUI", false, true

local Hud = Instance.new("Frame", Gui)
Hud.Size, Hud.Position, Hud.BackgroundColor3, Hud.BackgroundTransparency =
    UDim2.new(0, 210, 0, 32), UDim2.new(0, 16, 0, 16), Color3.fromRGB(16, 14, 28), 0.25
Instance.new("UICorner", Hud).CornerRadius = UDim.new(0, 10)
local HudLbl = Instance.new("TextLabel", Hud)
HudLbl.Size, HudLbl.Position, HudLbl.BackgroundTransparency = UDim2.new(1, -14, 1, 0), UDim2.new(0, 8, 0, 0), 1
HudLbl.Text, HudLbl.TextColor3, HudLbl.Font, HudLbl.TextSize, HudLbl.TextXAlignment =
    "FPS: 60 | Закат", Color3.fromRGB(220, 240, 255), Enum.Font.GothamBold, 12, Enum.TextXAlignment.Left

local Main = Instance.new("Frame", Gui)
Main.Size, Main.Position, Main.BackgroundColor3, Main.BackgroundTransparency =
    UDim2.new(0, 284, 0, 430), UDim2.new(1, 340, 0.5, -215), Color3.fromRGB(16, 14, 28), 0.14
Main.Active, Main.Draggable, Main.ClipsDescendants, Main.Visible = true, true, true, false
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 16)
local MainScale = Instance.new("UIScale", Main) MainScale.Scale = 0.85
local Stroke = Instance.new("UIStroke", Main) Stroke.Thickness, Stroke.Color = 2, Color3.fromRGB(120, 220, 255)
local Grad = Instance.new("UIGradient", Stroke)
Grad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 230, 255)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(185, 80, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 85, 190))
})

local Title = Instance.new("TextLabel", Main)
Title.Size, Title.Position, Title.BackgroundTransparency = UDim2.new(1, -90, 0, 42), UDim2.new(0, 14, 0, 6), 1
Title.Text, Title.TextColor3, Title.Font, Title.TextSize, Title.TextXAlignment =
    "DELTA v4.5 + HAT", Color3.fromRGB(255, 255, 255), Enum.Font.GothamBlack, 16, Enum.TextXAlignment.Left

local Scroll = Instance.new("ScrollingFrame", Main)
Scroll.Size, Scroll.Position, Scroll.BackgroundTransparency = UDim2.new(1, -20, 1, -108), UDim2.new(0, 10, 0, 56), 1
Scroll.ScrollBarThickness, Scroll.AutomaticCanvasSize = 3, Enum.AutomaticSize.Y
Instance.new("UIListLayout", Scroll).Padding = UDim.new(0, 7)

local Controls = {}
local function AddCycle(txt, opts, key, fn)
    local b = Instance.new("TextButton", Scroll)
    b.Size, b.BackgroundColor3, b.Text = UDim2.new(1, -6, 0, 34), Color3.fromRGB(32, 26, 56), ""
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    local l = Instance.new("TextLabel", b)
    l.Size, l.Position, l.BackgroundTransparency = UDim2.new(0.54, 0, 1, 0), UDim2.new(0, 12, 0, 0), 1
    l.Text, l.TextColor3, l.Font, l.TextSize, l.TextXAlignment = txt, Color3.fromRGB(240, 240, 255), Enum.Font.GothamMedium, 12.5, Enum.TextXAlignment.Left
    local v = Instance.new("TextLabel", b)
    v.Size, v.Position, v.BackgroundTransparency = UDim2.new(0.42, 0, 1, 0), UDim2.new(0.56, -8, 0, 0), 1
    v.Text, v.TextColor3, v.Font, v.TextSize, v.TextXAlignment = tostring(S[key]), Color3.fromRGB(0, 230, 255), Enum.Font.GothamBold, 12, Enum.TextXAlignment.Right
    local i = table.find(opts, S[key]) or 1
    b.MouseButton1Click:Connect(function()
        i = (i % #opts) + 1 S[key] = opts[i] v.Text = tostring(opts[i]) fn(opts[i])
    end)
    Controls[key] = function() i = table.find(opts, S[key]) or 1 v.Text = tostring(S[key]) end
end

local function AddToggle(txt, key, fn)
    local b = Instance.new("TextButton", Scroll)
    b.Size, b.BackgroundColor3, b.Text = UDim2.new(1, -6, 0, 34), Color3.fromRGB(28, 24, 48), ""
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    local l = Instance.new("TextLabel", b)
    l.Size, l.Position, l.BackgroundTransparency = UDim2.new(0.75, 0, 1, 0), UDim2.new(0, 12, 0, 0), 1
    l.Text, l.TextColor3, l.Font, l.TextSize, l.TextXAlignment = txt, Color3.fromRGB(240, 240, 255), Enum.Font.GothamMedium, 12.5, Enum.TextXAlignment.Left
    local st = Instance.new("Frame", b)
    st.Size, st.Position = UDim2.new(0, 36, 0, 18), UDim2.new(1, -46, 0.5, -9)
    st.BackgroundColor3 = S[key] and Color3.fromRGB(0, 210, 255) or Color3.fromRGB(60, 58, 80)
    Instance.new("UICorner", st).CornerRadius = UDim.new(1, 0)
    local function Sync()
        TweenService:Create(st, TweenInfo.new(0.2), {
            BackgroundColor3 = S[key] and Color3.fromRGB(0, 210, 255) or Color3.fromRGB(60, 58, 80)
        }):Play()
    end
    b.MouseButton1Click:Connect(function() S[key] = not S[key] Sync() if fn then fn(S[key]) end end)
    Controls[key] = Sync
end

AddCycle("Небо", {"Закат", "Киберпанк", "Космос", "Неон-день", "Выкл"}, "ShaderMode", D.ApplyShaders)
AddCycle("Bloom", {"Мягкий", "Яркий", "Ультра"}, "BloomPreset", function() D.ApplyShaders(S.ShaderMode) end)
AddCycle("Погода", {"Искры", "Снег", "Дождь", "Выкл"}, "WeatherMode", D.ApplyWeather)
AddToggle("3-е лицо", "ThirdPerson", D.ApplyCamera)
AddCycle("Дистанция", {8, 12, 16, 22}, "CameraDistance", D.ApplyCamera)
AddToggle("Китайская шляпа", "ChineseHat", function() D.ApplyChineseHat(LocalPlayer.Character) end)
AddToggle("RGB ободок шляпы", "HatRGB")
AddToggle("Шлейф и свет", "NeonAura", function() D.ApplyCharacterVisuals(LocalPlayer.Character) end)
AddToggle("Искры", "FloatingSparks", function() D.ApplyCharacterVisuals(LocalPlayer.Character) end)
AddToggle("Торнадо", "TornadoRing", function() D.ApplyCharacterVisuals(LocalPlayer.Character) end)
AddToggle("Кристалл", "CrystalChar", function(v) D.ApplyCrystal(LocalPlayer.Character, v) end)
AddToggle("RGB аура", "RainbowRGB")
AddToggle("ESP игроков", "HighlightPlayers", D.UpdateHighlights)
AddToggle("ESP вещей", "HighlightProps", D.UpdateHighlights)
AddToggle("Blur", "MotionBlur", D.UpdateBlur)
AddToggle("Динамик FOV", "DynamicFOV", function(v) if not v then Camera.FieldOfView = D.DefaultFOV end end)
AddToggle("HUD FPS", "ShowHUD", function(v) Hud.Visible = v end)

local Reset = Instance.new("TextButton", Main)
Reset.Size, Reset.Position, Reset.BackgroundColor3 = UDim2.new(1, -24, 0, 32), UDim2.new(0, 12, 1, -42), Color3.fromRGB(48, 28, 66)
Reset.Text, Reset.TextColor3, Reset.Font, Reset.TextSize = "Сбросить визуалы", Color3.fromRGB(255, 215, 255), Enum.Font.GothamBold, 12
Instance.new("UICorner", Reset).CornerRadius = UDim.new(0, 8)
Reset.MouseButton1Click:Connect(function()
    S.ShaderMode, S.WeatherMode, S.CrystalChar, S.RainbowRGB, S.HighlightProps, S.DynamicFOV, S.ThirdPerson, S.ChineseHat =
        "Выкл", "Выкл", false, false, false, false, false, false
    D.ApplyShaders("Выкл") D.ApplyWeather("Выкл") D.ApplyCrystal(LocalPlayer.Character, false)
    D.ApplyChineseHat(LocalPlayer.Character) D.ApplyCamera() D.UpdateHighlights() Camera.FieldOfView = D.DefaultFOV
    for _, f in pairs(Controls) do f() end
end)

local Min = Instance.new("TextButton", Main)
Min.Size, Min.Position, Min.BackgroundTransparency, Min.Text, Min.TextColor3, Min.TextSize =
    UDim2.new(0, 26, 0, 26), UDim2.new(1, -62, 0, 10), 1, "-", Color3.fromRGB(210, 210, 235), 20
Min.MouseButton1Click:Connect(function()
    D.Minimized = not D.Minimized
    TweenService:Create(Main, TweenInfo.new(0.28, Enum.EasingStyle.Quint), {
        Size = D.Minimized and UDim2.new(0, 284, 0, 52) or UDim2.new(0, 284, 0, 430)
    }):Play()
end)

local Close = Instance.new("TextButton", Main)
Close.Size, Close.Position, Close.BackgroundTransparency, Close.Text, Close.TextColor3, Close.TextSize =
    UDim2.new(0, 26, 0, 26), UDim2.new(1, -34, 0, 10), 1, "x", Color3.fromRGB(255, 175, 230), 20
Close.MouseButton1Click:Connect(function()
    if D.IsClosing then return end D.IsClosing = true
    for _, c in ipairs(D.Connections) do c:Disconnect() end
    Camera.FieldOfView = D.DefaultFOV
    LocalPlayer.CameraMode, LocalPlayer.CameraMinZoomDistance, LocalPlayer.CameraMaxZoomDistance =
        D.DefaultCamMode, D.DefaultMinZoom, D.DefaultMaxZoom
    local t = TweenService:Create(Main, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
        Position = UDim2.new(1, 360, Main.Position.Y.Scale, Main.Position.Y.Offset), BackgroundTransparency = 1
    })
    TweenService:Create(MainScale, TweenInfo.new(0.32), {Scale = 0.65}):Play()
    t:Play() t.Completed:Connect(function() if D.WP then D.WP:Destroy() end Gui:Destroy() end)
end)

local Splash = Instance.new("Frame", Gui)
Splash.Size, Splash.Position, Splash.BackgroundColor3, Splash.BackgroundTransparency =
    UDim2.new(0, 320, 0, 140), UDim2.new(0.5, -160, 0.5, -70), Color3.fromRGB(14, 12, 26), 1
Instance.new("UICorner", Splash).CornerRadius = UDim.new(0, 18)
local SpScale = Instance.new("UIScale", Splash) SpScale.Scale = 0.6
local SpLbl = Instance.new("TextLabel", Splash)
SpLbl.Size, SpLbl.Position, SpLbl.BackgroundTransparency = UDim2.new(1, 0, 0, 46), UDim2.new(0, 0, 0, 16), 1
SpLbl.Text, SpLbl.TextColor3, SpLbl.Font, SpLbl.TextSize = "DELTA v4.5 + HAT", Color3.fromRGB(255, 255, 255), Enum.Font.GothamBlack, 22
local Bar = Instance.new("Frame", Splash)
Bar.Size, Bar.Position, Bar.BackgroundColor3 = UDim2.new(0, 0, 0, 8), UDim2.new(0.1, 0, 0, 86), Color3.fromRGB(0, 230, 255)
Instance.new("UICorner", Bar).CornerRadius = UDim.new(1, 0)

task.spawn(function()
    TweenService:Create(Splash, TweenInfo.new(0.4), {BackgroundTransparency = 0.1}):Play()
    TweenService:Create(SpScale, TweenInfo.new(0.5, Enum.EasingStyle.Back), {Scale = 1}):Play()
    for i = 1, 100, 4 do if D.IsClosing then return end Bar.Size = UDim2.new(0.8 * i / 100, 0, 0, 8) task.wait(0.02) end
    local out = TweenService:Create(Splash, TweenInfo.new(0.25), {BackgroundTransparency = 1})
    TweenService:Create(SpScale, TweenInfo.new(0.25), {Scale = 0.7}):Play()
    out:Play() out.Completed:Wait() Splash:Destroy()
    Main.Visible = true
    TweenService:Create(Main, TweenInfo.new(0.48, Enum.EasingStyle.Quint), {Position = UDim2.new(1, -304, 0.5, -215)}):Play()
    TweenService:Create(MainScale, TweenInfo.new(0.48, Enum.EasingStyle.Back), {Scale = 1}):Play()
end)

local hue, acc, frames = 0, 0, 0
D.Track(RunService.RenderStepped:Connect(function(dt)
    if D.IsClosing then return end
    Grad.Rotation = (Grad.Rotation + 1.3) % 360
    if D.WP then D.WP.Position = Camera.CFrame.Position + Vector3.new(0, 14, 0) end
    acc += dt frames += 1
    if acc >= 0.4 then HudLbl.Text = string.format("FPS: %d | %s", math.round(frames / acc), S.ShaderMode) acc, frames = 0, 0 end
    if S.DynamicFOV and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local t = math.clamp(D.BaseFOV + LocalPlayer.Character.HumanoidRootPart.AssemblyLinearVelocity.Magnitude * 0.22, D.BaseFOV, 112)
        Camera.FieldOfView += (t - Camera.FieldOfView) * math.clamp(dt * 7, 0, 1)
    end
    hue = (hue + dt * 0.25) % 1
    local c = Color3.fromHSV(hue, 0.85, 1)
    if LocalPlayer.Character then
        if S.RainbowRGB then
            local pl, tr = LocalPlayer.Character:FindFirstChild("DeltaVis_Light", true), LocalPlayer.Character:FindFirstChild("DeltaVis_Trail", true)
            if pl then pl.Color = c end if tr then tr.Color = ColorSequence.new(c) end
        end
        if S.HatRGB then
            local rim = LocalPlayer.Character:FindFirstChild("Delta_HatRim", true)
            if rim then rim.Color = c end
        end
    end
end))

D.ApplyShaders(S.ShaderMode) D.UpdateBlur() D.ApplyWeather(S.WeatherMode)
D.ApplyCamera() D.ApplyCharacterVisuals(LocalPlayer.Character) D.UpdateHighlights()
D.Track(LocalPlayer.CharacterAdded:Connect(function(c) task.wait(0.8) D.ApplyCamera() D.ApplyCharacterVisuals(c) end))
D.Track(Players.PlayerAdded:Connect(function(p) D.Track(p.CharacterAdded:Connect(function() task.wait(0.8) D.UpdateHighlights() end)) end))
