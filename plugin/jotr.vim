" nvim-jotr: Neovim plugin for jotr CLI
" Registers commands and sets up the plugin

if exists('g:loaded_jotr')
  finish
endif
let g:loaded_jotr = 1

" User commands
command! JotrDaily lua require('jotr.commands').daily()
command! JotrDailyPrompt lua require('jotr.commands').daily_prompt()
command! JotrYesterday lua require('jotr.commands').yesterday()
command! JotrCapture lua require('jotr.commands').capture()
command! JotrSearch lua require('jotr.commands').search()
command! JotrDashboard lua require('jotr.commands').dashboard()
command! JotrNoteCreate lua require('jotr.commands').note_create()
command! JotrNoteOpen lua require('jotr.commands').note_open()
command! JotrQuick lua require('jotr.commands').quick()
command! JotrSummary lua require('jotr.commands').summary()
command! JotrStats lua require('jotr.commands').stats()
command! JotrSync lua require('jotr.commands').sync()
command! JotrArchive lua require('jotr.commands').archive()
command! JotrStreak lua require('jotr.commands').streak()

" Aliases
command! Jotr lua require('jotr.commands').dashboard()
command! JD lua require('jotr.commands').daily()
command! JC lua require('jotr.commands').capture()
command! JS lua require('jotr.commands').search()
command! JN lua require('jotr.commands').note_create()
command! JO lua require('jotr.commands').note_open()

