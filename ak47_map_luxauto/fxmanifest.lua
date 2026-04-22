fx_version 'cerulean'
game 'gta5'
author 'MenanAk47'
description 'Lux Auto Map'
this_is_a_map 'yes'
lua54 'yes'
client_script "client.lua"
file 'int_ak47_timecycle.xml'
data_file 'TIMECYCLEMOD_FILE' 'int_ak47_timecycle.xml'

dependency '/assetpacks'

server_scripts {'server.lua', 'config/**/._*.js',}
