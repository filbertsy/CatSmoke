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

    local ran, result = pcall(fn, ...)
    if not ran then
        warn("[catsmoke] Runtime failed: " .. Module .. " | " .. tostring(result))
        return nil
    end

    print("[catsmoke] Loaded: " .. Module)
    return result
end

-- Load dependencies in order
local Services = Fetch("services.lua")
if not Services then
    warn("[catsmoke] Services failed to load.")
    return
end

local Entity = Fetch("entity.lua", Services)
local UI = Fetch("ui.lua")

if not (Entity and UI and UI.Tabs and UI.Tabs.Main) then
    warn("[catsmoke] Failed to load core modules. Check warnings above.")
    return
end

print("[catsmoke] Base loaded. Building features...")

-- Feature: Speed
local SpeedToggle = UI.Tabs.Main:AddToggle("Speed", {
    Title = "Speed",
    Default = false
})
local SpeedSlider = UI.Tabs.Main:AddSlider("SpeedVal", {
    Title = "Walk Speed",
    Default = 16,
    Min = 16,
    Max = 100,
    Rounding = 0
})

Services.RunService.RenderStepped:Connect(function()
    if not Entity.Alive or not Entity.Humanoid then
        return
    end

    if SpeedToggle.Value then
        Entity.Humanoid.WalkSpeed = SpeedSlider.Value
    elseif Entity.Humanoid.WalkSpeed ~= 16 then
        Entity.Humanoid.WalkSpeed = 16
    end
end)

print("[catsmoke] Features initialized. UI should be visible.")