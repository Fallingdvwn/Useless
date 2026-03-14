-- Yes we skid son
-- yes we love ai
local playersFolder = game:GetService("Workspace"):FindFirstChild("Game"):FindFirstChild("Players")

local alive = true
local downed = true
local bots = true

local alreadyDown = {}
local espLabels = {}

local function isBot(model)
    return model:FindFirstChild("Hitbox") ~= nil
end

local function getColor(model, isDown)
    if isDown then
        return Color3.new(0, 1, 0)
    elseif isBot(model) then
        return Color3.new(1, 0, 0)
    else
        return Color3.new(0, 0.5, 1)
    end
end

local function removeESP(playerName)
    if espLabels[playerName] then
        espLabels[playerName].label:Remove()
        espLabels[playerName] = nil
    end
end

local function createESP(model, isDown)
    if isBot(model) and not bots then return end
    if not isDown and not isBot(model) and not alive then return end
    if isDown and not downed then return end

    local rootPart = model:FindFirstChild("HumanoidRootPart")
    if not rootPart then return end

    local label = Drawing.new("Text")
    label.Text = isDown and model.Name .. " [DOWNED]" or isBot(model) and model.Name .. " [BOT]" or model.Name
    label.Color = getColor(model, isDown)
    label.Outline = true
    label.Center = true
    label.Size = 14
    label.Font = Drawing.Fonts.System
    label.Visible = false
    label.ZIndex = 6

    espLabels[model.Name] = {label = label, rootPart = rootPart}

    task.spawn(function()
        while espLabels[model.Name] do
            if not rootPart or not rootPart.Parent then
                removeESP(model.Name)
                break
            end

            local pos3D = rootPart.Position
            local screenPos, onScreen = WorldToScreen(pos3D)

            if onScreen then
                label.Position = Vector2.new(screenPos.X, screenPos.Y)
                label.Visible = true
            else
                label.Visible = false
            end

            task.wait(0.01)
        end
    end)
end

task.spawn(function()
    while true do
        for _, model in ipairs(playersFolder:GetChildren()) do
            local isDown = model:FindFirstChild("Revives") ~= nil

            if not espLabels[model.Name] then
                if isDown and downed then
                    createESP(model, true)
                    alreadyDown[model.Name] = true
                elseif not isDown then
                    createESP(model, false)
                end
            end

            if isDown and not alreadyDown[model.Name] then
                alreadyDown[model.Name] = true
                removeESP(model.Name)
                if downed then
                    createESP(model, true)
                end
            elseif not isDown and alreadyDown[model.Name] then
                alreadyDown[model.Name] = false
                removeESP(model.Name)
                createESP(model, false)
            end
        end
        task.wait(0.5)
    end
end)
