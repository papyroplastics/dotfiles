function fish_user_key_bindings
    bind ctrl-q exit
    bind alt-h backward-kill-word
    bind ctrl-l 'echo; printf "\e[H\e[22J"; commandline -f repaint'
end
