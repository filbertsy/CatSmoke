-- catsmoke orchestrator
local BaseUrl = "https://raw.githubusercontent.com/filbertsy/CatSmoke/main/src/"

local function Fetch(Module, ...)
    local ok, code = pcall(game.HttpGet, game, BaseUrl .. Module)
    if not ok then
        warn("[catsmoke] Fetch failed: " .. Module .. " | " .. tostring(code))
        return nil
    end

    local fn, err = loadstring(code, Module)
    if not fn then
        warn("[catsmoke] Compile failed: " .. Module .. " | " .. tostring(err))
        return nil
    end

    -- Execute the module with provided arguments
    local ran, result = pcall(fn, ...)
    if not ran then
        warn("[catsmoke] Runtime failed: " .. Module .. " | " .. tostring(result))
        return nil
    end

    -- If the result is a function (factory), execute it to get the actual module
    if type(result) == "function" then
        local initRan, initResult = pcall(result)
        if not initRan then
            warn("[catsmoke] Init failed: " .. Module .. " | " .. tostring(initResult))
            return nil
        end
        result = initResult
    end

    print("[catsmoke] Loaded: " .. Module)
    return result
end

-- 1. Load Services first
local Services = Fetch("services.lua")

-- 2. Load Entity, passing Services
local Entity = Services and Fetch("entity.lua", Services)

-- 3. Load UI
local UI = Fetch("ui.lua")

-- 4. Load Disabler, passing Services and Entity
local Disabler = (Services and Entity) and Fetch("disabler.lua", Services, Entity)

if not (Services and Entity and UI) then
    warn("[catsmoke] Failed to load core modules. Check warnings above.")
    return
end

print("[catsmoke] Base loaded. Building features...")

-- Feature: Speed
local SpeedToggle = UI.Tabs.Main:AddToggle("Speed", { Title = "Speed", Default = false })
local SpeedSlider = UI.Tabs.Main:AddSlider("SpeedVal", { Title = "Walk Speed", Default = 16, Min = 16, Max = 100, Rounding = 0 })

-- Feature: AC Disabler
local DisablerToggle = UI.Tabs.Main:AddToggle("Disabler", { Title = "AC Disabler", Default = false })
DisablerToggle:OnChanged(function(Value)
    if Disabler then
        if Value then
            Disabler:Enable()
        else
            Disabler:Disable()
        end
    end
end)

-- Apply speed every frame
Services.RunService.RenderStepped:Connect(function()
    if not Entity or not Entity.Alive or not Entity.Humanoid then return end
    
    if SpeedToggle.Value then
        Entity.Humanoid.WalkSpeed = SpeedSlider.Value
    else
        if Entity.Humanoid.WalkSpeed ~= 16 then
            Entity.Humanoid.WalkSpeed = 16
        end
    end
end)

print("[catsmoke] Features initialized. UI should be visible.")
