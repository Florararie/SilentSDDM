Personal modification of [SilentSDDM](https://github.com/uiriansan/SilentSDDM) to add a theme I like.

See [README](https://github.com/Florararie/SilentSDDM/blob/main/README.md) on [main](https://github.com/Florararie/SilentSDDM/blob/main) for proper install instructions. The install script here is far more minimal.

---

Further SDDM changes for my own liking.

`/etc/sddm.conf.d/10-wayland.conf` - changer SDDM compositor to Hyprland

```conf
[General]
DisplayServer=wayland
GreeterEnvironment=QT_WAYLAND_SHELL_INTEGRATION=layer-shell

[Wayland]
CompositorCommand=start-hyprland -- -c /var/lib/sddm/.config/hypr/hyprland.lua
```

`/var/lib/sddm/.config/hypr/hyprland.lua` - Customized config (derived from my Hyprland dots repo)

```lua
-- ==========================================
-- 1. CURSOR & ENVIRONMENT
-- ==========================================
hl.env("HYPRCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("XCURSOR_SIZE", "24")

-- ==========================================
-- 2. MONITORS
-- ==========================================
hl.monitor({
    output = "DP-2",
    mode = "2560x1440@180",
    position = "0x0",
    scale = 1,
    bitdepth = 10,

    sdrbrightness = 1.3,
    sdrsaturation = 0.95,
})

hl.monitor({
    output = "HDMI-A-1",
    mode = "1920x1080@120",
    position = "2560x-240",
    scale = 1,
    transform = 1,
    disabled = false,
})

-- ==========================================
-- 3. GENERAL, INPUT, CURSOR & RENDER
-- ==========================================
hl.config({
    general = {
        allow_tearing = false,
        gaps_in = 5,
        gaps_out = 18,
        border_size = 6,
        col = {
            active_border   = { colors = { "rgba(d699b6ff)", "rgba(a79ad4ff)" }, angle = 45 },
            inactive_border = "rgba(3d3d4daa)",
        },
        layout = "dwindle",
    },

    input = {
        kb_layout     = "us",
        follow_mouse  = 1,
        sensitivity   = 0,
        accel_profile = "flat", -- Matches your desktop mouse feel at login
    },

    cursor = {
        default_monitor = "DP-2",
    },

    render = {
        direct_scanout = 0,
        cm_enabled     = true,
        cm_auto_hdr    = 0,
    },

    ecosystem = {
        no_donation_nag = true,
        no_update_news  = true,
    },

    misc = {
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        force_default_wallpaper  = 0,
    },
})

-- ==========================================
-- 4. VISUALS & ANIMATIONS
-- ==========================================
hl.config({
    decoration = {
        rounding       = 8,
        rounding_power = 4.0,

        active_opacity   = 1.0,
        inactive_opacity = 0.88,
        dim_inactive     = true,
        dim_strength     = 0.15,

        shadow = {
            enabled        = true,
            range          = 80,
            render_power   = 3,
            color          = "rgba(000000cc)",
            color_inactive = "rgba(00000088)",
            offset         = "0 4",
            scale          = 0.98,
        },

        glow = {
            enabled        = true,
            range          = 15,
            render_power   = 3,
            color          = "rgba(0d0d1aee)",
            color_inactive = "rgba(0d0d1a88)",
        },

        blur = {
            enabled           = true,
            xray              = true,
            size              = 8,
            passes            = 3,
            noise             = 0.08,
            contrast          = 0.9,
            brightness        = 0.85,
            vibrancy          = 0.22,
            vibrancy_darkness = 0.3,
            new_optimizations = true,
            popups            = true,
            variant           = "heat_shimmer",
            heat_shimmer      = { speed = 2.0 },
        },
    },

    animations = {
        enabled = true,
    },
})

hl.curve("windowBounce",    { type = "spring", mass = 1, stiffness = 350, dampening = 24 })
hl.curve("windowMove",      { type = "spring", mass = 1, stiffness = 350, dampening = 37 })
hl.curve("workspaceBounce", { type = "spring", mass = 1, stiffness = 250, dampening = 22 })
hl.curve("easeIn",  { type = "bezier", points = { {0.49, 0.04}, {0.98, 1.06} } })
hl.curve("easeOut", { type = "bezier", points = { {0.00, 0.33}, {0.31, 1.23} } })
hl.curve("linear",  { type = "bezier", points = { {0.00, 0.00}, {1.00, 1.00} } })

hl.animation({ leaf = "windowsIn",     enabled = true, speed = 1, spring = "windowBounce", style = "popin 60%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 1, spring = "windowBounce", style = "popin 90%" })
hl.animation({ leaf = "windowsMove",   enabled = true, speed = 1, spring = "windowMove" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 3, bezier = "easeOut", style = "popin 90%" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 3, bezier = "easeIn",  style = "popin 90%" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 3, bezier = "easeOut" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 3, bezier = "easeIn" })
hl.animation({ leaf = "fadeSwitch",    enabled = true, speed = 3, bezier = "easeIn" })
hl.animation({ leaf = "fadeShadow",    enabled = true, speed = 3, bezier = "easeIn" })
hl.animation({ leaf = "fadeDim",       enabled = true, speed = 5, bezier = "easeOut" })
hl.animation({ leaf = "fadePopupsIn",  enabled = true, speed = 3, bezier = "easeOut" })
hl.animation({ leaf = "fadePopupsOut", enabled = true, speed = 3, bezier = "easeIn" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 3, bezier = "easeOut" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 3, bezier = "easeIn" })
hl.animation({ leaf = "fadeDpms",      enabled = true, speed = 3, bezier = "easeOut" })
hl.animation({ leaf = "border",        enabled = true, speed = 4, bezier = "easeIn" })
hl.animation({ leaf = "borderangle",   enabled = true, speed = 50, bezier = "linear", style = "loop" })

-- ==========================================
-- 5. STARTUP FOCUS & CURSOR
-- ==========================================
hl.on("hyprland.start", function()
    hl.dispatch(hl.dsp.focus({ monitor = "DP-2" }))
    hl.exec_cmd("hyprctl setcursor Bibata-Modern-Classic 24")
end)
```

Ensure SDDM owns its configs

```fish
sudo chown -R sddm:sddm /var/lib/sddm/.config
```
