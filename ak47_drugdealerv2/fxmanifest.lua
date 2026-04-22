fx_version "bodacious"
game "gta5"
name "ak47_drugdealerv2"
author "MenanAk47 (MenanAk47#3129)"
description 'MenanAk47 - Optimized NPC Drugdealer'
version "2.0"
lua54 'yes'

server_scripts {
    'config.lua',
    'server/utils.lua',
    'server/loader.lua',
    
    'locales/locale.lua',
    'locales/en.lua',
}

client_scripts {
    'config.lua',
    'client/utils.lua',
    'client/loader.lua',
    
    'locales/locale.lua',
    'locales/en.lua',
}

escrow_ignore {
    'config.lua',
    'server/utils.lua',
    'client/utils.lua',
    'locales/locale.lua',
    'locales/en.lua',
}