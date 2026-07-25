Config = {}

-- General Settings
Config.Debug = false
Config.BanMessage = "Vous avez été banni pour triche"
Config.KickMessage = "Vous avez été kick pour suspicion de triche"
Config.LogBan = true
Config.LogKick = true
Config.AutoBan = true
Config.AutoKick = true

-- Detection Settings
Config.DetectionInterval = 1000 -- Check every 1 second
Config.MaxViolationsBeforeBan = 3
Config.MaxViolationsBeforeKick = 1
Config.ViolationResetTime = 300000 -- Reset violations after 5 minutes

-- Speed Detection
Config.MaxVehicleSpeed = 300.0 -- km/h
Config.MaxPedSpeed = 50.0 -- km/h
Config.SpeedTolerance = 5.0 -- km/h tolerance

-- Teleport Detection
Config.MaxTeleportDistance = 200.0 -- meters
Config.TeleportCheckInterval = 2000 -- Check every 2 seconds

-- God Mode Detection
Config.GodModeCheckInterval = 5000 -- Check every 5 seconds
Config.MaxHealth = 200 -- Maximum health for player
Config.MaxArmor = 100 -- Maximum armor for player

-- Weapon Detection
Config.BlacklistedWeapons = {
    `WEAPON_RAILGUN`,
    `WEAPON_MINIGUN`,
    `WEAPON_HOMINGLAUNCHER`,
    `WEAPON_COMPACTLAUNCHER`,
    `WEAPON_AIRSTRIKE_ROCKET`,
    `WEAPON_STINGER`,
    `WEAPON_VEHICLE_ROCKET`,
    `WEAPON_SPACE_ROCKET`,
    `WEAPON_WATER_CANNON`
}

-- Blacklisted Models
Config.BlacklistedModels = {
    `adder`,
    `blazer`,
    `blazer4`,
    `cargobob`,
    `cargobob2`,
    `cargobob3`,
    `cargobob4`,
    `buzzard`,
    `buzzard2`,
    `hydra`,
    `lazer`,
    `savage`,
    `valkyrie`,
    `valkyrie2`,
    `technical`,
    `technical2`,
    `technical3`,
    `insurgent`,
    `insurgent2`,
    `insurgent3`,
    `limo2`,
    `cutter`,
    `dump`,
    `flatbed`,
    `guardian`,
    `monster`,
    `mesa`,
    `mesa2`,
    `mesa3`,
    `rallytruck`,
    `phantom`,
    `phantom2`,
    `phantom3`,
    `boxville`,
    `boxville2`,
    `boxville3`,
    `boxville4`,
    `biff`,
    `mule`,
    `mule2`,
    `mule3`,
    `mule4`,
    `pounder`,
    `pounder2`,
    `barracks`,
    `barracks2`,
    `barracks3`,
    `crusader`,
    `trailersmall2`,
    `trailers2`,
    `trailers3`,
    `tvtrailer`,
    `tanker`,
    `tanker2`,
    `armytanker`,
    `armytanker2`,
    `trailers`,
    `trailers4`,
    `akula`,
    `annihilator`,
    `buzzard`,
    `cargobob`,
    `cargobob2`,
    `cargobob3`,
    `cargobob4`,
    `frogger`,
    `frogger2`,
    `havok`,
    `hunter`,
    `maverick`,
    `savage`,
    `seasparrow`,
    `skylift`,
    `supervolito`,
    `supervolito2`,
    `swift`,
    `swift2`,
    `valkyrie`,
    `valkyrie2`,
    `volatus`
}

-- Injection Detection
Config.DetectInjections = true
Config.DetectModMenus = true
Config.DetectMemoryManipulation = true

-- Advanced Detection Settings
Config.AdvancedDetection = true
Config.MemoryScanning = true
Config.MemoryScanInterval = 3000 -- Scan memory every 3 seconds
Config.SignatureDetection = true
Config.SignatureScanInterval = 2000 -- Scan signatures every 2 seconds
Config.ProcessMonitoring = true
Config.ProcessCheckInterval = 5000 -- Check processes every 5 seconds
Config.HookDetection = true
Config.HookCheckInterval = 4000 -- Check hooks every 4 seconds
Config.HeuristicAnalysis = true
Config.HeuristicCheckInterval = 6000 -- Analyze behavior every 6 seconds
Config.AntiTampering = true
Config.TamperingCheckInterval = 10000 -- Check tampering every 10 seconds

-- Debugger Detection
Config.DetectDebugger = true
Config.DebuggerCheckInterval = 5000 -- Check for debugger every 5 seconds

-- Virtualization Detection
Config.DetectVirtualization = true
Config.VirtualizationCheckInterval = 10000 -- Check for VM every 10 seconds

