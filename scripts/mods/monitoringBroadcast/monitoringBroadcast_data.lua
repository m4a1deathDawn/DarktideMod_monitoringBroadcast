local mod = get_mod("monitoringBroadcast")

return {
    name = mod:localize("mod_name"),
    description = mod:localize("mod_description"),
    is_togglable = true,
    options = {
        widgets = {
            {
                setting_id = "group_debug",
                type = "group",
                sub_widgets = {
                    {
                        setting_id = "enable_debug_mode",
                        type = "checkbox",
                        default_value = false,
                    },
                }
            },
            {
                setting_id = "group_crates",
                type = "group",
                sub_widgets = {
                    {
                        setting_id = "enable_crate_alert",
                        type = "checkbox",
                        default_value = true,
                    },
                    {
                        setting_id = "crate_color_r",
                        type = "numeric",
                        default_value = 255,
                        range = {0, 255},
                    },
                    {
                        setting_id = "crate_color_g",
                        type = "numeric",
                        default_value = 255,
                        range = {0, 255},
                    },
                    {
                        setting_id = "crate_color_b",
                        type = "numeric",
                        default_value = 0,
                        range = {0, 255},
                    },
                }
            },
            {
                setting_id = "group_ammo",
                type = "group",
                sub_widgets = {
                    {
                        setting_id = "enable_ammo_alert",
                        type = "checkbox",
                        default_value = true,
                    },
                    {
                        setting_id = "ammo_color_r",
                        type = "numeric",
                        default_value = 255,
                        range = {0, 255},
                    },
                    {
                        setting_id = "ammo_color_g",
                        type = "numeric",
                        default_value = 165,
                        range = {0, 255},
                    },
                    {
                        setting_id = "ammo_color_b",
                        type = "numeric",
                        default_value = 0,
                        range = {0, 255},
                    },
                }
            },
            {
                setting_id = "group_health",
                type = "group",
                sub_widgets = {
                    {
                        setting_id = "enable_health_alert",
                        type = "checkbox",
                        default_value = true,
                    },
                    {
                        setting_id = "health_color_r",
                        type = "numeric",
                        default_value = 255,
                        range = {0, 255},
                    },
                    {
                        setting_id = "health_color_g",
                        type = "numeric",
                        default_value = 0,
                        range = {0, 255},
                    },
                    {
                        setting_id = "health_color_b",
                        type = "numeric",
                        default_value = 0,
                        range = {0, 255},
                    },
                }
            },
            {
                setting_id = "group_ammo_pickup",
                type = "group",
                sub_widgets = {
                    {
                        setting_id = "enable_ammo_pickup_alert",
                        type = "checkbox",
                        default_value = true,
                    },
                    {
                        setting_id = "ammo_pickup_color_r",
                        type = "numeric",
                        default_value = 0,
                        range = {0, 255},
                    },
                    {
                        setting_id = "ammo_pickup_color_g",
                        type = "numeric",
                        default_value = 255,
                        range = {0, 255},
                    },
                    {
                        setting_id = "ammo_pickup_color_b",
                        type = "numeric",
                        default_value = 255,
                        range = {0, 255},
                    },
                }
            },
            {
                setting_id = "group_ability_stats",
                type = "group",
                sub_widgets = {
                    {
                        setting_id = "ability_stats_enabled",
                        type = "checkbox",
                        default_value = true,
                    },
                    {
                        setting_id = "ability_stats_x_percent",
                        type = "numeric",
                        default_value = 2,
                        range = {0, 100},
                    },
                    {
                        setting_id = "ability_stats_y_percent",
                        type = "numeric",
                        default_value = 20,
                        range = {0, 100},
                    },
                    {
                        setting_id = "ability_stats_scale",
                        type = "numeric",
                        default_value = 100,
                        range = {50, 200},
                    },
                }
            }
        }
    }
}
