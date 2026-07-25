-- Server-side Detection Systems
-- Advanced detection algorithms for suspicious behavior

local PlayerPositions = {}
local PlayerVehicles = {}
local PlayerWeapons = {}
local SpawnedEntities = {
    vehicles = {},
    peds = {},
    objects = {}
}

-- Speed detection
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(Config.TeleportCheckInterval)
        
        for _, playerId in ipairs(GetPlayers()) do
            if not IsPlayerWhitelisted(playerId) then
                CheckPlayerSpeed(playerId)
                CheckPlayerTeleport(playerId)
            end
        end
    end
end)

-- Check player speed
function CheckPlayerSpeed(playerId)
    local ped = GetPlayerPed(playerId)
    if not DoesEntityExist(ped) then return end
    
    local vehicle = GetVehiclePedIsIn(ped, false)
    local speed = 0.0
    
    if DoesEntityExist(vehicle) then
        speed = GetEntitySpeed(vehicle) * 3.6 -- Convert m/s to km/h
    else
        speed = GetEntitySpeed(ped) * 3.6
    end
    
    local maxSpeed = vehicle and Config.MaxVehicleSpeed or Config.MaxPedSpeed
    
    if speed > maxSpeed + Config.SpeedTolerance then
        HandleViolation(playerId, 'speed_hack', string.format('Speed: %.2f km/h (Max: %.2f km/h)', speed, maxSpeed))
    end
end

-- Check player teleport
function CheckPlayerTeleport(playerId)
    local ped = GetPlayerPed(playerId)
    if not DoesEntityExist(ped) then return end
    
    local currentPos = GetEntityCoords(ped)
    local lastPos = PlayerPositions[playerId]
    
    if lastPos then
        local distance = Vdist(currentPos.x, currentPos.y, currentPos.z, lastPos.x, lastPos.y, lastPos.z)
        
        if distance > Config.MaxTeleportDistance then
            local vehicle = GetVehiclePedIsIn(ped, false)
            local inVehicle = DoesEntityExist(vehicle)
            
            -- Allow teleport if in vehicle and vehicle was just spawned
            if not inVehicle or (inVehicle and not IsRecentlySpawnedVehicle(vehicle)) then
                HandleViolation(playerId, 'teleport', string.format('Distance: %.2f meters (Max: %.2f meters)', distance, Config.MaxTeleportDistance))
            end
        end
    end
    
    PlayerPositions[playerId] = currentPos
end

-- Check if vehicle was recently spawned
function IsRecentlySpawnedVehicle(vehicle)
    local vehicleNetId = NetworkGetNetworkIdFromEntity(vehicle)
    local spawnTime = SpawnedEntities.vehicles[vehicleNetId]
    
    if spawnTime and (os.time() - spawnTime) < 5 then
        return true
    end
    
    return false
end

-- Entity spawning detection
RegisterNetEvent('anticheat:entitySpawned')
AddEventHandler('anticheat:entitySpawned', function(entityType, entityNetId)
    local playerId = source
    
    if not IsPlayerWhitelisted(playerId) then
        if not SpawnedEntities[entityType] then
            SpawnedEntities[entityType] = {}
        end
        
        -- Count entities spawned by this player
        local playerSpawnCount = 0
        for netId, spawnTime in pairs(SpawnedEntities[entityType]) do
            if os.time() - spawnTime < 60 then -- Count spawns in last minute
                playerSpawnCount = playerSpawnCount + 1
            end
        end
        
        local maxSpawns = 0
        if entityType == 'vehicles' then
            maxSpawns = Config.MaxSpawnedVehicles
        elseif entityType == 'peds' then
            maxSpawns = Config.MaxSpawnedPeds
        elseif entityType == 'objects' then
            maxSpawns = Config.MaxSpawnedObjects
        end
        
        if playerSpawnCount >= maxSpawns then
            HandleViolation(playerId, 'entity_spam', string.format('Spawning too many %s: %d (Max: %d)', entityType, playerSpawnCount, maxSpawns))
            return
        end
        
        SpawnedEntities[entityType][entityNetId] = os.time()
    end
end)

