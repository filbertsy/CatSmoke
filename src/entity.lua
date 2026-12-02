-- catsmoke entity tracker
-- Services is passed in by main.lua
return function(Services)
    local Entity = {
        Alive = false,
        Character = nil,
        RootPart = nil,
        Humanoid = nil,
    }

    local function UpdateCharacter(Character)
        local Char = Character or Services.LocalPlayer.Character
        if not Char then
            Entity.Alive = false
            Entity.Character = nil
            Entity.RootPart = nil
            Entity.Humanoid = nil
            return
        end

        Entity.Character = Char
        Entity.RootPart = Char:FindFirstChild("HumanoidRootPart")
        Entity.Humanoid = Char:FindFirstChildOfClass("Humanoid")
        Entity.Alive = Entity.RootPart ~= nil
            and Entity.Humanoid ~= nil
            and Entity.Humanoid.Health > 0
    end

    Services.LocalPlayer.CharacterAdded:Connect(UpdateCharacter)
    Services.LocalPlayer.CharacterRemoving:Connect(function()
        Entity.Alive = false
        Entity.Character = nil
        Entity.RootPart = nil
        Entity.Humanoid = nil
    end)

    UpdateCharacter()
    return Entity
end