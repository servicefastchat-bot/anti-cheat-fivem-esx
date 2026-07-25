-- Client-side Detection Systems
-- Advanced detection for player behavior and exploits

local LastPositions = {}
local LastSpeeds = {}
local LastHealth = {}
local LastArmor = {}

-- Speed hack detection
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(Config.TeleportCheckInterval)
        
        if not DetectionEnabled then goto continue end
        
        local ped = PlayerPedId()
        
        if DoesEntityExist(ped) then
            CheckSpeedHack(ped)
        end
        
        ::continue::
    end
end)

-- Check for speed hack
function CheckSpeedHack(ped)
    local currentPos = GetEntityCoords(ped)
    local lastPos = LastPositions[ped] or currentPos
    local currentTime = GetGameTimer()
    local lastTime = LastSpeeds[ped] or (currentTime - 100)
    
    local distance = Vdist(currentPos.x, currentPos.y, currentPos.z, lastPos.x, lastPos.y, lastPos.z)
    local timeDiff = currentTime - lastTime
    
    if timeDiff > 0 then
        local speed = (distance / timeDiff) * 1000 * 3.6 -- Convert to km/h
        
        local inVehicle = IsPedInAnyVehicle(ped, false)
        local maxSpeed = inVehicle and Config.MaxVehicleSpeed or Config.MaxPedSpeed
        
        if speed > maxSpeed + Config.SpeedTolerance then
            -- Check if player is falling or in a cutscene
            if not IsPedFalling(ped) and not IsPedInCutscene(ped) then
                TriggerServerEvent('anticheat:reportViolation', 'speed_hack', string.format('Speed: %.2f km/h (Max: %.2f km/h)', speed, maxSpeed))
            end
        end
    end
    
    LastPositions[ped] = currentPos
    LastSpeeds[ped] = currentTime
end

-- Teleport detection
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(Config.TeleportCheckInterval)
        
        if not DetectionEnabled then goto continue end
        
        local ped = PlayerPedId()
        
        if DoesEntityExist(ped) then
            CheckTeleport(ped)
        end
        
        ::continue::
    end
end)

-- Check for teleport
function CheckTeleport(ped)
    local currentPos = GetEntityCoords(ped)
    local lastPos = LastPositions[ped] or currentPos
    
    local distance = Vdist(currentPos.x, currentPos.y, currentPos.z, lastPos.x, lastPos.y, lastPos.z)
    
    if distance > Config.MaxTeleportDistance then
        -- Allow teleport if in vehicle that was just spawned
        local vehicle = GetVehiclePedIsIn(ped, false)
        if not DoesEntityExist(vehicle) or not IsRecentlySpawnedVehicle(vehicle) then
            -- Check if player is in a teleport situation (respawn, etc.)
            if not IsPlayerTeleporting() then
                TriggerServerEvent('anticheat:reportViolation', 'teleport', string.format('Distance: %.2f meters (Max: %.2f meters)', distance, Config.MaxTeleportDistance))
            end
        end
    end
end

-- Check if player is teleporting (legitimate)
function IsPlayerTeleporting()
    -- Check for legitimate teleport situations
    local ped = PlayerPedId()
    
    -- Check if player is respawning
    if IsPedDeadOrDying(ped, true) then
        return true
    end
    
    -- Check if player is in a mission teleport
    if IsPedInAnyVehicle(ped, false) then
        local vehicle = GetVehiclePedIsIn(ped, false)
        if DoesEntityExist(vehicle) then
            -- Check if vehicle is being teleported by script
            local velocity = GetEntityVelocity(vehicle)
            if velocity.x == 0 and velocity.y == 0 and velocity.z == 0 then
                return true
            end
        end
    end
    
    return false
end

-- Health regeneration detection
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000)
        
        if not DetectionEnabled then goto continue end
        
        local ped = PlayerPedId()
        
        if DoesEntityExist(ped) and not IsPedDeadOrDying(ped, true) then
            CheckHealthRegen(ped)
        end
        
        ::continue::
    end
end)