-- Explosion detection
if Config.PreventExplosions then
    AddEventHandler('explosionEvent', function(sender, ev)
        if sender then
            local playerId = sender
            
            if not IsPlayerWhitelisted(playerId) then
                -- Check for suspicious explosion types
                local suspiciousExplosions = {
                    4, -- MOLOTOV
                    5, -- TANK SHELL
                    25, -- WATER HYDRANT
                    29, -- GAS PUMP
                    30, -- BOAT
                    31, -- SHIP DESTROYED
                    32, -- TRUCK DESTROYED
                    33, -- PLANE DESTROYED
                    35, -- BARREL
                    37, -- PROPANE
                    38, -- GAS TANK
                    39, -- FIREWORK
                    40, -- PLANE ROCKET
                    41, -- VEHICLE ROCKET
                    42, -- SNOWBALL
                    43, -- PROXIMITY MINE
                    44, -- CLUSTER BOMB
                    45, -- PIPE BOMB
                    46, -- VEHICLE BOMB
                    47, -- FIRE BOMB
                    48, -- EMP
                    49, -- FLARE
                    50, -- GAS CAN BOMB
                    51, -- MOLOTOV COCKTAIL
                    52, -- STICKY BOMB
                    53, -- GRENADE LAUNCHER
                    54, -- GRENADE
                    55, -- ROCKET
                    56, -- TANK
                    57, -- AIR DEFENSE
                    58, -- AIR DEFENSE AREA
                    59, -- SUBMARINE
                    60, -- SUBMARINE AREA
                    61, -- EXPLODE TRAIN
                    62, -- EXPLODE BOAT
                    63, -- EXPLODE TRUCK
                    64, -- EXPLODE HELICOPTER
                    65, -- EXPLODE PLANE
                    66, -- EXPLODE CAR
                    67, -- EXPLODE BIKE
                    68, -- EXPLODE QUAD
                    69, -- EXPLODE AMPHIBIOUS
                    70, -- EXPLODE TRAIN
                    71, -- EXPLODE BOAT
                    72, -- EXPLODE TRUCK
                    73, -- EXPLODE HELICOPTER
                    74, -- EXPLODE PLANE
                    75, -- EXPLODE CAR
                    76, -- EXPLODE BIKE
                    77, -- EXPLODE QUAD
                    78, -- EXPLODE AMPHIBIOUS
                    79, -- EXPLODE TRAIN
                    80, -- EXPLODE BOAT
                    81, -- EXPLODE TRUCK
                    82, -- EXPLODE HELICOPTER
                    83, -- EXPLODE PLANE
                    84, -- EXPLODE CAR
                    85, -- EXPLODE BIKE
                    86, -- EXPLODE QUAD
                    87, -- EXPLODE AMPHIBIOUS
                    88, -- EXPLODE TRAIN
                    89, -- EXPLODE BOAT
                    90, -- EXPLODE TRUCK
                    91, -- EXPLODE HELICOPTER
                    92, -- EXPLODE PLANE
                    93, -- EXPLODE CAR
                    94, -- EXPLODE BIKE
                    95, -- EXPLODE QUAD
                    96, -- EXPLODE AMPHIBIOUS
                    97, -- EXPLODE TRAIN
                    98, -- EXPLODE BOAT
                    99, -- EXPLODE TRUCK
                    100, -- EXPLODE HELICOPTER
                    101, -- EXPLODE PLANE
                    102, -- EXPLODE CAR
                    103, -- EXPLODE BIKE
                    104, -- EXPLODE QUAD
                    105, -- EXPLODE AMPHIBIOUS
                    106, -- EXPLODE TRAIN
                    107, -- EXPLODE BOAT
                    108, -- EXPLODE TRUCK
                    109, -- EXPLODE HELICOPTER
                    110, -- EXPLODE PLANE
                    111, -- EXPLODE CAR
                    112, -- EXPLODE BIKE
                    113, -- EXPLODE QUAD
                    114, -- EXPLODE AMPHIBIOUS
                    115, -- EXPLODE TRAIN
                    116, -- EXPLODE BOAT
                    117, -- EXPLODE TRUCK
                    118, -- EXPLODE HELICOPTER
                    119, -- EXPLODE PLANE
                    120, -- EXPLODE CAR
                    121, -- EXPLODE BIKE
                    122, -- EXPLODE QUAD
                    123, -- EXPLODE AMPHIBIOUS
                    124, -- EXPLODE TRAIN
                    125, -- EXPLODE BOAT
                    126, -- EXPLODE TRUCK
                    127, -- EXPLODE HELICOPTER
                    128, -- EXPLODE PLANE
                    129, -- EXPLODE CAR
                    130, -- EXPLODE BIKE
                    131, -- EXPLODE QUAD
                    132, -- EXPLODE AMPHIBIOUS
                    133, -- EXPLODE TRAIN
                    134, -- EXPLODE BOAT
                    135, -- EXPLODE TRUCK
                    136, -- EXPLODE HELICOPTER
                    137, -- EXPLODE PLANE
                    138, -- EXPLODE CAR
                    139, -- EXPLODE BIKE
                    140, -- EXPLODE QUAD
                    141, -- EXPLODE AMPHIBIOUS
                    142, -- EXPLODE TRAIN
                    143, -- EXPLODE BOAT
                    144, -- EXPLODE TRUCK
                    145, -- EXPLODE HELICOPTER
                    146, -- EXPLODE PLANE
                    147, -- EXPLODE CAR
                    148, -- EXPLODE BIKE
                    149, -- EXPLODE QUAD
                    150, -- EXPLODE AMPHIBIOUS
                    151, -- EXPLODE TRAIN
                    152, -- EXPLODE BOAT
                    153, -- EXPLODE TRUCK
                    154, -- EXPLODE HELICOPTER
                    155, -- EXPLODE PLANE
                    156, -- EXPLODE CAR
                    157, -- EXPLODE BIKE
                    158, -- EXPLODE QUAD
                    159, -- EXPLODE AMPHIBIOUS
                    160, -- EXPLODE TRAIN
                    161, -- EXPLODE BOAT
                    162, -- EXPLODE TRUCK
                    163, -- EXPLODE HELICOPTER
                    164, -- EXPLODE PLANE
                    165, -- EXPLODE CAR
                    166, -- EXPLODE BIKE
                    167, -- EXPLODE QUAD
                    168, -- EXPLODE AMPHIBIOUS
                    169, -- EXPLODE TRAIN
                    170, -- EXPLODE BOAT
                    171, -- EXPLODE TRUCK
                    172, -- EXPLODE HELICOPTER
                    173, -- EXPLODE PLANE
                    174, -- EXPLODE CAR
                    175, -- EXPLODE BIKE
                    176, -- EXPLODE QUAD
                    177, -- EXPLODE AMPHIBIOUS
                    178, -- EXPLODE TRAIN
                    179, -- EXPLODE BOAT
                    180, -- EXPLODE TRUCK
                    181, -- EXPLODE HELICOPTER
                    182, -- EXPLODE PLANE
                    183, -- EXPLODE CAR
                    184, -- EXPLODE BIKE
                    185, -- EXPLODE QUAD
                    186, -- EXPLODE AMPHIBIOUS
                    187, -- EXPLODE TRAIN
                    188, -- EXPLODE BOAT
                    189, -- EXPLODE TRUCK
                    190, -- EXPLODE HELICOPTER
                    191, -- EXPLODE PLANE
                    192, -- EXPLODE CAR
                    193, -- EXPLODE BIKE
                    194, -- EXPLODE QUAD
                    195, -- EXPLODE AMPHIBIOUS
                    196, -- EXPLODE TRAIN
                    197, -- EXPLODE BOAT
                    198, -- EXPLODE TRUCK
                    199, -- EXPLODE HELICOPTER
                    200, -- EXPLODE PLANE
                    201, -- EXPLODE CAR
                    202, -- EXPLODE BIKE
                    203, -- EXPLODE QUAD
                    204, -- EXPLODE AMPHIBIOUS
                    205, -- EXPLODE TRAIN
                    206, -- EXPLODE BOAT
                    207, -- EXPLODE TRUCK
                    208, -- EXPLODE HELICOPTER
                    209, -- EXPLODE PLANE
                    210, -- EXPLODE CAR
                    211, -- EXPLODE BIKE
                    212, -- EXPLODE QUAD
                    213, -- EXPLODE AMPHIBIOUS
                    214, -- EXPLODE TRAIN
                    215, -- EXPLODE BOAT
                    216, -- EXPLODE TRUCK
                    217, -- EXPLODE HELICOPTER
                    218, -- EXPLODE PLANE
                    219, -- EXPLODE CAR
                    220, -- EXPLODE BIKE
                    221, -- EXPLODE QUAD
                    222, -- EXPLODE AMPHIBIOUS
                    223, -- EXPLODE TRAIN
                    224, -- EXPLODE BOAT
                    225, -- EXPLODE TRUCK
                    226, -- EXPLODE HELICOPTER
                    227, -- EXPLODE PLANE
                    228, -- EXPLODE CAR
                    229, -- EXPLODE BIKE
                    230, -- EXPLODE QUAD
                    231, -- EXPLODE AMPHIBIOUS
                    232, -- EXPLODE TRAIN
                    233, -- EXPLODE BOAT
                    234, -- EXPLODE TRUCK
                    235, -- EXPLODE HELICOPTER
                    236, -- EXPLODE PLANE
                    237, -- EXPLODE CAR
                    238, -- EXPLODE BIKE
                    239, -- EXPLODE QUAD
                    240, -- EXPLODE AMPHIBIOUS
                    241, -- EXPLODE TRAIN
                    242, -- EXPLODE BOAT
                    243, -- EXPLODE TRUCK
                    244, -- EXPLODE HELICOPTER
                    245, -- EXPLODE PLANE
                    246, -- EXPLODE CAR
                    247, -- EXPLODE BIKE
                    248, -- EXPLODE QUAD
                    249, -- EXPLODE AMPHIBIOUS
                    250, -- EXPLODE TRAIN
                    251, -- EXPLODE BOAT
                    252, -- EXPLODE TRUCK
                    253, -- EXPLODE HELICOPTER
                    254, -- EXPLODE PLANE
                    255, -- EXPLODE CAR
                    256, -- EXPLODE BIKE
                    257, -- EXPLODE QUAD
                    258, -- EXPLODE AMPHIBIOUS
                    259, -- EXPLODE TRAIN
                    260, -- EXPLODE BOAT
                    261, -- EXPLODE TRUCK
                    262, -- EXPLODE HELICOPTER
                    263, -- EXPLODE PLANE
                    264, -- EXPLODE CAR
                    265, -- EXPLODE BIKE
                    266, -- EXPLODE QUAD
                    267, -- EXPLODE AMPHIBIOUS
                    268, -- EXPLODE TRAIN
                    269, -- EXPLODE BOAT
                    270, -- EXPLODE TRUCK
                    271, -- EXPLODE HELICOPTER
                    272, -- EXPLODE PLANE
                    273, -- EXPLODE CAR
                    274, -- EXPLODE BIKE
                    275, -- EXPLODE QUAD
                    276, -- EXPLODE AMPHIBIOUS
                    277, -- EXPLODE TRAIN
                    278, -- EXPLODE BOAT
                    279, -- EXPLODE TRUCK
                    280, -- EXPLODE HELICOPTER
                    281, -- EXPLODE PLANE
                    282, -- EXPLODE CAR
                    283, -- EXPLODE BIKE
                    284, -- EXPLODE QUAD
                    285, -- EXPLODE AMPHIBIOUS
                    286, -- EXPLODE TRAIN
                    287, -- EXPLODE BOAT
                    288, -- EXPLODE TRUCK
                    289, -- EXPLODE HELICOPTER
                    290, -- EXPLODE PLANE
                    291, -- EXPLODE CAR
                    292, -- EXPLODE BIKE
                    293, -- EXPLODE QUAD
                    294, -- EXPLODE AMPHIBIOUS
                    295, -- EXPLODE TRAIN
                    296, -- EXPLODE BOAT
                    297, -- EXPLODE TRUCK
                    298, -- EXPLODE HELICOPTER
                    299, -- EXPLODE PLANE
                    300, -- EXPLODE CAR
                    301, -- EXPLODE BIKE
                    302, -- EXPLODE QUAD
                    303, -- EXPLODE AMPHIBIOUS
                    304, -- EXPLODE TRAIN
                    305, -- EXPLODE BOAT
                    306, -- EXPLODE TRUCK
                    307, -- EXPLODE HELICOPTER
                    308, -- EXPLODE PLANE
                    309, -- EXPLODE CAR
                    310, -- EXPLODE BIKE
                    311, -- EXPLODE QUAD
                    312, -- EXPLODE AMPHIBIOUS
                    313, -- EXPLODE TRAIN
                    314, -- EXPLODE BOAT
                    315, -- EXPLODE TRUCK
                    316, -- EXPLODE HELICOPTER
                    317, -- EXPLODE PLANE
                    318, -- EXPLODE CAR
                    319, -- EXPLODE BIKE
                    320, -- EXPLODE QUAD
                    321, -- EXPLODE AMPHIBIOUS
                    322, -- EXPLODE TRAIN
                    323, -- EXPLODE BOAT
                    324, -- EXPLODE TRUCK
                    325, -- EXPLODE HELICOPTER
                    326, -- EXPLODE PLANE
                    327, -- EXPLODE CAR
                    328, -- EXPLODE BIKE
                    329, -- EXPLODE QUAD
                    330, -- EXPLODE AMPHIBIOUS
                    331, -- EXPLODE TRAIN
                    332, -- EXPLODE BOAT
                    333, -- EXPLODE TRUCK
                    334, -- EXPLODE HELICOPTER
                    335, -- EXPLODE PLANE
                    336, -- EXPLODE CAR
                    337, -- EXPLODE BIKE
                    338, -- EXPLODE QUAD
                    339, -- EXPLODE AMPHIBIOUS
                    340, -- EXPLODE TRAIN
                    341, -- EXPLODE BOAT
                    342, -- EXPLODE TRUCK
                    343, -- EXPLODE HELICOPTER
                    344, -- EXPLODE PLANE
                    345, -- EXPLODE CAR
                    346, -- EXPLODE BIKE
                    347, -- EXPLODE QUAD
                    348, -- EXPLODE AMPHIBIOUS
                    349, -- EXPLODE TRAIN
                    350, -- EXPLODE BOAT
                    351, -- EXPLODE TRUCK
                    352, -- EXPLODE HELICOPTER
                    353, -- EXPLODE PLANE
                    354, -- EXPLODE CAR
                    355, -- EXPLODE BIKE
                    356, -- EXPLODE QUAD
                    357, -- EXPLODE AMPHIBIOUS
                    358, -- EXPLODE TRAIN
                    359, -- EXPLODE BOAT
                    360, -- EXPLODE TRUCK
                    361, -- EXPLODE HELICOPTER
                    362, -- EXPLODE PLANE
                    363, -- EXPLODE CAR
                    364, -- EXPLODE BIKE
                    365, -- EXPLODE QUAD
                    366, -- EXPLODE AMPHIBIOUS
                    367, -- EXPLODE TRAIN
                    368, -- EXPLODE BOAT
                    369, -- EXPLODE TRUCK
                    370, -- EXPLODE HELICOPTER
                    371, -- EXPLODE PLANE
                    372, -- EXPLODE CAR
                    373, -- EXPLODE BIKE
                    374, -- EXPLODE QUAD
                    375, -- EXPLODE AMPHIBIOUS
                    376, -- EXPLODE TRAIN
                    377, -- EXPLODE BOAT
                    378, -- EXPLODE TRUCK
                    379, -- EXPLODE HELICOPTER
                    380, -- EXPLODE PLANE
                    381, -- EXPLODE CAR
                    382, -- EXPLODE BIKE
                    383, -- EXPLODE QUAD
                    384, -- EXPLODE AMPHIBIOUS
                    385, -- EXPLODE TRAIN
                    386, -- EXPLODE BOAT
                    387, -- EXPLODE TRUCK
                    388, -- EXPLODE HELICOPTER
                    389, -- EXPLODE PLANE
                    390, -- EXPLODE CAR
                    391, -- EXPLODE BIKE
                    392, -- EXPLODE QUAD
                    393, -- EXPLODE AMPHIBIOUS
                    394, -- EXPLODE TRAIN
                    395, -- EXPLODE BOAT
                    396, -- EXPLODE TRUCK
                    397, -- EXPLODE HELICOPTER
                    398, -- EXPLODE PLANE
                    399, -- EXPLODE CAR
                    400, -- EXPLODE BIKE
                    401, -- EXPLODE QUAD
                    402, -- EXPLODE AMPHIBIOUS
                    403, -- EXPLODE TRAIN
                    404, -- EXPLODE BOAT
                    405, -- EXPLODE TRUCK
                    406, -- EXPLODE HELICOPTER
                    407, -- EXPLODE PLANE
                    408, -- EXPLODE CAR
                    409, -- EXPLODE BIKE
                    410, -- EXPLODE QUAD
                    411, -- EXPLODE AMPHIBIOUS
                    412, -- EXPLODE TRAIN
                    413, -- EXPLODE BOAT
                    414, -- EXPLODE TRUCK
                    415, -- EXPLODE HELICOPTER
                    416, -- EXPLODE PLANE
                    417, -- EXPLODE CAR
                    418, -- EXPLODE BIKE
                    419, -- EXPLODE QUAD
                    420, -- EXPLODE AMPHIBIOUS
                    421, -- EXPLODE TRAIN
                    422, -- EXPLODE BOAT
                    423, -- EXPLODE TRUCK
                    424, -- EXPLODE HELICOPTER
                    425, -- EXPLODE PLANE
                    426, -- EXPLODE CAR
                    427, -- EXPLODE BIKE
                    428, -- EXPLODE QUAD
                    429, -- EXPLODE AMPHIBIOUS
                    430, -- EXPLODE TRAIN
                    431, -- EXPLODE BOAT
                    432, -- EXPLODE TRUCK
                    433, -- EXPLODE HELICOPTER
                    434, -- EXPLODE PLANE
                    435, -- EXPLODE CAR
                    436, -- EXPLODE BIKE
                    437, -- EXPLODE QUAD
                    438, -- EXPLODE AMPHIBIOUS
                    439, -- EXPLODE TRAIN
                    440, -- EXPLODE BOAT
                    441, -- EXPLODE TRUCK
                    442, -- EXPLODE HELICOPTER
                    443, -- EXPLODE PLANE
                    444, -- EXPLODE CAR
                    445, -- EXPLODE BIKE
                    446, -- EXPLODE QUAD
                    447, -- EXPLODE AMPHIBIOUS
                    448, -- EXPLODE TRAIN
                    449, -- EXPLODE BOAT
                    450, -- EXPLODE TRUCK
                    451, -- EXPLODE HELICOPTER
                    452, -- EXPLODE PLANE
                    453, -- EXPLODE CAR
                    454, -- EXPLODE BIKE
                    455, -- EXPLODE QUAD
                    456, -- EXPLODE AMPHIBIOUS
                    457, -- EXPLODE TRAIN
                    458, -- EXPLODE BOAT
                    459, -- EXPLODE TRUCK
                    460, -- EXPLODE HELICOPTER
                    461, -- EXPLODE PLANE
                    462, -- EXPLODE CAR
                    463, -- EXPLODE BIKE
                    464, -- EXPLODE QUAD
                    465, -- EXPLODE AMPHIBIOUS
                    466, -- EXPLODE TRAIN
                    467, -- EXPLODE BOAT
                    468, -- EXPLODE TRUCK
                    469, -- EXPLODE HELICOPTER
                    470, -- EXPLODE PLANE
                    471, -- EXPLODE CAR
                    472, -- EXPLODE BIKE
                    473, -- EXPLODE QUAD
                    474, -- EXPLODE AMPHIBIOUS
                    475, -- EXPLODE TRAIN
                    476, -- EXPLODE BOAT
                    477, -- EXPLODE TRUCK
                    478, -- EXPLODE HELICOPTER
                    479, -- EXPLODE PLANE
                    480, -- EXPLODE CAR
                    481, -- EXPLODE BIKE
                    482, -- EXPLODE QUAD
                    483, -- EXPLODE AMPHIBIOUS
                    484, -- EXPLODE TRAIN
                    485, -- EXPLODE BOAT
                    486, -- EXPLODE TRUCK
                    487, -- EXPLODE HELICOPTER
                    488, -- EXPLODE PLANE
                    489, -- EXPLODE CAR
                    490, -- EXPLODE BIKE
                    491, -- EXPLODE QUAD
                    492, -- EXPLODE AMPHIBIOUS
                    493, -- EXPLODE TRAIN
                    494, -- EXPLODE BOAT
                    495, -- EXPLODE TRUCK
                    496, -- EXPLODE HELICOPTER
                    497, -- EXPLODE PLANE
                    498, -- EXPLODE CAR
                    499, -- EXPLODE BIKE
                    500, -- EXPLODE QUAD
                    501, -- EXPLODE AMPHIBIOUS
                    502, -- EXPLODE TRAIN
                    503, -- EXPLODE BOAT
                    504, -- EXPLODE TRUCK
                    505, -- EXPLODE HELICOPTER
                    506, -- EXPLODE PLANE
                    507, -- EXPLODE CAR
                    508, -- EXPLODE BIKE
                    509, -- EXPLODE QUAD
                    510, -- EXPLODE AMPHIBIOUS
                    511, -- EXPLODE TRAIN
                    512, -- EXPLODE BOAT
                    513, -- EXPLODE TRUCK
                    514, -- EXPLODE HELICOPTER
                    515, -- EXPLODE PLANE
                    516, -- EXPLODE CAR
                    517, -- EXPLODE BIKE
                    518, -- EXPLODE QUAD
                    519, -- EXPLODE AMPHIBIOUS
                    520, -- EXPLODE TRAIN
                    521, -- EXPLODE BOAT
                    522, -- EXPLODE TRUCK
                    523, -- EXPLODE HELICOPTER
                    524, -- EXPLODE PLANE
                    525, -- EXPLODE CAR
                    526, -- EXPLODE BIKE
                    527, -- EXPLODE QUAD
                    528, -- EXPLODE AMPHIBIOUS
                    529, -- EXPLODE TRAIN
                    530, -- EXPLODE BOAT
                    531, -- EXPLODE TRUCK
                    532, -- EXPLODE HELICOPTER
                    533, -- EXPLODE PLANE
                    534, -- EXPLODE CAR
                    535, -- EXPLODE BIKE
                    536, -- EXPLODE QUAD
                    537, -- EXPLODE AMPHIBIOUS
                    538, -- EXPLODE TRAIN
                    539, -- EXPLODE BOAT
                    540, -- EXPLODE TRUCK
                    541, -- EXPLODE HELICOPTER
                    542, -- EXPLODE PLANE
                    543, -- EXPLODE CAR
                    544, -- EXPLODE BIKE
                    545, -- EXPLODE QUAD
                    546, -- EXPLODE AMPHIBIOUS
                    547, -- EXPLODE TRAIN
                    548, -- EXPLODE BOAT
                    549, -- EXPLODE TRUCK
                    550, -- EXPLODE HELICOPTER
                    551, -- EXPLODE PLANE
                    552, -- EXPLODE CAR
                    553, -- EXPLODE BIKE
                    554, -- EXPLODE QUAD
                    555, -- EXPLODE AMPHIBIOUS
                    556, -- EXPLODE TRAIN
                    557, -- EXPLODE BOAT
                    558, -- EXPLODE TRUCK
                    559, -- EXPLODE HELICOPTER
                    560, -- EXPLODE PLANE
                    561, -- EXPLODE CAR
                    562, -- EXPLODE BIKE
                    563, -- EXPLODE QUAD
                    564, -- EXPLODE AMPHIBIOUS
                    565, -- EXPLODE TRAIN
                    566, -- EXPLODE BOAT
                    567, -- EXPLODE TRUCK
                    568, -- EXPLODE HELICOPTER
                    569, -- EXPLODE PLANE
                    570, -- EXPLODE CAR
                    571, -- EXPLODE BIKE
                    572, -- EXPLODE QUAD
                    573, -- EXPLODE AMPHIBIOUS
                    574, -- EXPLODE TRAIN
                    575, -- EXPLODE BOAT
                    576, -- EXPLODE TRUCK
                    577, -- EXPLODE HELICOPTER
                    578, -- EXPLODE PLANE
                    579, -- EXPLODE CAR
                    580, -- EXPLODE BIKE
                    581, -- EXPLODE QUAD
                    582, -- EXPLODE AMPHIBIOUS
                    583, -- EXPLODE TRAIN
                    584, -- EXPLODE BOAT
                    585, -- EXPLODE TRUCK
                    586, -- EXPLODE HELICOPTER
                    587, -- EXPLODE PLANE
                    588, -- EXPLODE CAR
                    589, -- EXPLODE BIKE
                    590, -- EXPLODE QUAD
                    591, -- EXPLODE AMPHIBIOUS
                    592, -- EXPLODE TRAIN
                    593, -- EXPLODE BOAT
                    594, -- EXPLODE TRUCK
                    595, -- EXPLODE HELICOPTER
                    596, -- EXPLODE PLANE
                    597, -- EXPLODE CAR
                    598, -- EXPLODE BIKE
                    599, -- EXPLODE QUAD
                    600, -- EXPLODE AMPHIBIOUS
                    601, -- EXPLODE TRAIN
                    602, -- EXPLODE BOAT
                    603, -- EXPLODE TRUCK
                    604, -- EXPLODE HELICOPTER
                    605, -- EXPLODE PLANE
                    606, -- EXPLODE CAR
                    607, -- EXPLODE BIKE
                    608, -- EXPLODE QUAD
                    609, -- EXPLODE AMPHIBIOUS
                    610, -- EXPLODE TRAIN
                    611, -- EXPLODE BOAT
                    612, -- EXPLODE TRUCK
                    613, -- EXPLODE HELICOPTER
                    614, -- EXPLODE PLANE
                    615, -- EXPLODE CAR
                    616, -- EXPLODE BIKE
                    617, -- EXPLODE QUAD
                    618, -- EXPLODE AMPHIBIOUS
                    619, -- EXPLODE TRAIN
                    620, -- EXPLODE BOAT
                    621, -- EXPLODE TRUCK
                    622, -- EXPLODE HELICOPTER
                    623, -- EXPLODE PLANE
                    624, -- EXPLODE CAR
                    625, -- EXPLODE BIKE
                    626, -- EXPLODE QUAD
                    627, -- EXPLODE AMPHIBIOUS
                    628, -- EXPLODE TRAIN
                    629, -- EXPLODE BOAT
                    630, -- EXPLODE TRUCK
                    631, -- EXPLODE HELICOPTER
                    632, -- EXPLODE PLANE
                    633, -- EXPLODE CAR
                    634, -- EXPLODE BIKE
                    635, -- EXPLODE QUAD
                    636, -- EXPLODE AMPHIBIOUS
                    637, -- EXPLODE TRAIN
                    638, -- EXPLODE BOAT
                    639, -- EXPLODE TRUCK
                    640, -- EXPLODE HELICOPTER
                    641, -- EXPLODE PLANE
                    642, -- EXPLODE CAR
                    643, -- EXPLODE BIKE
                    644, -- EXPLODE QUAD
                    645, -- EXPLODE AMPHIBIOUS
                    646, -- EXPLODE TRAIN
                    647, -- EXPLODE BOAT
                    648, -- EXPLODE TRUCK
                    649, -- EXPLODE HELICOPTER
                    650, -- EXPLODE PLANE
                    651, -- EXPLODE CAR
                    652, -- EXPLODE BIKE
                    653, -- EXPLODE QUAD
                    654, -- EXPLODE AMPHIBIOUS
                    655, -- EXPLODE TRAIN
                    656, -- EXPLODE BOAT
                    657, -- EXPLODE TRUCK
                    658, -- EXPLODE HELICOPTER
                    659, -- EXPLODE PLANE
                    660, -- EXPLODE CAR
                    661, -- EXPLODE BIKE
                    662, -- EXPLODE QUAD
                    663, -- EXPLODE AMPHIBIOUS
                    664, -- EXPLODE TRAIN
                    665, -- EXPLODE BOAT
                    666, -- EXPLODE TRUCK
                    667, -- EXPLODE HELICOPTER
                    668, -- EXPLODE PLANE
                    669, -- EXPLODE CAR
                    670, -- EXPLODE BIKE
                    671, -- EXPLODE QUAD
                    672, -- EXPLODE AMPHIBIOUS
                    673, -- EXPLODE TRAIN
                    674, -- EXPLODE BOAT
                    675, -- EXPLODE TRUCK
                    676, -- EXPLODE HELICOPTER
                    677, -- EXPLODE PLANE
                    678, -- EXPLODE CAR
                    679, -- EXPLODE BIKE
                    680, -- EXPLODE QUAD
                    681, -- EXPLODE AMPHIBIOUS
                    682, -- EXPLODE TRAIN
                    683, -- EXPLODE BOAT
                    684, -- EXPLODE TRUCK
                    685, -- EXPLODE HELICOPTER
                    686, -- EXPLODE PLANE
                    687, -- EXPLODE CAR
                    688, -- EXPLODE BIKE
                    689, -- EXPLODE QUAD
                    690, -- EXPLODE AMPHIBIOUS
                    691, -- EXPLODE TRAIN
                    692, -- EXPLODE BOAT
                    693, -- EXPLODE TRUCK
                    694, -- EXPLODE HELICOPTER
                    695, -- EXPLODE PLANE
                    696, -- EXPLODE CAR
                    697, -- EXPLODE BIKE
                    698, -- EXPLODE QUAD
                    699, -- EXPLODE AMPHIBIOUS
                    700, -- EXPLODE TRAIN
                    701, -- EXPLODE BOAT
                    702, -- EXPLODE TRUCK
                    703, -- EXPLODE HELICOPTER
                    704, -- EXPLODE PLANE
                    705, -- EXPLODE CAR
                    706, -- EXPLODE BIKE
                    707, -- EXPLODE QUAD
                    708, -- EXPLODE AMPHIBIOUS
                    709, -- EXPLODE TRAIN
                    710, -- EXPLODE BOAT
                    711, -- EXPLODE TRUCK
                    712, -- EXPLODE HELICOPTER
                    713, -- EXPLODE PLANE
                    714, -- EXPLODE CAR
                    715, -- EXPLODE BIKE
                    716, -- EXPLODE QUAD
                    717, -- EXPLODE AMPHIBIOUS
                    718, -- EXPLODE TRAIN
                    719, -- EXPLODE BOAT
                    720, -- EXPLODE TRUCK
                    721, -- EXPLODE HELICOPTER
                    722, -- EXPLODE PLANE
                    723, -- EXPLODE CAR
                    724, -- EXPLODE BIKE
                    725, -- EXPLODE QUAD
                    726, -- EXPLODE AMPHIBIOUS
                    727, -- EXPLODE TRAIN
                    728, -- EXPLODE BOAT
                    729, -- EXPLODE TRUCK
                    730, -- EXPLODE HELICOPTER
                    731, -- EXPLODE PLANE
                    732, -- EXPLODE CAR
                    733, -- EXPLODE BIKE
                    734, -- EXPLODE QUAD
                    735, -- EXPLODE AMPHIBIOUS
                    736, -- EXPLODE TRAIN
                    737, -- EXPLODE BOAT
                    738, -- EXPLODE TRUCK
                    739, -- EXPLODE HELICOPTER
                    740, -- EXPLODE PLANE
                    741, -- EXPLODE CAR
                    742, -- EXPLODE BIKE
                    743, -- EXPLODE QUAD
                    744, -- EXPLODE AMPHIBIOUS
                    745, -- EXPLODE TRAIN
                    746, -- EXPLODE BOAT
                    747, -- EXPLODE TRUCK
                    748, -- EXPLODE HELICOPTER
                    749, -- EXPLODE PLANE
                    750, -- EXPLODE CAR
                    751, -- EXPLODE BIKE
                    752, -- EXPLODE QUAD
                    753, -- EXPLODE AMPHIBIOUS
                    754, -- EXPLODE TRAIN
                    755, -- EXPLODE BOAT
                    756, -- EXPLODE TRUCK
                    757, -- EXPLODE HELICOPTER
                    758, -- EXPLODE PLANE
                    759, -- EXPLODE CAR
                    760, -- EXPLODE BIKE
                    761, -- EXPLODE QUAD
                    762, -- EXPLODE AMPHIBIOUS
                    763, -- EXPLODE TRAIN
                    764, -- EXPLODE BOAT
                    765, -- EXPLODE TRUCK
                    766, -- EXPLODE HELICOPTER
                    767, -- EXPLODE PLANE
                    768, -- EXPLODE CAR
                    769, -- EXPLODE BIKE
                    770, -- EXPLODE QUAD
                    771, -- EXPLODE AMPHIBIOUS
                    772, -- EXPLODE TRAIN
                    773, -- EXPLODE BOAT
                    774, -- EXPLODE TRUCK
                    775, -- EXPLODE HELICOPTER
                    776, -- EXPLODE PLANE
                    777, -- EXPLODE CAR
                    778, -- EXPLODE BIKE
                    779, -- EXPLODE QUAD
                    780, -- EXPLODE AMPHIBIOUS
                    781, -- EXPLODE TRAIN
                    782, -- EXPLODE BOAT
                    783, -- EXPLODE TRUCK
                    784, -- EXPLODE HELICOPTER
                    785, -- EXPLODE PLANE
                    786, -- EXPLODE CAR
                    787, -- EXPLODE BIKE
                    788, -- EXPLODE QUAD
                    789, -- EXPLODE AMPHIBIOUS
                    790, -- EXPLODE TRAIN
                    791, -- EXPLODE BOAT
                    792, -- EXPLODE TRUCK
                    793, -- EXPLODE HELICOPTER
                    794, -- EXPLODE PLANE
                    795, -- EXPLODE CAR
                    796, -- EXPLODE BIKE
                    797, -- EXPLODE QUAD
                    798, -- EXPLODE AMPHIBIOUS
                    799, -- EXPLODE TRAIN
                    800, -- EXPLODE BOAT
                    801, -- EXPLODE TRUCK
                    802, -- EXPLODE HELICOPTER
                    803, -- EXPLODE PLANE
                    804, -- EXPLODE CAR
                    805, -- EXPLODE BIKE
                    806, -- EXPLODE QUAD
                    807, -- EXPLODE AMPHIBIOUS
                    808, -- EXPLODE TRAIN
                    809, -- EXPLODE BOAT
                    810, -- EXPLODE TRUCK
                    811, -- EXPLODE HELICOPTER
                    812, -- EXPLODE PLANE
                    813, -- EXPLODE CAR
                    814, -- EXPLODE BIKE
                    815, -- EXPLODE QUAD
                    816, -- EXPLODE AMPHIBIOUS
                    817, -- EXPLODE TRAIN
                    818, -- EXPLODE BOAT
                    819, -- EXPLODE TRUCK
                    820, -- EXPLODE HELICOPTER
                    821, -- EXPLODE PLANE
                    822, -- EXPLODE CAR
                    823, -- EXPLODE BIKE
                    824, -- EXPLODE QUAD
                    825, -- EXPLODE AMPHIBIOUS
                    826, -- EXPLODE TRAIN
                    827, -- EXPLODE BOAT
                    828, -- EXPLODE TRUCK
                    829, -- EXPLODE HELICOPTER
                    830, -- EXPLODE PLANE
                    831, -- EXPLODE CAR
                    832, -- EXPLODE BIKE
                    833, -- EXPLODE QUAD
                    834, -- EXPLODE AMPHIBIOUS
                    835, -- EXPLODE TRAIN
                    836, -- EXPLODE BOAT
                    837, -- EXPLODE TRUCK
                    838, -- EXPLODE HELICOPTER
                    839, -- EXPLODE PLANE
                    840, -- EXPLODE CAR
                    841, -- EXPLODE BIKE
                    842, -- EXPLODE QUAD
                    843, -- EXPLODE AMPHIBIOUS
                    844, -- EXPLODE TRAIN
                    845, -- EXPLODE BOAT
                    846, -- EXPLODE TRUCK
                    847, -- EXPLODE HELICOPTER
                    848, -- EXPLODE PLANE
                    849, -- EXPLODE CAR
                    850, -- EXPLODE BIKE
                    851, -- EXPLODE QUAD
                    852, -- EXPLODE AMPHIBIOUS
                    853, -- EXPLODE TRAIN
                    854, -- EXPLODE BOAT
                    855, -- EXPLODE TRUCK
                    856, -- EXPLODE HELICOPTER
                    857, -- EXPLODE PLANE
                    858, -- EXPLODE CAR
                    859, -- EXPLODE BIKE
                    860, -- EXPLODE QUAD
                    861, -- EXPLODE AMPHIBIOUS
                    862, -- EXPLODE TRAIN
                    863, -- EXPLODE BOAT
                    864, -- EXPLODE TRUCK
                    865, -- EXPLODE HELICOPTER
                    866, -- EXPLODE PLANE
                    867, -- EXPLODE CAR
                    868, -- EXPLODE BIKE
                    869, -- EXPLODE QUAD
                    870, -- EXPLODE AMPHIBIOUS
                    871, -- EXPLODE TRAIN
                    872, -- EXPLODE BOAT
                    873, -- EXPLODE TRUCK
                    874, -- EXPLODE HELICOPTER
                    875, -- EXPLODE PLANE
                    876, -- EXPLODE CAR
                    877, -- EXPLODE BIKE
                    878, -- EXPLODE QUAD
                    879, -- EXPLODE AMPHIBIOUS
                    880, -- EXPLODE TRAIN
                    881, -- EXPLODE BOAT
                    882, -- EXPLODE TRUCK
                    883, -- EXPLODE HELICOPTER
                    884, -- EXPLODE PLANE
                    885, -- EXPLODE CAR
                    886, -- EXPLODE BIKE
                    887, -- EXPLODE QUAD
                    888, -- EXPLODE AMPHIBIOUS
                    889, -- EXPLODE TRAIN
                    890, -- EXPLODE BOAT
                    891, -- EXPLODE TRUCK
                    892, -- EXPLODE HELICOPTER
                    893, -- EXPLODE PLANE
                    894, -- EXPLODE CAR
                    895, -- EXPLODE BIKE
                    896, -- EXPLODE QUAD
                    897, -- EXPLODE AMPHIBIOUS
                    898, -- EXPLODE TRAIN
                    899, -- EXPLODE BOAT
                    900, -- EXPLODE TRUCK
                    901, -- EXPLODE HELICOPTER
                    902, -- EXPLODE PLANE
                    903, -- EXPLODE CAR
                    904, -- EXPLODE BIKE
                    905, -- EXPLODE QUAD
                    906, -- EXPLODE AMPHIBIOUS
                    907, -- EXPLODE TRAIN
                    908, -- EXPLODE BOAT
                    909, -- EXPLODE TRUCK
                    910, -- EXPLODE HELICOPTER
                    911, -- EXPLODE PLANE
                    912, -- EXPLODE CAR
                    913, -- EXPLODE BIKE
                    914, -- EXPLODE QUAD
                    915, -- EXPLODE AMPHIBIOUS
                    916, -- EXPLODE TRAIN
                    917, -- EXPLODE BOAT
                    918, -- EXPLODE TRUCK
                    919, -- EXPLODE HELICOPTER
                    920, -- EXPLODE PLANE
                    921, -- EXPLODE CAR
                    922, -- EXPLODE BIKE
                    923, -- EXPLODE QUAD
                    924, -- EXPLODE AMPHIBIOUS
                    925, -- EXPLODE TRAIN
                    926, -- EXPLODE BOAT
                    927, -- EXPLODE TRUCK
                    928, -- EXPLODE HELICOPTER
                    929, -- EXPLODE PLANE
                    930, -- EXPLODE CAR
                    931, -- EXPLODE BIKE
                    932, -- EXPLODE QUAD
                    933, -- EXPLODE AMPHIBIOUS
                    934, -- EXPLODE TRAIN
                    935, -- EXPLODE BOAT
                    936, -- EXPLODE TRUCK
                    937, -- EXPLODE HELICOPTER
                    938, -- EXPLODE PLANE
                    939, -- EXPLODE CAR
                    940, -- EXPLODE BIKE
                    941, -- EXPLODE QUAD
                    942, -- EXPLODE AMPHIBIOUS
                    943, -- EXPLODE TRAIN
                    944, -- EXPLODE BOAT
                    945, -- EXPLODE TRUCK
                    946, -- EXPLODE HELICOPTER
                    947, -- EXPLODE PLANE
                    948, -- EXPLODE CAR
                    949, -- EXPLODE BIKE
                    950, -- EXPLODE QUAD
                    951, -- EXPLODE AMPHIBIOUS
                    952, -- EXPLODE TRAIN
                    953, -- EXPLODE BOAT
                    954, -- EXPLODE TRUCK
                    955, -- EXPLODE HELICOPTER
                    956, -- EXPLODE PLANE
                    957, -- EXPLODE CAR
                    958, -- EXPLODE BIKE
                    959, -- EXPLODE QUAD
                    960, -- EXPLODE AMPHIBIOUS
                    961, -- EXPLODE TRAIN
                    962, -- EXPLODE BOAT
                    963, -- EXPLODE TRUCK
                    964, -- EXPLODE HELICOPTER
                    965, -- EXPLODE PLANE
                    966, -- EXPLODE CAR
                    967, -- EXPLODE BIKE
                    968, -- EXPLODE QUAD
                    969, -- EXPLODE AMPHIBIOUS
                    970, -- EXPLODE TRAIN
                    971, -- EXPLODE BOAT
                    972, -- EXPLODE TRUCK
                    973, -- EXPLODE HELICOPTER
                    974, -- EXPLODE PLANE
                    975, -- EXPLODE CAR
                    976, -- EXPLODE BIKE
                    977, -- EXPLODE QUAD
                    978, -- EXPLODE AMPHIBIOUS
                    979, -- EXPLODE TRAIN
                    980, -- EXPLODE BOAT
                    981, -- EXPLODE TRUCK
                    982, -- EXPLODE HELICOPTER
                    983, -- EXPLODE PLANE
                    984, -- EXPLODE CAR
                    985, -- EXPLODE BIKE
                    986, -- EXPLODE QUAD
                    987, -- EXPLODE AMPHIBIOUS
                    988, -- EXPLODE TRAIN
                    989, -- EXPLODE BOAT
                    990, -- EXPLODE TRUCK
                    991, -- EXPLODE HELICOPTER
                    992, -- EXPLODE PLANE
                    993, -- EXPLODE CAR
                    994, -- EXPLODE BIKE
                    995, -- EXPLODE QUAD
                    996, -- EXPLODE AMPHIBIOUS
                    997, -- EXPLODE TRAIN
                    998, -- EXPLODE BOAT
                    999, -- EXPLODE TRUCK
                    1000 -- EXPLODE HELICOPTER
                }
                
                for _, suspiciousType in ipairs(suspiciousExplosions) do
                    if ev.explosionType == suspiciousType then
                        HandleViolation(playerId, 'suspicious_explosion', 'Explosion type: ' .. ev.explosionType)
                        CancelEvent()
                        return
                    end
                end
            end
        end
    end)
end

-- Clean up old spawned entities
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(60000) -- Clean up every minute
        
        for entityType, entities in pairs(SpawnedEntities) do
            for netId, spawnTime in pairs(entities) do
                if os.time() - spawnTime > 300 then -- Remove entities older than 5 minutes
                    entities[netId] = nil
                end
            end
        end
    end
end)
