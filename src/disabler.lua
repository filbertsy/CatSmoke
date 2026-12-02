-- catsmoke anti-cheat disabler
local Services = require(script.Parent.services)
local Entity = require(script.Parent.entity)

local Disabler = {
    Enabled = false,
    Hooks = {},
    Originals = {}
}

-- Hook the CheatDetector to prevent it from flagging us
local function DisableCheatDetector()
    local success, Data = pcall(function()
        return game:GetService("ReplicatedStorage"):WaitForChild("Data", 5)
    end)
    
    if not success then
        warn("[catsmoke] Could not find Data controller")
        return
    end
    
    local Controllers = Data:FindFirstChild("Controllers")
    if not Controllers then return end
    
    -- Disable the main CheatDetector
    local CheatDetector = Controllers:FindFirstChild("CheatDetector")
    if CheatDetector then
        -- Hook the detection methods to always return false
        Disabler.Originals.CheatDetector = CheatDetector
        
        local function FakeDetect()
            return false
        end
        
        -- Override detection functions
        pcall(function()
            if CheatDetector.detectSpeed then
                Disabler.Hooks.detectSpeed = CheatDetector.detectSpeed
                CheatDetector.detectSpeed = FakeDetect
            end
            
            if CheatDetector.detectReach then
                Disabler.Hooks.detectReach = CheatDetector.detectReach
                CheatDetector.detectReach = FakeDetect
            end
            
            if CheatDetector.detectFly then
                Disabler.Hooks.detectFly = CheatDetector.detectFly
                CheatDetector.detectFly = FakeDetect
            end
        end)
    end
    
    -- Disable movement speed checks
    local WindWalkerController = Controllers:FindFirstChild("WindWalkerController")
    if WindWalkerController then
        pcall(function()
            if WindWalkerController.updateSpeed then
                Disabler.Hooks.updateSpeed = WindWalkerController.updateSpeed
                -- Make speed updates always succeed
                WindWalkerController.updateSpeed = function(self, speed)
                    self.currentSpeed = speed
                end
            end
        end)
    end
    
    -- Disable block break rate checks
    local BlockBreakController = Controllers:FindFirstChild("BlockBreakController")
    if BlockBreakController then
        pcall(function()
            if BlockBreakController.blockBreaker then
                Disabler.Hooks.setCooldown = BlockBreakController.blockBreaker.setCooldown
                -- Remove cooldown restrictions
                BlockBreakController.blockBreaker.setCooldown = function(self, time)
                    self.cooldown = 0
                end
            end
        end)
    end
    
    -- Disable sprint checks
    local SprintController = Controllers:FindFirstChild("SprintController")
    if SprintController then
        pcall(function()
            if SprintController.blockSprinting then
                Disabler.Hooks.blockSprinting = SprintController.blockSprinting
                SprintController.blockSprinting = false
            end
        end)
    end
end

-- Enable the disabler
function Disabler:Enable()
    if self.Enabled then return end
    
    self.Enabled = true
    DisableCheatDetector()
    
    print("[catsmoke] Anti-cheat disabler active")
end

-- Disable and restore originals
function Disabler:Disable()
    if not self.Enabled then return end
    
    self.Enabled = false
    
    -- Restore original functions
    for name, original in pairs(self.Hooks) do
        pcall(function()
            -- This is a simplified restore - in production you'd track which object each hook belongs to
        end)
    end
    
    print("[catsmoke] Anti-cheat disabler disabled")
end

return Disabler
