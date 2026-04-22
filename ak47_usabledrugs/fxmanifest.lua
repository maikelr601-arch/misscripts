fx_version 'adamant'
game 'gta5'
name "ak47_usabledrugs"
author "MenanAk47 (MenanAk47#3129)"
description "MenanAk47 - Optimized Usable Drugs"
version "1.0"
lua54 'yes'


server_scripts {
	'locales/en.lua',
	'config.lua',
	'server/loader.lua',
}

client_scripts {
	'locales/en.lua',
	'config.lua',
	'client/editable.lua',
	'client/loader.lua',
}

escrow_ignore {
	'locales/en.lua',
	'config.lua',
	'client/editable.lua',
}
dependency '/assetpacks'