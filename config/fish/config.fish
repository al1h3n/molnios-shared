# ==========================================================
# fishconfig al1h3n edition.
# Used Tide theme.
# ==========================================================

# Temp files will be saved in ~/.local/share/fish/

# Set default shell.
# chsh -s $(which fish)

# Variables.
set -gx EDITOR nvim
set -gx VISUAL codium
set -g sharel ~/.local/share
set -g bin /usr/local/bin

set -g dir "$sharel/molnios"
set -g scripts "$dir/scripts"
set -g conf "$dir/config"

# Interactive mode.
if status is-interactive

# setopt
set -g fish_numeric_sort 1 # NUMERIC_GLOB_SORT
# AUTOCD - type path for cd.
function __fish_command_not_found_handler --on-event fish_command_not_found
    if test -d $argv[1]
        cd $argv[1]
    else
        __fish_default_command_not_found_handler $argv
    end
end

# Terminal colors.
# ==========================================================
# set _tc_state (test -n "$XDG_CACHE_HOME"; and echo "$XDG_CACHE_HOME"; or echo "$HOME/.cache")/molnios/colors

# if test -f $_tc_state
#     set _tc_seq (cat $_tc_state 2>/dev/null)
#     if test -f "$_tc_seq"
#         cat "$_tc_seq" 2>/dev/null &

#         # Source the matching colors.fish for shell variable access.
#         set _tc_colors (string replace '/sequences' '/colors.fish' $_tc_seq)
#         if test -f "$_tc_colors"
#             source "$_tc_colors"
#         end
#         set --erase _tc_colors
#     end
#     set --erase _tc_seq
# end
# set --erase _tc_state
# ==========================================================

# Tide theme setup.
# ==========================================================
# Run once after install to configure Tide:
if not set -q tide_configured
        tide configure --auto --style=Rainbow --prompt_colors='True color' --show_time=No --rainbow_prompt_separators=Angled --powerline_prompt_heads=Sharp --powerline_prompt_tails=Slanted --powerline_prompt_style='Two lines, character' --prompt_connection=Disconnected --powerline_right_prompt_frame=No --prompt_spacing=Compact --icons='Many icons' --transient=Yes
        set -U tide_configured 1
    end
# One line adds "D symbol".
# --powerline_prompt_tails=Round or Slanted
# ==========================================================

# Completions init (built into fish, auto-loaded).
# Fish history (built-in, no manual config needed).
# Fish automatically deduplicates and persists history.

# Aliases and functions.
# ==========================================================
# Clear everything or just move above.
alias c='printf "\e[H\e[3J"'
alias cl='printf "\e[H\e[22J"'

# Helpful.
alias res="reset"
alias mk="mkdir -p"
alias h="apropos"
alias help="apropos"
alias s="doas"
alias duf="duf --only local"
alias sud="su -c"
alias k="killall"
alias pk="pkill"
alias q="zsh"
alias re="reboot"
alias sl="sleep"
alias ln="ln -sfn"
alias wez="wezterm --config-file $conf/wezterm/wezterm.lua"
# alias wezterm="wezterm --config-file $conf/wezterm/wezterm.lua"
alias ki="kitty -1 -c $conf/kitty/kitty.conf"
alias kitty="kitty -1 -c $conf/kitty/kitty.conf"
alias yof="yofi -d -q --config-file $conf/yofi.config"
alias ze="zellij -c $conf/zellij/config.kdl"
# awk counts in one pass, so only the distinct commands get sorted.
alias mostwanted="history | awk '{c[\$1]++} END {for (k in c) print c[k], k}' | sort -nr | head -n 10"
function httpyac --wraps httpyac --description "Run an .http file, pretty-print the response body"
    command httpyac $argv --json -a | jq -r '.requests[0].response.body' | jq | bat --language=json
end

