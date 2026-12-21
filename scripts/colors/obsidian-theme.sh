#!/usr/bin/env sh
# Noctalia user template "obsidian-theme" (config/noctalia-v5.toml): prints
# where theme.css goes in every vault and writes the theme's manifest.json,
# so "Noctalia" shows up in Settings -> Appearance -> Themes next to Default.
# Vaults: obsidian.json, kept current by Obsidian itself.
cfg="${XDG_CONFIG_HOME:-$HOME/.config}/obsidian/obsidian.json"
[ -f "$cfg" ] || exit 0

jq -r '.vaults[].path' "$cfg" | while IFS= read -r vault; do
  o="$vault/.obsidian"
  [ -d "$o" ] || continue
  mkdir -p "$o/themes/Noctalia"
  [ -f "$o/themes/Noctalia/manifest.json" ] ||
    echo '{"name":"Noctalia","version":"1.0.0","minAppVersion":"1.0.0","author":"Noctalia"}' > "$o/themes/Noctalia/manifest.json"

  # Old community "obsidian" snippet recolored every theme, Default too.
  if [ -f "$o/snippets/noctalia.css" ]; then
    rm -f "$o/snippets/noctalia.css"
    [ -f "$o/appearance.json" ] &&
      jq '.enabledCssSnippets -= ["noctalia"]' "$o/appearance.json" > "$o/appearance.json.tmp" &&
      mv "$o/appearance.json.tmp" "$o/appearance.json"
  fi

  echo "$o/themes/Noctalia/theme.css"
done
