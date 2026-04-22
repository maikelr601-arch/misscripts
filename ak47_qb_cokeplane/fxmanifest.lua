fx_version 'adamant'
game 'gta5'
name "ak47_cokeplane"
description "MenanAk47 - Optimized Coke Plane"
author "MenanAk47 (MenanAk47#3129)"
version "1.0"
lua54 "yes"

server_scripts {
	'locales/en.lua',
    'config.lua',
    'server/loader.lua'
}

client_scripts {
	'locales/en.lua',
	'config.lua',
    'client/loader.lua',
    'client/editable.lua',
}

escrow_ignore {
    'config.lua',
    'client/editable.lua',
    'locales/en.lua',
}
dependency '/assetpacks'