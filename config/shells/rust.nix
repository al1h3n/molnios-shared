# Rust dev shell.
#
#   ns rust     # one-off (nom-shell ~/.config/shells/rust.nix)
#   nsc rust    # per-project ./shell.nix, fish/zsh auto-enter it
#
# cargo, rustc and linker are deliberately NOT in system profile - they
# have no users outside project checkout. rust-analyzer: editors (molnixos
# apps/lsp); it uses cargo/clippy/rustfmt from here.
{ pkgs ? import <nixpkgs> { } }:

pkgs.mkShell {
  # mkShell already pulls in stdenv, so cc/ld/make are on PATH. Listing gcc
  # here would shadow wrapped compiler and break linking.
  packages = with pkgs; [
    cargo
    rustc
    rustfmt
    clippy

    pkg-config # Almost every crate with a -sys dependency needs it.
  ];

  # rust-analyzer resolves std:: through this. Without it every symbol from
  # core/std reports "no definition found" and it looks like the LSP is broken.
  RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";
}
