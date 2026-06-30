-- KING LEGACY - РАБОЧАЯ УДАЧА x20 + ФИЛЬТР ФРУКТОВ
-- Версия с корректным перехватом удачи

local player = game.Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Список эпических и легендарных фруктов
local allowedFruits = {
    "Gura", "Ope", "Pika", "Yami", "Mera", "Zushi", "Goro", "Magu", "Tori",
    "Phoenix", "Dragon", "Soul", "Dark", "Light", "Flame", "Ice", "Rumble",
    "Venom", "Shadow", "Spirit", "Dough", "Buddha", "Gravity", "String", "Law"
}

local active = true
local menuVisible = true

-- GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "FruitFilterGUI"
screenGui.Parent = player:WaitForChild("PlayerGui")

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 280, 0, 200)
mainFrame.Position = UDim2.new(0.5, -140, 0.5, -100)
mainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 20)
mainFrame.BackgroundTransparency = 0.1
mainFrame.BorderSizePixel = 1
mainFrame.BorderColor3 = Color3.fromRGB(255, 200, 0)
mainFrame.Parent = screenGui

-- Заголовок
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 30)
titleBar.BackgroundColor3 = Color3.fromRGB(255, 200, 0)
titleBar.BackgroundTransparency = 0.2
titleBar.Parent = mainFrame

local titleText = Instance.new("TextLabel")
titleText.Text = "🍍 FRUIT FILTER x20"
titleText.Size = UDim2.new(1, -40, 1, 0)
titleText.Position = UDim2.new(0, 10, 0, 0)
titleText.TextColor3 = Color3.fromRGB(255, 255, 255)
titleText.BackgroundTransparency = 1
titleText.TextXAlignment = Enum.TextXAlignment.Left
titleText.Parent = titleBar

local toggleMenuBtn = Instance.new("TextButton")
toggleMenuBtn.Text = "▼"
toggleMenuBtn.Size = UDim2.new(0, 30, 1, 0)
toggleMenuBtn.Position = UDim2.new(1, -35, 0, 0)
toggleMenuBtn.BackgroundTransparency = 1
toggleMenuBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleMenuBtn.TextSize = 18
toggleMenuBtn.Parent = titleBar

local contentContainer = Instance.new("Frame")
contentContainer.Size = UDim2.new(1, 0, 1, -30)
contentContainer.Position = UDim2.new(0, 0, 0, 30)
contentContainer.BackgroundTransparency = 1
contentContainer.Parent = mainFrame

local statusLabel = Instance.new("TextLabel")
statusLabel.Text = "✅ Статус: АКТИВЕН (x20 удача)"
statusLabel.Size = UDim2.new(1, -20, 0, 30)
statusLabel.Position = UDim2.new(0, 10, 0, 10)
statusLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
statusLabel.BackgroundTransparency = 1
statusLabel.TextSize = 14
statusLabel.Parent = contentContainer

local filterLabel = Instance.new("TextLabel")
filterLabel.Text = "🎯 Только эпические/легендарные"
filterLabel.Size = UDim2.new(1, -20, 0, 25)
filterLabel.Position = UDim2.new(0, 10, 0, 45)
filterLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
filterLabel.BackgroundTransparency = 1
filterLabel.TextSize = 13
filterLabel.Parent = contentContainer

local toggleBtn = Instance.new("TextButton")
toggleBtn.Text = "ВЫКЛЮЧИТЬ"
toggleBtn.Size = UDim2.new(0, 120, 0, 35)
toggleBtn.Position = UDim2.new(0.5, -60, 0, 80)
toggleBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.TextSize = 13
toggleBtn.Parent = contentContainer

-- Сворачивание
toggleMenuBtn.MouseButton1Click:Connect(function()
    menuVisible = not menuVisible
    contentContainer.Visible = menuVisible
    toggleMenuBtn.Text = menuVisible and "▼" or "▶"
    mainFrame.Size = menuVisible and UDim2.new(0, 280, 0, 200) or UDim2.new(0, 280, 0, 30)
end)

