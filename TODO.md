### Now
- Decide: delete unreferenced scripts (no config, script or nix module calls them):
  - `scripts/debug/obashfuscator.sh`, `scripts/debug/test-fonts.sh`
  - `scripts/lock/playr.sh` (hyprlock uses `hyprsong.sh`)
  - `scripts/menu/test-defaults.sh`, `scripts/menu/test-yad.sh`, `scripts/radio/test-radio.sh`
  - `scripts/monitor/tlp-status.sh` (TLP off, power-profiles-daemon on)
  - `scripts/rofi/gta_sa.sh`, `scripts/switcher/niri-cycle.sh`, `scripts/wifi.sh`
  - `scripts/disk-mounter.sh` - standalone tool, installer README links it. Keep?
- Menu internals: menus stored as `\x1E`-joined strings -> bash namerefs; `cmd:` actions run through `eval`.

### Later
- Rofi animations in Niri.
- SwayNC blur when Niri supports it.
- Switch `.ini` config to `.lua` once ly 1.6 is released. Pay attention that `.ini` uses `null` while `.lua` uses `nil`.