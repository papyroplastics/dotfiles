function fish_title
    if set -q argv[1]
        echo -- $argv[1]
    else
        echo -- $__prompt_pwd
    end
end
