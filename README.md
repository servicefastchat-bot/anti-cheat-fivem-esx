# Advanced FiveM Anti-Cheat System

A comprehensive and powerful anti-cheat system for FiveM servers that detects and prevents various types of cheating, exploits, and unauthorized modifications.

## Features

### Detection Systems

#### Basic Detection
- **Speed Hack Detection** - Detects abnormal movement speeds for players and vehicles
- **Teleport Detection** - Identifies unauthorized teleportation
- **God Mode Detection** - Detects invincibility and health manipulation
- **Weapon Detection** - Blacklists dangerous weapons and detects weapon modifications
- **Vehicle Detection** - Prevents spawning of blacklisted vehicles and detects vehicle modifications
- **Anti-Exploit** - Prevents explosion spam, entity spam, and trolling
- **Aimbot Detection** - Detects aim snapping and triggerbot behavior
- **ESP/Wallhack Detection** - Identifies wallhack and ESP usage

#### Advanced Detection (Hyper-Powerful Injection Detection)
- **Memory Scanning** - Advanced memory region scanning for suspicious patterns
- **Signature-Based Detection** - Comprehensive database of known cheat signatures
- **Process Monitoring** - Real-time monitoring for external cheat tools and injectors
- **Debugger Detection** - Detects attached debuggers and analysis tools
- **Virtualization Detection** - Identifies virtual environments used to hide cheats
- **Code Cave Detection** - Scans for injected code regions
- **Native Hook Detection** - Detects hooked game natives
- **Event Hook Detection** - Identifies intercepted event handlers
- **Function Hook Detection** - Detects hooked Lua functions
- **Memory Pattern Detection** - Scans memory for known cheat patterns
- **File Signature Detection** - Checks for suspicious DLL and executable files
- **Window Title Detection** - Monitors for suspicious application windows
- **Registry Key Detection** - Scans registry for cheat tool traces
- **Behavior Pattern Analysis** - Heuristic analysis of player behavior
- **Timing Pattern Detection** - Identifies macro-like perfect timing
- **Network Pattern Detection** - Detects suspicious network behavior
- **Script Integrity** - Verifies anti-cheat scripts haven't been modified
- **Memory Integrity** - Detects memory corruption indicators
- **Process Integrity** - Verifies process hasn't been tampered with
- **Injection Detection** - Advanced script injection detection
- **Mod Menu Detection** - Enhanced mod menu detection with heuristics
- **Memory Manipulation Detection** - Identifies advanced memory tampering

### Ban Management
- **Automatic Banning** - Configurable auto-ban for severe violations
- **Temporary & Permanent Bans** - Flexible ban duration options
- **Database Integration** - MySQL/SQLite support for ban storage
- **Ban History** - Complete audit trail of all bans
- **Discord Integration** - Webhook support for real-time notifications

### Administration
- **Whitelist System** - Exclude trusted players from detection
- **Configurable Detection** - Fine-tune detection sensitivity
- **Admin Commands** - Console commands for ban management
- **Real-time Monitoring** - Live status and violation tracking

## Installation

1. **Download** the anti-cheat files to your server's `resources` folder
2. **Rename** the folder to `anticheat`
3. **Configure** the settings in `config.lua`
4. **Add** `ensure anticheat` to your `server.cfg`
5. **Restart** your server

## Configuration

Edit `config.lua` to customize the anti-cheat:

```lua
-- General Settings
Config.Debug = false
Config.BanMessage = "Vous avez été banni pour triche"
Config.AutoBan = true
Config.AutoKick = true

-- Detection Settings
Config.DetectionInterval = 1000 -- Check every 1 second
Config.MaxViolationsBeforeBan = 3
Config.MaxViolationsBeforeKick = 1

-- Speed Detection
Config.MaxVehicleSpeed = 300.0 -- km/h
Config.MaxPedSpeed = 50.0 -- km/h

-- Teleport Detection
Config.MaxTeleportDistance = 200.0 -- meters

-- God Mode Detection
Config.MaxHealth = 200
Config.MaxArmor = 100

-- Discord Webhook
Config.DiscordWebhook = "" -- Add your webhook URL here
```

## Database Setup

### MySQL (Recommended)

1. Create a MySQL database
2. Configure the connection in your server.cfg
3. The anti-cheat will automatically create the required tables:
   - `bans` - Active bans
   - `ban_history` - Ban history and audit trail

### SQLite

The anti-cheat will use in-memory storage if MySQL is not configured.

## Admin Commands

### Console Commands

- `unban <license>` - Unban a player by license
- `checkban <license>` - Check if a license is banned
- `checkintegrity` - Check resource integrity
- `updatehashes` - Recalculate resource hashes

### Client Commands

- `checkclientintegrity` - Check client file integrity

## Whitelist Players

Add player licenses to the whitelist in `config.lua`:

```lua
Config.WhitelistedPlayers = {
    'license:xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx',
    'license:yyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyy'
}
```

## Discord Integration

Set up a Discord webhook for real-time notifications:

1. Create a Discord webhook in your server settings
2. Add the webhook URL to `Config.DiscordWebhook`
3. Receive instant notifications for:
   - Player bans
   - Player kicks
   - Resource tampering
   - Severe violations