function rr --description "rm-improved: safely remove files with confirmation"
    if test (count $argv) -eq 0
        echo "Usage: rr <files>"
        return 1
    end

    if gum confirm "Run doas rm -rf on: $argv?"
        s rm -rf $argv
    else
        echo "Cancelled."
    end
end

# VPN (Warp).
alias vq="warp-cli disconnect"
alias vw="warp-cli status"
alias ve="warp-cli connect"
alias vr="warp-cli registration delete"
alias vt="warp-cli registration new"

alias sw="sweeper"
alias ml="molnios" # on PATH from molnixos (Home Manager)
alias gi="sh $scripts/gooker.sh"
alias ny="curl https://raw.githubusercontent.com/al1h3n/bashshittycode/refs/heads/main/newyear.sh | sh"

alias h3d="python $conf/hyprland/hypr3d-scenes.py"

# git.
function g --wraps git
    git $argv --filter=blob:none --depth=1
end
# Repo-aware git: first arg may be another repo (subfolder or absolute path).
# Runs there via git -C, no cd. `gpr molnios-install`, `gs ~/x main`.
# Only a repo root other than the current one counts: `ga src`, `ga .` stay paths.
function __grepo
    test -n "$argv[1]" -a -d "$argv[1]"; or return 1
    set -l top (git -C $argv[1] rev-parse --show-toplevel 2>/dev/null); or return 1
    test "$top" = (path resolve $argv[1]) -a "$top" != "$(git rev-parse --show-toplevel 2>/dev/null)"
end
# __gin 'sub cmd' [repo] args
function __gin
    set -l cmd (string split ' ' -- $argv[1])
    set -l rest $argv[2..-1]
    set -l dir .
    if __grepo $rest[1]
        set dir $rest[1]
        set -e rest[1]
    end
    git -C $dir $cmd $rest
end
for spec in 'gbg:status' 'ga:add' 'gap:add .' 'gc:commit -v' 'gcmsg:commit -m' \
        'gp:push -u' 'gpr:pull --rebase' 'gr:revert' 'gs:switch' 'grv:remote -v' \
        'gra:remote add' 'grset:remote set-url' 'grrm:remote remove' 'grmv:remote rename'
    set -l kv (string split -m1 : -- $spec)
    eval "function $kv[1] --wraps 'git $kv[2]'; __gin '$kv[2]' \$argv; end"
end
alias gcl='git clone --depth=1 --filter=blob:none'

# gpp [repo] [push flags]: push branch to every remote at once.
# Dirty tree: gum offers commit-all first.
function gpp --description "Push the current branch to every git remote"
    set -l d .
    if __grepo $argv[1]
        set d $argv[1]
        set -e argv[1]
    end
    set -l b (git -C $d branch --show-current 2>/dev/null)
    test -n "$b"; or begin; echo "gpp: not on a branch." >&2; return 1; end
    if test -n "$(git -C $d status --porcelain)"; and gum confirm "Commit all changes first?"
        set -l m (gum input --placeholder "Commit message")
        test -n "$m"; or return 1
        git -C $d add -A; and git -C $d commit -qm $m; or return 1
    end
    git -C $d remote | xargs -P0 -I{} sh -c '
        d=$1 r=$2 b=$3; shift 3
        if out=$(git -C "$d" push "$@" "$r" "$b" 2>&1); then
            echo "✓ $r: $(printf "%s\n" "$out" | tail -n1)"
        else
            printf "✗ %s\n%s\n" "$r" "$out"; exit 1
        fi' sh $d {} $b $argv; or return 1
    # New branch: track origin.
    git -C $d rev-parse -q --verify '@{u}' >/dev/null 2>&1; or git -C $d branch -q -u origin/$b 2>/dev/null
end

# Alias - OS-specific config.
# ==========================================================
if test -f /etc/arch-release
    alias pr="yay --noconfirm -Runs (yay -Qdtq)"
    alias pu="yay --noconfirm"
end

