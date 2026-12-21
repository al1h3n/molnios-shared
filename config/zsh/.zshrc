# ==========================================================
# zshconfig sheldon edition.
# Used powerlevel10k theme.
# ==========================================================

# Temp files will be saved in ~/.cache/zsh, ~/.zsh_history
# .zshenv is used for non interactive actions, .zshrc only when user opens terminal interactively.

# Pokemons.
pokemon-colorscripts -r

# Powerlevel10k instant prompt.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]];then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Terminal colors. "reset" to bring back to normal.
# _tc_state="${XDG_CACHE_HOME:-$HOME/.cache}/molnios/colors"
# if [[ -f "$_tc_state" ]]; then
#   _tc_seq="$(cat "$_tc_state" 2>/dev/null)"
#   if [[ -f "$_tc_seq" ]]; then
#     (cat "$_tc_seq" 2>/dev/null &)

#     # Source the matching colors.sh for shell variable access ($color0…$color15)
#     _tc_colors="${_tc_seq%/sequences}/colors.sh"
#     [[ -f "$_tc_colors" ]] && source "$_tc_colors"
#     unset _tc_colors
#   fi
#   unset _tc_seq
# fi
# unset _tc_state

# 0. Variables.
EDITOR=nvim
VISUAL=nvim # codium
PHOTO=feh
MEDIA=mpv
COMPRESSOR=peazip
sharel=~/.local/share
bin=/usr/local/bin

dir="$sharel/molnios"
scripts=$dir/scripts
conf=$dir/config

# ZSH history.
HISTSIZE=20000
SAVEHIST=$HISTSIZE
HISTFILE=~/.zsh_history
setopt SHARE_HISTORY
setopt HIST_IGNORE_SPACE # Use spacebar to prevent unimportant commands to be written.
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_FIND_NO_DUPS

setopt AUTOCD # Type just path.
setopt NUMERIC_GLOB_SORT # Sort by numbers.

compdef eza=ls # Set autocompletion for ls to eza.

# 1. Plugin manager (Sheldon)
if command -v sheldon &>/dev/null;then
  if [[ -f /etc/arch-release ]];then
			eval "$(sheldon source --profile arch)"
	else
			eval "$(sheldon source)"
	fi
else
  echo "ERROR: Sheldon is not installed."
fi

autoload zmv

# 5. Functions and custom commands.

exists(){
	command -v "$1" &>/dev/null
}

# Clear everything or just move above.
alias c='printf "\e[H\e[3J"'
alias cl='printf "\e[H\e[22J"'

# Output.
alias -g Q='>/dev/null 2>&1'
alias -g NE='2>/dev/null'
alias -g NO='>/dev/null'
alias -g J='| jq'

# Helpful.
alias res="reset"
alias mk="mkdir -p"
alias h="apropos"
alias help="apropos"
alias s="doas"
alias duf="duf --only local"
alias sud="su -c"
unalias g 2>/dev/null
g() {
    git "$@" --filter=blob:none --depth=1
}
alias k="killall"
alias pk="pkill"
alias q="fish"
alias re="reboot"
alias sl="sleep"
alias ln="ln -sfn"
alias ki="kitty -1 -c $conf/kitty/kitty.conf"
alias kitty="kitty -1 -c $conf/kitty/kitty.conf"
alias yof="yofi -d -q --config-file $conf/yofi.config"
alias wez="wezterm --config-file $conf/wezterm/wezterm.lua"
alias ze="zellij -c $conf/zellij/config.kdl"
# awk counts in one pass, so only the distinct commands get sorted.
alias mostwanted="fc -ln 1 | awk '{c[\$1]++} END {for (k in c) print c[k], k}' | sort -nr | head -n 15"
httpyac(){ command httpyac "$@" --json -a | jq -r '.requests[0].response.body' | jq | bat --language=json; }

