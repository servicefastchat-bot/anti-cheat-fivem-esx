-- Main Server Anti-Cheat Script
-- Core detection and management system

local PlayerViolations = {}
local PlayerLastCheck = {}

-- Initialize anti-cheat
Citizen.CreateThread(function()
    print('^2[Anti-Cheat] ^7System initialized')
    print('^2[Anti-Cheat] ^7Loading configuration...')
    
    -- Load existing bans from database
    LoadBans()
    
    -- Start detection loops
    StartDetectionLoops()
    
    -- Setup event handlers
    SetupEventHandlers()
    
    print('^2[Anti-Cheat] ^7System ready and monitoring')
end)

-- Start detection loops
function StartDetectionLoops()
    -- Check for suspicious activity periodically
    Citizen.CreateThread(function()
        while true do
            Citizen.Wait(Config.DetectionInterval)
            
            -- Check all connected players
            for _, playerId in ipairs(GetPlayers()) do
                if not IsPlayerWhitelisted(playerId) then
                    CheckPlayerActivity(playerId)
                end
            end
        end
    end)
    
    -- Clean up old violations
    Citizen.CreateThread(function()
        while true do
            Citizen.Wait(Config.ViolationResetTime)
            CleanupOldViolations()
        end
    end)
end)

-- Setup event handlers
function SetupEventHandlers()
    -- Player connecting
    AddEventHandler('playerConnecting', function(name, setKickReason, deferrals)
        local playerId = source
        deferrals.defer()
        
        Citizen.Wait(100)
        
        -- Check if player is banned
        if IsPlayerBanned(playerId) then
            local banInfo = GetPlayerBanInfo(playerId)
            deferrals.done(Config.BanMessage .. "\nRaison: " .. banInfo.reason .. "\nExpire: " .. banInfo.expire)
            CancelEvent()
            return
        end
        
        deferrals.done()
    end)
    
    -- Player dropping
    AddEventHandler('playerDropped', function(reason)
        local playerId = source
        CleanupPlayerData(playerId)
    end)
    
    -- Receive violation reports from client
    RegisterNetEvent('anticheat:reportViolation')
    AddEventHandler('anticheat:reportViolation', function(violationType, details)
        local playerId = source
        if not IsPlayerWhitelisted(playerId) then
            HandleViolation(playerId, violationType, details)
        end
    end)
    
    -- Receive heartbeat from client
    RegisterNetEvent('anticheat:heartbeat')
    AddEventHandler('anticheat:heartbeat', function(data)
        local playerId = source
        PlayerLastCheck[playerId] = os.time()
        
        -- Validate client data
        ValidateClientData(playerId, data)
    end)
    
    -- Blacklisted event detection
    for _, eventName in ipairs(Config.BlacklistedEvents) do
        RegisterNetEvent(eventName)
        AddEventHandler(eventName, function()
            local playerId = source
            if not IsPlayerWhitelisted(playerId) then
                HandleViolation(playerId, 'blacklisted_event', 'Tried to trigger event: ' .. eventName)
            end
        end)
    end
end)

-- Check player activity
function CheckPlayerActivity(playerId)
    local lastCheck = PlayerLastCheck[playerId] or 0
    local currentTime = os.time()
    
    -- Check if client is sending heartbeats
    if currentTime - lastCheck > 10 then
        HandleViolation(playerId, 'no_heartbeat', 'Client not responding')
    end
end

-- Validate client data
function ValidateClientData(playerId, data)
    -- Check for suspicious data patterns
    if data.health and data.health > Config.MaxHealth then
        HandleViolation(playerId, 'invalid_health', 'Health exceeds maximum: ' .. data.health)
    end
    
    if data.armor and data.armor > Config.MaxArmor then
        HandleViolation(playerId, 'invalid_armor', 'Armor exceeds maximum: ' .. data.armor)
    end
    
    if data.weapon and IsWeaponBlacklisted(data.weapon) then
        HandleViolation(playerId, 'blacklisted_weapon', 'Blacklisted weapon detected: ' .. data.weapon)
    end
end)