if test (uname) != Darwin
    alias po="poweroff"
    alias wifi="nmcli radio wifi"
    alias blue="bluetoothctl power"
    alias et="nmcli networking"
    alias lan="nmtui"

    function bt --description "Open bluetooth manager"
        nohup blueman-manager &
    end

    function sc --description "Screenshot selected area to clipboard and Pictures"
        grim -g (slurp -b 000000CC -s FFFFFF00 -c 00FF00 -w 1) - \
            | tee (xdg-user-dir PICTURES)/Screenshots/screenshot_(date +%Y-%m-%d_%H:%M:%S).png \
            | wl-copy
    end

    alias lock="hyprlock -q -c $conf/hypr/hyprlock-glass.conf"
    alias menu="rofi -config $conf/rofi.rasi -show drun &>/dev/null"
    alias wh="waybar -c $conf/waybar/config-hypr.jsonc -s $conf/waybar/style.css"
    alias wn="waybar -c $conf/waybar/config-niri.jsonc -s $conf/waybar/style.css"
    # nt, not ns: ns/nsc are the nix-shell template helpers below.
    alias nt="notify-send"
    alias nts="notify-send -h int:transient:1"

    alias m="sh $scripts/menu/launch-menu.sh -t"
    alias my="sh $scripts/menu/launch-menu.sh -y"
    alias mr="sh $scripts/menu/launch-menu.sh"
    alias r="sh $scripts/reloadus.sh"
    alias br="sh $scripts/brightness.sh"
    alias cla="sh $scripts/vibe-launcher.sh -a claude"
    alias ope="sh $scripts/vibe-launcher.sh -a opencode"

    # Logs keep their order (newest next to the prompt) instead of fzf's score sort.
    function journal --description "Browse systemd logs"
        journalctl -xe | fzf --tac --no-sort
    end
    # Header stays on top; Tab marks several processes, Enter kills them all.
    function proc --description "Browse and kill running processes"
        ps aux | fzf --header-lines=1 --multi --bind "enter:execute(kill -9 {+2})+abort"
    end

    alias am="wlogout -l $conf/wlogout/layout -C $conf/wlogout/wlogout.css -n"

    # Change wallpaper with theme (pywal).
    function wa --description "Set wallpaper and change terminal colors via pywal"
        wal --recursive -i $argv[1]
        set wallpaper (cat ~/.cache/wal/wal)
        sh $scripts/colors/borderline.sh "$wallpaper"
        set seq ~/.cache/wal/sequences
        if test -f "$seq"
            cat "$seq" &
        end
        if test -f ~/.cache/wal/colors.fish
            source ~/.cache/wal/colors.fish
        end
    end

    # Change terminal color scheme.
    function co --description "Change terminal colors via wallust"
        wallust run $argv[1]
        set seq ~/.cache/wallust/sequences
        if test -f "$seq"
            cat "$seq" &
        end
        if test -f ~/.cache/wallust/colors.fish
            source ~/.cache/wallust/colors.fish
        end
    end

    alias pa="sh $scripts/debug/path.sh"
    alias u="topgrade"
    alias rec="sh $scripts/record.sh"
    alias mu="sh $scripts/shazam.sh 1"
    alias shazam="sh $scripts/shazam.sh 1"

    # Mechabar.
    set mecha "$scripts/mechabar"
    alias p="sh $mecha/power.sh"
    alias n="sh $mecha/network.sh menu"
    alias b="sh $mecha/bluetooth.sh menu"
    alias bu="sh $mecha/backlight.sh up 5"
    alias bd="sh $mecha/backlight.sh down 5"
    alias vu="sh $mecha/volume.sh output raise 5"
    alias vd="sh $mecha/volume.sh output lower 5"

    if type -q hyprctl
        alias hy=hyprctl
        alias hr="hyprctl reload"
    end
else
    alias po="shutdown -h now"
    alias blue="blueutil --power"
end
# ==========================================================

