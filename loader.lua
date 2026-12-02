--!nocheck
if not game:IsLoaded()then game.Loaded:Wait()end
local H=game:GetService("HttpService")
local D="catsmoke"
local O="filbertsy"
local R="CatSmoke"
local B="main"
local isfile=isfile or function(p)local s,_=pcall(readfile,p)return s end
local isfolder=isfolder or function(p)local s,_=pcall(listfiles,p)return s end
if not isfolder(D)then makefolder(D)end
local s,r=pcall(function()return game:HttpGet(`https://api.github.com/repos/{O}/{R}/commits/{B}`)end)
if not s then warn("[catsmoke] Could not reach GitHub")return end
local d,j=pcall(H.JSONDecode,H,r)
if not d then warn("[catsmoke] Failed to parse response")return end
local c=`{D}/commit.txt`
local m=`{D}/main.lua`
local n=not isfile(c)or readfile(c)~=j.sha
if n then
warn("[catsmoke] Updating to "..j.sha)
local s2,r2=pcall(function()return game:HttpGet(`https://raw.githubusercontent.com/{O}/{R}/{B}/src/main.lua`)end)
if s2 then
writefile(m,r2)
writefile(c,j.sha)
warn("[catsmoke] Update complete")
else
warn("[catsmoke] Failed to download main.lua")
end
else
warn("[catsmoke] Already up to date")
end
if isfile(m)then
local s3,e=pcall(function()loadstring(readfile(m))()end)
if not s3 then warn("[catsmoke] Execution error: "..tostring(e))end
else
warn("[catsmoke] main.lua not found")
end
