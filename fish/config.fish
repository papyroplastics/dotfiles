# ~/.config/fish/config.fish

# -------------
#  Environment
# -------------

# brew shellenv
set -gx HOMEBREW_NO_AUTO_UPDATE 1

set -gx HOMEBREW_PREFIX /opt/homebrew
set -gx HOMEBREW_CELLAR /opt/homebrew/Cellar
set -gx HOMEBREW_REPOSITORY /opt/homebrew
fish_add_path --global --move --path /opt/homebrew/bin /opt/homebrew/sbin
if test -n "$MANPATH"
    set -gx MANPATH (string replace --regex '^:*(.*?):*$' ':$1' -- "$MANPATH")
end
if not contains -- /opt/homebrew/share/info $INFOPATH
    set -gx INFOPATH /opt/homebrew/share/info $INFOPATH
end


fish_add_path --global --move --path /opt/homebrew/opt/mysql-client@8.4/bin
fish_add_path --global --move --path ~/.local/bin

# asdf
set -q ASDF_DATA_DIR; or set -gx ASDF_DATA_DIR ~/.asdf
fish_add_path --global --move --path $ASDF_DATA_DIR/shims
test -f $ASDF_DATA_DIR/plugins/java/set-java-home.fish
and source $ASDF_DATA_DIR/plugins/java/set-java-home.fish

status is-interactive; or return

set -gx VISUAL vim
set -gx EDITOR vim
set -gx SUDO_EDITOR vim

set -gx LESS '--ignore-case --incsearch --mouse --use-color --RAW-CONTROL-CHARS'

set -gx DOCKER_HOST unix://$HOME/.colima/default/docker.sock

set -gx DIRENV_LOG_FORMAT
direnv hook fish | source

set -gx PIP_REQUIRE_VENV 1
set -gx VIRTUAL_ENV_DISABLE_PROMPT 1

# -------------
#  Completions
# -------------

if not contains -- /opt/homebrew/completions/fish $fish_complete_path
    set -g fish_complete_path $fish_complete_path[1] /opt/homebrew/completions/fish $fish_complete_path[2..]
end

# ---------
#  Options
# ---------

set -g fish_greeting
fish_config theme choose catppuccin-mocha

# ---------
#  Aliases
# ---------

abbr --add mna man
abbr --add suod sudo
abbr --add cd.. cd ..
abbr --add sl ls
abbr --add cim vim
abbr --add ncim nvim
abbr --add nivm nvim

function ls --wraps ls; command ls --color=auto -F $argv; end
function l --wraps ls; ls $argv; end
function ll --wraps ls; ls -lh $argv; end
function la --wraps ls; ls -A $argv; end
function lal --wraps ls; ls -lhA $argv; end
function lla --wraps ls; ls -lhA $argv; end

function v --wraps vi; vi $argv; end

function clear; printf '\e[H\e[22J'; end

# ---------------------
#  Prompt shared state
# ---------------------

function __prompt_update_pwd --on-variable PWD
    set -l p $PWD
    if test "$p" != /
        if test "$p" = "$HOME"; or string match -q -- "$HOME/*" $p
            set p "~"(string sub --start (math (string length -- $HOME) + 1) -- $p)
        end
        set p (string replace --regex -- '^/' '' $p)
        set p (string replace --regex -- '/.*/' "/..../" $p)
    end
    set -g __prompt_pwd $p
end
__prompt_update_pwd
