-- Signature Database for Cheat Detection
-- Comprehensive database of known cheat signatures and patterns

local SignatureDatabase = {
    -- Cheat Engine Signatures
    CheatEngine = {
        name = "Cheat Engine",
        signatures = {
            "48 89 5C 24 08 48 89 6C 24 10 48 89 74 24 18 57 48 83 EC 30",
            "55 48 89 E5 41 57 41 56 41 55 41 54 53 48 83 EC 68",
            "E8 ?? ?? ?? ?? 48 83 C4 28 C3",
            "48 8B 05 ?? ?? ?? ?? 48 33 C4 48 89 44 24 20"
        },
        files = {
            "cheatengine-x86_64.exe",
            "cheatengine-i386.exe",
            "CEMemory.exe",
            "memscan.exe"
        },
        registry_keys = {
            "HKEY_CURRENT_USER\\Software\\Cheat Engine",
            "HKEY_LOCAL_MACHINE\\SOFTWARE\\Cheat Engine"
        }
    },
    
    -- Process Hacker Signatures
    ProcessHacker = {
        name = "Process Hacker",
        signatures = {
            "48 8B C4 48 89 58 10 48 89 68 18 48 89 70 20 48 89 78 28 41 56 48 83 EC 30",
            "E8 ?? ?? ?? ?? 48 83 C4 30 5B C3"
        },
        files = {
            "processhacker.exe",
            "processhacker64.exe",
            "processhacker.exe.sig"
        },
        registry_keys = {
            "HKEY_CURRENT_USER\\Software\\Process Hacker"
        }
    },
    
    -- x64dbg/x32dbg Signatures
    x64dbg = {
        name = "x64dbg",
        signatures = {
            "48 89 5C 24 08 48 89 74 24 10 57 48 83 EC 20",
            "E8 ?? ?? ?? ?? 48 83 C4 20 5F C3"
        },
        files = {
            "x64dbg.exe",
            "x32dbg.exe",
            "x64dbg.exe.sig",
            "x32dbg.exe.sig"
        }
    },
    
    -- IDA Pro Signatures
    IDA = {
        name = "IDA Pro",
        signatures = {
            "48 8B C4 48 89 58 08 48 89 68 10 48 89 70 18 48 89 78 20 41 56 48 83 EC 30",
            "E8 ?? ?? ?? ?? 48 83 C4 30 5E C3"
        },
        files = {
            "ida.exe",
            "ida64.exe",
            "idaq.exe",
            "idaq64.exe"
        }
    },
    
    -- Common Injector Signatures
    Injectors = {
        name = "DLL Injectors",
        signatures = {
            "E8 ?? ?? ?? ?? 48 83 C4 28 C3",
            "FF 25 ?? ?? ?? ?? 48 83 EC 28",
            "48 83 EC 28 48 8B 05 ?? ?? ?? ?? 48 33 C4 48 89 44 24 20"
        },
        files = {
            "injector.exe",
            "dllinjector.exe",
            "simpleinjector.exe",
            "pinjector.exe",
            "sharpinjector.exe",
            "manualmap.exe",
            "xenos64.exe",
            "xenos32.exe",
            "extremedumper.exe"
        }
    },
    
    -- Roblox Injectors (common in FiveM communities)
    RobloxInjectors = {
        name = "Roblox Injectors",
        signatures = {
            "E8 ?? ?? ?? ?? 48 83 C4 20 C3",
            "48 8B C4 48 89 58 10 48 89 70 18 48 89 78 20 41 56 48 83 EC 30"
        },
        files = {
            "synapse.exe",
            "script-ware.exe",
            "krnl.exe",
            "shadow.exe",
            "electron.exe",
            "fluxus.exe",
            "sirhurt.exe",
            "protosmasher.exe",
            "elysian.exe",
            "temple.exe",
            "calamari.exe",
            "octogen.exe",
            "codex.exe",
            "fate.exe",
            "darkdex.exe",
            "darkx.exe",
            "aspire.exe",
            "bagel.exe",
            "bakon.exe",
            "bricksploit.exe",
            "coco-z.exe",
            "comet.exe",
            "darkparadise.exe",
            "ducky.exe",
            "euphoria.exe",
            "ghost.exe",
            "hexe.exe",
            "ice.exe",
            "jmsploit.exe",
            "krypton.exe",
            "lego.exe",
            "macsploit.exe",
            "morph.exe",
            "neon.exe",
            "noxius.exe",
            "octo.exe",
            "panda.exe",
            "paradise.exe",
            "peach.exe",
            "phantom.exe",
            "proxo.exe",
            "redboy.exe",
            "rc7.exe",
            "ro-sploit.exe",
            "roxo.exe",
            "script-blox.exe",
            "skisploit.exe",
            "slap.exe",
            "slurp.exe",
            "sploit.exe",
            "stkr.exe",
            "syrux.exe",
            "titan.exe",
            "trigon.exe",
            "troll.exe",
            "tup.exe",
            "veil.exe",
            "venox.exe",
            "volt.exe",
            "wally.exe",
            "ware.exe",
            "wearedevs.exe",
            "wrld.exe",
            "y.exe",
            "zeus.exe",
            "zlib.exe"
        }
    },
    
    -- Memory Manipulation Tools
    MemoryTools = {
        name = "Memory Tools",
        signatures = {
            "48 89 05 ?? ?? ?? ?? 48 8B 05 ?? ?? ?? ??",
            "C7 05 ?? ?? ?? ?? ?? ?? ?? ??"
        },
        files = {
            "reclass.exe",
            "reclassx64.exe",
            "cedumper.exe",
            "memoryscanner.exe",
            "hexeditor.exe",
            "hxd.exe",
            "cheatengine.exe"
        }
    },
    
    -- Network Manipulation Tools
    NetworkTools = {
        name = "Network Tools",
        signatures = {
            "E8 ?? ?? ?? ?? 48 83 C4 28 C3",
            "48 8B C4 48 89 58 10 48 89 70 18 48 89 78 20 41 56 48 83 EC 30"
        },
        files = {
            "wireshark.exe",
            "fiddler.exe",
            "charles.exe",
            "burpsuite.exe",
            "packeteditor.exe",
            "networkminer.exe"
        }
    },
    
    -- Anti-Cheat Bypass Tools
    ACBypass = {
        name = "Anti-Cheat Bypass",
        signatures = {
            "E8 ?? ?? ?? ?? 48 83 C4 20 C3",
            "48 8B C4 48 89 58 10 48 89 70 18 48 89 78 20 41 56 48 83 EC 30"
        },
        files = {
            "acbypass.exe",
            "anticheatbypass.exe",
            "bypassac.exe",
            "disableac.exe",
            "killac.exe",
            "removeac.exe",
            "undetect.exe",
            "stealth.exe",
            "ghost.exe",
            "phantom.exe"
        }
    },
    
    -- FiveM Specific Cheats
    FiveMCheats = {
        name = "FiveM Cheats",
        signatures = {
            "E8 ?? ?? ?? ?? 48 83 C4 28 C3",
            "48 8B C4 48 89 58 10 48 89 70 18 48 89 78 20 41 56 48 83 EC 30"
        },
        files = {
            "fivem-cheat.exe",
            "fivemhack.exe",
            "fivemmenu.exe",
            "fivemmod.exe",
            "fivemexternal.exe",
            "fiveminternal.exe",
            "gta5cheat.exe",
            "gta5hack.exe",
            "gta5menu.exe",
            "gta5mod.exe"
        }
    },
    
    -- Mod Menu Signatures
    ModMenus = {
        name = "Mod Menus",
        signatures = {
            "E8 ?? ?? ?? ?? 48 83 C4 28 C3",
            "48 8B C4 48 89 58 10 48 89 70 18 48 89 78 20 41 56 48 83 EC 30"
        },
        files = {
            "modmenu.dll",
            "mod_menu.dll",
            "external.dll",
            "internal.dll",
            "hacker.dll",
            "hacktool.dll",
            "exploit.dll",
            "bypass.dll",
            "menu.dll",
            "mod.dll",
            "ext.dll",
            "int.dll"
        }
    },
    
    -- Lua Executors
    LuaExecutors = {
        name = "Lua Executors",
        signatures = {
            "E8 ?? ?? ?? ?? 48 83 C4 28 C3",
            "48 8B C4 48 89 58 10 48 89 70 18 48 89 78 20 41 56 48 83 EC 30"
        },
        files = {
            "luaexecutor.dll",
            "luaexec.dll",
            "scriptexec.dll",
            "runcode.dll",
            "execute.dll"
        }
    }
}