-- Check for health regeneration hacks
function CheckHealthRegen(ped)
    local currentHealth = GetEntityHealth(ped)
    local lastHealth = LastHealth[ped] or currentHealth
    
    -- Check if health increased too fast
    if currentHealth > lastHealth then
        local healthDiff = currentHealth - lastHealth
        
        -- Normal health regen is slow
        if healthDiff > 10 then
            -- Check if player was healed by another player or script
            local wasHealed = false
            
            -- Check if player is in a healing zone
            -- Add your own checks here
            
            if not wasHealed then
                TriggerServerEvent('anticheat:reportViolation', 'health_regen', 'Health increased too fast: ' .. healthDiff)
            end
        end
    end
    
    LastHealth[ped] = currentHealth
end

-- Armor regeneration detection
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000)
        
        if not DetectionEnabled then goto continue end
        
        local ped = PlayerPedId()
        
        if DoesEntityExist(ped) then
            CheckArmorRegen(ped)
        end
        
        ::continue::
    end
end)

-- Check for armor regeneration hacks
function CheckArmorRegen(ped)
    local currentArmor = GetPedArmour(ped)
    local lastArmor = LastArmor[ped] or currentArmor
    
    -- Check if armor increased too fast
    if currentArmor > lastArmor then
        local armorDiff = currentArmor - lastArmor
        
        -- Normal armor regen is slow or non-existent
        if armorDiff > 5 then
            TriggerServerEvent('anticheat:reportViolation', 'armor_regen', 'Armor increased too fast: ' .. armorDiff)
        end
    end
    
    LastArmor[ped] = currentArmor
end

-- Weapon damage modification detection
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(5000)
        
        if not DetectionEnabled then goto continue end
        
        local ped = PlayerPedId()
        
        if DoesEntityExist(ped) then
            CheckWeaponDamage(ped)
        end
        
        ::continue::
    end
end)

-- Check for weapon damage modification
function CheckWeaponDamage(ped)
    local weapon = GetSelectedPedWeapon(ped)
    
    if weapon ~= `WEAPON_UNARMED` then
        -- Check weapon damage
        local damage = GetWeaponDamage(weapon)
        
        -- Most weapons have damage between 10-100
        if damage > 200 then
            TriggerServerEvent('anticheat:reportViolation', 'weapon_damage_mod', 'Weapon damage modified: ' .. damage)
        end
    end
end

-- Vehicle modification detection
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(3000)
        
        if not DetectionEnabled then goto continue end
        
        local ped = PlayerPedId()
        
        if DoesEntityExist(ped) and IsPedInAnyVehicle(ped, false) then
            local vehicle = GetVehiclePedIsIn(ped, false)
            CheckVehicleMods(vehicle)
        end
        
        ::continue::
    end
end)

-- Check for vehicle modifications
function CheckVehicleMods(vehicle)
    if not DoesEntityExist(vehicle) then return end
    
    -- Check for impossible vehicle performance
    local handling = GetVehicleHandlingFloat(vehicle, 'CHandlingData', 'fInitialDriveForce')
    if handling > 2.0 then
        TriggerServerEvent('anticheat:reportViolation', 'vehicle_mod', 'Vehicle drive force modified: ' .. handling)
    end
    
    -- Check for impossible top speed
    local maxSpeed = GetVehicleHandlingFloat(vehicle, 'CHandlingData', 'fInitialDriveMaxFlatVel')
    if maxSpeed > 200.0 then
        TriggerServerEvent('anticheat:reportViolation', 'vehicle_mod', 'Vehicle max speed modified: ' .. maxSpeed)
    end
    
    -- Check for impossible acceleration
    local acceleration = GetVehicleHandlingFloat(vehicle, 'CHandlingData', 'fInitialDriveMaxFlatVel')
    if acceleration > 50.0 then
        TriggerServerEvent('anticheat:reportViolation', 'vehicle_mod', 'Vehicle acceleration modified: ' .. acceleration)
    end
end

-- Anti-troll detection
if Config.PreventTrolling then
    Citizen.CreateThread(function()
        while true do
            Citizen.Wait(100)
            
            if not DetectionEnabled then goto continue end
            
            local ped = PlayerPedId()
            
            if DoesEntityExist(ped) then
                CheckTrollingBehavior(ped)
            end
            
            ::continue::
        end
    end)
