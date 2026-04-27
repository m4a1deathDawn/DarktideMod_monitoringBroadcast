local mod = get_mod("monitoringBroadcast")

require("scripts/foundation/utilities/color")

local UIWorkspaceSettings = require("scripts/settings/ui/ui_workspace_settings")
local UIWidget = require("scripts/managers/ui/ui_widget")
local UIRenderer = mod:original_require("scripts/managers/ui/ui_renderer")
local ui_renderer_instance = Managers.ui:ui_constant_elements():ui_renderer()

local HudElementAbilityStats = class("HudElementAbilityStats", "HudElementBase")

local BASE_FONT_SIZE = 16
local MAX_PLAYERS = 4
local LINE_HEIGHT = 24
local HEADER_HEIGHT = 22
local PADDING = 8
local BACKGROUND_PADDING = 6
local FRAME_THICKNESS = 1
local CORNER_LENGTH = 5
local CORNER_THICKNESS = 1

-- 列间距
local COLUMN_SPACING = 8
local ID_GRENADE_SPACING = 20

-- 颜色定义 (使用 Color 函数)
local COLOR_ORANGE = Color.orange(255, true)
local COLOR_RED = Color.red(255, true)
local COLOR_GREEN = Color.green(255, true)
local COLOR_WHITE = Color.white(255, true)

local frame_color = {
    220,
    106,
    130,
    106,
}
local corner_color = {
    255,
    230,
    230,
    230,
}

mod.ability_stats_refresh_flags = {
    pos_or_scale = true,
    position = true,
}

mod.ability_stats_hud_dimensions = {
    container_size = { 300, 150 },
}

mod.ability_stats_hud_dimensions.init = function(self)
    local scale = (mod:get("ability_stats_scale") or 100) / 100
    mod.ability_stats_hud_dimensions.scale = scale

    local font_size = BASE_FONT_SIZE * scale
    local line_height = LINE_HEIGHT * scale
    local header_height = HEADER_HEIGHT * scale
    local padding = PADDING * scale
    local background_padding = BACKGROUND_PADDING * scale

    -- 计算表头和各列最大宽度
    local header_id, _ = mod.get_ability_stats_text_size("玩家", scale)
    local header_skill, _ = mod.get_ability_stats_text_size("技能次数", scale)
    local header_grenade, _ = mod.get_ability_stats_text_size("闪击次数", scale)

    -- 最大18字符ID宽度
    local max_id_width, _ = mod.get_ability_stats_text_size("XXXXXXXXXXXXXXXXXX", scale)

    mod.ability_stats_hud_dimensions.font_size = font_size
    mod.ability_stats_hud_dimensions.header_height = header_height
    mod.ability_stats_hud_dimensions.line_height = line_height
    mod.ability_stats_hud_dimensions.padding = padding
    mod.ability_stats_hud_dimensions.background_padding = background_padding
    mod.ability_stats_hud_dimensions.max_id_width = max_id_width
    mod.ability_stats_hud_dimensions.header_id_width = header_id
    mod.ability_stats_hud_dimensions.header_skill_width = header_skill
    mod.ability_stats_hud_dimensions.header_grenade_width = header_grenade

    -- 计算容器大小 (根据表头)
    local skill_col_offset = max_id_width + COLUMN_SPACING
    local grenade_col_offset = skill_col_offset + header_skill + ID_GRENADE_SPACING
    local total_content_width = grenade_col_offset + header_grenade
    local container_width = total_content_width + padding * 2
    local container_height = header_height + MAX_PLAYERS * line_height + padding * 2

    mod.ability_stats_hud_dimensions.container_size = { container_width, container_height }
    mod.ability_stats_hud_dimensions.skill_col_offset = skill_col_offset
    mod.ability_stats_hud_dimensions.grenade_col_offset = grenade_col_offset
end

mod.get_ability_stats_text_size = function(text, scale)
    local font_size = BASE_FONT_SIZE * scale
    local width, height, _, caret = UIRenderer.text_size(ui_renderer_instance, text, "proxima_nova_bold", font_size)
    width = math.max(width, caret[1])
    height = math.max(height, caret[2])
    return width, height
end

mod.ability_stats_hud_dimensions:init()

local scenegraph_definition = {
    screen = UIWorkspaceSettings.screen,
    container = {
        parent = "screen",
        scale = "fit",
        vertical_alignment = "top",
        horizontal_alignment = "left",
        size = mod.ability_stats_hud_dimensions.container_size,
        position = { 0, 0, 0 },
    },
}

