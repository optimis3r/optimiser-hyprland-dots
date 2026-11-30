local root = assert(debug.getinfo(1, "S").source:match("^@(.+)/[^/]+$"))
local home = os.getenv("HOME")
local config = (os.getenv("XDG_CONFIG_HOME") or home .. "/.config") .. "/vesper/"
local nested = os.getenv("VESPER_NESTED") == "1"
local function setting(name)
    local file = io.open(config .. name)
    if not file then return nil end
    local value = file:read("l")
    file:close()
    return value
end

local theme = nested and os.getenv("VESPER_THEME") or setting("theme")
local variants = {infernum=true, sanguine=true, overgrowth=true, icarus=true}
if not variants[theme] then theme = "vesper" end
local variant = theme == "vesper" and root or root .. "/themes/" .. theme
local reduced = nested and os.getenv("VESPER_REDUCED_MOTION") == "1" or not nested and setting("motion") == "reduced"
local style = variant == root and {} or assert(loadfile(variant .. "/style.lua"))()

local function quote(value)
    return "'" .. value:gsub("'", "'\\''") .. "'"
end

vesper_ipc = assert(loadfile(root .. "/desktop/ipc.lua"))()
assert(loadfile(root .. "/desktop/bindings.lua"))(root)
local runner = quote(root .. "/bin/vesper")
vesper_move_tab = assert(loadfile(root .. "/desktop/overview.lua"))()
hl.env("VESPER_ROOT", root)
hl.env("VESPER_THEME", theme)
hl.env("VESPER_THEME_DIR", variant)
-- Empty lets GTK follow the current settings even after reloading an older session.
hl.env("GTK_THEME", "", not nested)
hl.env("XCURSOR_THEME", "Vesper-Plus")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_THEME", "Vesper-Plus")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("PATH", root .. "/bin/apps:" .. (os.getenv("PATH") or "/usr/bin"))
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
hl.config({
    general = {
        layout = "dwindle",
        gaps_in = style.gaps_in or 8,
        gaps_out = style.gaps_out or 16,
        border_size = style.border_size or 1,
        resize_on_border = true,
        col = {
            active_border = style.active or "rgba(ced2ddff)",
            inactive_border = style.inactive or "rgba(474a51ff)",
        },
    },
    decoration = {
        rounding = style.rounding or 12,
        shadow = { enabled = true, range = 20, render_power = 3, color = "rgba(040306c4)" },
        blur = { enabled = true, size = style.blur_size or 5, passes = style.blur_passes or 2, vibrancy = 0, new_optimizations = true },
    },
    group = {
        col = { border_active = style.active or "rgba(ced2ddff)", border_inactive = style.inactive or "rgba(474a51ff)" },
        groupbar = {
            col = { active = style.active or "rgba(ced2ddff)", inactive = style.inactive or "rgba(474a51ff)" },
            text_color = "rgba(ecebefff)", font_family = "Adwaita Sans", font_size = 11,
            disable_when_only = true,
        },
    },
    dwindle = { preserve_split = true },
    binds = { workspace_back_and_forth = 1 },
    gestures = { workspace_swipe_distance = 320 },
    input = {
        follow_mouse = 1,
        sensitivity = 0.30,
        repeat_delay = 320,
        repeat_rate = 38,
        touchpad = { natural_scroll = true },
    },
    misc = { disable_hyprland_logo = true, disable_splash_rendering = true },
})
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

hl.curve("vesper_arrive", { type = "bezier", points = style.arrive or { { 0.21, 0.83 }, { 0.27, 1 } } })
hl.curve("vesper_leave", { type = "bezier", points = { { 0.4, 0 }, { 0.75, 0.74 } } })
hl.curve("vesper_travel", { type = "bezier", points = { { 0.32, 0.06 }, { 0.2, 1 } } })
hl.curve("vesper_reflow", { type = "spring", mass = 1, stiffness = style.stiffness or 285, damping = style.damping or 34 })