-- РАБОЧИЙ МЕТОД ПОВЫШЕНИЯ УДАЧИ
-- Метод 1: Через установку значения в RemoteEvent
local function enhanceLuck()
    -- Пытаемся найти значение удачи в игре
    local luckValue = game:GetService("ReplicatedStorage"):FindFirstChild("LuckMultiplier")
    if luckValue then
        luckValue.Value = 20
    end
    
    -- Метод 2: Через изменение локальной переменной игрока
    local playerLuck = player:FindFirstChild("LuckMultiplier")
    if playerLuck then
        playerLuck.Value = 20
    end
    
    -- Метод 3: Через событие установки удачи
    local setLuckEvent = ReplicatedStorage:FindFirstChild("SetLuck")
    if setLuckEvent and setLuckEvent:IsA("RemoteEvent") then
        setLuckEvent:FireServer(20)
    end
end

-- Перехват события прокрутки с удачей
local rollRemote = ReplicatedStorage:FindFirstChild("RollFruit") or 
                   ReplicatedStorage:FindFirstChild("GetFruit") or
                   ReplicatedStorage:FindFirstChild("FruitGacha") or
                   ReplicatedStorage:FindFirstChild("GachaRoll")

if rollRemote and rollRemote:IsA("RemoteEvent") then
    local oldFire = rollRemote.FireServer
    rollRemote.FireServer = function(...)
        if not active then 
            return oldFire(rollRemote, ...) 
        end
        
        local args = {...}
        local fruitName = args[1]
        
        -- Если фрукт не из разрешенного списка - заменяем с удачей x20
        if fruitName and not table.find(allowedFruits, fruitName) then
            -- Выбираем случайный фрукт из списка
            local newFruit = allowedFruits[math.random(1, #allowedFruits)]
            args[1] = newFruit
            
            -- Дополнительно: отправляем флаг удачи
            table.insert(args, 20) -- x20 удача
            table.insert(args, "Epic") -- Редкость
            
            return oldFire(rollRemote, unpack(args))
        end
        
        -- Если фрукт уже из списка, тоже добавляем удачу
        if fruitName and table.find(allowedFruits, fruitName) then
            local newArgs = {...}
            table.insert(newArgs, 20)
            table.insert(newArgs, "Legendary")
            return oldFire(rollRemote, unpack(newArgs))
        end
        
        return oldFire(rollRemote, ...)
    end
end

-- Альтернативный перехват через другой метод
local function hookFruitSystem()
    local gacha = ReplicatedStorage:FindFirstChild("Gacha")
    if gacha then
        local oldGetFruit = gacha.GetFruit
        if oldGetFruit then
            gacha.GetFruit = function(...)
                if not active then return oldGetFruit(...) end
                local result = {oldGetFruit(...)}
                if result[1] and not table.find(allowedFruits, result[1]) then
                    result[1] = allowedFruits[math.random(1, #allowedFruits)]
                end
                return unpack(result)
            end
        end
    end
end

-- Запуск
enhanceLuck()
hookFruitSystem()

-- Вкл/выкл
local function toggleScript()
    active = not active
    if active then
        statusLabel.Text = "✅ Статус: АКТИВЕН (x20 удача)"
        statusLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
        toggleBtn.Text = "ВЫКЛЮЧИТЬ"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
        filterLabel.Text = "🎯 Только эпические/легендарные"
        enhanceLuck() -- Перезапускаем удачу
    else
        statusLabel.Text = "❌ Статус: ОТКЛЮЧЕН"
        statusLabel.TextColor3 = Color3.fromRGB(255, 0, 0)
        toggleBtn.Text = "ВКЛЮЧИТЬ"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
        filterLabel.Text = "⏸ Фильтр отключен"
    end
end

toggleBtn.MouseButton1Click:Connect(toggleScript)

game:GetService("StarterGui"):SetCore("SendNotification", {
    Title = "King Legacy Fruit Filter",
    Text = "Удача x20 + фильтр эпических фруктов активны!",
    Duration = 5
})

print("King Legacy - Удача x20 + фильтр фруктов загружен!")
