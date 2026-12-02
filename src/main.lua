-- CatSmoke main orchestrator
local RepoOwner = "filbertsy"
local RepoName = "CatSmoke"
local Branch = "main"
local BaseUrl = "https://raw.githubusercontent.com/" .. RepoOwner .. "/" .. RepoName .. "/" .. Branch .. "/src/"

local function Fetch(Module, ...)
    local success, code = pcall(function()
        return game:HttpGet(BaseUrl .. Module)
    end)

    if not success then
        warn("[catsmoke] Failed to fetch " .. Module .. ": " .. tostring(code))
        return nil
    end

    local fn, err = loadstring(code, Module)
    if not fn then
        warn("[catsmoke] Compile error in " .. Module .. ": " .. tostring(err))
        return nil
    end

    local ran, result = pcall(fn, ...)
    if not ran then
        warn("[catsmoke] Runtime error in " .. Module .. ": " .. tostring(result))
        return nil
    end

    return result
end

local Services = Fetch("services.lua")
if not Services then
    return
end

local Entity = Fetch("entity.lua", Services)
local UI = Fetch("ui.lua", Services, Entity)

if Entity and UI then
    print("[catsmoke] Base loaded successfully.")
end
