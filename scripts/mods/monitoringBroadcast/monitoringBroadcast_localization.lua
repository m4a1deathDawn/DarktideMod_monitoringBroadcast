local mod = get_mod("monitoringBroadcast")

return {
    mod_name = {
        en = "Monitoring & Broadcast",
        ["zh-cn"] = "监测播报",
    },
    mod_description = {
        en = "Announces deployables in chat. Tracks low ammo (10%) and team low health (50%). Displays skill and grenade usage stats.",
        ["zh-cn"] = "监控放置医疗箱和弹药箱，并在聊天发送高亮提示。同时监控玩家低弹药和全队低血量状态。显示技能和手雷使用次数统计。",
    },

    -- 分组标题
    group_crates = {
        en = "Deployable Alert Settings",
        ["zh-cn"] = "医疗箱与弹药箱提示设置",
    },
    group_ammo = {
        en = "Low Ammo Alert Settings",
        ["zh-cn"] = "低弹药警告设置",
    },
    group_health = {
        en = "Low Health Alert Settings",
        ["zh-cn"] = "低血量警告设置",
    },
    group_debug = {
        en = "Debug Settings",
        ["zh-cn"] = "调试设置",
    },
    group_ammo_pickup = {
        en = "Ammo Pickup Alert Settings",
        ["zh-cn"] = "弹药箱拾取提示设置",
    },

    -- 弹药箱拾取
    enable_ammo_pickup_alert = {
        en = "Enable Ammo Pickup Alerts",
        ["zh-cn"] = "启用弹药箱拾取提示",
    },
    enable_ammo_pickup_alert_description = {
        en = "Announce in chat when a player picks up ammo from an ammo crate.",
        ["zh-cn"] = "开启后，当玩家从弹药箱拾取弹药时在聊天区提示。",
    },
    ammo_pickup_color_r = { en = "Ammo Pickup Alert Color (Red)", ["zh-cn"] = "弹药箱拾取提示颜色 (红 / R)", },
    ammo_pickup_color_r_description = { en = "0-255", ["zh-cn"] = "{#color(255,0,0)}调整此颜色会改变实际提示效果{#reset()}", },
    ammo_pickup_color_g = { en = "Ammo Pickup Alert Color (Green)", ["zh-cn"] = "弹药箱拾取提示颜色 (绿 / G)", },
    ammo_pickup_color_g_description = { en = "0-255", ["zh-cn"] = "{#color(0,255,0)}调整此颜色会改变实际提示效果{#reset()}", },
    ammo_pickup_color_b = { en = "Ammo Pickup Alert Color (Blue)", ["zh-cn"] = "弹药箱拾取提示颜色 (蓝 / B)", },
    ammo_pickup_color_b_description = { en = "0-255", ["zh-cn"] = "{#color(0,0,255)}调整此颜色会改变实际提示效果{#reset()}", },

    -- 调试
    enable_debug_mode = {
        en = "Enable Debug Mode",
        ["zh-cn"] = "启用调试模式",
    },
    enable_debug_mode_description = {
        en = "When enabled, all monitor messages will also be output to the local chat box for debugging. Works in solo training grounds.",
        ["zh-cn"] = "开启后，模组监控发送的所有信息会同时在本地聊天框中输出，方便调试。单人训练场下也能看到。",
    },

    -- 部署物
    enable_crate_alert = {
        en = "Enable Deployable Alerts",
        ["zh-cn"] = "启用部署物提示",
    },
    enable_crate_alert_description = {
        en = "Announce in chat when a player places a medical or ammo crate.",
        ["zh-cn"] = "开启后，当玩家放置医疗箱或弹药箱时在聊天区提示。",
    },
    crate_color_r = { en = "Crate Alert Color (Red)", ["zh-cn"] = "部署物提示颜色 (红 / R)", },
    crate_color_r_description = { en = "0-255", ["zh-cn"] = "{#color(255,0,0)}调整此颜色会改变实际提示效果{#reset()}", },
    crate_color_g = { en = "Crate Alert Color (Green)", ["zh-cn"] = "部署物提示颜色 (绿 / G)", },
    crate_color_g_description = { en = "0-255", ["zh-cn"] = "{#color(0,255,0)}调整此颜色会改变实际提示效果{#reset()}", },
    crate_color_b = { en = "Crate Alert Color (Blue)", ["zh-cn"] = "部署物提示颜色 (蓝 / B)", },
    crate_color_b_description = { en = "0-255", ["zh-cn"] = "{#color(0,0,255)}调整此颜色会改变实际提示效果{#reset()}", },

    -- 弹药
    enable_ammo_alert = {
        en = "Enable Low Ammo Alerts",
        ["zh-cn"] = "启用低弹药警告",
    },
    enable_ammo_alert_description = {
        en = "Announce in chat when a player's ammo falls below 10%.",
        ["zh-cn"] = "开启后，当玩家弹药降至10%以下时在聊天区发出警告。",
    },
    ammo_color_r = { en = "Ammo Alert Color (Red)", ["zh-cn"] = "弹药警告颜色 (红 / R)", },
    ammo_color_r_description = { en = "0-255", ["zh-cn"] = "{#color(255,0,0)}调整此颜色会改变实际提示效果{#reset()}", },
    ammo_color_g = { en = "Ammo Alert Color (Green)", ["zh-cn"] = "弹药警告颜色 (绿 / G)", },
    ammo_color_g_description = { en = "0-255", ["zh-cn"] = "{#color(0,255,0)}调整此颜色会改变实际提示效果{#reset()}", },
    ammo_color_b = { en = "Ammo Alert Color (Blue)", ["zh-cn"] = "弹药警告颜色 (蓝 / B)", },
    ammo_color_b_description = { en = "0-255", ["zh-cn"] = "{#color(0,0,255)}调整此颜色会改变实际提示效果{#reset()}", },

    -- 血量
    enable_health_alert = {
        en = "Enable Team Low Health Alerts",
        ["zh-cn"] = "启用全队低血量警告",
    },
    enable_health_alert_description = {
        en = "Announce in chat when the entire team's health falls below 50%.",
        ["zh-cn"] = "开启后，当全队存活玩家的血量均降至50%以下时发出警告。",
    },
    health_color_r = { en = "Health Alert Color (Red)", ["zh-cn"] = "血量警告颜色 (红 / R)", },
    health_color_r_description = { en = "0-255", ["zh-cn"] = "{#color(255,0,0)}调整此颜色会改变实际提示效果{#reset()}", },
    health_color_g = { en = "Health Alert Color (Green)", ["zh-cn"] = "血量警告颜色 (绿 / G)", },
    health_color_g_description = { en = "0-255", ["zh-cn"] = "{#color(0,255,0)}调整此颜色会改变实际提示效果{#reset()}", },
    health_color_b = { en = "Health Alert Color (Blue)", ["zh-cn"] = "血量警告颜色 (蓝 / B)", },
    health_color_b_description = { en = "0-255", ["zh-cn"] = "{#color(0,0,255)}调整此颜色会改变实际提示效果{#reset()}", },

    -- 技能统计
    group_ability_stats = {
        en = "Ability Stats Display Settings",
        ["zh-cn"] = "技能统计显示设置",
    },
    ability_stats_enabled = {
        en = "Enable Ability Stats Display",
        ["zh-cn"] = "启用技能统计显示",
    },
    ability_stats_enabled_description = {
        en = "Display skill and grenade usage stats on screen",
        ["zh-cn"] = "在屏幕上显示技能和手雷使用次数统计",
    },
    ability_stats_x_percent = {
        en = "Horizontal Position",
        ["zh-cn"] = "水平位置",
    },
    ability_stats_y_percent = {
        en = "Vertical Position",
        ["zh-cn"] = "垂直位置",
    },
    ability_stats_scale = {
        en = "UI Scale",
        ["zh-cn"] = "UI缩放",
    },

}
