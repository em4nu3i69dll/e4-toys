fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'e4-toys'
author 'Emanuel Nazareno Duarte (EM4NU3L69dll)'
description 'E4 Toys | Shoulder collectibles'
version '1.1.1'

dependency '/onesync'

shared_scripts {
    'config.lua',
    'catalogo.lua',
}
server_script 'servidor.lua'
client_scripts { 'cliente.lua', 'menu.lua' }
ui_page 'ui/index.html'

files {
    'ui/index.html',
    'ui/estilo.css',
    'ui/panel.js',
    'ui/img/*.png',
    'ui/fonts/*.ttf',
    'ui/fonts/*.woff2',
    'stream/e4toy_vaelish_figure.ytyp',
    'stream/e4toy_em4nu3l69dll_figure.ytyp',
    'stream/e4toy_jace_figure.ytyp',
    'stream/e4toy_jacecuy_figure.ytyp',
}

data_file 'DLC_ITYP_REQUEST' 'stream/e4toy_vaelish_figure.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/e4toy_em4nu3l69dll_figure.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/e4toy_jace_figure.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/e4toy_jacecuy_figure.ytyp'

escrow_ignore {
    '*.lua',
    'stream/*.ytyp',
}
