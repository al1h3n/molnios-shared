### How to apply configurations?
molnixos copies `config/vscode/user-settings.json` and `keybinds.json` into VSCodium's `User/` on switch (`modules/home/apps/vscodium.nix`).
By hand: type `>json`, pick `user settings` / `keymaps` and paste.

### Extensions (declarative, molnixos)
Linked by Home Manager, nothing to install by hand. Marketplace installs still work next to them.

| Language | Extension | Server / linter (on codium's PATH only) |
| :--- | :--- | :--- |
| Nix | `Nix IDE` | nixd (completes nixpkgs + this host's NixOS/Home Manager options), nixfmt |
| Rust | `rust-analyzer` | rust-analyzer, clippy on save (cargo from the project shell) |
| Python | `ty`, `Ruff` | ty (types, completion), ruff (lint, format) |
| Go | `Go` | gopls, gofumpt, golangci-lint |
| C/C++ | `clangd` | clangd + clang-tidy |
| Lua | `Lua` | lua-language-server |
| Shell | `Bash IDE` | bash-language-server, shellcheck, shfmt |

Themes: `Gruvbox Theme`, `Material Icon Theme`, `Noctalia` (generated, Ctrl+K Ctrl+T).
List: molnixos `modules/home/apps/lsp/*.nix` (servers + extensions, shared with LazyVim).

Toolchains (cargo, go, python, compilers) are not global: open the project from its dev shell (`ns rust`, then `codium .`) or let a `shell.nix` auto-enter.

#### Legacy plugins
Vibrancy Continued - cool pastel design. (doesn't work on `UNIX`)!<br>
Color Theme=Dark+<br>
F1, Reload Vibrancy<br>
