# *[MolniOS](https://codeberg.org/al1h3n/molnios-install)* shell reference

Source of truth: `config/fish/config.fish` and `config/zsh/.zshrc`.
Entries marked **(Fish only)** / **(ZSH only)** exist in one shell only; everything else is in both.
Unless noted, Linux-only commands are not defined on macOS (there only `po` and `blue` exist, in a macOS form).

**Themes:**
- **Fish:** [Tide](https://github.com/IlanCosman/tide)
- **ZSH:** [PowerLevel10K](https://github.com/romkatv/powerlevel10k)

On start a random Pokémon is printed (`pokemon-colorscripts -r`). Typing just a directory path changes into it (AUTOCD).

## Keybinds

`Shift + Tab` — accept autosuggestion **(ZSH only)**. In Fish use `Right arrow` / `Ctrl + F`.<br>
`Ctrl + \` — toggle autosuggestions **(ZSH only)**.<br>
`Up / Down` — history search by the text already typed **(ZSH only)**.

`Ctrl + Left / Right` — move through words.<br>
`Shift + arrows` — select text **(ZSH only**, zsh-shift-select; `Ctrl + Shift + arrows` selects by word, depends on terminal emulator).

`Ctrl + R` — fuzzy history search (`fzf` shell integration). `fzf` also adds `Ctrl + T` (insert file path) and `Alt + C` (cd into directory).<br>
`Tab` — completions. ZSH: `fzf-tab` with preview. Fish: built-in pager.

### Dynamic shortcuts
`Ctrl + XU` — undo.<br>
`Ctrl + Y` — redo.<br>
`Ctrl + XE` — edit the command in **nvim** (both shells force nvim here, whatever `$VISUAL` is).<br>
`Ctrl + XL` — clear screen and scrollback, keep what you typed.<br>
`Ctrl + XC` — copy the command buffer to the clipboard (`wl-copy`, `pbcopy` on macOS).<br>
`Ctrl + XW` — types `wal --recursive -i ""` with the cursor between the quotes; put a directory in and press Enter.

`Ctrl + XG` followed by:
- `C` — types `git commit -m ""`, cursor inside the quotes.
- `P` — types `git push origin ` (finish it yourself).
- `A` — types `git clone --depth=1 --filter=blob:none` (finish it yourself).
- `S` — runs `git status`.
- `L` — runs `git log --oneline -n 10`.

---

## Shortcuts

### Helpful
`NE / NO / Q` — add to the end of a command to silence `stderr` / `stdout` / both **(ZSH only)**.<br>
`J` — add to the end of a command to pipe it to `jq` **(ZSH only)**.

`c` — wipe scrollback and move the cursor home.<br>
`cl` — push everything on screen up into scrollback.<br>
`ki` / `kitty` — kitty with the MolniOS config.<br>
`wez` — wezterm with the MolniOS config.<br>
`ze` — zellij with the MolniOS config.<br>
`duf` — `duf --only local` (local disks only).<br>
`res` — `reset` the terminal.<br>
`history clear` (Fish) / `rm -f ~/.zsh_history` (ZSH) — clear command history.<br>
`mk` — `mkdir -p`.<br>
`mostwanted` — most used commands in history (top 10 in Fish, top 15 in ZSH).<br>
`httpyac` — run an `.http` file and pretty-print the response body as JSON.<br>
`ag` — install an AI skill globally for Claude Code and OpenCode. Usage: `ag <owner/repo|url> [skill ...] [-- extra flags]`. Without skill names it lists them with a `gum` picker. Needs `gum` and `bunx`.<br>
`h3d` — [hypr3d](https://github.com/samine825/Hypr3D) scenes script (`hyprland/hypr3d-scenes.py`).<br>
`ny` — download and run the new-year script from `al1h3n/bashshittycode`.

`s` — [doas](https://github.com/Duncaen/OpenDoas) (less code than sudo, so a smaller attack surface).<br>
`sud` — `su -c` (a real root login; sudo/doas give only temporary permissions).<br>
`h` / `help` — `apropos` (find commands by description).<br>
`k` / `pk` — `killall` / `pkill`.<br>
`q` — switch shell (Fish → `zsh`, ZSH → `fish`).<br>
`po` — power off (`poweroff`, `shutdown -h now` on macOS).<br>
`re` — `reboot`.<br>
`sl` — `sleep`.<br>
`ln` — `ln -sfn` (always symlink, overwrite, no dereference). `lh` shows `ln --help`.<br>
`rr` — **rm-improved**: asks for confirmation (`gum confirm`), then runs `doas rm -rf` on all given files (**as root**, no trash).<br>
`nt` / `nts` — `notify-send` / transient notification (`-h int:transient:1`).<br>
`we` — weather via [wttr.in](https://github.com/chubin/wttr.in): `we London`, or no argument for your location.<br>
`myip` — public IP, location, coordinates and ISP (`scripts/whereami.sh`).<br>
`mu` / `shazam` — identify the playing song (`scripts/shazam.sh`, *songrec*).<br>
`f` — [Pay Respects](https://github.com/iffse/pay-respects): after a failed command, type `f` for a fix.<br>
`cat` — [bat](https://github.com/sharkdp/bat) in plain mode (`bat -p`: no line numbers or frame).<br>
`man` — [tealdeer](https://github.com/tealdeer-rs/tealdeer): `tldr` first, real manpage if there is no tldr page.<br>
`glob` - [globe-cli](https://github.com/adam-wier/globe) interactive mode.
`sakura` / `sakurastatic` — [cbonsai](https://gitlab.com/jallbrit/cbonsai) tree (animated / static).<br>
`pokemon` — print a random pokemon.<br>
`ca` — `cava` audio visualizer with the MolniOS config.<br>
`sc` — screenshot a selected area (`grim` + `slurp`) to the clipboard and `~/Pictures/Screenshots`.

`co <file>` — change terminal colors with [wallust](https://codeberg.org/explosion-mental/wallust) (a single file, not recursive).<br>
`wa <image|dir>` — set the colors from a wallpaper with [pywal16](https://github.com/eylles/pywal16) (recursive), then refresh border colors (`colors/borderline.sh`).

`wifi` / `blue` / `et` — `nmcli radio wifi` / `bluetoothctl power` / `nmcli networking`; give `on` or `off`. (macOS: only `blue`, via `blueutil --power`.)

`wi` / `bi` / `vo` — TUI managers: impala (Wi-Fi), bluetui (Bluetooth), wiremix (volume).

`vq` / `vw` / `ve` / `vr` / `vt` — `warp-cli` disconnect / status / connect / registration delete / registration new.

---

### `fzf` related (dynamic lists)
`fbat` — fuzzy find a file (hidden ones included) and show it with bat.<br>
`gtrack` — browse git-tracked files with preview.<br>
`hist` — fuzzy search the whole history, newest first, and run the pick (Fish puts it on the prompt and runs it; ZSH `eval`s it).<br>
`txt` — live text search inside files: ripgrep runs again as you type, so only its matches reach fzf. `txt word` starts with a query. Enter opens the match in nvim on that line. Hidden files are searched; `.git` and `node_modules` are skipped.<br>
`journal` — browse `journalctl -xe`, in log order (newest next to the prompt).<br>
`proc` — process list; `Tab` marks several, Enter runs `kill -9` on the marked (or the selected) process.<br>
`en` — browse environment variables.<br>
`a` — browse aliases.<br>
`gb` — browse git branches (view only, it does not check out). `gba` to include remote branches. Both take a repo folder too (see Git).

---

### Custom scripts
`sw` — [sweeper](https://github.com/Alihan1ai9595/sweeper) (clean system junk).<br>
`ml` — `molnios`, the [installer / updater](https://codeberg.org/al1h3n/install) (on `PATH` from molnixos).<br>
`u` — update everything with **`topgrade`** (Linux only). Topgrade runs `molnios --update --yes` as one of its steps, so for MolniOS alone use `ml --update`.<br>
`gi` — `scripts/gooker.sh`, the git helper made for MolniOS (all-in-one swiss knife for `git`).<br>
`pa` — path script (shorten paths of configurations).<br>
`m` / `my` / `mr` — MolniOS manager menu (`scripts/menu/launch-menu.sh`): `m` = TUI (`gum`), `my` = YAD, `mr` = Rofi. Compositor settings, wallpapers, themes, power and the Liquid Glass toggle live here.<br>
`am` — action menu (wlogout).<br>
`rec` — record the screen (`scripts/record.sh`).<br>
`r` — `reloadus.sh`: reload configuration and applications.<br>
`br` — brightness script: a value like `-10%` or `50%`, or `-g` to read the current one.<br>
`cla` / `ope` — open Claude Code / OpenCode in a terminal in a chosen directory (`scripts/vibe-launcher.sh`).

---

### Commands
`lock` — `hyprlock` with the glass config.<br>
`menu` — Rofi application launcher (drun).<br>
`y` — terminal file manager ([yazi](https://github.com/sxyazi/yazi)).<br>
`e` — second terminal file manager ([superfile](https://github.com/yorukot/superfile)).<br>
`yt` — browse and play YouTube from the terminal ([yt-x](https://github.com/Benexl/yt-x), mpv).<br>
`radio` / `ra` — browse YouTube with yt-x and play the pick in cliamp. Default volume is -13 dB (`RADIO_VOLUME` changes it); `radio --vol -20` or `radio dQw4w9WgXcQ -20` sets it for one run. Quitting cliamp returns to the radio menu.<br>
`cli` — `cliamp --vol -12`.<br>
`fa` / `fas` / `fast` — `scripts/fetch.sh` fetch screen: `fa` = the preset video, `fas` = static (`-f`), `fast` = animated (`-m`). It uses [anifetch](https://github.com/Notenlish/anifetch), then brrtfetch, then fastfetch.<br>
`nixfetch` — fastfetch with the NixOS glass logo.<br>
`wh` / `wn` — [waybar](https://github.com/Alexays/Waybar) with the Hyprland / Niri config. Dead: noctalia is the bar that actually autostarts.<br>
`hy` / `hr` — `hyprctl` / `hyprctl reload` (only if Hyprland is installed).<br>
`l` / `dir` — [eza](https://github.com/eza-community/eza) with icons; `ls` — `eza -la`; `lt` — tree, 2 levels.

#### Connection
`lan` — connection manager (`nmtui`).<br>
`bt` — bluetooth manager (blueman).

#### Editing
`v` — [nvim](https://github.com/neovim/neovim).<br>
`d` / `cfg` / `scr` — open yazi in `~/.local/share/molnios` / its `config/` / its `scripts/`.

#### [Mechabar](https://github.com/sejjy/mechabar)
`p` — power menu.<br>
`n` / `b` — network / bluetooth managers (`menu` mode).<br>
`bu` / `bd` — backlight up / down by 5.<br>
`vu` / `vd` — output volume up / down by 5.

---

### Arch Linux specific (only when `/etc/arch-release` exists)
`pr` — remove orphaned packages (`yay -Runs`).<br>
`pu` — update all packages (`yay`).<br>
ZSH also loads the Oh My Zsh `archlinux` plugin aliases on Arch.

### nix specific (only when `nix` is installed)
`ni` — `nom-shell -p` (`nix-shell -p` with [nom](https://github.com/maralorn/nix-output-monitor)'s build tree instead of raw logs).<br>
`nic` — `nh clean all`: old generations (user + system) and stale gcroots (`result` links, direnv), asks sudo/doas by itself.<br>
`nq` — fuzzy search nixpkgs packages, NixOS and Home Manager options ([nix-search-tv](https://github.com/3timeslazy/nix-search-tv)) with a preview. `nq firefox` starts with a query.<br>
More nix tools (nh, nom, nvd, nurl): `documentation/nix.md`.<br>
`ns` — pick one of the per-language dev shells in `~/.config/shells` (molnixos: `modules/home/apps/shells.nix`) with fzf (preview shows the file), and enter it (via `nom-shell`). Shells hold toolchains only; LSPs/linters live in the editors (molnixos `apps/lsp`). With an argument, enters that one directly: `ns rust`. Throwaway: nothing is written to the project, and leaving the shell ends it.<br>
`nsc` — copies a template in as `./shell.nix`: `nsc rust`, or `nsc` alone for the fzf picker. Persistent and project-local, so the nix hook (below) auto-enters it on every `cd` into that directory. Refuses to overwrite an existing `shell.nix`.<br>
Both tab-complete the template names.

---

### Git
Same in both shells (ZSH replaces the Oh My Zsh `git` plugin's versions of these names; its other aliases, like `gst` or `gco`, stay).

**Other repo without `cd`:** the first argument may be another repository, either a subfolder (`molnios-install`) or an absolute path (`/home/al1h3n/molnios-shared`). The command then runs there (`git -C`), and you stay where you are. Only a repository root other than the current one counts, so `ga src` or `ga .` are still plain paths. Works for every command below except `g` and `gcl`.<br>
Examples: `gpr molnios-install`, `gs ~/repo/molnixos main`, `gcmsg molnios-shared "Fix"`.

`gbg` — `git status`<br>
`ga` / `gap` — `git add` / `git add .`<br>
`gc` — `git commit -v` (opens editor)<br>
`gcmsg` — `git commit -m` (inline text)<br>
`gp` — `git push -u`<br>
`gpr` — `git pull --rebase`<br>
`gr` — `git revert`<br>
`gs` — `git switch` (the branch change is saved in the repo, not just this terminal)<br>
`grv` — `git remote -v`<br>
`gra` / `grset` / `grrm` / `grmv` — `git remote` `add` / `set-url` / `remove` / `rename`<br>
`gb` / `gba` — browse local / all branches in fzf (also listed above)<br>
`gpp` — push the current branch to **every** remote (all mirrors) at once; one line per remote, ✓ or ✗ with the error. Uncommitted changes: `gum` offers to commit them all first. Extra flags go to every push: `gpp --force-with-lease`. A new branch tracks `origin`. Parallel pushes: passphrase SSH keys need `ssh-agent`.

`g` — `git <args> --filter=blob:none --depth=1` (meant for `g clone <url>`).<br>
`gcl` — `git clone --depth=1 --filter=blob:none`

---

## Automatic behavior

**Hooks on `cd`** (both shells):
- `.venv/` or `venv/` in the directory — activated; leaving deactivates it.
- `flake.nix` containing `devShell(s)` — runs `nom develop`. Otherwise `shell.nix` — runs `nom-shell`. Skipped inside a nix shell, or if the directory has a `.no-auto-nix` file.
- `.nvmrc` — runs `nvm use`.

**File-type aliases** — type just a filename to open it **(ZSH only)**:
`.md` → codium, `.txt` → `$EDITOR`, `.rs` → `cargo run`, `.py` → python, `.sh` → sh, `.pdf` → masterpdfeditor5, `.yaml` → bat, `.json` → jq, `.zip/.7z/.rar/.tar/.gz` → peazip, `.png/.jpg/.svg` → feh, `.mp3/.opus/.mkv/.mp4/.mov` → mpv.

**ZSH extras from plugins:** `Esc Esc` puts `sudo` in front of the command (omz `sudo`), unknown commands suggest the package that provides them (omz `command-not-found`).

**History (ZSH):** 20 000 entries, shared between terminals, duplicates removed, commands starting with a space are not saved. Fish deduplicates and persists on its own.

---

## Navigating (extreme speed)

1. Train the `zoxide` algorithm simply by moving into directories (it tracks your activity).
2. Type `cd folder1 folder2` to find the nearest match.
   *(Example: writing `~/.config/hyprland/custom/img` repeatedly means you can just type `cd hyprland img` next time!)*

**Rules:**
1. Last component must be the final folder.
2. No reversed searches (e.g., `cd img hyprland` won't work).
Or type `cd` alone to show an `fzf` picker of your most used directories.

### FAQ
- Remove a folder from tracking: `zoxide remove <dir>`
- Edit tracking list interactively: `zoxide edit`
- Restore default `cd`: remove `--cmd cd` flag from shell config.

---

## (ZSH Only) Extra Features

### zmv command
`zmv '(*).log' '$1.txt'` renames all `.log` files to `.txt`.<br>
Simpler syntax: `zmv -W '*.txt' '*.log'`
*(Use `-n` to preview changes, `-i` for interactive).*

### Bookmarking directories
Use `hash -d BOOK=~/your/folder` to bookmark a directory. Open using `~BOOK`.

---

## Technical Notes
- **Fish:** History, completions, highlighting and autosuggestions are built in. Plugins come from nixpkgs (Home Manager `fish.nix`): `tide`, `fzf-fish`, `autopair`, `sponge`, `plugin-git`. `Ctrl + R` etc. come from `fzf --fish`.
- **ZSH:** Plugins are loaded by Sheldon (`config/zsh/sheldon.toml`): powerlevel10k, zsh-completions, zsh-autosuggestions, zsh-syntax-highlighting, zsh-shift-select, fzf-tab, and the Oh My Zsh `git`, `sudo`, `command-not-found` (and `archlinux` on Arch) snippets. `Ctrl + R` etc. come from `fzf --zsh`.
- **Editor:** `$EDITOR` is `nvim` in both. `$VISUAL` is `codium` in Fish and `nvim` in ZSH (`Ctrl + XE` uses nvim in both).