end

-- Check for trolling behavior
function CheckTrollingBehavior(ped)
    -- Check if player is attacking other players excessively
    local isShooting = IsPedShooting(ped)
    
    if isShooting then
        local weapon = GetSelectedPedWeapon(ped)
        local target = GetEntityPlayerIsFreeAimingAt(PlayerId())
        
        if target ~= 0 and IsPedAPlayer(target) then
            -- Player is shooting at another player
            -- Add cooldown or rate limiting here
        end
    end
end

-- Detect aimbot
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(100)
        
        if not DetectionEnabled then goto continue end
        
        local ped = PlayerPedId()
        
        if DoesEntityExist(ped) then
            CheckAimbot(ped)
        end
        
        ::continue::
    end
end)

-- Check for aimbot
function CheckAimbot(ped)
    if IsPedAiming(ped) then
        local target = GetEntityPlayerIsFreeAimingAt(PlayerId())
        
        if target ~= 0 and IsPedAPlayer(target) then
            -- Check if aim snap is too fast
            local currentRotation = GetGameplayCamRot(2)
            local lastRotation = LastRotation or currentRotation
            
            local rotationDiff = math.abs(currentRotation.z - lastRotation.z)
            
            if rotationDiff > 90 and rotationDiff < 270 then
                -- Aim snap detected
                TriggerServerEvent('anticheat:reportViolation', 'aimbot', 'Aim snap detected: ' .. rotationDiff)
            end
            
            LastRotation = currentRotation
        end
    end
end

-- Detect ESP/Wallhack
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(5000)
        
        if not DetectionEnabled then goto continue end
        
        local ped = PlayerPedId()
        
        if DoesEntityExist(ped) then
            CheckESP(ped)
        end
        
        ::continue::
    end
end)

-- Check for ESP/Wallhack
function CheckESP(ped)
    -- Check if player is looking at entities trough walls
    local cameraCoords = GetGameplayCamCoord()
    local cameraRotation = GetGameplayCamRot(2)
    
    -- Convert rotation to direction
    local radians = cameraRotation.z * math.pi / 180
    local directionX = -math.sin(radians)
    local directionY = math.cos(radians)
    
    -- Check if player is tracking entities through walls
    local players = GetActivePlayers()
    for _, player in ipairs(players) do
        if player ~= PlayerId() then
            local targetPed = GetPlayerPed(player)
            if DoesEntityExist(targetPed) then
                local targetPos = GetEntityCoords(targetPed)
                
                -- Check if target is behind a wall
                local _, hit, _, _, _ = ShapeTestRay(cameraCoords.x, cameraCoords.y, cameraCoords.z, 
                    targetPos.x, targetPos.y, targetPos.z, 
                    -1, PlayerPedId(), 7)
                
                -- If ray hits something before target, target is behind wall
                if hit ~= 0 then
                    -- Check if player is still aiming at target
                    if IsEntityOnScreen(targetPed) then
                        -- Possible ESP detected
                        -- This is a basic check and may need refinement
                    end
                end
            end
        end
    end
end

-- Detect triggerbot
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(100)
        
        if not DetectionEnabled then goto continue end
        
        local ped = PlayerPedId()
        
        if DoesEntityExist(ped) then
            CheckTriggerbot(ped)
        end
        
        ::continue::
    end
end)

-- Check for triggerbot
function CheckTriggerbot(ped)
    if IsPedAiming(ped) then
        local target = GetEntityPlayerIsFreeAimingAt(PlayerId())
        
        if target ~= 0 then
            local lastShotTime = LastShotTime or 0
            local currentTime = GetGameTimer()
            
            if IsPedShooting(ped) then
                local timeDiff = currentTime - lastShotTime
                
                -- If shot immediately after aiming at target
                if timeDiff < 100 then
                    TriggerServerEvent('anticheat:reportViolation', 'triggerbot', 'Triggerbot detected: ' .. timeDiff .. 'ms')
                end
                
                LastShotTime = currentTime
            end
        end
    end
end
