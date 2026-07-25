-- Ban Management System
-- Handles player bans, database operations, and ban history

local Bans = {}
local BanHistory = {}

-- Load bans from database
function LoadBans()
    if Config.DatabaseType == 'mysql' then
        MySQL.Async.execute('CREATE TABLE IF NOT EXISTS ' .. Config.BanDatabase .. ' (license VARCHAR(50) PRIMARY KEY, reason TEXT, expire BIGINT, permanent BOOLEAN DEFAULT false, admin VARCHAR(50), timestamp BIGINT)', {}, function()
            MySQL.Async.execute('CREATE TABLE IF NOT EXISTS ' .. Config.BanHistoryDatabase .. ' (id INT AUTO_INCREMENT PRIMARY KEY, license VARCHAR(50), reason TEXT, expire BIGINT, permanent BOOLEAN DEFAULT false, admin VARCHAR(50), timestamp BIGINT, unbanned BOOLEAN DEFAULT false, unban_reason TEXT)', {}, function()
                MySQL.Async.fetchAll('SELECT * FROM ' .. Config.BanDatabase, {}, function(results)
                    if results then
                        for _, ban in ipairs(results) do
                            Bans[ban.license] = ban
                        end
                        print('^2[Anti-Cheat] ^7Loaded ' .. #results .. ' bans from database')
                    end
                end)
            end)
        end)
    else
        -- SQLite fallback
        -- Load from file or create in-memory storage
        print('^2[Anti-Cheat] ^7Using in-memory ban storage (SQLite not configured)')
    end
end

-- Check if player is banned
function IsPlayerBanned(playerId)
    local license = GetPlayerIdentifier(playerId, 0)
    
    if not license then return false end
    
    local ban = Bans[license]
    
    if not ban then return false end
    
    -- Check if ban has expired
    if not ban.permanent and ban.expire < os.time() then
        -- Ban has expired, remove it
        RemoveBan(license)
        return false
    end
    
    return true
end

-- Get player ban info
function GetPlayerBanInfo(playerId)
    local license = GetPlayerIdentifier(playerId, 0)
    
    if not license then return nil end
    
    local ban = Bans[license]
    
    if not ban then return nil end
    
    local expireText = ban.permanent and "Permanent" or os.date("%Y-%m-%d %H:%M:%S", ban.expire)
    
    return {
        reason = ban.reason,
        expire = expireText,
        permanent = ban.permanent,
        admin = ban.admin,
        timestamp = os.date("%Y-%m-%d %H:%M:%S", ban.timestamp)
    }
end

-- Ban player
function BanPlayer(playerId, reason, details, permanent)
    local license = GetPlayerIdentifier(playerId, 0)
    local playerName = GetPlayerName(playerId)
    
    if not license then
        print('^1[Anti-Cheat] ^7Could not get license for player: ' .. playerId)
        return
    end
    
    local expireTime = permanent and 0 or (os.time() + Config.DefaultBanDuration)
    local banReason = reason .. ": " .. details
    
    -- Add to bans
    Bans[license] = {
        license = license,
        reason = banReason,
        expire = expireTime,
        permanent = permanent,
        admin = "Anti-Cheat",
        timestamp = os.time()
    }
    
    -- Save to database
    if Config.DatabaseType == 'mysql' then
        MySQL.Async.execute('INSERT INTO ' .. Config.BanDatabase .. ' (license, reason, expire, permanent, admin, timestamp) VALUES (?, ?, ?, ?, ?, ?) ON DUPLICATE KEY UPDATE reason = ?, expire = ?, permanent = ?, admin = ?, timestamp = ?', {
            license, banReason, expireTime, permanent, "Anti-Cheat", os.time(),
            banReason, expireTime, permanent, "Anti-Cheat", os.time()
        })
    end
    
    -- Add to history
    AddToBanHistory(license, banReason, expireTime, permanent, "Anti-Cheat")
    
    -- Log ban
    print('^1[Anti-Cheat] ^7Banned player: ' .. playerName .. ' (' .. license .. ') - ' .. banReason)
    
    -- Send to Discord
    if Config.DiscordWebhook ~= "" then
        SendDiscordBanLog(playerName, license, banReason, permanent)
    end
    
    -- Kick player
    DropPlayer(playerId, Config.BanMessage .. "\nRaison: " .. banReason .. "\nExpire: " .. (permanent and "Permanent" or os.date("%Y-%m-%d %H:%M:%S", expireTime)))
    
    -- Clean up player data
    CleanupPlayerData(playerId)
end

-- Add to ban history
function AddToBanHistory(license, reason, expire, permanent, admin)
    if Config.DatabaseType == 'mysql' then
        MySQL.Async.execute('INSERT INTO ' .. Config.BanHistoryDatabase .. ' (license, reason, expire, permanent, admin, timestamp, unbanned) VALUES (?, ?, ?, ?, ?, ?, false)', {
            license, reason, expire, permanent, admin, os.time()
        })
    end
end

-- Remove ban
function RemoveBan(license)
    Bans[license] = nil
    
    if Config.DatabaseType == 'mysql' then
        MySQL.Async.execute('DELETE FROM ' .. Config.BanDatabase .. ' WHERE license = ?', {license})
    end
end

-- Unban player
function UnbanPlayer(license, admin, reason)
    local ban = Bans[license]
    
    if not ban then
        return false, "Player is not banned"
    end
    
    -- Add to history with unban info
    if Config.DatabaseType == 'mysql' then
        MySQL.Async.execute('UPDATE ' .. Config.BanHistoryDatabase .. ' SET unbanned = true, unban_reason = ? WHERE license = ? AND timestamp = ? ORDER BY id DESC LIMIT 1', {
            reason, license, ban.timestamp
        })
    end
    
    -- Remove from active bans
    RemoveBan(license)
    
    print('^2[Anti-Cheat] ^7Unbanned license: ' .. license .. ' by ' .. admin)
    
    return true, "Player unbanned successfully"
end

-- Kick player
function KickPlayer(playerId, reason, details)
    local playerName = GetPlayerName(playerId)
    local kickReason = reason .. ": " .. details
    
    -- Log kick
    print('^3[Anti-Cheat] ^7Kicked player: ' .. playerName .. ' - ' .. kickReason)
    
    -- Send to Discord
    if Config.DiscordWebhook ~= "" then
        SendDiscordKickLog(playerName, kickReason)
    end
    
    -- Kick player
    DropPlayer(playerId, Config.KickMessage .. "\nRaison: " .. kickReason)
    
    -- Clean up player data
    CleanupPlayerData(playerId)
end

-- Send Discord ban log
function SendDiscordBanLog(playerName, license, reason, permanent)
    local discordMessage = {
        username = Config.DiscordWebhookTitle,
        embeds = {
            {
                title = "🔒 Player Banned",
                color = 16711680, -- Red
                fields = {
                    {name = "Player", value = playerName, inline = true},
                    {name = "License", value = license, inline = true},
                    {name = "Reason", value = reason, inline = false},
                    {name = "Type", value = permanent and "Permanent" or "Temporary", inline = true},
                    {name = "Banned By", value = "Anti-Cheat System", inline = true}
                },
                timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")
            }
        }
    }
    
    PerformHttpRequest(Config.DiscordWebhook, function(err, text, headers) end, 'POST', json.encode(discordMessage), {['Content-Type'] = 'application/json'})
end

-- Send Discord kick log
function SendDiscordKickLog(playerName, reason)
    local discordMessage = {
        username = Config.DiscordWebhookTitle,
        embeds = {
            {
                title = "⚠️ Player Kicked",
                color = 16776960, -- Yellow
                fields = {
                    {name = "Player", value = playerName, inline = true},
                    {name = "Reason", value = reason, inline = false},
                    {name = "Kicked By", value = "Anti-Cheat System", inline = true}
                },
                timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")
            }
        }
    }
    
    PerformHttpRequest(Config.DiscordWebhook, function(err, text, headers) end, 'POST', json.encode(discordMessage), {['Content-Type'] = 'application/json'})
end

-- Export functions for admin commands
exports('BanPlayer', BanPlayer)
exports('UnbanPlayer', UnbanPlayer)
exports('KickPlayer', KickPlayer)
exports('GetBanInfo', GetPlayerBanInfo)
exports('GetAllBans', function()
    return Bans
end)

-- Admin command to unban
RegisterCommand('unban', function(source, args, rawCommand)
    if source ~= 0 then -- Only console can use this by default
        -- Add admin check here if needed
        return
    end
    
    if #args < 1 then
        print("Usage: unban <license>")
        return
    end
    
    local license = args[1]
    local success, message = UnbanPlayer(license, "Console", "Manual unban")
    
    if success then
        print("^2[Anti-Cheat] ^7" .. message)
    else
        print("^1[Anti-Cheat] ^7" .. message)
    end
end, true)

-- Admin command to check ban
RegisterCommand('checkban', function(source, args, rawCommand)
    if #args < 1 then
        print("Usage: checkban <license>")
        return
    end
    
    local license = args[1]
    local ban = Bans[license]
    
    if ban then
        print("^2[Anti-Cheat] ^7Ban found:")
        print("  License: " .. ban.license)
        print("  Reason: " .. ban.reason)
        print("  Expire: " .. (ban.permanent and "Permanent" or os.date("%Y-%m-%d %H:%M:%S", ban.expire)))
        print("  Admin: " .. ban.admin)
    else
        print("^2[Anti-Cheat] ^7No active ban found for license: " .. license)
    end
end, true)
