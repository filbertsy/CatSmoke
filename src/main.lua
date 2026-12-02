-- catsmoke main orchestrator
print("[catsmoke] Initializing...")

local RepoOwner = "filbertsy"
local RepoName = "CatSmoke"
local Branch = "main"
local BaseUrl = `https://raw.githubusercontent.com/{RepoOwner}/{RepoName}/{Branch}/src/`

local function Fetch(Module)
    local success, code = pcall(function()
        return game:HttpGet(BaseUrl .. Module)
    end)
    if not success then
        warn(`[catsmoke] Failed to fetch {Module}`)
        return nil
    end
    local fn, err = loadstring(code, Module)
    if not fn then
        warn(`[catsmoke] Compile error in {Module}: {err}`)
        return nil
    end
    return fn()
end

-- Load UI
local UI = Fetch("ui.lua")

if UI then
    print("[catsmoke] UI loaded successfully.")
    -- Future: Load BedWars modules here
else
    warn("[catsmoke] UI failed to load.")
end
