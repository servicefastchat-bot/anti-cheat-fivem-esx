-- Client-side Integrity Verification
-- Ensures client files haven't been modified

local ClientHashes = {}
local IntegrityCheckInterval = 30000 -- Check every 30 seconds

-- Initialize client integrity
Citizen.CreateThread(function()
    print('^2[Anti-Cheat] ^7Client integrity system initialized')
    
    -- Calculate initial hashes
    CalculateClientHashes()
    
    -- Start integrity checks
    StartClientIntegrityChecks()
end)

-- Calculate client file hashes
function CalculateClientHashes()
    local resourceFiles = {
        'client/main.lua',
        'client/detection.lua',
        'client/integrity.lua',
        'config.lua'
    }
    
    for _, filename in ipairs(resourceFiles) do
        local content = LoadResourceFile(GetCurrentResourceName(), filename)
        if content then
            local hash = CalculateStringHash(content)
            ClientHashes[filename] = hash
            print('^2[Anti-Cheat] ^7Calculated hash for ' .. filename .. ': ' .. hash)
        end
    end
end

-- Calculate string hash
function CalculateStringHash(str)
    local hash = 0
    for i = 1, #str do
        hash = hash + string.byte(str, i)
        hash = hash * 31
        hash = hash % 4294967296
    end
    return tostring(hash)
end

-- Start client integrity checks
function StartClientIntegrityChecks()
    Citizen.CreateThread(function()
        while true do
            Citizen.Wait(IntegrityCheckInterval)
            
            CheckClientIntegrity()
        end
    end)
end

-- Check client integrity
function CheckClientIntegrity()
    local resourceFiles = {
        'client/main.lua',
        'client/detection.lua',
        'client/integrity.lua',
        'config.lua'
    }
    
    for _, filename in ipairs(resourceFiles) do
        local content = LoadResourceFile(GetCurrentResourceName(), filename)
        if content then
            local currentHash = CalculateStringHash(content)
            local originalHash = ClientHashes[filename]
            
            if currentHash ~= originalHash then
                print('^1[Anti-Cheat] ^7Client file modified: ' .. filename)
                TriggerServerEvent('anticheat:reportViolation', 'client_tampering', 'Client file modified: ' .. filename)
                
                -- Reload the resource
                TriggerServerEvent('anticheat:reloadResource')
                return
            end
        end
    end
end

-- Detect script execution tampering
Citizen.CreateThread(function()
    local originalExecuteCommand = ExecuteCommand
    
    -- Monitor ExecuteCommand calls
    -- This is a basic check and may need more sophisticated detection
end)

-- Detect memory tampering
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(10000)
        
        if not DetectionEnabled then goto continue end
        
        CheckMemoryIntegrity()
        
        ::continue::
    end
end)

-- Check memory integrity
function CheckMemoryIntegrity()
    -- Check for common memory manipulation patterns
    local ped = PlayerPedId()
    
    if DoesEntityExist(ped) then
        -- Check for frozen entities
        if IsEntityFrozen(ped) and not IsPedInAnyVehicle(ped, false) then
            TriggerServerEvent('anticheat:reportViolation', 'memory_tampering', 'Entity frozen')
            UnfreezeEntity(ped)
        end
        
        -- Check for collision disabled
        if not IsEntityCollisionEnabled(ped) then
            TriggerServerEvent('anticheat:reportViolation', 'memory_tampering', 'Collision disabled')
            SetEntityCollision(ped, true, true)
        end
        
        -- Check for gravity disabled
        if not HasEntityGravity(ped) and not IsPedInAnyVehicle(ped, false) and not IsPedFalling(ped) then
            TriggerServerEvent('anticheat:reportViolation', 'memory_tampering', 'Gravity disabled')
            SetEntityGravity(ped, true)
        end
    end
end

-- Detect anti-cheat bypass attempts
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(5000)
        
        if not DetectionEnabled then goto continue end
        
        CheckAntiCheatBypass()
        
        ::continue::
    end
end)

-- Check for anti-cheat bypass attempts
function CheckAntiCheatBypass()
    -- Check if detection was disabled
    if not DetectionEnabled then
        -- Check if it was disabled legitimately
        -- Add your own checks here
    end
    
    -- Check for suspicious native calls
    local ped = PlayerPedId()
    if DoesEntityExist(ped) then
        -- Check if player is trying to hide
        if IsEntityVisible(ped) == false and not IsPedInAnyVehicle(ped, false) then
            TriggerServerEvent('anticheat:reportViolation', 'ac_bypass', 'Player trying to hide')
            SetEntityVisible(ped, true, false)
        end
    end
    
    -- Check for network manipulation
    local networkLatency = GetNetworkLatency(PlayerId())
    if networkLatency > 1000 then
        TriggerServerEvent('anticheat:reportViolation', 'network_manipulation', 'High network latency: ' .. networkLatency)
    end
end

-- Detect resource tampering
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(15000)
        
        if not DetectionEnabled then goto continue end
        
        CheckResourceTampering()
        
        ::continue::
    end
end)

-- Check for resource tampering
function CheckResourceTampering()
    -- Check if any resources have been stopped or started unexpectedly
    local currentResources = {}
    local numResources = GetNumResources()
    
    for i = 0, numResources - 1 do
        local resourceName = GetResourceByFindIndex(i)
        if resourceName then
            currentResources[resourceName] = true
        end
    end
    
    -- Compare with known resources
    -- Add your own logic here
end

-- Detect file system tampering
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(20000)
        
        if not DetectionEnabled then goto continue end
        
        CheckFileSystemTampering()
        
        ::continue::
    end
end)

-- Check for file system tampering
function CheckFileSystemTampering()
    -- Check if any files have been modified
    -- This is a basic check and may need more sophisticated detection
    
    local resourceFiles = {
        'client/main.lua',
        'client/detection.lua',
        'client/integrity.lua',
        'config.lua'
    }
    
    for _, filename in ipairs(resourceFiles) do
        local fileTime = GetResourceFileTime(GetCurrentResourceName(), filename)
        -- Add your own logic to check file modification times
    end
end

-- Export functions
exports('CalculateClientHashes', CalculateClientHashes)
exports('CheckClientIntegrity', CheckClientIntegrity)
exports('GetClientHashes', function()
    return ClientHashes
end)

-- Command to manually check integrity
RegisterCommand('checkclientintegrity', function(source, args, rawCommand)
    print('^2[Anti-Cheat] ^7Checking client integrity...')
    
    CheckClientIntegrity()
    
    print('^2[Anti-Cheat] ^7Client integrity check complete')
end)