-- 创建表头widget
local create_header_widget = function()
    local dims = mod.ability_stats_hud_dimensions
    local passes = {
        {
            value_id = "header_id",
            style_id = "header_id",
            pass_type = "text",
            value = "玩家",
            style = {
                text_color = COLOR_WHITE,
                font_size = BASE_FONT_SIZE,
                drop_shadow = true,
                font_type = "proxima_nova_bold",
                size = { dims.max_id_width, dims.header_height },
                text_horizontal_alignment = "left",
                text_vertical_alignment = "center",
                horizontal_alignment = "left",
                vertical_alignment = "top",
                offset = { 0, 0, 10 },
            },
        },
        {
            value_id = "header_skill",
            style_id = "header_skill",
            pass_type = "text",
            value = "技能次数",
            style = {
                text_color = COLOR_WHITE,
                font_size = BASE_FONT_SIZE,
                drop_shadow = true,
                font_type = "proxima_nova_bold",
                size = { dims.header_skill_width, dims.header_height },
                text_horizontal_alignment = "left",
                text_vertical_alignment = "center",
                horizontal_alignment = "left",
                vertical_alignment = "top",
                offset = { dims.skill_col_offset, 0, 10 },
            },
        },
        {
            value_id = "header_grenade",
            style_id = "header_grenade",
            pass_type = "text",
            value = "闪击次数",
            style = {
                text_color = COLOR_WHITE,
                font_size = BASE_FONT_SIZE,
                drop_shadow = true,
                font_type = "proxima_nova_bold",
                size = { dims.header_grenade_width, dims.header_height },
                text_horizontal_alignment = "left",
                text_vertical_alignment = "center",
                horizontal_alignment = "left",
                vertical_alignment = "top",
                offset = { dims.grenade_col_offset, 0, 10 },
            },
        },
    }

    return UIWidget.create_definition(passes, "container")
end

-- 创建玩家数据widget (每行3个text pass: ID, 技能次数, 闪击次数)
local create_player_widget = function(player_index)
    local dims = mod.ability_stats_hud_dimensions
    local passes = {
        {
            value_id = "player_id",
            style_id = "player_id",
            pass_type = "text",
            value = "-",
            style = {
                text_color = COLOR_ORANGE,
                font_size = BASE_FONT_SIZE,
                drop_shadow = true,
                font_type = "proxima_nova_bold",
                size = { dims.max_id_width, dims.line_height },
                text_horizontal_alignment = "left",
                text_vertical_alignment = "center",
                horizontal_alignment = "left",
                vertical_alignment = "top",
                offset = { 0, 0, 10 },
            },
        },
        {
            value_id = "player_skill",
            style_id = "player_skill",
            pass_type = "text",
            value = "-",
            style = {
                text_color = COLOR_RED,
                font_size = BASE_FONT_SIZE,
                drop_shadow = true,
                font_type = "proxima_nova_bold",
                size = { 50, dims.line_height },  -- 足够容纳3位数字
                text_horizontal_alignment = "left",
                text_vertical_alignment = "center",
                horizontal_alignment = "left",
                vertical_alignment = "top",
                offset = { dims.skill_col_offset, 0, 10 },
            },
        },
        {
            value_id = "player_grenade",
            style_id = "player_grenade",
            pass_type = "text",
            value = "-",
            style = {
                text_color = COLOR_GREEN,
                font_size = BASE_FONT_SIZE,
                drop_shadow = true,
                font_type = "proxima_nova_bold",
                size = { 50, dims.line_height },  -- 足够容纳3位数字
                text_horizontal_alignment = "left",
                text_vertical_alignment = "center",
                horizontal_alignment = "left",
                vertical_alignment = "top",
                offset = { dims.grenade_col_offset, 0, 10 },
            },
        },
    }

    return UIWidget.create_definition(passes, "container")
end