-- Code Cave Detection
Config.DetectCodeCaves = true
Config.CodeCaveCheckInterval = 3000 -- Check for code caves every 3 seconds

-- Native Hook Detection
Config.DetectNativeHooks = true
Config.NativeHookCheckInterval = 4000 -- Check native hooks every 4 seconds

-- Event Hook Detection
Config.DetectEventHooks = true
Config.EventHookCheckInterval = 4000 -- Check event hooks every 4 seconds

-- Function Hook Detection
Config.DetectFunctionHooks = true
Config.FunctionHookCheckInterval = 4000 -- Check function hooks every 4 seconds

-- Memory Pattern Detection
Config.DetectMemoryPatterns = true
Config.MemoryPatternCheckInterval = 3000 -- Check memory patterns every 3 seconds

-- File Signature Detection
Config.DetectFileSignatures = true
Config.FileSignatureCheckInterval = 5000 -- Check file signatures every 5 seconds

-- Window Title Detection
Config.DetectSuspiciousWindows = true
Config.WindowCheckInterval = 3000 -- Check windows every 3 seconds

-- Registry Key Detection
Config.DetectSuspiciousRegistry = true
Config.RegistryCheckInterval = 10000 -- Check registry every 10 seconds

-- Behavior Pattern Detection
Config.DetectBehaviorPatterns = true
Config.BehaviorCheckInterval = 6000 -- Check behavior patterns every 6 seconds

-- Timing Pattern Detection
Config.DetectTimingPatterns = true
Config.TimingCheckInterval = 6000 -- Check timing patterns every 6 seconds

-- Network Pattern Detection
Config.DetectNetworkPatterns = true
Config.NetworkCheckInterval = 6000 -- Check network patterns every 6 seconds

-- Script Integrity Detection
Config.DetectScriptTampering = true
Config.ScriptIntegrityCheckInterval = 10000 -- Check script integrity every 10 seconds

-- Memory Integrity Detection
Config.DetectMemoryCorruption = true
Config.MemoryIntegrityCheckInterval = 10000 -- Check memory integrity every 10 seconds

-- Process Integrity Detection
Config.DetectProcessTampering = true
Config.ProcessIntegrityCheckInterval = 10000 -- Check process integrity every 10 seconds

-- Resource Integrity
Config.CheckResourceIntegrity = true
Config.ProtectedResources = {
    'anticheat',
    'es_extended',
    'qb-core'
}

-- Anti-Exploit Settings
Config.PreventExplosions = true
Config.PreventVehicleSpawning = true
Config.PreventPedSpawning = true
Config.PreventObjectSpawning = true
Config.MaxSpawnedVehicles = 5
Config.MaxSpawnedPeds = 10
Config.MaxSpawnedObjects = 20

-- Anti-Troll Settings
Config.PreventVehicleDamage = true
Config.PreventPlayerDamage = true
Config.PreventTrolling = true

-- Blacklisted Events
Config.BlacklistedEvents = {
    'esx_ambulancejob:revive',
    'esx_policejob:handcuff',
    'esx_jailer:jailPlayer',
    'esx_status:set',
    'esx_basicneeds:healPlayer',
    'qb-ambulancejob:revive',
    'qb-policejob:handcuff',
    'qb-jail:jailPlayer',
    'qb-status:set',
    'qb-basicneeds:healPlayer'
}

-- Blacklisted Commands
Config.BlacklistedCommands = {
    'car',
    'dv',
    'fix',
    'clean',
    'tpm',
    'noclip',
    'godmode',
    'infiniteammo',
    'invisible'
}

-- Whitelist (Players that bypass detection)
Config.WhitelistedPlayers = {
    -- Add license identifiers here
    -- 'license:xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx'
}

-- Discord Webhook for logging
Config.DiscordWebhook = "" -- Add your webhook URL here
Config.DiscordWebhookTitle = "Anti-Cheat Alert"
Config.DiscordWebhookColor = 16711680 -- Red color

-- Database Settings
Config.DatabaseType = 'mysql' -- 'mysql' or 'sqlite'
Config.BanDatabase = 'bans'
Config.BanHistoryDatabase = 'ban_history'

-- Ban Duration Settings
Config.DefaultBanDuration = 604800 -- 7 days in seconds
Config.PermanentBanViolations = {
    'injection_detected',
    'mod_menu_detected',
    'memory_manipulation',
    'resource_tampering',
    'signature_detected',
    'suspicious_process',
    'debugger_detected',
    'virtualization_detected',
    'native_hook',
    'event_hook',
    'function_hook',
    'memory_pattern',
    'suspicious_file',
    'memory_region_suspicious',
    'code_cave_suspicious',
    'script_tampering',
    'memory_corruption',
    'process_tampering',
    'behavior_pattern',
    'timing_pattern',
    'network_pattern'
}

return Config
