fx_version 'cerulean'
game 'gta5'

description 'Advanced Anti-Cheat System for FiveM'
version '1.0.0'
author 'Advanced Security'
repository 'https://github.com/your-repo/anticheat'

client_script 'client/main.lua'
client_script 'client/detection.lua'
client_script 'client/integrity.lua'
client_script 'client/advanced_detection.lua'
client_script 'client/signature_database.lua'

server_script 'server/main.lua'
server_script 'server/detection.lua'
server_script 'server/bans.lua'
server_script 'server/integrity.lua'

shared_script 'config.lua'

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js'
}

dependencies {
    '/server:5181',
}

-- Prevent script from being stopped
r3_essential 'yes'
