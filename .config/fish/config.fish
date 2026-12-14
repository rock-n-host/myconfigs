# ================================= #
# ========= initialization ======== #
# ================================= #

clear

# Starship prompt
starship init fish | source

# Optional startup quote
type -q fortune; and fortune

# ================================= #
# =========== variables =========== #
# ================================= #

set -gx EDITOR nvim
set -gx BROWSER brave
set -gx SERVICES ~/services
set -gx FISH_CONFIG ~/.config/fish/config.fish

alias code=$EDITOR

# ================================= #
# ======= filesystem utils ======== #
# ================================= #

alias cls="clear"
alias ll="ls -la"
alias cdd="cd .."
alias cddd="cd ../.."
alias lsnotes="ls -la ~/notes"

function updatebash
    set -l timestamp (date +%Y%m%d_%H%M%S)
    mv ~/.bashrc "$HOME/.bashrc_backup_$timestamp"
    curl -O https://raw.githubusercontent.com/rock-n-host/myconfigs/mainstream/.bashrc
end

function mkcd
    if test (count $argv) -ne 1
        echo "Usage: mkcd <directory>"
        return 1
    end

    mkdir -p "$argv[1]"
    and cd "$argv[1]"
end

function extract
    if not test -f "$argv[1]"
        echo "'$argv[1]' is not a valid file"
        return 1
    end

    switch "$argv[1]"
        case "*.tar.bz2"
            tar xjf "$argv[1]"
        case "*.tar.gz"
            tar xzf "$argv[1]"
        case "*.bz2"
            bunzip2 "$argv[1]"
        case "*.rar"
            unrar x "$argv[1]"
        case "*.gz"
            gunzip "$argv[1]"
        case "*.tar"
            tar xf "$argv[1]"
        case "*.tbz2"
            tar xjf "$argv[1]"
        case "*.tgz"
            tar xzf "$argv[1]"
        case "*.zip"
            unzip "$argv[1]"
        case "*.7z"
            7z x "$argv[1]"
        case "*"
            echo "Don't know how to extract '$argv[1]'"
            return 1
    end
end

function compress
    if test (count $argv) -ne 2
        echo "Usage: compress <target> <format: zip|tar|gz|bz2|xz>"
        return 1
    end

    set -l target (string trim -r -c '/' -- "$argv[1]")
    set -l format "$argv[2]"

    switch "$format"
        case zip
            zip -r "$target.zip" "$argv[1]"
        case tar
            tar cf "$target.tar" "$argv[1]"
        case gz
            tar czf "$target.tar.gz" "$argv[1]"
        case bz2
            tar cjf "$target.tar.bz2" "$argv[1]"
        case xz
            tar cJf "$target.tar.xz" "$argv[1]"
        case "*"
            echo "Unknown format: $format"
            return 1
    end
end

function peek
    switch "$argv[1]"
        case "*.zip"
            unzip -l "$argv[1]"
        case "*.tar*"
            tar -tf "$argv[1]"
        case "*.rar"
            unrar l "$argv[1]"
        case "*.7z"
            7z l "$argv[1]"
        case "*"
            echo "Don't know how to peek into '$argv[1]'"
            return 1
    end
end

function mktempd
    set -l dir (mktemp -d)
    and cd "$dir"
    and echo "Entered temp dir: $dir"
end

function note
    if test (count $argv) -ne 1
        echo "Usage: note <name>"
        return 1
    end

    mkdir -p ~/notes
    and cd ~/notes
    and $EDITOR ~/notes/"$argv[1].md"
end

function hgrep
    if test (count $argv) -eq 0
        echo "Usage: hgrep <text>"
        return 1
    end

    history | grep -i "$argv"
end

function mkvenv
    if test (count $argv) -ne 1
        echo "Usage: mkvenv <directory>"
        return 1
    end

    python3 -m venv "$argv[1]"
    and source "$argv[1]/bin/activate.fish"
