-- catsmoke anti-cheat disabler
return function(Services, Entity)
    local Disabler = {
        Enabled = false,
        Originals = {}
    }

    function Disabler:Enable()
        if self.Enabled then return end
        self.Enabled = true
        
        local success, Data = pcall(function()
            return game:GetService("ReplicatedStorage"):WaitForChild("Data", 5)
        end)
        
        if not success then
            warn("[catsmoke] Could not find Data controller (Are you in BedWars?)")
            return
        end
        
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
        
        -- Disable block break rate checks
        local BlockBreak = Controllers:FindFirstChild("BlockBreakController")
        if BlockBreak then
            pcall(function()
                if BlockBreak.blockBreaker and BlockBreak.blockBreaker.setCooldown then
                    self.Originals.setCooldown = BlockBreak.blockBreaker.setCooldown
                    BlockBreak.blockBreaker.setCooldown = function(self, time)
                        self.cooldown = 0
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
            
            local BlockBreak = Controllers:FindFirstChild("BlockBreakController")
            if BlockBreak and BlockBreak.blockBreaker and self.Originals.setCooldown then
                BlockBreak.blockBreaker.setCooldown = self.Originals.setCooldown
            end
        end
        
        print("[catsmoke] Anti-cheat disabler disabled")
    end

    return Disabler
end
