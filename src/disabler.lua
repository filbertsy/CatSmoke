-- catsmoke anti-cheat disabler
return function(Services, Entity)
    local Disabler = {
        Enabled = false,
        Originals = {}
    }

    function Disabler:Enable()
        if self.Enabled then return end
        
        local success, Data = pcall(function()
            return game:GetService("ReplicatedStorage"):WaitForChild("Data", 5)
        end)
        
        if not success then
            warn("[catsmoke] Could not find Data controller (Are you in BedWars?)")
            return
        end
        
        self.Enabled = true -- Set enabled only after confirming Data exists
        
        local Controllers = Data:FindFirstChild("Controllers")
        if not Controllers then return end
        
        -- Disable movement speed checks
        local WindWalker = Controllers:FindFirstChild("WindWalkerController")
        if WindWalker then
            pcall(function()
                if WindWalker.updateSpeed then
                    self.Originals.updateSpeed = WindWalker.updateSpeed
                    WindWalker.updateSpeed = function(self, speed)
                        self.currentSpeed = speed
                    end
                end
            end)
        end
        
        print("[catsmoke] Anti-cheat disabler active")
    end

    function Disabler:Disable()
        if not self.Enabled then return end
        self.Enabled = false
        
        local success, Data = pcall(function()
            return game:GetService("ReplicatedStorage"):WaitForChild("Data", 5)
        end)
        
        if success and Data:FindFirstChild("Controllers") then
            local Controllers = Data.Controllers
            local WindWalker = Controllers:FindFirstChild("WindWalkerController")
            if WindWalker and self.Originals.updateSpeed then
                WindWalker.updateSpeed = self.Originals.updateSpeed
            end
        end
        
        print("[catsmoke] Anti-cheat disabler disabled")
    end

    return Disabler
end
