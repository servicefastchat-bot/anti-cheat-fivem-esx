-- Resource Integrity Verification System
-- Ensures that protected resources haven't been tampered with

local ResourceHashes = {}
local ResourceCheckInterval = 60000 -- Check every minute

-- Initialize resource integrity system
Citizen.CreateThread(function()
    if not Config.CheckResourceIntegrity then
        return
    end
    
    print('^2[Anti-Cheat] ^7Resource integrity system initialized')
    
    -- Calculate initial hashes
    CalculateResourceHashes()
    
    -- Start periodic checks
    StartIntegrityChecks()
end)

-- Calculate resource hashes
function CalculateResourceHashes()
    for _, resourceName in ipairs(Config.ProtectedResources) do
        local hash = CalculateResourceHash(resourceName)
        if hash then
            ResourceHashes[resourceName] = hash
            print('^2[Anti-Cheat] ^7Calculated hash for ' .. resourceName .. ': ' .. hash)
        else
            print('^1[Anti-Cheat] ^7Failed to calculate hash for ' .. resourceName)
        end
    end
end

-- Calculate hash for a resource
function CalculateResourceHash(resourceName)
    local files = {}
    
    -- Get all files in the resource
    local numFiles = GetNumResourceFiles(resourceName)
    
    for i = 0, numFiles - 1 do
        local filename = GetResourceFile(resourceName, i)
        if filename then
            table.insert(files, filename)
        end
    end
    
    if #files == 0 then
        return nil
    end
    
    -- Simple hash calculation (in production, use proper hashing)
    local hash = 0
    for _, filename in ipairs(files) do
        local content = LoadResourceFile(resourceName, filename)
        if content then
            for i = 1, #content do
                hash = hash + string.byte(content, i)
            end
        end
    end
    
    return tostring(hash)
end

-- Start integrity checks
function StartIntegrityChecks()
    Citizen.CreateThread(function()
        while true do
            Citizen.Wait(ResourceCheckInterval)
            
            for _, resourceName in ipairs(Config.ProtectedResources) do
                CheckResourceIntegrity(resourceName)
            end
        end
    end)
end

-- Check resource integrity
function CheckResourceIntegrity(resourceName)
    local currentHash = CalculateResourceHash(resourceName)
    local originalHash = ResourceHashes[resourceName]
    
    if not currentHash or not originalHash then
        print('^1[Anti-Cheat] ^7Failed to check integrity for ' .. resourceName)
        return
    end
    
    if currentHash ~= originalHash then
        print('^1[Anti-Cheat] ^7RESOURCE TAMPERING DETECTED: ' .. resourceName)
        print('^1[Anti-Cheat] ^7Original hash: ' .. originalHash)
        print('^1[Anti-Cheat] ^7Current hash: ' .. currentHash)
        
        -- Log to Discord
        if Config.DiscordWebhook ~= "" then
            SendDiscordIntegrityAlert(resourceName, originalHash, currentHash)
        end
        
        -- Take action (restart resource or alert admins)
        -- For now, just log
    end
end

-- Send Discord integrity alert
function SendDiscordIntegrityAlert(resourceName, originalHash, currentHash)
    local discordMessage = {
        username = Config.DiscordWebhookTitle,
        embeds = {
            {
                title = "🚨 Resource Tampering Detected",
                color = 16711680, -- Red
                fields = {
                    {name = "Resource", value = resourceName, inline = true},
                    {name = "Original Hash", value = originalHash, inline = true},
                    {name = "Current Hash", value = currentHash, inline = true},
                    {name = "Action", value = "Resource files have been modified!", inline = false}
                },
                timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")
            }
        }
    }
    
    PerformHttpRequest(Config.DiscordWebhook, function(err, text, headers) end, 'POST', json.encode(discordMessage), {['Content-Type'] = 'application/json'})
end

-- Export functions
exports('CalculateResourceHash', CalculateResourceHash)
exports('CheckResourceIntegrity', CheckResourceIntegrity)
exports('GetResourceHashes', function()
    return ResourceHashes
end)

-- Command to manually check integrity
RegisterCommand('checkintegrity', function(source, args, rawCommand)
    print('^2[Anti-Cheat] ^7Checking resource integrity...')
    
    for _, resourceName in ipairs(Config.ProtectedResources) do
        CheckResourceIntegrity(resourceName)
    end
    
    print('^2[Anti-Cheat] ^7Integrity check complete')
end, true)

-- Command to recalculate hashes
RegisterCommand('updatehashes', function(source, args, rawCommand)
    print('^2[Anti-Cheat] ^7Recalculating resource hashes...')
    
    CalculateResourceHashes()
    
    print('^2[Anti-Cheat] ^7Hashes updated')
end, true)