local create_background_widget = function()
    local passes = {
        {
            style_id = "terminal_texture",
            pass_type = "texture",
            value = "content/ui/materials/backgrounds/terminal_basic",
            style = {
                scale_to_material = true,
                color = {
                    255,
                    50,
                    75,
                    50,
                },
                offset = { 0, 0, 1 },
            },
            visibility_function = function(content, style)
                return mod:get("ability_stats_enabled")
            end,
        },
        {
            style_id = "background_gradient",
            pass_type = "texture",
            value = "content/ui/materials/gradients/gradient_vertical",
            style = {
                color = Color.terminal_background_gradient(130, true),
                offset = { 0, 0, 2 },
            },
            visibility_function = function(content, style)
                return mod:get("ability_stats_enabled")
            end,
        },
        {
            style_id = "frame_left",
            pass_type = "rect",
            style = {
                color = frame_color,
                vertical_alignment = "top",
                horizontal_alignment = "left",
            },
            offset = { 0, 0, 3 },
            visibility_function = function(content, style)
                return mod:get("ability_stats_enabled")
            end,
        },
        {
            style_id = "frame_right",
            pass_type = "rect",
            style = {
                color = frame_color,
                vertical_alignment = "top",
                horizontal_alignment = "left",
            },
            offset = { 0, 0, 3 },
            visibility_function = function(content, style)
                return mod:get("ability_stats_enabled")
            end,
        },
        {
            style_id = "frame_top",
            pass_type = "rect",
            style = {
                color = frame_color,
                vertical_alignment = "top",
                horizontal_alignment = "left",
            },
            offset = { 0, 0, 3 },
            visibility_function = function(content, style)
                return mod:get("ability_stats_enabled")
            end,
        },
        {
            style_id = "frame_bottom",
            pass_type = "rect",
            style = {
                color = frame_color,
                vertical_alignment = "top",
                horizontal_alignment = "left",
            },
            offset = { 0, 0, 3 },
            visibility_function = function(content, style)
                return mod:get("ability_stats_enabled")
            end,
        },
        {
            style_id = "corner_top_left",
            pass_type = "rect",
            style = {
                color = corner_color,
                vertical_alignment = "top",
                horizontal_alignment = "left",
            },
            offset = { 0, 0, 6 },
            visibility_function = function(content, style)
                return mod:get("ability_stats_enabled")
            end,
        },
        {
            style_id = "corner_left_top",
            pass_type = "rect",
            style = {
                color = corner_color,
                vertical_alignment = "top",
                horizontal_alignment = "left",
            },
            offset = { 0, 0, 6 },
            visibility_function = function(content, style)
                return mod:get("ability_stats_enabled")
            end,
        },
        {
            style_id = "corner_top_right",
            pass_type = "rect",
            style = {
                color = corner_color,
                vertical_alignment = "top",
                horizontal_alignment = "left",
            },
            offset = { 0, 0, 6 },
            visibility_function = function(content, style)
                return mod:get("ability_stats_enabled")
            end,
        },
        {
            style_id = "corner_right_top",
            pass_type = "rect",
            style = {
                color = corner_color,
                vertical_alignment = "top",
                horizontal_alignment = "left",
            },
            offset = { 0, 0, 6 },
            visibility_function = function(content, style)
                return mod:get("ability_stats_enabled")
            end,
        },
        {
            style_id = "corner_bot_left",
            pass_type = "rect",
            style = {
                color = corner_color,
                vertical_alignment = "top",
                horizontal_alignment = "left",
            },
            offset = { 0, 0, 6 },
            visibility_function = function(content, style)
                return mod:get("ability_stats_enabled")
            end,
        },
        {
            style_id = "corner_left_bot",
            pass_type = "rect",
            style = {
                color = corner_color,
                vertical_alignment = "top",
                horizontal_alignment = "left",
            },
            offset = { 0, 0, 6 },
            visibility_function = function(content, style)
                return mod:get("ability_stats_enabled")
            end,
        },
        {
            style_id = "corner_bot_right",
            pass_type = "rect",
            style = {
                color = corner_color,
                vertical_alignment = "top",
                horizontal_alignment = "left",
            },
            offset = { 0, 0, 6 },
            visibility_function = function(content, style)
                return mod:get("ability_stats_enabled")
            end,
        },
        {
            style_id = "corner_right_bot",
            pass_type = "rect",
            style = {
                color = corner_color,
                vertical_alignment = "top",
                horizontal_alignment = "left",
            },
            offset = { 0, 0, 6 },
            visibility_function = function(content, style)
                return mod:get("ability_stats_enabled")
            end,
        },
    }

    return UIWidget.create_definition(passes, "container")
end

