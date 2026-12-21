# Go dev shell.
#
#   ns go / nsc go
#
# gopls, gofumpt, goimports, golangci-lint: editors (molnixos apps/lsp).
{ pkgs ? import <nixpkgs> { } }:

pkgs.mkShell {
  packages = with pkgs; [
    go
    delve # Debugger.
  ];

  # Keep module/build caches inside project instead of ~/go, so deleting
  # checkout reclaims space.
  shellHook = ''
    export GOPATH="$PWD/.go"
    export GOBIN="$GOPATH/bin"
    export PATH="$GOBIN:$PATH"
  '';
}
