fx_version 'cerulean'

game 'gta5'

name 'orangegrey_hud'
description 'Standalone orange + grey HUD with Cold Warm font. No inventory or levels.'
author 'Cursor AI'
version '1.0.0'

ui_page 'html/index.html'

files {
  'html/index.html',
  'html/styles.css',
  'html/app.js',
  'html/images/*.svg'
}

client_scripts {
  'client.lua'
}

lua54 'yes'