-- Handle violations
function HandleViolation(playerId, violationType, details)
    if not PlayerViolations[playerId] then
        PlayerViolations[playerId] = {}
    end
    
    -- Add violation
    table.insert(PlayerViolations[playerId], {
        type = violationType,
        details = details,
        timestamp = os.time()
    })
    
    -- Log violation
    LogViolation(playerId, violationType, details)
    
    -- Check if player should be banned or kicked
    local violationCount = #PlayerViolations[playerId]
    
    -- Check for permanent ban violations
    if Config.AutoBan and IsPermanentBanViolation(violationType) then
        BanPlayer(playerId, violationType, details, true)
        return
    end
    
    -- Check for auto-ban
    if Config.AutoBan and violationCount >= Config.MaxViolationsBeforeBan then
        BanPlayer(playerId, violationType, details, false)
        return
    end
    
    -- Check for auto-kick
    if Config.AutoKick and violationCount >= Config.MaxViolationsBeforeKick then
        KickPlayer(playerId, violationType, details)
        return
    end
    
    -- Warn player
    SendViolationWarning(playerId, violationType, violationCount)
end

-- Check if violation type requires permanent ban
function IsPermanentBanViolation(violationType)
    for _, permViolation in ipairs(Config.PermanentBanViolations) do
        if permViolation == violationType then
            return true
        end
    end
    return false
end

-- Check if weapon is blacklisted
function IsWeaponBlacklisted(weapon)
    for _, blacklistedWeapon in ipairs(Config.BlacklistedWeapons) do
        if blacklistedWeapon == weapon then
            return true
        end
    end
    return false
end

-- Check if player is whitelisted
function IsPlayerWhitelisted(playerId)
    local license = GetPlayerIdentifier(playerId, 0)
    
    for _, whitelistedLicense in ipairs(Config.WhitelistedPlayers) do
        if whitelistedLicense == license then
            return true
        end
    end
    
    return false
end

-- Send violation warning to player
function SendViolationWarning(playerId, violationType, count)
    TriggerClientEvent('anticheat:warning', playerId, {
        type = violationType,
        count = count,
        max = Config.MaxViolationsBeforeBan
    })
end

-- Clean up old violations
function CleanupOldViolations()
    local currentTime = os.time()
    
    for playerId, violations in pairs(PlayerViolations) do
        local validViolations = {}
        
        for _, violation in ipairs(violations) do
            if currentTime - violation.timestamp < Config.ViolationResetTime then
                table.insert(validViolations, violation)
            end
        end
        
        PlayerViolations[playerId] = validViolations
    end
end

-- Clean up player data
function CleanupPlayerData(playerId)
    PlayerViolations[playerId] = nil
    PlayerLastCheck[playerId] = nil
end

-- Log violation
function LogViolation(playerId, violationType, details)
    local playerName = GetPlayerName(playerId)
    local license = GetPlayerIdentifier(playerId, 0)
    local discord = GetPlayerIdentifier(playerId, 2)
    
    print('^1[Anti-Cheat] ^7Violation detected: ' .. playerName .. ' (' .. license .. ') - ' .. violationType .. ' - ' .. details)
    
    -- Send to Discord webhook if configured
    if Config.DiscordWebhook ~= "" then
        SendDiscordLog(playerName, license, discord, violationType, details)
    end
end

-- Send Discord log
function SendDiscordLog(playerName, license, discord, violationType, details)
    local discordMessage = {
        username = Config.DiscordWebhookTitle,
        embeds = {
            {
                title = "Anti-Cheat Violation",
                color = Config.DiscordWebhookColor,
                fields = {
                    {name = "Player", value = playerName, inline = true},
                    {name = "License", value = license, inline = true},
                    {name = "Discord", value = discord or "N/A", inline = true},
                    {name = "Violation", value = violationType, inline = true},
                    {name = "Details", value = details, inline = false}
                },
                timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")
            }
        }
    }
    
    PerformHttpRequest(Config.DiscordWebhook, function(err, text, headers) end, 'POST', json.encode(discordMessage), {['Content-Type'] = 'application/json'})
end

-- Export functions
exports('IsPlayerBanned', IsPlayerBanned)
exports('GetPlayerViolations', function(playerId)
    return PlayerViolations[playerId] or {}
end)
exports('ClearPlayerViolations', function(playerId)
    PlayerViolations[playerId] = nil
end)
