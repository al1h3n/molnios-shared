# *[MolniOS](https://codeberg.org/al1h3n/molnios-install)* nix tools

From the molnixos `nix-tools` app (base profile): [nh](https://github.com/nix-community/nh), [nom](https://github.com/maralorn/nix-output-monitor), [nvd](https://khumba.net/projects/nvd), [nurl](https://github.com/nix-community/nurl), [nix-search-tv](https://github.com/3timeslazy/nix-search-tv).
Use them instead of plain nix where the table says why. `$NH_FLAKE` points at your molnixos checkout, so `nh` commands need no path.

## Switch and build — nh

| Instead of | Use | Gain |
| :--- | :--- | :--- |
| `sudo nixos-rebuild switch --flake .` | `nh os switch` | One compact build view instead of the log wall, package diff, sudo only for activation |
| `sudo nixos-rebuild boot / test` | `nh os boot` / `nh os test` | Same |
| `nixos-rebuild build` + diff by hand | `nh os build` | Builds, prints what would change, activates nothing |
| `sudo darwin-rebuild switch --flake .` | `nh darwin switch` | Same as `nh os` |
| `home-manager switch --flake .` | `nh home switch` | No `home-manager` CLI needed |
| `nix flake update` + switch | `nh os switch -u` | One step; `-U nixpkgs` updates one input |
| `sudo nix-collect-garbage -d` | `nh clean all` (`nic`) | Also drops stale gcroots (`result` links, direnv); keeps the current generation |

Useful flags: `-a` ask before activating, `-n` dry run, `--diff never` skip the diff.
`nh clean all -k 3 -K 7d` keeps the last 3 generations and everything from the past week; `--optimise` dedupes the store afterwards.

## Build output — nom

Same speed as nix, but a live tree of what is built and downloaded, with times, instead of raw logs.

| Instead of | Use |
| :--- | :--- |
| `nix build` / `nix shell` / `nix develop` | `nom build` / `nom shell` / `nom develop` |
| `nix-build` / `nix-shell` | `nom-build` / `nom-shell` (`ni`, `ns` and the `cd` hook already do) |
| any other nix command | `nix flake check --log-format internal-json -v \|& nom --json` |

## What changed — nvd

```sh
nvd diff /run/booted-system /run/current-system   # since boot
nvd history -p /nix/var/nix/profiles/system      # every generation, diff to the previous one
nvd list -r /run/current-system 'fire*'           # packages of the system, by glob
```

## Search — nix-search-tv, nh

`nq [query]` — fuzzy search of nixpkgs, NixOS and Home Manager options with a preview (version, description, option type and default). Uses a cached index, so no `nix search` evaluation of all of nixpkgs.<br>
`nh search <query>` — packages from search.nixos.org, nothing evaluated locally.

## Hashes — nurl

Instead of `lib.fakeHash` -> rebuild -> copy hash from the error, or `nix-prefetch-git` + parsing:

```sh
nurl https://github.com/owner/repo           # newest commit: full fetchFromGitHub { ... }
nurl https://github.com/owner/repo v1.2.3    # a tag or rev
nurl https://github.com/owner/repo v1.2.3 -H # hash only
nurl https://github.com/owner/repo -a sparseCheckout '[ "dir" ]'   # extra fetcher args
nurl -e '(import <nixpkgs> { }).hello.src'   # hash of any fixed-output derivation
```

molnixos uses it in `modules/nixos/desktop/*-latest-hash.sh`.
