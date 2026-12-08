set -g __prompt_logo_col (set_color brred)
set -g __prompt_host_col (set_color brblue)
set -g __prompt_dir_col (set_color brmagenta)
set -g __prompt_git_col (set_color brcyan)
set -g __prompt_exit_col (set_color brred)
set -g __prompt_icon_col (set_color brwhite)
set -g __prompt_no_col (set_color normal)

set -g __prompt_host (string split --max 1 --fields 1 . -- $hostname)

function __prompt_git
    set -l dir $PWD
    set -l git_dir
    while true
        if test -d $dir/.git
            set git_dir $dir/.git
            break
        else if test -f $dir/.git
            read -l line <$dir/.git
            set git_dir (string replace -- 'gitdir: ' '' $line)
            string match -q -- '/*' $git_dir; or set git_dir $dir/$git_dir
            break
        end
        test "$dir" = /; and return
        set dir (path dirname -- $dir)
    end

    read -l head <$git_dir/HEAD 2>/dev/null; or return

    if string match -q -- 'ref: refs/heads/*' $head
        echo -n " "(string sub --start 17 -- $head)" "
        return
    end

    if test "$head" != "$__prompt_detached_head"
        set -g __prompt_detached_head $head
        set -g __prompt_detached_tag (command git --git-dir=$git_dir describe --tags --exact-match $head 2>/dev/null)
    end

    if test -n "$__prompt_detached_tag"
        echo -n " $__prompt_detached_tag "
    else
        echo -n " "(string sub --length 7 -- $head)" "
    end
end

function fish_prompt
    set -l last_status $status

    set -l exit_status
    test $last_status -ne 0; and set exit_status " $last_status "

    echo -n -s \
        $__prompt_logo_col ' ' \
        $__prompt_host_col $USER @ $__prompt_host ' ' \
        $__prompt_dir_col $__prompt_pwd ' ' \
        $__prompt_git_col (__prompt_git) \
        $__prompt_exit_col $exit_status \
        $__prompt_icon_col ' ' \
        $__prompt_no_col
end
