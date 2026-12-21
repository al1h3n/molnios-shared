# C/C++ dev shell.
#
#   ns cpp / nsc cpp
#
# clangd, clang-format, clang-tidy: editors (molnixos apps/lsp).
#
# gcc and gnumake used to sit in environment.systemPackages with nothing on
# machine calling them. stdenv provides both here, scoped to project.
{ pkgs ? import <nixpkgs> { } }:

pkgs.mkShell {
  # gcc/g++/ld/make come from stdenv. Listing pkgs.gcc explicitly would shadow
  # wrapper and drop NixOS include/lib paths.
  packages = with pkgs; [
    cmake
    ninja
    pkg-config
    gdb
  ];

  # clangd reads compile_commands.json; without it every #include of a nix-store
  # header is flagged as missing.
  shellHook = ''
    export CMAKE_EXPORT_COMPILE_COMMANDS=1
  '';
}