end

function cdfind
    if test (count $argv) -ne 1
        echo "Usage: cdfind <directory-name>"
        return 1
    end

    set -l dir (find . -type d -name "$argv[1]" 2>/dev/null | head -n 1)

    if test -n "$dir"
        cd "$dir"
    else
        echo "No directory named '$argv[1]' found."
        return 1
    end
end

function finfo
    if test (count $argv) -ne 1
        echo "Usage: finfo <path>"
        return 1
    end

    file "$argv[1]"
    du -h "$argv[1]"
end

function largestfiles
    set -l count 10
    test (count $argv) -gt 0; and set count "$argv[1]"
    du -ah . | sort -rh | head -n "$count"
end

function append
    if test (count $argv) -ne 1
        echo "Usage: append <filename>"
        return 1
    end

    set -l filename "$argv[1]"
    read -P "Append text to $filename: " input_text
    and echo "$input_text" >> "$filename"
    and echo "✓ Text successfully appended!"
end

function prepend
    if test (count $argv) -ne 1
        echo "Usage: prepend <filename>"
        return 1
    end

    set -l filename "$argv[1]"
    read -P "Prepend text to $filename: " input_text
    or return 1

    set -l temp_file (mktemp)
    printf "%s\n" "$input_text" > "$temp_file"
    cat "$filename" >> "$temp_file"
    mv "$temp_file" "$filename"

    echo "✓ Text successfully prepended!"
end

# ================================= #
# ======= system management ======= #
# ================================= #

function fkill
    if test (count $argv) -ne 1
        echo "Usage: fkill <process-name>"
        return 1
    end

    set -l pids (ps -ef | grep "$argv[1]" | grep -v grep | awk '{print $2}')

    if test (count $pids) -eq 0
        echo "No process found for: $argv[1]"
        return 1
    end

    echo "Killing: $pids"
    kill -9 $pids
end

function psgrep
    if test (count $argv) -ne 1
        echo "Usage: psgrep <process-name>"
        return 1
    end

    ps aux | grep -i --color=auto "$argv[1]" | grep -v grep
end

function dcrun
    if test (count $argv) -eq 0
        echo "Usage: dcrun <image>"
        return 1
    end

    docker run -it --rm "$argv[1]" /bin/bash
end

function dcup
    if test (count $argv) -ne 1
        echo "Usage: dcup <service>"
        return 1
    end

    cd "$SERVICES/$argv[1]"
    and docker compose up -d
end

function dcdown
    if test (count $argv) -ne 1
        echo "Usage: dcdown <service>"
        return 1
    end

    cd "$SERVICES/$argv[1]"
    and docker compose down
end

function mkbackup
    if test (count $argv) -ne 1
        echo "Usage: mkbackup <file>"
        return 1
    end

    cp "$argv[1]" "$argv[1]"_(date +%Y%m%d_%H%M%S)
end

# ================================= #
# ======= networking tools ======== #
# ================================= #

alias pubip="curl -s https://api.ipify.com"

function gitcommit
    git add --all
    read -P "Enter commit message: " message

    if test -z "$message"
        echo "Commit aborted: empty commit message."
        return 1
    end

    git commit -m "$message"
end

function browse
    if test (count $argv) -eq 0
        echo "Usage: browse <url>"
        return 1
    end

    $BROWSER $argv
end

function weather
    set -l location "New York"
    test (count $argv) -gt 0; and set location "$argv"

    curl -s "wttr.in/$location?format=3"
end

function findport
    if test (count $argv) -ne 1
        echo "Usage: findport <port>"
        return 1
    end

    sudo lsof -i ":$argv[1]" | grep LISTEN
end

function downwebsite
    if test (count $argv) -ne 1
        echo "Usage: downwebsite <URL>"
        return 1
    end

    wget --mirror --convert-links --page-requisites --no-parent "$argv[1]"
end
