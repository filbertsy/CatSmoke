-- catsmoke entity tracker
return function(Services)
    local Entity = {
        Alive = false,
        Character = nil,
        RootPart = nil,
        Humanoid = nil,
    }

    local function UpdateCharacter()
        local Char = Services.LocalPlayer.Character
        if not Char then 
            Entity.Alive = false 
            return 
        end
        
        Entity.Character = Char
        -- Use WaitForChild with a timeout to ensure they exist
        Entity.RootPart = Char:WaitForChild("HumanoidRootPart", 5)
        Entity.Humanoid = Char:WaitForChild("Humanoid", 5)
        
        if Entity.RootPart and Entity.Humanoid then
            Entity.Alive = Entity.Humanoid.Health > 0
        end
    end

    UpdateCharacter()
    Services.LocalPlayer.CharacterAdded:Connect(UpdateCharacter)
    
    -- Continuously update Alive state based on health
    Services.RunService.RenderStepped:Connect(function()
        if Entity.Humanoid then
            Entity.Alive = Entity.Humanoid.Health > 0
        else
            Entity.Alive = false
        end
    end)

    return Entity
end