local widget_definitions = {}
widget_definitions["header"] = create_header_widget()
for i = 1, MAX_PLAYERS do
    widget_definitions["player_" .. i] = create_player_widget(i)
end
widget_definitions["background"] = create_background_widget()

HudElementAbilityStats.init = function(self, parent, draw_layer, start_scale)
    HudElementAbilityStats.super.init(self, parent, draw_layer, start_scale, {
        scenegraph_definition = scenegraph_definition,
        widget_definitions = widget_definitions,
    })
end

HudElementAbilityStats.update = function(self, dt, t, ui_renderer, render_settings, input_service)
    HudElementAbilityStats.super.update(self, dt, t, ui_renderer, render_settings, input_service)

    if mod.ability_stats_refresh_flags.position then
        local x_percent = mod:get("ability_stats_x_percent") or 2
        local y_percent = mod:get("ability_stats_y_percent") or 20

        local screen_size = UIWorkspaceSettings.screen.size
        local pos_x = screen_size[1] * x_percent / 100
        local pos_y = screen_size[2] * (100 - y_percent) / 100

        self:set_scenegraph_position("container", pos_x, pos_y, 0)
        mod.ability_stats_refresh_flags.position = false
    end

    if mod.ability_stats_refresh_flags.pos_or_scale then
        mod.ability_stats_hud_dimensions:init()
        local dims = mod.ability_stats_hud_dimensions
        local scale = dims.scale
        local padding = dims.padding
        local background_padding = dims.background_padding
        local line_height = dims.line_height
        local header_height = dims.header_height

        local container_width = dims.container_size[1]
        local container_height = dims.container_size[2]

        local bg_widget = self._widgets_by_name["background"]
        local bg_style = bg_widget.style

        local actual_container_width = container_width + background_padding * 2
        local actual_container_height = container_height + background_padding * 2

        bg_style.terminal_texture.offset = {
            -background_padding,
            -background_padding,
            1
        }
        bg_style.terminal_texture.size = {
            actual_container_width,
            actual_container_height
        }
        bg_style.background_gradient.offset = {
            -background_padding,
            -background_padding,
            2
        }
        bg_style.background_gradient.size = {
            actual_container_width,
            actual_container_height
        }

        local frame_thickness = math.max(1, math.floor(FRAME_THICKNESS * scale + 0.5))
        local corner_thickness = math.max(1, math.floor(CORNER_THICKNESS * scale + 0.5))
        local corner_length = math.max(1, math.floor(CORNER_LENGTH * scale + 0.5))

        local horiz_corner_size = { corner_length, corner_thickness }
        local vertic_corner_size = { corner_thickness, corner_length }

        bg_style.frame_left.size = {
            frame_thickness,
            actual_container_height + 2 * frame_thickness - 2,
        }
        bg_style.frame_left.offset = {
            -frame_thickness - background_padding + 1,
            -frame_thickness - background_padding + 1,
            3
        }

        bg_style.frame_right.size = {
            frame_thickness,
            actual_container_height + 2 * frame_thickness - 2,
        }
        bg_style.frame_right.offset = {
            actual_container_width - background_padding - 1,
            -frame_thickness - background_padding + 1,
            3
        }

        bg_style.frame_top.size = {
            actual_container_width + 2 * frame_thickness - 2,
            frame_thickness,
        }
        bg_style.frame_top.offset = {
            -frame_thickness - background_padding + 1,
            -frame_thickness - background_padding + 1,
            3
        }

        bg_style.frame_bottom.size = {
            actual_container_width + 2 * frame_thickness - 2,
            frame_thickness,
        }
        bg_style.frame_bottom.offset = {
            -frame_thickness - background_padding + 1,
            actual_container_height - background_padding - 1,
            3
        }

        bg_style.corner_top_left.size = horiz_corner_size
        bg_style.corner_top_left.offset = {
            -frame_thickness - background_padding + 1,
            -frame_thickness - background_padding + 1,
            6
        }
        bg_style.corner_left_top.size = vertic_corner_size
        bg_style.corner_left_top.offset = {
            -frame_thickness - background_padding + 1,
            -frame_thickness - background_padding + 1,
            6
        }

        bg_style.corner_top_right.size = horiz_corner_size
        bg_style.corner_top_right.offset = {
            actual_container_width - background_padding - corner_length + corner_thickness,
            -frame_thickness - background_padding + 1,
            6
        }
        bg_style.corner_right_top.size = vertic_corner_size
        bg_style.corner_right_top.offset = {
            actual_container_width - background_padding - 1,
            -frame_thickness - background_padding + 1,
            6
        }

        bg_style.corner_bot_left.size = horiz_corner_size
        bg_style.corner_bot_left.offset = {
            -frame_thickness - background_padding + 1,
            actual_container_height - background_padding - corner_length + corner_thickness,
            6
        }
        bg_style.corner_left_bot.size = vertic_corner_size
        bg_style.corner_left_bot.offset = {
            -frame_thickness - background_padding + 1,
            actual_container_height - background_padding - 1,
            6
        }

        bg_style.corner_bot_right.size = horiz_corner_size
        bg_style.corner_bot_right.offset = {
            actual_container_width - background_padding - corner_length + corner_thickness,
            actual_container_height - background_padding - corner_length + corner_thickness,
            6
        }
        bg_style.corner_right_bot.size = vertic_corner_size
        bg_style.corner_right_bot.offset = {
            actual_container_width - background_padding - 1,
            actual_container_height - background_padding - 1,
            6
        }

        -- 更新表头位置和大小
        local header_widget = self._widgets_by_name["header"]
        if header_widget then
            local y_offset = padding + background_padding
            local scaled_font = BASE_FONT_SIZE * scale

            header_widget.style.header_id.font_size = scaled_font
            header_widget.style.header_id.size = { dims.max_id_width, header_height }
            header_widget.style.header_id.offset = {
                padding + background_padding,
                y_offset,
                10
            }

            header_widget.style.header_skill.font_size = scaled_font
            header_widget.style.header_skill.size = { dims.header_skill_width, header_height }
            header_widget.style.header_skill.offset = {
                padding + background_padding + dims.skill_col_offset,
                y_offset,
                10
            }

            header_widget.style.header_grenade.font_size = scaled_font
            header_widget.style.header_grenade.size = { dims.header_grenade_width, header_height }
            header_widget.style.header_grenade.offset = {
                padding + background_padding + dims.grenade_col_offset,
                y_offset,
                10
            }
        end

        -- 更新玩家数据位置
        for i = 1, MAX_PLAYERS do
            local widget = self._widgets_by_name["player_" .. i]
            local y_offset = padding + background_padding + header_height + (i - 1) * line_height
            local scaled_font = BASE_FONT_SIZE * scale

            widget.style.player_id.font_size = scaled_font
            widget.style.player_id.size = { dims.max_id_width, line_height }
            widget.style.player_id.offset = {
                padding + background_padding,
                y_offset,
                10
            }

            widget.style.player_skill.font_size = scaled_font
            widget.style.player_skill.size = { 50, line_height }
            widget.style.player_skill.offset = {
                padding + background_padding + dims.skill_col_offset,
                y_offset,
                10
            }

            widget.style.player_grenade.font_size = scaled_font
            widget.style.player_grenade.size = { 50, line_height }
            widget.style.player_grenade.offset = {
                padding + background_padding + dims.grenade_col_offset,
                y_offset,
                10
            }
        end

        mod.ability_stats_refresh_flags.pos_or_scale = false
    end

    if not mod:get("ability_stats_enabled") then
        return
    end

    local players = Managers.player:players()
    local sorted_players = {}

    for _, player in pairs(players) do
        local player_unit = player.player_unit
        if player_unit and ALIVE[player_unit] then
            table.insert(sorted_players, player)
        end
    end

    table.sort(sorted_players, function(a, b)
        return (a:account_id() or "") < (b:account_id() or "")
    end)

    for i = 1, MAX_PLAYERS do
        local player = sorted_players[i]
        local widget = self._widgets_by_name["player_" .. i]

        if player then
            local uuid = player:account_id() or player:name()
            local ability_count = mod.record_ability_used[uuid] or 0
            local grenade_count = mod.record_grenade_used[uuid] or 0
            local display_name = player:name()

            -- 截断过长的ID到18字符
            if #display_name > 18 then
                display_name = string.sub(display_name, 1, 15) .. "..."
            end

            widget.content.player_id = display_name
            widget.content.player_skill = tostring(ability_count)
            widget.content.player_grenade = tostring(grenade_count)
        else
            widget.content.player_id = "-"
            widget.content.player_skill = "-"
            widget.content.player_grenade = "-"
        end
    end
end

return HudElementAbilityStats