local function motion(leaf, ms, curve, style)
    hl.animation({ leaf = leaf, enabled = true, speed = ms / 100, bezier = "vesper_" .. curve, style = style })
end
local transition_extension_ms = 250
local window_in_ms = (style.open_ms or 225) + transition_extension_ms
local window_out_ms = (style.close_ms or 160) + transition_extension_ms
local workspace_ms = style.workspace_ms or 190

motion("global", 180, "arrive")
motion("border", 145, "arrive")
hl.animation({ leaf = "borderangle", enabled = false })
motion("fade", 165, "arrive")
motion("fadeIn", reduced and 115 or window_in_ms, "arrive")
motion("fadeOut", reduced and 95 or window_out_ms, reduced and "leave" or "travel")
motion("fadeLayersIn", 170, "arrive")
motion("fadeLayersOut", 125, "leave")
motion("layersIn", 245, "arrive", reduced and "fade" or "slide")
motion("layersOut", 160, "leave", reduced and "fade" or "slide")
for _, leaf in ipairs({ "workspaces", "workspacesIn", "workspacesOut" }) do
    motion(leaf, reduced and 135 or workspace_ms, "travel", "fade")
end
for _, leaf in ipairs({ "specialWorkspace", "specialWorkspaceIn", "specialWorkspaceOut" }) do
    motion(leaf, reduced and 135 or workspace_ms, "travel", "fade")
end
if reduced then
    for _, leaf in ipairs({ "windows", "windowsIn", "windowsOut", "windowsMove" }) do
        hl.animation({ leaf = leaf, enabled = false })
    end
else
    motion("windowsIn", window_in_ms, "arrive", style.open or "popin 94%")
    motion("windowsOut", window_out_ms, "travel", style.close or "popin 96%")
    hl.animation({ leaf = "windowsMove", enabled = true, speed = 2.5, spring = "vesper_reflow" })
end

hl.layer_rule({ name = "vesper-wallpaper", match = { namespace = "awww-daemonvesper" }, no_anim = true })
hl.layer_rule({ name = "vesper-screenshot", match = { namespace = "(vesper-screenshot|selection)" }, no_anim = true })
hl.layer_rule({ name = "vesper-auth-reveal", match = { namespace = "vesper-auth-reveal" }, no_anim = true })
hl.layer_rule({ name = "vesper-launcher", match = { namespace = "rofi" },
    animation = reduced and "fade" or (style.launcher or "popin 99%"), blur = true, ignore_alpha = 0.12 })
hl.layer_rule({ name = "vesper-notifications", match = { namespace = "swaync-control-center" },
    animation = reduced and "fade" or "slide right", blur = true, ignore_alpha = 0.12 })
hl.layer_rule({ name = "vesper-bar", match = { namespace = "vesper-waybar" },
    animation = reduced and "fade" or "slide top", blur = false, blur_popups = true })
hl.layer_rule({ name = "vesper-popup", match = { namespace = "(vesper-popup|vesper-overview)" },
    no_anim = true, blur = true, ignore_alpha = 0.12 })
hl.layer_rule({ name = "vesper-material", match = { namespace = "vesper-material" }, no_anim = true, no_screen_share = true })
hl.layer_rule({ name = "vesper-overview-capture", match = { namespace = "vesper-overview" }, no_screen_share = true })
hl.window_rule({ name = "vesper-settings", match = { class = "(nm-connection-editor|blueman-manager|org[.]pulseaudio[.]pavucontrol|pavucontrol|io[.]local[.]NitroControl[.]Popup)" },
    float = true, center = true })
hl.window_rule({ name = "vesper-dialogs", match = { modal = true }, float = true, center = true })
hl.layer_rule({ name = "vesper-power", match = { namespace = "logout_dialog" }, animation = "fade" })
hl.on("hyprland.start", function()
    hl.exec_cmd(runner .. " session")
    hl.exec_cmd(runner .. " wallpaper-session")
    if not nested then hl.exec_cmd(runner .. " services") end
end)
if nested then
    hl.on("monitor.removed", function()
        hl.dispatch(hl.dsp.exit())
    end)
end
