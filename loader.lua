--!nocheck
if not game:IsLoaded() then game.Loaded:Wait() end

local HttpService = game:GetService("HttpService")
local Directory = "catsmoke"
local RepoOwner = "filbertsy"
local RepoName = "CatSmoke"
local Branch = "main"

-- Polyfills
local isfile = isfile or function(path)
    local success, _ = pcall(readfile, path)
    return success
end
local isfolder = isfolder or function(path)
    local success, _ = pcall(listfiles, path)
    return success
end

local function EnsureFolder(path)
    if not isfolder(path) then makefolder(path) end
end

EnsureFolder(Directory)

-- Direct Raw Fetch (No API, No JSON)
local function GetRawFile(Path)
    local success, result = pcall(function()
        return game:HttpGet(`https://raw.githubusercontent.com/{RepoOwner}/{RepoName}/{Branch}/{Path}`)
    end)
    if success then return result end
    return nil
end

-- Check Version
local remoteVersion = GetRawFile("version.txt")
if not remoteVersion then
    warn("[catsmoke] Could not reach GitHub Raw")
    return
end

local versionPath = `{Directory}/version.txt`
local mainPath = `{Directory}/main.lua`

local needsUpdate = not isfile(versionPath) or readfile(versionPath) ~= remoteVersion

if needsUpdate then
    warn("[catsmoke] Updating...")
    
    -- Download main.lua
    local mainCode = GetRawFile("src/main.lua")
    if mainCode then
        writefile(mainPath, mainCode)
        writefile(versionPath, remoteVersion)
        warn("[catsmoke] Update complete")
    else
        warn("[catsmoke] Failed to download main.lua")
        return
    end
else
    warn("[catsmoke] Already up to date")
end

-- Execute
if isfile(mainPath) then
    local success, err = pcall(function()
        loadstring(readfile(mainPath))()
    end)
    if not success then
        warn("[catsmoke] Execution error: " .. tostring(err))
    end
else
    warn("[catsmoke] main.lua not found")
end
