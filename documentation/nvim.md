# *[MolniOS](https://codeberg.org/al1h3n/molnios-install)* neovim custom keybinds:

`Main + plus/minus` - change scale of application (related to `kitty` configuration.)<md>

#### LazyVim LSPs
molnixos `dev` profile (`lsp` app) turns on LazyExtras `lang.nix/python/rust/go/clangd` + bashls, with the same servers as VSCodium (`modules/home/apps/lsp/*.nix`): nixd (NixOS/Home Manager option completion), ty + ruff, rust-analyzer, gopls, clangd, lua-language-server, bash-language-server. They live on nvim's own PATH, not in the terminal. Mason is off: add a language there, not in `:LazyExtras`.
