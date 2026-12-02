-- CatSmoke services wrapper
local cloneref = cloneref or function(reference)
    return reference
end

local Players = cloneref(game:GetService("Players"))

local Services = {
    Players = Players,
    RunService = cloneref(game:GetService("RunService")),
    UserInputService = cloneref(game:GetService("UserInputService")),
    ReplicatedStorage = cloneref(game:GetService("ReplicatedStorage")),
    Workspace = cloneref(game:GetService("Workspace")),
    Lighting = cloneref(game:GetService("Lighting")),
    LocalPlayer = Players.LocalPlayer,
}

return Services
