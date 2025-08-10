-- Minimal info-beamer (hosted) package to show a value from a JSON asset centered on screen.
--
-- Files watched:
--  - data.json: expected to contain { "value": <string|number> }
--  - font.ttf: TTF/OTF font used to render the text
--
-- How it works:
--  - The package uses util.file_watch to auto-reload when data.json changes.
--  - The font is (re)loaded on startup and when font.ttf changes.
--  - The value is rendered centered on a black background.

local json = require "json"
local util = require "util"

local WIDTH, HEIGHT = sys.get_extents()
local function update_extents()
    WIDTH, HEIGHT = sys.get_extents()
end

-- Appearance settings
local BG = {0, 0, 0}
local FG = {1, 1, 1}
local FONT_SIZE = 160 -- can be overridden by config.json
local VALUE_KEY = "value" -- can be overridden by config.json

-- Current state
local current_value = ""

-- Font handling
local font
local function try_load_font()
    local ok, result = pcall(resource.load_font, "font.ttf")
    if ok then
        font = result
        print("[font] loaded font.ttf")
    else
        font = nil
        print("[font] failed to load font.ttf:", result)
    end
end

try_load_font()

-- If util.resource_watch is available (hosted), reload font on change
if util.resource_watch then
    util.resource_watch("font.ttf", function()
        try_load_font()
    end)
end

-- Watch JSON data file for changes
util.file_watch("data.json", function(raw)
    local ok, parsed = pcall(json.decode, raw)
    if not ok or type(parsed) ~= "table" then
        print("[json] invalid JSON in data.json:", parsed)
        return
    end
    local v = parsed[VALUE_KEY]
    if v == nil then
        current_value = ""
    else
        current_value = tostring(v)
    end
end)

-- Watch package configuration (provided by Hosted as config.json)
util.file_watch("config.json", function(raw)
    local ok, cfg = pcall(json.decode, raw)
    if not ok or type(cfg) ~= "table" then
        print("[config] invalid JSON in config.json:", cfg)
        return
    end
    -- Colors can arrive as 0-255 RGBA arrays in Hosted UI; convert to 0..1 RGB
    local function to_rgb(tbl)
        if type(tbl) == "table" and #tbl >= 3 then
            return { (tbl[1] or 0)/255, (tbl[2] or 0)/255, (tbl[3] or 0)/255 }
        end
        return nil
    end
    if cfg.background then
        BG = to_rgb(cfg.background) or BG
    end
    if cfg.foreground then
        FG = to_rgb(cfg.foreground) or FG
    end
    if cfg.font_size and tonumber(cfg.font_size) then
        FONT_SIZE = tonumber(cfg.font_size)
    end
    if cfg.key and type(cfg.key) == "string" and #cfg.key > 0 then
        VALUE_KEY = cfg.key
    end
end)

function node.render()
    update_extents()
    gl.clear(BG[1], BG[2], BG[3], 1)

    if not font then
        -- No font available yet; nothing to render
        return
    end

    local text = current_value or ""
    local size = FONT_SIZE
    local text_w = font:width(text, size)

    local x = (WIDTH - text_w) / 2
    local y = (HEIGHT - size) / 2

    font:write(x, y, text, size, FG[1], FG[2], FG[3], 1)
end
