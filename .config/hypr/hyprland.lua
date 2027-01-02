local blue     = "rgb(89b4fa)"
local surface2 = "rgb(585b70)"

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

local terminal    = "kitty"
local fileManager = "thunar"
local menu        = "tofi-drun --drun-launch=true"
local browser     = "firefox"
local powermenu   = "powermenu-tofi"

hl.on("hyprland.start", function()
    hl.exec_cmd("hyprctl setcursor catppuccin-mocha-dark-cursors 18")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("waybar")
    hl.exec_cmd("nm-applet")
    hl.exec_cmd("mako")
    hl.exec_cmd("swayosd-server")
    hl.exec_cmd("wl-paste --watch cliphist store")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface color-scheme prefer-dark")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface gtk-theme 'catppuccin-mocha-blue-standard+default'")
end)

hl.env("XCURSOR_SIZE", "18")
hl.env("HYPRCURSOR_SIZE", "18")

hl.config({
    general = {
        gaps_in = 4,
        gaps_out = 8,
        border_size = 2,
        col = { active_border = blue, inactive_border = surface2 },
        resize_on_border = false,
        allow_tearing = false,
        layout = "master",
    },
    decoration = { rounding = 4 },
    animations = { enabled = true },
    master = { new_status = "slave", new_on_top = true, mfact = 0.60 },
    misc = { disable_hyprland_logo = true },
    xwayland = { force_zero_scaling = true },
    input = {
        kb_layout = "br",
        kb_variant = "abnt2",
        follow_mouse = 1,
        touchpad = { natural_scroll = true },
    },
})

local function curve(name, x1, y1, x2, y2)
    hl.curve(name, { type = "bezier", points = { { x1, y1 }, { x2, y2 } } })
end
curve("wind", 0.05, 0.9, 0.1, 1.05)
curve("winIn", 0.1, 1.1, 0.1, 1.1)
curve("winOut", 0.3, -0.3, 0, 1)
curve("liner", 1, 1, 1, 1)
curve("overshot", 0.05, 0.9, 0.1, 1.05)
curve("smoothOut", 0.5, 0, 0.99, 0.99)

local function anim(leaf, speed, bezier, style)
    hl.animation({ leaf = leaf, enabled = true, speed = speed, bezier = bezier, style = style })
end
anim("windows", 6, "wind", "slide")
anim("windowsIn", 5, "winIn", "slide")
anim("windowsOut", 3, "smoothOut", "slide")
anim("windowsMove", 5, "wind", "slide")
anim("border", 1, "liner")
anim("borderangle", 100, "liner", "loop")
anim("fade", 3, "smoothOut")
anim("workspaces", 5, "overshot")
anim("workspacesIn", 5, "winIn", "slide")
anim("workspacesOut", 5, "winOut", "slide")

hl.device({ name = "compx-2.4g-wireless-receiver", kb_layout = "us", kb_variant = "" })
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

local mod = "SUPER"
local shift = mod .. " + SHIFT"
local function run(keys, cmd, opts) hl.bind(keys, hl.dsp.exec_cmd(cmd), opts) end

hl.bind(mod .. " + Q", hl.dsp.window.close())
run(mod .. " + W", browser)
run(mod .. " + E", fileManager)
run(mod .. " + SPACE", menu)
run(mod .. " + RETURN", terminal)
run(mod .. " + M", powermenu)
run(mod .. " + V", "cliphist list | tofi | cliphist decode | wl-copy")

run(mod .. " + S", "hyprshot -m region --clipboard-only")
run(shift .. " + S", "hyprshot -m output --clipboard-only")
run("PRINT", "hyprshot -m region -- satty -f")
run("SHIFT + PRINT", "hyprshot -m output -- swayimg")

for key, dir in pairs({ H = "left", L = "right", K = "up", J = "down" }) do
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ direction = dir }))
end

for i = 1, 10 do
    local key = i % 10
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(shift .. " + " .. key, hl.dsp.window.move({ workspace = i }))
end

hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
hl.bind(mod .. " + TAB", hl.dsp.layout("swapwithmaster"))

local media = { locked = true, repeating = true }
run("XF86AudioRaiseVolume", "swayosd-client --output-volume raise", media)
run("XF86AudioLowerVolume", "swayosd-client --output-volume lower", media)
run("XF86AudioMute", "swayosd-client --output-volume mute-toggle", media)
run("XF86AudioMicMute", "swayosd-client --input-volume mute-toggle", media)
run("XF86MonBrightnessUp", "swayosd-client --brightness raise", media)
run("XF86MonBrightnessDown", "swayosd-client --brightness lower", media)

local function rule(name, match, effects)
    effects.name, effects.match = name, match
    hl.window_rule(effects)
end
rule("suppress-maximize", { class = ".*" }, { suppress_event = "maximize" })
rule("fix-xwayland-drags",
    { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    { no_focus = true })
-- Toolbox reposiciona a própria janela depois de abrir, então movemos logo em seguida
hl.on("window.open", function(w)
    if w.class ~= "jetbrains-toolbox" then return end
    local selector = "address:" .. w.address
    hl.timer(function()
        local win = hl.get_window(selector)
        if win then
            -- encostado à direita, com 8px de margem
            local mon = win.monitor
            local x = math.floor(mon.position.x + mon.width / mon.scale - win.size.x - 8)
            hl.dispatch(hl.dsp.window.move({ x = x, y = mon.position.y + 42, window = selector }))
        end
    end, { timeout = 50, type = "oneshot" })
end)
-- Workspaces por aplicação
local workspaces = {
    { "1", "kitty" },
    { "2", "firefox" },
    { "3", "orca-ide" },
    { "4", "jetbrains-(idea|webstorm|pycharm|goland|clion|rustrover|datagrip|dataspell|rider|phpstorm|rubymine|studio).*" },
    { "5", "org\\.mozilla\\.Thunderbird|thunderbird|[Tt]hunar|org\\.bleachbit\\.BleachBit" },
}
local known = { "jetbrains-toolbox" }
for _, item in ipairs(workspaces) do
    rule("ws-" .. item[1], { class = "^(" .. item[2] .. ")$" }, { workspace = item[1] })
    table.insert(known, item[2])
end
-- o resto vai para o 6 (janelas flutuantes, como diálogos, ficam onde abriram)
rule("ws-others", { class = "negative:^(" .. table.concat(known, "|") .. ")$", float = false }, { workspace = "6" })
rule("firefox-float", { class = "firefox", float = true }, { size = { "monitor_w * 0.6", "monitor_h * 0.6" } })