rr(){ # rm-improved
  # 1. Check if files were actually passed to the command
  if [ $# -eq 0 ];then
    echo "Usage: rr <files>"
    return 1
  fi

  # 2. Ask; "$*" shows the list of files you are about to delete.
  if gum confirm "Run doas rm -rf on: $*?";then
    s rm -rf "$@"
  else
    echo "Cancelled."
  fi
}

if exists nix;then
  # nom-shell/nom develop: nix-shell/nix develop with nom's build tree
  # instead of raw logs (same speed). nh clean: generations + stale gcroots,
  # user and system, sudo/doas by itself. Cheat sheet: documentation/nix.md.
  alias ni="nom-shell -p"
  alias nic="nh clean all"
  nq(){ nix-search-tv print | fzf --preview 'nix-search-tv preview {}' --scheme history --query "$*"; }

  # Per-language dev shells from ~/.config/shells (molnixos: modules/home/apps/shells.nix).
  #   ns        - list templates
  #   ns rust   - enter that shell
  #   nsc rust  - drop it in as ./shell.nix, nix_hook then auto-enters on cd
  # (N) makes the glob empty instead of an error when nothing matches
  # (~/.config/shells is missing until home-manager has run once); :t:r keeps
  # the bare name. No find/sed/sort: works on macOS too.
  __ns_list(){
    local -a f=($HOME/.config/shells/*.nix(N:t:r))
    (( $#f )) && print -l -- $f
  }

  # Template picker with a preview.
  __ns_pick(){
    local t; t=$(__ns_list)
    [[ -n $t ]] || { echo "No templates in $HOME/.config/shells." >&2; return 1; }
    print -r -- "$t" | fzf --height 40% --reverse --prompt 'nix shell> ' \
      --preview "bat --color=always -p $HOME/.config/shells/{}.nix"
  }

  ns(){
    local d="$HOME/.config/shells" t="$1"
    [[ -n $t ]] || t=$(__ns_pick) || return 1
    [ -f "$d/$t.nix" ] || { echo "No '$t' template in $d." >&2; return 1; }
    nom-shell "$d/$t.nix"
  }

  nsc(){
    local d="$HOME/.config/shells" t="$1"
    [ -e shell.nix ] && { echo "shell.nix already exists here." >&2; return 1; }
    [[ -n $t ]] || t=$(__ns_pick) || return 1
    [ -f "$d/$t.nix" ] || { echo "No '$t' template in $d." >&2; return 1; }
    cp "$d/$t.nix" shell.nix && echo "$t.nix -> ./shell.nix"
  }

  compdef '_values shell $(__ns_list)' ns nsc
fi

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

if [ -f /etc/arch-release ];then
  alias pr="yay --noconfirm -Runs \$(yay -Qdtq)"
  alias pu="yay --noconfirm" # Can be changed to paru or just pacman.
fi

# Related to hyprconfig. $OSTYPE, not $(uname): no extra process at startup.
if [[ $OSTYPE != darwin* ]];then
  alias po="poweroff"
  alias wifi="nmcli radio wifi"
  alias blue="bluetoothctl power"
  alias et="nmcli networking"
  alias lan="nmtui"
  function bt(){ nohup blueman-manager & }

  function sc(){
    grim -g "$(slurp -b 000000CC -s FFFFFF00 -c 00FF00 -w 1)" - | tee $(xdg-user-dir PICTURES)/Screenshots/screenshot_$(date +%Y-%m-%d_%H:%M:%S).png | wl-copy
  }
  alias lock="hyprlock -q -c $conf/hypr/hyprlock-glass.conf" # Doesn't support -qc
  alias menu="rofi -config $conf/rofi.rasi -show drun &>/dev/null"
  alias wh="waybar -c $conf/waybar/config-hypr.jsonc -s $conf/waybar/style.css"
  alias wn="waybar -c $conf/waybar/config-niri.jsonc -s $conf/waybar/style.css"
  # nt, not ns: ns/nsc are the nix-shell template helpers above, and a zsh alias
  # shadows a function of the same name.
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
  alias journal="journalctl -xe | fzf --tac --no-sort --ghost 'These are logs of currently running services'"
  # Header stays on top; Tab marks several processes, Enter kills them all.
  alias proc="ps aux | fzf --header-lines=1 --multi --ghost 'These are running processes on your PC' --bind 'enter:execute(kill -9 {+2})+abort'"

  alias am="wlogout -l $conf/wlogout/layout -C $conf/wlogout/wlogout.css -n"


  # Change wallpaper with theme (pywall).
  # Works only with images.
  wa() {
    wal --recursive -i $1
    local wallpaper=$(cat ~/.cache/wal/wal)
    sh $scripts/colors/borderline.sh "$wallpaper"
    local seq=~/.cache/wal/sequences
    [[ -f "$seq" ]] && (cat "$seq" &)
    [[ -f ~/.cache/wal/colors.sh ]] && source ~/.cache/wal/colors.sh
  }

  # Change terminal color scheme. Doesn't support recursive (only file).
  co() {
    wallust run $1
    local seq=~/.cache/wallust/sequences
    [[ -f "$seq" ]] && (cat "$seq" &)
    [[ -f ~/.cache/wallust/colors.sh ]] && source ~/.cache/wallust/colors.sh
  }

  alias pa="sh $scripts/debug/path.sh"
  alias u="topgrade"
  alias rec="sh $scripts/record.sh"
  alias mu="sh $scripts/shazam.sh 1"
  alias shazam="sh $scripts/shazam.sh 1"

  # Mechabar - not my scripts.
  mecha=$scripts/mechabar
  alias p="sh $mecha/power.sh"
  alias n="sh $mecha/network.sh menu"
  alias b="sh $mecha/bluetooth.sh menu"
  alias bu="sh $mecha/backlight.sh up 5"
  alias bd="sh $mecha/backlight.sh down 5"
  alias vu="sh $mecha/volume.sh output raise 5"
  alias vd="sh $mecha/volume.sh output lower 5"

  if exists hyprctl;then
    alias hy=hyprctl
    alias hr="hyprctl reload"
  fi
else
  alias po="shutdown -h now"
  alias blue="blueutil --power" # brew install blueutil
fi

alias y="yazi"
alias yt="yt-x -p mpv --preview"
alias fa="sh $scripts/fetch.sh -m $MOLNIOS_DIR/molnios-media/wallpapers/fastfetch/invincible_variants.mp4"
alias fas="sh $scripts/fetch.sh -f"
alias fast="sh $scripts/fetch.sh -m "
alias nixfetch="sh $scripts/fetch.sh -f -m $MOLNIOS_DIR/images/nixglass.png -w 30 -p left"
alias ca="cava -p $conf/cava.ini"
alias cat="bat -p"

alias wi="impala"
alias bi="bluetui"
alias vo="wiremix"

alias l="eza --icons always"
alias dir="eza --icons always"
alias ls="eza --icons always -la"
alias lt="eza --icons always -TL 2"

# alias find="fd -u"
# alias grep="rg -up"

alias glob="globe -in"
alias sakura="cbonsai -k 201,94,213,130 -lt .1"
alias sakurastatic="cbonsai -k 201,94,213,130 -t .1"
alias pokemon="pokemon-colorscripts -r"
alias e="superfile -c $conf/superfile.toml"

fbat(){
  local file
  file=$(fd -HLE .git . | fzf --ghost "Enter a file path" --preview 'if [ -d {} ]; then eza -TL 2 {}; else bat --style=numbers,changes --color=always --line-range :300 {}; fi') && bat --style=numbers,changes --color=always "$file"
}

gtrack(){
  git ls-files | fzf --ghost "These are tracked files by git" --preview 'bat --color=always --style=numbers {}'
}

# fc -rln 1: the whole history, newest first, without numbers (plain
# `history` shows only the last 16 entries).
hist(){
  eval "$(fc -rln 1 | fzf --scheme=history --ghost "Search your history")"
}

# ripgrep re-runs as you type (fzf only shows its results), so fzf never has
# to filter one huge list. Enter opens the match in nvim on that line.
txt() {
  local rg="rg --column --line-number --no-heading --color=always --smart-case --hidden -g '!.git' -g '!node_modules'"
  fzf --ansi --disabled --query "$*" --delimiter : --ghost "Type text to search for" \
    --bind "start:reload:$rg {q} || true" \
    --bind "change:reload:sleep 0.1; $rg {q} || true" \
    --preview 'bat --color=always --style=numbers --highlight-line {2} {1}' \
    --preview-window '~3,+{2}+3/2' \
    --bind 'enter:become(nvim {1} +{2})'
}

we() {
  local city="${*:-}"
  city="${city// /+}"
  curl wttr.in/${city}?format=3
}

myip() {
  local script="${WHEREAMI_SCRIPT:-$scripts/whereami.sh}"

  local WHEREAMI_IP WHEREAMI_CITY WHEREAMI_REGION WHEREAMI_COUNTRY WHEREAMI_LAT WHEREAMI_LON WHEREAMI_ISP
  eval "$(sh $script --export)" || return 1

  # Build location string — omit region if empty or identical to city
  local location="$WHEREAMI_CITY"
  [[ -n "$WHEREAMI_REGION" && "$WHEREAMI_REGION" != "$WHEREAMI_CITY" ]] \
    && location+=", $WHEREAMI_REGION"
  location+=", $WHEREAMI_COUNTRY"

  echo -e "
  󰩟 IP: $WHEREAMI_IP
   Location: $location
   Coordinates: $WHEREAMI_LAT,$WHEREAMI_LON
   ISP (your provider): $WHEREAMI_ISP
"
}

ag() {
  emulate -L zsh
  setopt local_options pipefail

  if (( $# == 0 )); then
    print -u2 "usage: ag <owner/repo|url> [skill ...] [-- extra flags]"
    return 1
  fi

  if ! command -v gum >/dev/null 2>&1; then
    print -u2 "ag: needs gum -> https://github.com/charmbracelet/gum"
    return 1
  fi

  local source=$1; shift
  local -a explicit=() extra=()
  local a
  for a in "$@"; do
    if [[ $a == -* ]]; then
      extra+=("$a")          # pass unknown flags straight through
    else
      explicit+=("$a")       # treat as an explicit skill name
    fi
  done

  local -a selected=()
  if (( ${#explicit[@]} > 0 )); then
    selected=("${explicit[@]}")   # user already named the skill(s) -> skip the picker
  else
    local tmp
    tmp=$(mktemp) || return 1

    gum style --foreground 244 "Looking up skills in $source..."
    if ! NO_COLOR=1 bunx --bun skills add "$source" --list >"$tmp" 2>&1; then
      gum style --foreground 1 "Couldn't list skills for $source:"
      sed -E $'s/\x1b\[[0-9;?]*[A-Za-z]//g' "$tmp" >&2
      rm -f "$tmp"
      return 1
    fi

    local -a names=()
    names=("${(@f)$(sed -E $'s/\x1b\[[0-9;?]*[A-Za-z]//g' "$tmp" \
      | grep -E '^(\||│) {4}[^ ]' \
      | sed -E 's/^(\||│) {4}//')}")
    rm -f "$tmp"

    if (( ${#names[@]} == 0 )); then
      gum style --foreground 1 "No skills found in $source."
      return 1
    elif (( ${#names[@]} == 1 )); then
      selected=("${names[@]}")   # only one skill -> nothing to choose
      gum style --foreground 2 "Only one skill available: ${names[1]}"
    else
      local picked
      picked=$(printf '%s\n' "${names[@]}" \
        | gum choose --no-limit --height 15 \
            --header "Select skill(s) from $source:")
      if [[ -z $picked ]]; then
        gum style --foreground 3 "Nothing selected, aborting."
        return 1
      fi
      selected=("${(@f)picked}")
    fi
  fi

  local -a skillflags=()
  for a in "${selected[@]}"; do
    skillflags+=(--skill "$a")
  done

  gum style --foreground 2 "Installing: ${(j:, :)selected} from $source"
  bunx --bun skills add "$source" "${skillflags[@]}" -g -y -a claude-code opencode "${extra[@]}"
}

alias cli="cliamp --vol -12"
radio(){ sh "$scripts/radio/radio.sh" "$@"; }
alias ra="radio"

alias en="printenv|fzf --ghost 'These are environment variables on your PC'"
alias a="alias|fzf --ghost 'These are existing alias in your shell'"
unalias gb gba 2>/dev/null
gb(){ __gin branch "$@" | fzf --ghost 'These are branches in your git repo'; }
gba(){ __gin 'branch -a' "$@" | fzf --ghost 'These are branches in your git repo'; }

# Open config dirs.
alias v="nvim"
alias d="yazi $dir"
alias cfg="yazi $conf"
alias scr="yazi $scripts"

# Help.
man() {
  tldr "$@" 2>/dev/null || command man "$@"
}
alias lh="ln --help"

# Auto bind for cd command.
autoload -Uz add-zsh-hook
add-zsh-hook chpwd nix_hook
add-zsh-hook chpwd python_hook
add-zsh-hook chpwd nvm_hook

python_hook(){
  if [[ -d .venv ]];then
    source .venv/bin/activate
  elif [[ -d venv ]];then
    source venv/bin/activate
  elif [[ -n "$VIRTUAL_ENV" ]];then
    deactivate
  fi
}

nix_hook(){
  [[ -n $IN_NIX_SHELL || -n $NIX_DEVELOP ]] && return
  [[ -f ".no-auto-nix" ]] && return
  if [[ -f "flake.nix" ]];then
    if grep -q "devShells\|devShell" flake.nix 2>/dev/null;then
      echo " Detected flake.nix - entering nix develop."
      export NIX_DEVELOP=1
      nom develop
    fi
    elif [[ -f "shell.nix" ]];then
      echo " Detected shell.nix - entering nix-shell."
      nom-shell
    fi
}

# Hook for NodeJS projects.
nvm_hook(){
  if [[ -f .nvmrc ]];then
    nvm use
  fi
}

# Aliases for files extensions.
alias -s md=codium
alias -s txt=$EDITOR
alias -s rs="cargo run"
alias -s py=python
alias -s pdf=masterpdfeditor5
alias -s sh=sh
alias -s yaml="bat -l yaml"
alias -s json=jq

alias -s zip=$COMPRESSOR
alias -s 7z=$COMPRESSOR
alias -s rar=$COMPRESSOR
alias -s tar=$COMPRESSOR
alias -s gz=$COMPRESSOR

alias -s png=$PHOTO
alias -s jpg=$PHOTO
alias -s svg=$PHOTO

alias -s mp3=$MEDIA
alias -s opus=$MEDIA
alias -s mkv=$MEDIA
alias -s mp4=$MEDIA
alias -s mov=$MEDIA

# Repo-aware git: first arg may be another repo (subfolder or absolute path).
# Runs there via git -C, no cd. `gpr molnios-install`, `gs ~/x main`.
# Only a repo root other than the current one counts: `ga src`, `ga .` stay paths.
# Replaces the Oh My Zsh git plugin's versions of these names.
__grepo(){
  [[ -n $1 && -d $1 ]] || return 1
  local top; top=$(git -C "$1" rev-parse --show-toplevel 2>/dev/null) || return 1
  [[ $top == ${1:A} && $top != $(git rev-parse --show-toplevel 2>/dev/null) ]]
}
# __gin 'sub cmd' [repo] args
__gin(){
  local -a cmd=(${=1}); shift
  local dir=.
  if __grepo "$1"; then dir=$1; shift; fi
  git -C "$dir" $cmd "$@"
}
for spec in 'gbg:status' 'ga:add' 'gap:add .' 'gc:commit -v' 'gcmsg:commit -m' \
    'gp:push -u' 'gpr:pull --rebase' 'gr:revert' 'gs:switch' 'grv:remote -v' \
    'gra:remote add' 'grset:remote set-url' 'grrm:remote remove' 'grmv:remote rename'; do
  unalias ${spec%%:*} 2>/dev/null
  eval "${spec%%:*}(){ __gin '${spec#*:}' \"\$@\"; }"
done
unset spec
alias gcl='git clone --depth=1 --filter=blob:none'

# gpp [repo] [push flags]: push branch to every remote at once.
# Dirty tree: gum offers commit-all first.
unalias gpp 2>/dev/null
gpp(){
  local d=.
  if __grepo "$1"; then d=$1; shift; fi
  local b; b=$(git -C "$d" branch --show-current 2>/dev/null)
  [[ -n $b ]] || { print -u2 "gpp: not on a branch."; return 1; }
  if [[ -n $(git -C "$d" status --porcelain) ]] && gum confirm "Commit all changes first?"; then
    local m; m=$(gum input --placeholder "Commit message")
    [[ -n $m ]] || return 1
    git -C "$d" add -A && git -C "$d" commit -qm "$m" || return 1
  fi
  git -C "$d" remote | xargs -P0 -I{} sh -c '
    d=$1 r=$2 b=$3; shift 3
    if out=$(git -C "$d" push "$@" "$r" "$b" 2>&1); then
      echo "✓ $r: $(printf "%s\n" "$out" | tail -n1)"
    else
      printf "✗ %s\n%s\n" "$r" "$out"; exit 1
    fi' sh "$d" {} "$b" "$@" || return 1
  # New branch: track origin.
  git -C "$d" rev-parse -q --verify '@{u}' >/dev/null 2>&1 || git -C "$d" branch -q -u "origin/$b" 2>/dev/null
}

# 6. ZSH highlight colors — Gruvbox theme. (requires 24-bit terminal)
typeset -A ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#fb4934,bold'        # bright red   — not found
ZSH_HIGHLIGHT_STYLES[command]='fg=#b8bb26'                   # bright green — known command
ZSH_HIGHLIGHT_STYLES[path]='fg=#fabd2f'                      # bright yellow — file/dir
ZSH_HIGHLIGHT_STYLES[builtin]='fg=#8ec07c'                   # bright aqua  — zsh built-in
ZSH_HIGHLIGHT_STYLES[alias]='fg=#fe8019'                     # bright orange — alias
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=#83a598'    # bright blue  — 'string'
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=#d3869b'    # bright purple — "string"
ZSH_HIGHLIGHT_STYLES[comment]='fg=#928374'                   # gray   — # comments
ZSH_HIGHLIGHT_STYLES[globbing]='fg=#fabd2f,bold'             # yellow — wildcards like *
ZSH_HIGHLIGHT_STYLES[redirection]='fg=#fe8019'               # orange — >, >>
ZSH_HIGHLIGHT_STYLES[commandseparator]='fg=#fb4934'          # red    — ;, |, &&
ZSH_HIGHLIGHT_STYLES[arg0]='fg=#b8bb26'                      # green  — first word of command

# 7. Theme config.
source $conf/zsh/.p10k.zsh

# 8. ZSH settings.
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza --icons $realpath'

eval "$(fzf --zsh)"
eval "$(zoxide init --cmd cd zsh)"
export _PR_AI_ADDITIONAL_PROMPT="User is on Arch Linux or nixOS with Fish shell. Answer him the questions for both systems."
eval "$(pay-respects zsh)"

# 9. Keybinds.
# Shift + arrows. [moving]
bindkey "^[[1;5D" backward-word
bindkey "^[[1;5C" forward-word

# ZSH autosuggestion shift keybind.
bindkey '^[[Z' autosuggest-accept
bindkey '^\' autosuggest-toggle

# History search with Up/Down.
# 1. Load the internal functions from Zsh
autoload -U up-line-or-beginning-search down-line-or-beginning-search
# 2. Register them as ZLE widgets
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
# 3. Bind them to physical keys (Handles standard, Kitty, and WezTerm escape codes)
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
bindkey '^[OA' up-line-or-beginning-search
bindkey '^[OB' down-line-or-beginning-search

# Edit command line.
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^Xe' edit-command-line

# Undo/redo.
bindkey '^Xu' undo
bindkey '^Y' redo

# Clear screen but keep current command buffer (position).
function clear-screen-and-scrollback() {
  echoti civis >"$TTY"
  printf '%b' '\e[H\e[2J\e[3J' >"$TTY"
  echoti cnorm >"$TTY"
  zle redisplay
}
zle -N clear-screen-and-scrollback
bindkey '^Xl' clear-screen-and-scrollback

# Copy text.
if [[ $OSTYPE == darwin* ]]; then
  clipboard_cmd=pbcopy
else
  clipboard_cmd=wl-copy
fi

copy-buffer-to-clipboard() {
  echo -n "$BUFFER" | $clipboard_cmd
  zle -M "Copied to clipboard"
}

zle -N copy-buffer-to-clipboard
bindkey '^Xc' copy-buffer-to-clipboard

# Ctrl+V pastes text (kitty passes Ctrl+V through, like fish's default).
paste-from-clipboard() {
  local clip
  if [[ $OSTYPE == darwin* ]]; then clip=$(pbpaste); else clip=$(wl-paste --no-newline --type text 2>/dev/null); fi
  LBUFFER+=$clip
}
zle -N paste-from-clipboard
bindkey '^V' paste-from-clipboard

# Dynamic hotkeys. (custom cursor placement).
git-commit-msg() {
  LBUFFER+='git commit -m "'
  RBUFFER='"'
}
zle -N git-commit-msg
bindkey '^Xgc' git-commit-msg
bindkey -s '^Xgp' 'git push origin '
bindkey -s '^Xga' 'git --depth=1 --filter=blob:none '
bindkey -s '^Xgs' 'git status\n'
bindkey -s '^Xgl' 'git log --oneline -n 10\n'


wal-folder() {
  LBUFFER+='wal --recursive -i "'
  RBUFFER='"'
}
zle -N wal-folder
bindkey '^Xw' wal-folder
