-- hyprconfig (lua edition) - made for MolniOS.
-- Most of the comments are cut, find them in monolithic edition.

-- 1. Resolve your $MOLNIOS_DIR and $conf variables dynamically
local home = os.getenv("HOME")
local l_path = os.getenv("MOLNIOS_DIR") or (home .. "/.local/share/molnios")
local conf = l_path .. "/config/"

-- 2. Tell Lua to look for modules in $conf/hyprland/modules
package.path = package.path .. ";" .. conf .. "hyprland/modules/?.lua"

-- 3. Expose global variables for other modules.
_G.dir = l_path
_G.conf = conf
_G.scripts = l_path .. "/scripts/"
_G.conf_mono = conf .. "/hyprland-monolithic/"
_G.conf_lua = conf .. "/hyprland/"

-- 4. Load your modules sequentially.
-- You can use require("folder.luafile") too.

-- Mandatory for work.
require("custom-theme")
require("env")
require("variables")

-- Other modules.
require("animations")
require("binds")
require("input")
require("layout")
require("misc")
require("monitors")
require("rules")
require("autostart")
require("theme")
require("visual")

-- Hyprmod's module.
require("hyprland-gui")

-- Plugins.
require("hyprglass")
require("hypr3d")

-- Noctalia's palette, written to ~/.config/hypr/noctalia.lua by its "hyprland" builtin template.
-- The file only defines apply_theme() and returns it, so nothing happened until
-- something called it - that is why theme changes never reached the borders. Loaded last so it wins over theme.lua's fallbacks.
local noctalia_theme = io.open(home .. "/.config/hypr/noctalia.lua")
if noctalia_theme then
    noctalia_theme:close()
    local ok, mod = pcall(dofile, home .. "/.config/hypr/noctalia.lua")
    if ok and type(mod) == "table" and mod.apply_theme then mod.apply_theme() end
end