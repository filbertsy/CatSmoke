-- CatSmoke local-player state tracker
local Services = ...

local Entity = {
    Alive = false,
    Character = nil,
    RootPart = nil,
    Humanoid = nil,
}

local function UpdateCharacter(Character)
    Character = Character or Services.LocalPlayer.Character

    Entity.Character = Character
    Entity.RootPart = Character and Character:FindFirstChild("HumanoidRootPart") or nil
    Entity.Humanoid = Character and Character:FindFirstChildOfClass("Humanoid") or nil
    Entity.Alive = Entity.RootPart ~= nil
        and Entity.Humanoid ~= nil
        and Entity.Humanoid.Health > 0
end

Services.LocalPlayer.CharacterAdded:Connect(function(Character)
    UpdateCharacter(Character)
end)

Services.LocalPlayer.CharacterRemoving:Connect(function()
    Entity.Alive = false
    Entity.Character = nil
    Entity.RootPart = nil
    Entity.Humanoid = nil
end)

UpdateCharacter()

return Entity