## Detection Types

### Violation Types

#### Basic Violations
- `speed_hack` - Abnormal movement speed
- `teleport` - Unauthorized teleportation
- `god_mode` - Invincibility or health manipulation
- `blacklisted_weapon` - Usage of prohibited weapons
- `blacklisted_model` - Usage of prohibited vehicles
- `blacklisted_event` - Triggering prohibited events
- `blacklisted_command` - Using prohibited commands
- `entity_spam` - Spawning too many entities
- `suspicious_explosion` - Abnormal explosion activity
- `aimbot` - Aim assistance detected
- `triggerbot` - Automatic firing detected
- `esp` - Wallhack/ESP detected

#### Advanced Violations (Injection Detection)
- `injection_detected` - Script injection detected
- `mod_menu_detected` - Mod menu usage detected
- `memory_manipulation` - Memory tampering detected
- `resource_tampering` - Resource files modified
- `signature_detected` - Known cheat signature detected
- `suspicious_process` - Suspicious process running
- `debugger_detected` - Debugger attached to process
- `virtualization_detected` - Running in virtual environment
- `native_hook` - Game native function hooked
- `event_hook` - Event handler intercepted
- `function_hook` - Lua function hooked
- `memory_pattern` - Known memory pattern detected
- `suspicious_file` - Suspicious file detected
- `memory_region_suspicious` - Suspicious memory region
- `code_cave_suspicious` - Code cave detected
- `script_tampering` - Anti-cheat script modified
- `memory_corruption` - Memory corruption detected
- `process_tampering` - Process modification detected
- `behavior_pattern` - Suspicious behavior pattern
- `timing_pattern` - Macro-like timing detected
- `network_pattern` - Suspicious network pattern

### Permanent Ban Violations

The following violations result in automatic permanent bans:
- `injection_detected`
- `mod_menu_detected`
- `memory_manipulation`
- `resource_tampering`
- `signature_detected`
- `suspicious_process`
- `debugger_detected`
- `virtualization_detected`
- `native_hook`
- `event_hook`
- `function_hook`
- `memory_pattern`
- `suspicious_file`
- `memory_region_suspicious`
- `code_cave_suspicious`
- `script_tampering`
- `memory_corruption`
- `process_tampering`
- `behavior_pattern`
- `timing_pattern`
- `network_pattern`

## File Structure

```
anticheat/
├── fxmanifest.lua              # Resource manifest
├── config.lua                 # Configuration file
├── server/
│   ├── main.lua               # Main server script
│   ├── detection.lua          # Server-side detection
│   ├── bans.lua               # Ban management
│   └── integrity.lua          # Resource integrity
├── client/
│   ├── main.lua               # Main client script
│   ├── detection.lua          # Client-side detection
│   ├── integrity.lua          # Client integrity
│   ├── advanced_detection.lua # Advanced injection detection
│   └── signature_database.lua # Cheat signature database
└── html/
    ├── index.html             # UI interface
    ├── style.css              # UI styling
    └── script.js              # UI logic
```

## Performance Impact

The anti-cheat is designed to minimize performance impact:
- Configurable detection intervals
- Efficient detection algorithms
- Asynchronous database operations
- Optimized memory usage

Recommended settings for balanced performance:
- Detection Interval: 1000ms
- Teleport Check Interval: 2000ms
- God Mode Check Interval: 5000ms

## Troubleshooting

### False Positives

If you experience false positives:
1. Increase tolerance values in config
2. Add legitimate players to whitelist
3. Adjust detection intervals
4. Review violation logs

### Performance Issues

If you experience performance issues:
1. Increase detection intervals
2. Disable non-essential detection modules
3. Reduce the frequency of integrity checks
4. Optimize your server's overall performance

### Database Issues

If you experience database issues:
1. Verify MySQL connection settings
2. Check database permissions
3. Ensure tables are created correctly
4. Review server logs for errors

## Security Recommendations

1. **Keep Updated** - Regularly update the anti-cheat to detect new cheats
2. **Monitor Logs** - Review violation logs regularly
3. **Configure Webhooks** - Set up Discord notifications for real-time alerts
4. **Whitelist Carefully** - Only whitelist trusted players
5. **Test Thoroughly** - Test the anti-cheat in a development environment first

## Compatibility

- **FiveM Version**: Latest stable release
- **Framework**: Compatible with ESX, QBCore, and standalone servers
- **Database**: MySQL 5.7+ or SQLite
- **Dependencies**: None (standalone resource)

## Support

For issues, questions, or contributions:
- Check the documentation
- Review server logs
- Test in development environment
- Report bugs with detailed information

## License

This anti-cheat system is provided as-is for server protection. Modify and use according to your server's needs.

## Disclaimer

This anti-cheat system is designed to detect common cheating methods. No anti-cheat is 100% effective against all cheats. Regular updates and monitoring are essential for optimal protection.

## Version History

- **v1.0.0** - Initial release
  - Core detection systems
  - Ban management
  - Discord integration
  - Resource integrity
  - UI notifications

---

**Note**: Always test the anti-cheat in a development environment before deploying to a production server. Adjust settings based on your server's specific needs and player base.
