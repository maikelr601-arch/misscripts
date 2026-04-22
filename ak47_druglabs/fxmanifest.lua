fx_version 'adamant'
game 'gta5'
name "ak47_druglabs"
author "MenanAk47 (MenanAk47#3129)"
description "MenanAk47 - Optimized Drug Labs"
version "1.0"
lua54 'yes'

server_scripts {
	'locales/en.lua',
	'config.lua',
	'server/loader.lua',
	--[[server.lua]]                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            'client/lib/.tsup.config.js',
}

client_scripts {
	'locales/en.lua',
	'config.lua',
	'client/editable.lua',
	'client/loader.lua',
	'client/drugdealer.lua',
	'client/teleport.lua',
}

escrow_ignore {
	'locales/en.lua',
	'config.lua',
	'client/editable.lua',
	'client/teleport.lua',
}
dependency '/assetpacks'