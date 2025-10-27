-- Roblox Işınlanma Scripti
-- Developer: Ne_Quica

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local mouse = player:GetMouse()

-- Değişkenler
local isEnabled = true
local cooldown = false
local cooldownTime = 0 -- saniye (0 yaparak cooldown'u kaldırdık)
local scriptActive = true
local isMinimized = false
local screenGui = nil
local mainFrame = nil
local contentFrame = nil
local minimizeButton = nil
local closeButton = nil
local checkbox = nil
local statusLabel = nil

-- GUI oluşturma fonksiyonu
local function createGUI()
    if screenGui then
        screenGui:Destroy()
    end
    
    screenGui = Instance.new("ScreenGui")
    screenGui.Name = "TeleportGUI"
    screenGui.Parent = player.PlayerGui

    mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.new(0, 180, 0, 100)
    mainFrame.Position = UDim2.new(0, 10, 0, 10)
    mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    mainFrame.BorderSizePixel = 0
    mainFrame.BackgroundTransparency = 0.1
    mainFrame.Parent = screenGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = mainFrame

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(80, 80, 80)
    stroke.Thickness = 1
    stroke.Parent = mainFrame

    -- Başlık çubuğu
    local titleBar = Instance.new("Frame")
    titleBar.Name = "TitleBar"
    titleBar.Size = UDim2.new(1, 0, 0, 20)
    titleBar.Position = UDim2.new(0, 0, 0, 0)
    titleBar.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    titleBar.BorderSizePixel = 0
    titleBar.Parent = mainFrame

    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(0, 6)
    titleCorner.Parent = titleBar

    -- Başlık text
    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.Size = UDim2.new(0.6, 0, 1, 0)
    title.Position = UDim2.new(0, 5, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = "Işınlanma"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.TextSize = 12
    title.Font = Enum.Font.GothamSemibold
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = titleBar

    -- Minimize butonu (-)
    minimizeButton = Instance.new("TextButton")
    minimizeButton.Name = "MinimizeButton"
    minimizeButton.Size = UDim2.new(0, 18, 0, 18)
    minimizeButton.Position = UDim2.new(1, -40, 0, 1)
    minimizeButton.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    minimizeButton.BorderSizePixel = 0
    minimizeButton.Text = "-"
    minimizeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    minimizeButton.TextSize = 14
    minimizeButton.Font = Enum.Font.GothamBold
    minimizeButton.Parent = titleBar

    local minimizeCorner = Instance.new("UICorner")
    minimizeCorner.CornerRadius = UDim.new(0, 3)
    minimizeCorner.Parent = minimizeButton

    -- Close butonu (X)
    closeButton = Instance.new("TextButton")
    closeButton.Name = "CloseButton"
    closeButton.Size = UDim2.new(0, 18, 0, 18)
    closeButton.Position = UDim2.new(1, -20, 0, 1)
    closeButton.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
    closeButton.BorderSizePixel = 0
    closeButton.Text = "X"
    closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeButton.TextSize = 12
    closeButton.Font = Enum.Font.GothamBold
    closeButton.Parent = titleBar

    local closeCorner = Instance.new("UICorner")
    closeCorner.CornerRadius = UDim.new(0, 3)
    closeCorner.Parent = closeButton

    -- Buton hover efektleri
    local function setupButtonHover(button, defaultColor, hoverColor)
        button.MouseEnter:Connect(function()
            button.BackgroundColor3 = hoverColor
        end)
        
        button.MouseLeave:Connect(function()
            button.BackgroundColor3 = defaultColor
        end)
    end

    setupButtonHover(minimizeButton, Color3.fromRGB(60, 60, 60), Color3.fromRGB(80, 80, 80))
    setupButtonHover(closeButton, Color3.fromRGB(200, 60, 60), Color3.fromRGB(220, 80, 80))

    -- İçerik alanı
    contentFrame = Instance.new("Frame")
    contentFrame.Name = "ContentFrame"
    contentFrame.Size = UDim2.new(1, 0, 1, -20)
    contentFrame.Position = UDim2.new(0, 0, 0, 20)
    contentFrame.BackgroundTransparency = 1
    contentFrame.Visible = true
    contentFrame.Parent = mainFrame

    -- Aktif/Pasif kontrolü
    local checkboxFrame = Instance.new("Frame")
    checkboxFrame.Name = "CheckboxFrame"
    checkboxFrame.Size = UDim2.new(1, -10, 0, 20)
    checkboxFrame.Position = UDim2.new(0, 5, 0, 5)
    checkboxFrame.BackgroundTransparency = 1
    checkboxFrame.Parent = contentFrame

    -- Checkbox kutusu
    checkbox = Instance.new("TextButton")
    checkbox.Name = "Checkbox"
    checkbox.Size = UDim2.new(0, 16, 0, 16)
    checkbox.Position = UDim2.new(0, 0, 0, 2)
    checkbox.BackgroundColor3 = isEnabled and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(80, 80, 80)
    checkbox.BorderSizePixel = 0
    checkbox.Text = ""
    checkbox.Parent = checkboxFrame

    local checkboxCorner = Instance.new("UICorner")
    checkboxCorner.CornerRadius = UDim.new(0, 3)
    checkboxCorner.Parent = checkbox

    local checkboxStroke = Instance.new("UIStroke")
    checkboxStroke.Color = Color3.fromRGB(150, 150, 150)
    checkboxStroke.Thickness = 1
    checkboxStroke.Parent = checkbox

    -- Checkbox label
    local checkboxLabel = Instance.new("TextLabel")
    checkboxLabel.Name = "CheckboxLabel"
    checkboxLabel.Size = UDim2.new(1, -20, 1, 0)
    checkboxLabel.Position = UDim2.new(0, 20, 0, 0)
    checkboxLabel.BackgroundTransparency = 1
    checkboxLabel.Text = "Işınlanma Aktif"
    checkboxLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    checkboxLabel.TextSize = 11
    checkboxLabel.Font = Enum.Font.Gotham
    checkboxLabel.TextXAlignment = Enum.TextXAlignment.Left
    checkboxLabel.Parent = checkboxFrame

    -- Bilgi metni
    local infoLabel = Instance.new("TextLabel")
    infoLabel.Name = "Info"
    infoLabel.Size = UDim2.new(1, -10, 0, 15)
    infoLabel.Position = UDim2.new(0, 5, 0, 30)
    infoLabel.BackgroundTransparency = 1
    infoLabel.Text = "R tuşu ile ışınlan (Spam yapabilirsin)"
    infoLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    infoLabel.TextSize = 10
    infoLabel.Font = Enum.Font.Gotham
    infoLabel.TextXAlignment = Enum.TextXAlignment.Left
    infoLabel.Parent = contentFrame

    -- Developer yazısı
    local developerLabel = Instance.new("TextLabel")
    developerLabel.Name = "Developer"
    developerLabel.Size = UDim2.new(1, -10, 0, 15)
    developerLabel.Position = UDim2.new(0, 5, 0, 50)
    developerLabel.BackgroundTransparency = 1
    developerLabel.Text = "Developer: Ne_Quica"
    developerLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
    developerLabel.TextSize = 9
    developerLabel.Font = Enum.Font.Gotham
    developerLabel.TextXAlignment = Enum.TextXAlignment.Left
    developerLabel.Parent = contentFrame
end

-- Checkbox toggle fonksiyonu
local function toggleCheckbox()
    isEnabled = not isEnabled
    
    if checkbox then
        if isEnabled then
            checkbox.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
        else
            checkbox.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
        end
    end
    
    print("Işınlanma " .. (isEnabled and "Aktif" or "Pasif"))
end

-- Menüyü küçültme fonksiyonu
local function toggleMinimize()
    if not mainFrame or not contentFrame then return end
    
    isMinimized = not isMinimized
    
    if isMinimized then
        -- Küçült - sadece başlık çubuğu göster
        mainFrame.Size = UDim2.new(0, 180, 0, 20)
        contentFrame.Visible = false
        minimizeButton.Text = "+"
    else
        -- Büyüt - tüm içeriği göster
        mainFrame.Size = UDim2.new(0, 180, 0, 100)
        contentFrame.Visible = true
        minimizeButton.Text = "-"
    end
end

-- Script'i tamamen kapatma fonksiyonu
local function closeScript()
    scriptActive = false
    if screenGui then
        screenGui:Destroy()
        screenGui = nil
        mainFrame = nil
        contentFrame = nil
        checkbox = nil
    end
    print("Işınlanma sistemi kapatıldı")
end

-- Buton event'lerini bağlama
local function setupButtonEvents()
    if minimizeButton then
        minimizeButton.MouseButton1Click:Connect(toggleMinimize)
    end
    
    if closeButton then
        closeButton.MouseButton1Click:Connect(closeScript)
    end
    
    if checkbox then
        checkbox.MouseButton1Click:Connect(toggleCheckbox)
        
        -- Checkbox hover efekti
        checkbox.MouseEnter:Connect(function()
            checkbox.UIStroke.Color = Color3.fromRGB(255, 255, 255)
        end)
        
        checkbox.MouseLeave:Connect(function()
            checkbox.UIStroke.Color = Color3.fromRGB(150, 150, 150)
        end)
    end
end

-- Işınlanma fonksiyonu (cooldown'suz)
local function teleportToMouse()
    if not scriptActive or not isEnabled then return end
    
    local character = player.Character
    if not character then return end
    
    local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
    if not humanoidRootPart then return end
    
    -- Mouse pozisyonunu al
    local targetPosition = mouse.Hit.Position + Vector3.new(0, 3, 0) -- Yükseklik ekle
    
    -- Işınlanma (cooldown yok)
    humanoidRootPart.CFrame = CFrame.new(targetPosition)
end

-- Fare ile sürükleme
local dragging = false
local dragInput, dragStart, startPos

local function update(input)
    if mainFrame and dragging then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end

-- Sürükleme event'lerini bağlama
local function setupDragEvents()
    if mainFrame then
        local titleBar = mainFrame:FindFirstChild("TitleBar")
        if titleBar then
            titleBar.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    dragging = true
                    dragStart = input.Position
                    startPos = mainFrame.Position
                    
                    input.Changed:Connect(function()
                        if input.UserInputState == Enum.UserInputState.End then
                            dragging = false
                        end
                    end)
                end
            end)

            titleBar.InputChanged:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseMovement then
                    dragInput = input
                end
            end)
        end
    end
end

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        update(input)
    end
end)

-- Input handler (spam yapılabilir)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    if input.KeyCode == Enum.KeyCode.R and scriptActive then
        teleportToMouse()
    end
end)

-- Başlangıçta GUI'yi oluştur ve event'leri bağla
createGUI()
setupButtonEvents()
setupDragEvents()

-- Başlangıç mesajı
print("=== Işınlanma Sistemi Yüklendi ===")
print("R tuşu - Işınlan (Spam yapabilirsin)")
print("Yeşil kutu - Aktif/Pasif yap")
print("- butonu - Menüyü küçült/büyüt")
print("X butonu - Sistemi kapat")
print("Başlık çubuğu - Menüyü sürükle")
print("Developer: Ne_Quica")
print("================================")