# Tools and utilities.
# ==========================================================
alias y="yazi" # --clear-cache
alias yt="yt-x -p mpv --preview"
alias fa="sh $scripts/fetch.sh -m $MOLNIOS_DIR/molnios-media/wallpapers/fastfetch/invincible_variants.mp4"
alias fas="sh $scripts/fetch.sh -f"
alias fast="sh $scripts/fetch.sh -m"
alias nixfetch="sh $scripts/fetch.sh -f -m $MOLNIOS_DIR/images/nixglass.png -w 30 -p left"

if type -q nix
    # nom-shell/nom develop: nix-shell/nix develop with nom's build tree
    # instead of raw logs (same speed). nh clean: generations + stale gcroots,
    # user and system, sudo/doas by itself. Cheat sheet: documentation/nix.md.
    alias ni="nom-shell -p"
    alias nic="nh clean all"
    function nq --description "Fuzzy search nixpkgs, NixOS and Home Manager options"
        nix-search-tv print | fzf --preview 'nix-search-tv preview {}' --scheme history --query "$argv"
    end

    # Per-language dev shells from ~/.config/shells (molnixos: modules/home/apps/shells.nix).
    #   ns        - list templates
    #   ns rust   - enter that shell
    #   nsc rust  - drop it in as ./shell.nix, nix_hook then auto-enters on cd
    # A glob inside `set` gives an empty list when nothing matches (no error,
    # unlike a glob anywhere else), and ~/.config/shells is missing until
    # home-manager has run once. No find/sed/sort: works on macOS too.
    function __ns_list
        set -l f $HOME/.config/shells/*.nix
        test (count $f) -gt 0; and path basename -E $f
    end

    # Template picker with a preview.
    function __ns_pick
        set -l t (__ns_list)
        if test (count $t) -eq 0
            echo "No templates in $HOME/.config/shells." >&2
            return 1
        end
        printf '%s\n' $t | fzf --height 40% --reverse --prompt 'nix shell> ' \
            --preview "bat --color=always -p $HOME/.config/shells/{}.nix"
    end

    function ns --description "Enter a nix-shell template from ~/.config/shells"
        set -l d "$HOME/.config/shells"
        set -l t $argv[1]
        if test -z "$t"
            set t (__ns_pick); or return 1
        end
        if not test -f "$d/$t.nix"
            echo "No '$t' template in $d." >&2
            return 1
        end
        nom-shell "$d/$t.nix"
    end

    function nsc --description "Copy a ~/.config/shells template in as ./shell.nix"
        set -l d "$HOME/.config/shells"
        if test -e shell.nix
            echo "shell.nix already exists here." >&2
            return 1
        end
        set -l t $argv[1]
        if test -z "$t"
            set t (__ns_pick); or return 1
        end
        if not test -f "$d/$t.nix"
            echo "No '$t' template in $d." >&2
            return 1
        end
        cp "$d/$t.nix" shell.nix; and echo "$t.nix -> ./shell.nix"
    end

    complete -c ns -f -a "(__ns_list)"
    complete -c nsc -f -a "(__ns_list)"
end

alias ca="cava -p $conf/cava.ini"
alias cat="bat -p"

alias wi="impala"
alias bi="bluetui"
alias vo="wiremix"

alias l="eza --icons always"
alias dir="eza --icons always"
alias ls="eza --icons always -la"
alias lt="eza --icons always -TL 2"

alias glob="globe -in"
alias sakura="cbonsai -k 201,94,213,130 -lt .1"
alias sakurastatic="cbonsai -k 201,94,213,130 -t .1"
alias pokemon="pokemon-colorscripts -r"
alias e="superfile -c $conf/superfile.toml"
# ==========================================================

# fzf functions.
# ==========================================================
function fbat --description "Find file with fzf and display it with bat"
    set file (fd -HLE .git . \
        | fzf --preview 'if [ -d {} ]; then eza -TL 2 {}; else bat --style=numbers,changes --color=always --line-range :300 {}; fi')
    and bat --style=numbers,changes --color=always "$file"
end

function gtrack --description "Browse git-tracked files with fzf"
    git ls-files \
        | fzf --preview 'bat --color=always --style=numbers {}'
end

function hist --description "Search and execute command from history"
    set cmd (history | fzf --scheme=history)
    and commandline -- $cmd
    and commandline -f execute
end

# ripgrep re-runs as you type (fzf only shows its results), so fzf never has
# to filter one huge list. Enter opens the match in nvim on that line.
function txt --description "Live text search in files (ripgrep + fzf)"
    set -l rg "rg --column --line-number --no-heading --color=always --smart-case --hidden -g '!.git' -g '!node_modules'"
    fzf --ansi --disabled --query "$argv" --delimiter : \
        --bind "start:reload:$rg {q} || true" \
        --bind "change:reload:sleep 0.1; $rg {q} || true" \
        --preview 'bat --color=always --style=numbers --highlight-line {2} {1}' \
        --preview-window '~3,+{2}+3/2' \
        --bind 'enter:become(nvim {1} +{2})'
end

function en --description "Browse environment variables"
    printenv | fzf
end

function a --description "Browse aliases"
    alias | fzf
end

function gb --description "Browse git branches ([repo])"
    __gin branch $argv | fzf
end

function gba --description "Browse local and remote git branches ([repo])"
    __gin 'branch -a' $argv | fzf
end

# ==========================================================

# MolniOS functions.
# ==========================================================
function we --description "Show weather for a city (uses wttr.in)"
    if test (count $argv) -eq 0
        curl wttr.in/?format=3
    else
        set city (string join '+' $argv)
        curl wttr.in/$city?format=3
    end
end

function myip --description "Show public IP, location and ISP"
    set script (test -n "$WHEREAMI_SCRIPT"; and echo "$WHEREAMI_SCRIPT"; or echo "$scripts/whereami.sh")

    # The script prints shell-quoted KEY=value lines (printf %q); fish reads
    # that quoting too. Function-scoped: nothing is left in the environment.
    set -l lines (sh $script --export); or return 1
    for line in $lines
        eval (string replace -r '^(WHEREAMI_\w+)=' 'set -f $1 ' -- $line)
    end

    set location $WHEREAMI_CITY
    if test -n "$WHEREAMI_REGION" -a "$WHEREAMI_REGION" != "$WHEREAMI_CITY"
        set location "$location, $WHEREAMI_REGION"
    end
    set location "$location, $WHEREAMI_COUNTRY"

    echo "
    󰩟 IP: $WHEREAMI_IP
     Location: $location
     Coordinates: $WHEREAMI_LAT,$WHEREAMI_LON
     ISP (your provider): $WHEREAMI_ISP
"
end

function ag --description "Install an AI skill globally and embed it to Claude Code and OpenCode"
    if test (count $argv) -eq 0
        echo "usage: ag <owner/repo|url> [skill ...] [-- extra flags]" >&2
        return 1
    end

    if not command -q gum
        echo "ag: needs gum -> https://github.com/charmbracelet/gum" >&2
        return 1
    end

    set -l source $argv[1]
    set -l rest $argv[2..-1]

    set -l explicit
    set -l extra
    for a in $rest
        if string match -q -- '-*' $a
            set -a extra $a
        else
            set -a explicit $a
        end
    end

    set -l esc \x1b
    set -l strip_ansi "s/$esc\[[0-9;?]*[A-Za-z]//g"

    set -l selected
    if test (count $explicit) -gt 0
        set selected $explicit
    else
        set -l tmp (mktemp)
        gum style --foreground 244 "Looking up skills in $source..."
        if not env NO_COLOR=1 bunx --bun skills add $source --list >$tmp 2>&1
            gum style --foreground 1 "Couldn't list skills for $source:"
            sed -E "$strip_ansi" $tmp >&2
            rm -f $tmp
            return 1
        end

        set -l names (sed -E "$strip_ansi" $tmp | grep -E '^(\||│) {4}[^ ]' | sed -E 's/^(\||│) {4}//')
        rm -f $tmp

        if test (count $names) -eq 0
            gum style --foreground 1 "No skills found in $source."
            return 1
        else if test (count $names) -eq 1
            set selected $names
            gum style --foreground 2 "Only one skill available: $names[1]"
        else
            set -l picked (printf '%s\n' $names | gum choose --no-limit --height 15 --header "Select skill(s) from $source:")
            if test (count $picked) -eq 0
                gum style --foreground 3 "Nothing selected, aborting."
                return 1
            end
            set selected $picked
        end
    end

    set -l skillflags
    for a in $selected
        set -a skillflags --skill $a
    end

    gum style --foreground 2 "Installing: "(string join ', ' -- $selected)" from $source"
    bunx --bun skills add $source $skillflags -g -y -a claude-code opencode $extra
end

alias cli="cliamp --vol -12"
function radio --description "YouTube audio player (yt-x discovery + cliamp)"
    bash "$scripts/radio/radio.sh" $argv
end
alias ra="radio"

# Pokemon greeting.
function fish_greeting
    pokemon-colorscripts -r
end
# ==========================================================

# Editor and navigation.
# ==========================================================
alias v="nvim"
alias d="yazi $dir"
alias cfg="yazi $conf"
alias scr="yazi $scripts"

function man --description "Use tldr first, fallback to man"
    tldr $argv 2>/dev/null
    or command man $argv
end

alias lh="ln --help"
# ==========================================================

# Hooks.
# ==========================================================
# Auto bind for cd command (Hooks)
function python_hook --on-variable PWD
    if test -d .venv
        source .venv/bin/activate.fish
    else if test -d venv
        source venv/bin/activate.fish
    else if set -q VIRTUAL_ENV
        deactivate
    end
end

function nix_hook --on-variable PWD
    if set -q IN_NIX_SHELL; or set -q NIX_DEVELOP; or test -f ".no-auto-nix"
        return
    end
    if test -f "flake.nix"
        if grep -q "devShells\|devShell" flake.nix 2>/dev/null
            echo " Detected flake.nix - entering nix develop."
            set -gx NIX_DEVELOP 1
            nom develop
        end
    else if test -f "shell.nix"
        echo " Detected shell.nix - entering nix-shell."
        nom-shell
    end
end

function nvm_hook --on-variable PWD
    if test -f .nvmrc
        nvm use
    end
end

function edit_in_nvim
    set -lx VISUAL nvim
    edit_command_buffer
end
# ==========================================================

# Dynamic keybinds.
# ==========================================================
bind \cxu undo
bind \cy redo
bind \cxe edit_in_nvim
bind \cxl 'clear; commandline -f repaint'

function copy-buffer-to-clipboard
    if test (uname) = "Darwin"
        commandline | pbcopy
    else
        commandline | wl-copy
    end
    echo -e "\nCopied to clipboard"
    commandline -f repaint
end
bind \cxc copy-buffer-to-clipboard
bind \cv fish_clipboard_paste # kitty passes Ctrl+V through.

bind \cxgc 'commandline -i "git commit -m \""; commandline -i "\""; commandline -f backward-char'
bind \cxgp 'commandline -i "git push origin "'
bind \cxgs 'commandline -i "git status"; commandline -f execute'
bind \cxgl 'commandline -i "git log --oneline -n 10"; commandline -f execute'
bind \cxw 'commandline -i "wal --recursive -i \""; commandline -i "\""; commandline -f backward-char'
# ==========================================================

# Shell integrations & imports.
# ==========================================================
fzf --fish | source
zoxide init --cmd cd fish | source # Smart cd.
pay-respects fish | source
# ==========================================================

# Interactive variables.
# ==========================================================
set -gx _PR_AI_ADDITIONAL_PROMPT "User is on Arch Linux or nixOS with Fish shell. Answer him the questions for both systems."
# ==========================================================
end # End of interactive mode.