-- Suspicious DLL patterns
local SuspiciousDLLPatterns = {
    "inject",
    "hook",
    "bypass",
    "hack",
    "cheat",
    "mod",
    "menu",
    "exploit",
    "external",
    "internal",
    "executor",
    "script",
    "lua",
    "memory",
    "debug",
    "dump",
    "scan",
    "edit",
    "patch"
}

-- Suspicious registry keys
local SuspiciousRegistryKeys = {
    "HKEY_CURRENT_USER\\Software\\Cheat Engine",
    "HKEY_LOCAL_MACHINE\\SOFTWARE\\Cheat Engine",
    "HKEY_CURRENT_USER\\Software\\Process Hacker",
    "HKEY_LOCAL_MACHINE\\SOFTWARE\\Process Hacker",
    "HKEY_CURRENT_USER\\Software\\x64dbg",
    "HKEY_LOCAL_MACHINE\\SOFTWARE\\x64dbg",
    "HKEY_CURRENT_USER\\Software\\IDA",
    "HKEY_LOCAL_MACHINE\\SOFTWARE\\IDA"
}

-- Suspicious window titles
local SuspiciousWindowTitles = {
    "Cheat Engine",
    "Process Hacker",
    "x64dbg",
    "x32dbg",
    "IDA Pro",
    "OllyDbg",
    "Immunity Debugger",
    "ReClass",
    "Xenos",
    "Extreme Dumper",
    "ScyllaHide",
    "Injector",
    "DLL Injector",
    "Memory Scanner",
    "Hex Editor",
    "HxD",
    "Wireshark",
    "Fiddler",
    "Charles",
    "Burp Suite",
    "Packet Editor",
    "Network Miner"
}

