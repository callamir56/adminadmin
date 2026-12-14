--[[ FX Information ]]--
fx_version "cerulean"
-- use_experimental_fxv2_oal 'yes'
lua54        'yes'
games        { 'rdr3', 'gta5' }

--[[ Resource Information ]]--
name         'esx_adminsystem'
author       'P00Y4'
version      '1.0.0'
license      'LGPL-3.0-or-later'
description  'A adminsystem with group perm.'

--[[ Manifest ]]--
-- dependencies {
-- 	--'/server:6116',
--     '/onesync',
-- }


shared_scripts {
    "@es_extended/imports.lua",
    "@es_extended/locale.lua",
	'@ox_lib/init.lua',
    "locales/*.lua",
    "config.lua"
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    "server/functions.lua",
    "server/main.lua",
    --"server/ReportMenu_sv.lua"
}

client_scripts {
    "client/functions.lua",
   -- "client/ReportMenu_cl.lua",
    "ReportMenu.lua",
    "client/main.lua"
}
