if status is-interactive
    set -g fish_greeting
end

if not set -q LS_COLORS
    set -gx LS_COLORS (dircolors -b | sed "s/[^']*'//; s/'.*//; s/.\$//")
end

set -x MANPAGER bat -p -l man --strip-ansi always

function fish_command_not_found
    __fish_default_command_not_found_handler $argv
end

#---------#
#   FZF   #
#---------#

set -x FZF_DEFAULT_OPTS '
    --cycle
    --style=full:sharp
    --border=none
    --layout=reverse
    --pointer=">"
    --marker="┃"
    --gutter=" "
    --color=fg:-1,fg+:#FBF1C7,bg:-1,bg+:#282828
    --color=hl:#98971A,hl+:#B8BB26
    --color=prompt:#b26386,pointer:#6a9d6b,marker:#8fbf7c
    --color=info:#928374,spinner:#689D6A,header:#458588,label:#aeaeae
    --color=border:#7d6f65
    --bind "change:first"
' # --border=double

#--------------#
#   fzf.fish   #
#--------------#

fzf_configure_bindings --directory=ctrl-f

set fzf_fd_opts --hidden --exclude .git --no-ignore
set fzf_preview_dir_cmd eza --icons -a --group-directories-first -1 --no-user --color=always
set fzf_preview_file_cmd bat -p --color=always

#---------------#
#   fifc.fish   #
#---------------#

set fifc_bat_opts -p
set fifc_fd_opts --hidden --exclude .git --no-ignore --max-depth 1
set fifc_eza_opts --icons -a --group-directories-first -1 --no-user --color=always

function _autopair_tab
    _fifc
end

#----------#
#   tide   #
#----------#

set tide_time_color black
set tide_time_bg_color brblack

set tide_time_format '%H:%M'
set tide_left_prompt_items pwd git newline

#-----------#
#   alias   #
#-----------#

alias cd "echo 'deprecated: use z'"
alias l "eza --icons -a --group-directories-first -1 --no-user --long"
alias tree "eza --icons --tree --group-directories-first"
alias rg "rg --hidden"

# --- one letter --- #
alias m "ms"
alias f "spf"
alias h "help"
alias c "clear"

# --- mitos workspaces --- #
alias dot "m ~/dotfiles/"
alias notes "m ~/Documents/notes/"

#----------#
#   abbr   #
#----------#

# --- program rename --- #
abbr -a -- mk "mkdir -p"
abbr -a -- copy "wl-copy"
abbr -a -- dsize "du -hs"
abbr -a -- icat "kitten icat"
abbr -a -- py "python"
abbr -a -- ipy "ipython"
abbr -a -- gfixf "gramma -l fr listen"
abbr -a -- gfixe "gramma -l en listen"

# --- program overide --- #
abbr -a -- code "codium"

# --- dnf --- #
abbr -a -- in 'sudo dnf in'
abbr -a -- update 'sudo dnf upgrade --refresh && flatpak update && cargo install-update -ag'
abbr -a -- clean 'sudo dnf clean all && sudo dnf autoremove'

# --- git --- #
abbr -a -- g lazygit
abbr -a -- gf 'onefetch --number-of-file-churns 0 --no-color-palette'

abbr -a -- gs "git status"
abbr -a -- gss "git status -s"
abbr -a -- gcl "git clone"
abbr -a -- gd "git diff"
abbr -a -- ga "git add"
abbr -a -- gaa "git add --all"
abbr -a -- gc "git commit"
abbr -a -- gcm "git commit -m"
abbr -a -- gpl "git pull"
abbr -a -- gps "git push"
abbr -a -- gpst "git push && git push --tags"
abbr -a -- gtag "git tag -ma"
abbr -a -- gb "git branch"
abbr -a -- gch "git checkout"
abbr -a -- gchb "git checkout -b"
abbr -a -- glog "git log --oneline --decorate --graph"
abbr -a -- glol "git log --graph --pretty='%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ar) %C(bold blue)<%an>%Creset'"
abbr -a -- glola "git log --graph --pretty='%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ar) %C(bold blue)<%an>%Creset' --all"
abbr -a -- glols "git log --graph --pretty='%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ar) %C(bold blue)<%an>%Creset' --stat"

# --- other --- #
abbr -a -- which type

# repeated dots for backward cd
for n in (seq 2 10)
    function (string repeat -n $n .) --inherit-variable n
        builtin cd (string repeat -n (math $n - 1) ../)
    end
end

#---------------#
#   functions   #
#---------------#

function rgd --wraps rg --description 'ripgrep with delta highlighting'
    rg --json $argv | delta
end

function help --description 'Get the help of the given command. First look for man page, then `--help`.'
    if test (count $argv) -eq 0
        echo "usage: help command [args...]" >&2
        return 2
    end

    if man "$argv" 2>/dev/null
        return 0
    end

    if not command -q $argv
        echo "command not found: $argv"
        return 127
    end

    if command -q bat
        $argv --help 2>&1 | bat -p -l help --strip-ansi always
        return $pipestatus[1]
    else
        $argv --help
    end
end

function fish_reload_config
    source ~/.config/fish/config.fish
end

function gds --description 'Git diff stats with then net line changes'
    git diff --stat=$COLUMNS --color=always $argv | awk '/^ *[0-9]+ files? changed/ {
        ins = 0; del = 0
        for (i = 1; i <= NF; i++) {
            if ($i ~ /^insertion/) ins = $(i-1)
            if ($i ~ /^deletion/)  del = $(i-1)
        }
        gsub(/\(\+\)/, "(\033[32m+\033[0m)")
        gsub(/\(-\)/,  "(\033[31m-\033[0m)")
        net = ins - del
        if (net >= 0) s = sprintf("%d net insertion%s(\033[34m+\033[0m)", net, net == 1 ? "" : "s")
        else          s = sprintf("%d net deletion%s(\033[34m-\033[0m)", -net, net == -1 ? "" : "s")
        $0 = $0 ", " s
    } 1' | bat --plain --paging=auto --color=never
end

function memtop
    sudo (command -v memtop)
end

#------------#
#   zoxide   #
#------------#

zoxide init fish | source