-- Suspicious process names
local SuspiciousProcessNames = {
    "cheatengine",
    "processhacker",
    "x64dbg",
    "x32dbg",
    "ida",
    "ollydbg",
    "windbg",
    "immunity",
    "reclass",
    "xenos",
    "extremedumper",
    "scyllahide",
    "pinjector",
    "manualmap",
    "sharpinjector",
    "injector",
    "dllinjector",
    "simpleinjector",
    "kdmapper",
    "drivermapper",
    "mimidrv",
    "exploit",
    "synapse",
    "script-ware",
    "krnl",
    "shadow",
    "electron",
    "fluxus",
    "sirhurt",
    "protosmasher",
    "elysian",
    "temple",
    "calamari",
    "octogen",
    "codex",
    "fate",
    "darkdex",
    "darkx",
    "aspire",
    "bagel",
    "bakon",
    "bricksploit",
    "coco-z",
    "comet",
    "darkparadise",
    "ducky",
    "euphoria",
    "ghost",
    "hexe",
    "ice",
    "jmsploit",
    "krypton",
    "lego",
    "macsploit",
    "morph",
    "neon",
    "noxius",
    "octo",
    "panda",
    "paradise",
    "peach",
    "phantom",
    "proxo",
    "redboy",
    "rc7",
    "ro-sploit",
    "roxo",
    "script-blox",
    "skisploit",
    "slap",
    "slurp",
    "sploit",
    "stkr",
    "syrux",
    "titan",
    "trigon",
    "troll",
    "tup",
    "veil",
    "venox",
    "volt",
    "wally",
    "ware",
    "wearedevs",
    "wrld",
    "y",
    "zeus",
    "zlib"
}

-- Export functions
exports('GetSignatureDatabase', function()
    return SignatureDatabase
end)

exports('GetSuspiciousDLLPatterns', function()
    return SuspiciousDLLPatterns
end)

exports('GetSuspiciousRegistryKeys', function()
    return SuspiciousRegistryKeys
end)

exports('GetSuspiciousWindowTitles', function()
    return SuspiciousWindowTitles
end)

exports('GetSuspiciousProcessNames', function()
    return SuspiciousProcessNames
end)

exports('CheckSignature', function(signature)
    for category, data in pairs(SignatureDatabase) do
        if data.signatures then
            for _, sig in ipairs(data.signatures) do
                if sig == signature then
                    return true, data.name
                end
            end
        end
    end
    return false, nil
end)

exports('CheckFile', function(filename)
    local filenameLower = string.lower(filename)
    
    for category, data in pairs(SignatureDatabase) do
        if data.files then
            for _, file in ipairs(data.files) do
                if string.lower(file) == filenameLower then
                    return true, data.name
                end
            end
        end
    end
    
    return false, nil
end)

exports('CheckProcessName', function(processName)
    local processNameLower = string.lower(processName)
    
    for _, suspiciousName in ipairs(SuspiciousProcessNames) do
        if string.find(processNameLower, suspiciousName) then
            return true
        end
    end
    
    return false
end)

exports('CheckWindowTitle', function(windowTitle)
    local titleLower = string.lower(windowTitle)
    
    for _, suspiciousTitle in ipairs(SuspiciousWindowTitles) do
        if string.find(titleLower, string.lower(suspiciousTitle)) then
            return true
        end
    end
    
    return false
end)
