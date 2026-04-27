local mod = get_mod("monitoringBroadcast")

-- 引入网络字典模块，用于将网络事件中的 ID (pickup_id) 映射为实际的物品名称
local NetworkLookup = require("scripts/network_lookup/network_lookup")
local InteractionSettings = require("scripts/settings/interaction/interaction_settings")
local interaction_results = InteractionSettings.results

-- 定义需要监控部署的物品名称，并设置在聊天框中显示的中文名
local target_crates = {
    medical_crate_deployable = "医疗箱",
    ammo_cache_deployable = "弹药箱"
}

--=============================================================================--
--  技能与闪击统计模块
--=============================================================================--

mod.record_ability_name = mod:persistent_table("record_ability_name")
mod.record_ability_previous = mod:persistent_table("record_ability_previous")
mod.record_ability_used = mod:persistent_table("record_ability_used")
mod.record_grenade_name = mod:persistent_table("record_grenade_name")
mod.record_grenade_previous = mod:persistent_table("record_grenade_previous")
mod.record_grenade_used = mod:persistent_table("record_grenade_used")

local local_game_modes = {
    "shooting_range",
    "prologue",
    "prologue_hub",
}

mod.is_local_game = function()
    local game_mode = Managers.state and Managers.state.game_mode and Managers.state.game_mode:game_mode_name()
    if not game_mode then
        return false
    end
    if table.array_contains(local_game_modes, game_mode) then
        return true
    end
    if Managers.multiplayer_session:host_type() == "singleplay" then
        return true
    end
    return false
end

mod.get_player_uuid = function(player)
    if not player then
        return
    end
    return player:account_id() or player:name()
end

local player_from_unit = function(unit)
    if unit then
        for _, player in pairs(Managers.player:players()) do
            if player.player_unit == unit then
                return player
            end
        end
    end
    return nil
end

local ability_hook_function = function(self, unit, dt, t)
    local combat_enabled = self:ability_enabled("combat_ability")
    local grenade_enabled = self:ability_enabled("grenade_ability")

    local player = player_from_unit(unit)
    if not player then
        return
    end
    local player_uuid = mod.get_player_uuid(player)
    if not player_uuid then
        return
    end

    local ability_components = self._ability_components or self._components

    if combat_enabled then
        local component = ability_components["combat_ability"]
        if component then
            local name = nil
            if self._equipped_abilities.combat_ability then
                name = self._equipped_abilities.combat_ability.name
            end
            local name_previous = mod.record_ability_name[player_uuid] or nil
            local ability_previous = mod.record_ability_previous[player_uuid] or 0
            local current_num_charges = component.num_charges

            if name == name_previous and ability_previous ~= current_num_charges then
                local charge_delta = current_num_charges - ability_previous
                if charge_delta < 0 then
                    mod.record_ability_used[player_uuid] = mod.record_ability_used[player_uuid] or 0
                    mod.record_ability_used[player_uuid] = mod.record_ability_used[player_uuid] - charge_delta
                end
            end
            mod.record_ability_previous[player_uuid] = current_num_charges
            mod.record_ability_name[player_uuid] = name
        end
    end

    if grenade_enabled then
        local component = ability_components["grenade_ability"]
        if component then
            local name = nil
            if self._equipped_abilities.grenade_ability then
                name = self._equipped_abilities.grenade_ability.name
            end
            local name_previous = mod.record_grenade_name[player_uuid] or nil
            local grenade_previous = mod.record_grenade_previous[player_uuid] or 0
            local current_num_charges = component.num_charges

            if name == name_previous and grenade_previous ~= current_num_charges then
                local charge_delta = current_num_charges - grenade_previous
                if charge_delta < 0 then
                    mod.record_grenade_used[player_uuid] = mod.record_grenade_used[player_uuid] or 0
                    mod.record_grenade_used[player_uuid] = mod.record_grenade_used[player_uuid] - charge_delta
                end
            end
            mod.record_grenade_previous[player_uuid] = current_num_charges
            mod.record_grenade_name[player_uuid] = name
        end
    end
end

mod:hook_safe(CLASS.PlayerUnitAbilityExtension, "update", ability_hook_function)
mod:hook_safe(CLASS.PlayerHuskAbilityExtension, "update", ability_hook_function)

function mod.on_game_state_changed(status, state_name)
    if state_name == "StateGameplay" and status == "enter" then
        for key in pairs(mod.record_ability_name) do
            mod.record_ability_name[key] = nil
        end
        for key in pairs(mod.record_ability_previous) do
            mod.record_ability_previous[key] = nil
        end
        for key in pairs(mod.record_ability_used) do
            mod.record_ability_used[key] = nil
        end
        for key in pairs(mod.record_grenade_name) do
            mod.record_grenade_name[key] = nil
        end
        for key in pairs(mod.record_grenade_previous) do
            mod.record_grenade_previous[key] = nil
        end
        for key in pairs(mod.record_grenade_used) do
            mod.record_grenade_used[key] = nil
        end
    end
end

--=============================================================================--
--  HUD元素注册 (技能统计)
--=============================================================================--

local hud_element = {
    class_name = "HudElementAbilityStats",
    filename = "monitoringBroadcast/scripts/mods/monitoringBroadcast/AbilityStats_HUDElement",
    use_hud_scale = true,
    visibility_groups = {
        "dead",
        "alive",
    },
}

mod:add_require_path(hud_element.filename)

local add_hud_element = function(elements)
    local i, t = table.find_by_key(elements, "class_name", hud_element.class_name)
    if not i or not t then
        table.insert(elements, hud_element)
    else
        elements[i] = hud_element
    end
end

mod:hook_require("scripts/ui/hud/hud_elements_player", add_hud_element)
mod:hook_require("scripts/ui/hud/hud_elements_player_onboarding", add_hud_element)
mod:hook_require("scripts/ui/hud/hud_elements_spectator", add_hud_element)

-- 设置变化回调 - 监听技能统计相关设置的改变
mod:hook_safe("ModSettings", "validate", function(self, ...)
    mod.ability_stats_refresh_flags.pos_or_scale = true
    mod.ability_stats_refresh_flags.position = true
end)

mod.on_setting_changed = function(setting_name)
    if setting_name == "ability_stats_x_percent" or
       setting_name == "ability_stats_y_percent" then
        mod.ability_stats_refresh_flags.position = true
    elseif setting_name == "ability_stats_scale" or
           setting_name == "ability_stats_enabled" then
        mod.ability_stats_refresh_flags.pos_or_scale = true
    end
end

--=============================================================================--
--  通用工具函数
--=============================================================================--

-- 根据 Mod 设置菜单中调整的 RGB 值，实时返回格式化的带颜色前缀字符串
-- 例如：{#color(255,0,0)}代表纯红。使用这个动态函数替代原先的硬编码。
local function get_alert_color(alert_type)
    local r = mod:get(alert_type .. "_color_r") or 255
    local g = mod:get(alert_type .. "_color_g") or 255
    local b = mod:get(alert_type .. "_color_b") or 255
    return string.format("{#color(%d,%d,%d)}", r, g, b)
end

-- 获取距离某个世界坐标 (通常是医疗箱/弹匣生成位置) 最近的玩家
-- 用于判定 "是谁放下了这个箱子"
local function get_closest_player(position)
    local players = Managers.player:players()
    local closest_player = nil
    local closest_dist = math.huge -- 将初值设位无限大

    -- 遍历所有玩家
    for _, player in pairs(players) do
        local player_unit = player.player_unit
        -- ALIVE 判断该实体是否真的存在于游戏世界里并没有被销毁
        if player_unit and ALIVE[player_unit] then
            -- 获取玩家在地板上的坐标
            local pos = Unit.world_position(player_unit, 1)
            -- 使用 distance_squared（距离求平方）来代替 distance（包含开方），优化计算开销
            local dist = Vector3.distance_squared(position, pos)

            -- 更新最小距离与其对应的玩家主角
            if dist < closest_dist then
                closest_dist = dist
                closest_player = player
            end
        end
    end

    -- 小于 225 的二次方距离代表距离约为 15 米内
    -- 若最近的玩家处于此距离，则判定为有效
    if closest_dist < 225 then
        return closest_player
    end
    return nil
end

-- 组队聊天广播函数
-- 用于向当前玩家所在的小队/任务/大厅的聊天频道推送提示
local function send_team_chat(message)
    local chat_manager = Managers.chat
    if not chat_manager then return end

    local chat_constants = require("scripts/foundation/managers/chat/chat_manager_constants")

    -- 遍历获取当前存在的聊天频段实例
    for channel_handle, channel in pairs(chat_manager._sessions) do
        local tag = channel.tag
        -- 检测是否是我们需要广播的通讯频段种类
        if tag == chat_constants.ChannelTag.MISSION or tag == chat_constants.ChannelTag.PARTY or tag == chat_constants.ChannelTag.HUB then
            chat_manager:send_channel_message(channel_handle, message)
            return -- 只要送到第一个合适的频道中即可
        end
    end
end

-- Debug 本地输出函数
-- 通过 system_chat_message 事件发送消息到聊天框，单人训练场下也能使用
local function send_debug_chat(message)
    if not mod:get("enable_debug_mode") then return end
    -- 添加 [DEBUG] 前缀以便识别
    local debug_message = "[DEBUG] " .. message
    Managers.event:trigger("system_chat_message", debug_message, "SYSTEM")
end

--=============================================================================--
--  部署物核心逻辑 (医疗箱 & 弹药箱)
--=============================================================================--

-- 弹药箱拾取次数追踪表（用于区分 remaining_charges_before 相同的情况）
local ammo_cache_pickup_counts = {}

-- 弹药箱拾取监控函数
local function handle_ammo_pickup(interactor_unit, target_unit)
    -- 检测设置面版开关是否启用
    if not mod:get("enable_ammo_pickup_alert") then return end

    -- 检查是否是弹药箱
    local pickup_name = Unit.get_data(target_unit, "pickup_type")
    if pickup_name ~= "ammo_cache_deployable" then return end

    -- 获取拾取者信息
    local player = nil

    -- 方式1：通过 interactor_unit 获取
    if interactor_unit then
        player = Managers.state.player_unit_spawn:owner(interactor_unit)
    end

    -- 方式2：如果方式1失败，通过 players 列表遍历匹配 player_unit
    if not player then
        local players = Managers.player:players()
        for _, p in pairs(players) do
            if p.player_unit == interactor_unit then
                player = p
                break
            end
        end
    end

    -- 方式3：如果还是失败，尝试通过 interactee_extension 获取
    if not player then
        local interactee_extension = ScriptUnit.has_extension(target_unit, "interactee_system")
        if interactee_extension then
            local owning_player = interactee_extension:owning_player()
            if owning_player then
                player = owning_player
            end
        end
    end

    if not player then return end

    local player_name = player:name()

    -- 获取 game_object_id 作为弹药箱的唯一标识
    local game_object_id = Managers.state.unit_spawner:game_object_id(target_unit)
    if not game_object_id then return end

    -- 获取该弹药箱已拾取次数（如果没有记录则初始化为0）
    local pickup_count = ammo_cache_pickup_counts[game_object_id] or 0

    -- 计算拾取后的剩余次数
    -- 弹药箱最大使用次数为4次，已拾取pickup_count次后，剩余3-pickup_count次
    local display_charges = 3 - pickup_count

    -- 记录这次拾取
    ammo_cache_pickup_counts[game_object_id] = pickup_count + 1

    -- 发送带颜色的聊天消息
    local color_tag = get_alert_color("ammo_pickup")
    local chat_message = color_tag .. string.format("玩家 [%s] 拾取了弹药箱，剩余使用次数 %d 次{#reset()}", player_name, display_charges)
    send_team_chat(chat_message)
    send_debug_chat(string.format("[弹药箱拾取监控] 玩家 [%s] 拾取了弹药箱，剩余使用次数 %d 次", player_name, display_charges))
end

-- Hook: 拦截所有交互停止事件（通过 InteracteeExtension.stopped）
mod:hook(CLASS.InteracteeExtension, "stopped", function(func, self, result, ...)
    if result == interaction_results.success then
        local type = self:interaction_type() or ""
        local unit = self._interactor_unit

        if unit and type == "ammunition" then
            -- 通过 _interactor_unit 获取玩家
            local player = Managers.state.player_unit_spawn:owner(unit)
            if player then
                local target_unit = self._unit
                if target_unit then
                    local pickup_name = Unit.get_data(target_unit, "pickup_type")
                    if pickup_name == "ammo_cache_deployable" then
                        handle_ammo_pickup(unit, target_unit)
                    end
                end
            end
        end
    end

    return func(self, result, ...)
end)

-- 经过分析后由 Hook 最终调用的实际广播逻辑
local function handle_crate_spawn(crate_key, position)
    -- 检测设置面版开关是否启用
    if not mod:get("enable_crate_alert") then return end

    local display_name = target_crates[crate_key]
    if display_name then
        local player = get_closest_player(position)
        if player then
            -- 注入带有RGB染色效果的消息并发出
            local color_tag = get_alert_color("crate")
            local chat_message = color_tag .. string.format("注意：玩家 [%s] 放置了 [%s]！{#reset()}", player:name(), display_name)
            send_team_chat(chat_message)
            send_debug_chat(string.format("[部署物监控] 玩家 [%s] 放置了 [%s]", player:name(), display_name))
        end
    end
end

-- Hook 1: 拦截本机（作为主机Server，或自己放置）的生成逻辑来补捉放置动作
mod:hook_safe("UnitSpawnerManager", "spawn_network_unit", function(self, unit_name, unit_template_name, position, ...)
    local crate_key = unit_template_name

    -- Darktide 中部分掉落/放置物都被统称为 "pickup" 模板，具体的类型在变长参数中作为 ID 被发送
    -- 使用循环将其取出并经过 network_lookup 转化为可见的物品名称以供检验
    if unit_template_name == "pickup" then
        local args = {...}
        for _, arg in ipairs(args) do
            if type(arg) == "number" and NetworkLookup.pickup_names[arg] then
                crate_key = NetworkLookup.pickup_names[arg]
                break
            end
        end
    end

    -- 若名称属于需要监控的列表中，推送至执行广播操作
    if target_crates[crate_key] then
        handle_crate_spawn(crate_key, position)
    end
end)

-- Hook 2: 拦截客机（作为Client客户端，观测队友放置）的网络同步外壳（Husk）生成逻辑
mod:hook_safe("UnitSpawnerManager", "spawn_husk_unit", function(self, game_object_id, owner_id)
    local session = self._game_session
    local go_field = GameSession.game_object_field

    -- 通过抓取 GameSession 中的网络对象字段提取模板名称
    local unit_template_id = go_field(session, game_object_id, "unit_template")
    local unit_template_name = self._unit_template_network_lookup[unit_template_id]

    local crate_key = unit_template_name
    if unit_template_name == "pickup" then
        -- pcall 可以防止客机还没完成当前字段的同步导致 Lua 引发崩溃
        local status, pickup_id = pcall(go_field, session, game_object_id, "pickup_id")
        if status and pickup_id then
            crate_key = NetworkLookup.pickup_names[pickup_id]
        end
    end

    if target_crates[crate_key] then
        -- 同样使用 pcall 防止因网络同步延迟未抓到位置而出错
        local status, position = pcall(go_field, session, game_object_id, "position")
        if status and position then
            handle_crate_spawn(crate_key, position)
        end
    end
end)

--=============================================================================--
--  队伍状态轮询模块 (低血量 & 低弹药监测)
--=============================================================================--

-- 分别存放已拉过警报的 弹药标记表(每个玩家单独控制) 及 队伍血量全局标记
local player_low_ammo_flags = {}
-- 初始化设为 true (当作已经在CD中)，可以完美防止玩家因为中途参战、网络延迟等情况在血量没刷新好之前胡乱发出一次警报。
-- 必须等到有人达到 50% 以上后其值变为 false 时它才会工作（即"见高才防低"）
local team_low_health_flag = true
local check_timer = 0


-- 这是一个客制化的底层安全弹药百分比计算函数。
-- 为什么不用暗潮自带的 Ammo.current_total_percentage?
-- 答: 因为那个函数底层假设玩家有完全访问本地 loadout_system 的权限，当在你的游戏客户端里使用它去读取
-- "由于网络同步而被生成的队友(Husk)" 时，会导致获取物品槽出错返回崩溃并默认为 1 (100%没弹药警报)。
-- 原理就是直接从引擎组件里面抽取 "slot_primary(主)" 和 "slot_secondary(副)" 两槽手工计算总存量和最大存量做除数
local function get_safe_ammo_percent(player_unit)
    local unit_data_extension = ScriptUnit.has_extension(player_unit, "unit_data_system")
    if not unit_data_extension then return nil end

    local Ammo = require("scripts/utilities/ammo")
    -- 主近战副远程槽位（由于部分职业倒置所以两个都抓起来相加）
    local weapon_slots = { "slot_primary", "slot_secondary" }
    local total_current_ammo = 0
    local total_max_ammo = 0
    local uses_ammo = false

    -- 轮询这两把武器，抽取网络组件内的数值
    for i = 1, #weapon_slots do
        local slot_id = weapon_slots[i]
        if unit_data_extension:has_component(slot_id) then
            local inventory_component = unit_data_extension:read_component(slot_id)
            if inventory_component then
                -- 备弹参数获取
                local max_reserve = inventory_component.max_ammunition_reserve or 0
                local current_reserve = inventory_component.current_ammunition_reserve or 0

                -- 使用 pcall 尝试安全取出枪管内的数值(有的武器可能不用子弹就为报错退出防崩)
                local max_clip = 0
                local ok_max, res_max = pcall(Ammo.max_ammo_in_clips, inventory_component)
                if ok_max and res_max then max_clip = res_max end

                local current_clip = 0
                local ok_cur, res_cur = pcall(Ammo.current_ammo_in_clips, inventory_component)
                if ok_cur and res_cur then current_clip = res_cur end

                -- 如果有备弹或弹匣限制，证明这不是一把法杖且拥有子弹概念
                if max_reserve > 0 or max_clip > 0 then
                    uses_ammo = true
                    -- 叠加并入总数
                    total_current_ammo = total_current_ammo + current_clip + current_reserve
                    total_max_ammo = total_max_ammo + max_clip + max_reserve
                end
            end
        end
    end

    -- 返回最终统计的结果百分比
    if not uses_ammo then return nil end
    if total_max_ammo > 0 then
        return total_current_ammo / total_max_ammo
    else
        return 1
    end
end

-- 暗潮 Mod 框架周期循环入口，随帧刷新调用
mod.update = function(dt)
    -- 控制检查节流 (这里配置为每 1.0 秒进行一次检查以免性能浪费)
    check_timer = check_timer + dt
    if check_timer < 1.0 then return end
    check_timer = 0

    -- [关键状态过滤]
    -- 若刚切地图或是尚在大厅(HUB)，或是游戏刚刚载入等情况下，
    -- 我们不需要推送弹药与血量的警告。提前跳出保护环境。
    local game_mode_manager = Managers.state.game_mode
    if not game_mode_manager or game_mode_manager:is_social_hub() then
        -- 注意这儿也得重归 true 和空表确保再进图之后能够反向防崩溃启动
        team_low_health_flag = true
        player_low_ammo_flags = {}
        return
    end

    local player_manager = Managers.player
    if not player_manager then return end

    local players = player_manager:players()
    if not players then return end

    -- 全局检测标记位定义
    local any_player_valid = false   -- 今天队伍里是否起码进来了人，而不是只有你自己在结算画面发呆
    local all_below_50 = true        -- 判断 "全队低于 50%" 用
    local any_above_50 = false       -- 用于重置 team_low_health_flag 的回弹钩子 (队友一旦吃血/复活上了50%该标志激活)

    local Ammo = require("scripts/utilities/ammo")

    -- 开始遍历队友与自己
    for unique_id, player in pairs(players) do
        local player_unit = player.player_unit

        -- 确认单位还存活着在地图内
        if player_unit and ALIVE[player_unit] then
            any_player_valid = true

            -- ===== 玩法1：弹药下降提示模块 =====
            -- 对于从未被监测过的玩家初始化为 true 以防止被同步成0的假象直接抓出来报警
            if player_low_ammo_flags[unique_id] == nil then
                player_low_ammo_flags[unique_id] = true
            end

            -- 开启菜单提示功能的场合中生效
            if mod:get("enable_ammo_alert") then
                local ammo_percent = get_safe_ammo_percent(player_unit)
                -- 只有能够取到有实际意义数值的人（排除法杖）
                if ammo_percent then
                    -- 警告位阈值: 10%
                    if ammo_percent <= 0.1 then
                        -- 判断标志位，只有是从高处下落来的才会由 false 转 true 并发一次
                        if player_low_ammo_flags[unique_id] == false then
                            player_low_ammo_flags[unique_id] = true

                            local color_tag = get_alert_color("ammo")
                            local chat_message = color_tag .. string.format("警告：玩家 [%s] 剩余子弹低于 10%%，请注意子弹消耗！{#reset()}", player:name())
                            send_team_chat(chat_message)
                            send_debug_chat(string.format("[弹药监控] 玩家 [%s] 剩余子弹低于 10%%", player:name()))
                        end
                    -- 当玩家吃弹药箱恢复到了 10% 以上时，解除警告位限制
                    elseif ammo_percent > 0.1 then
                        player_low_ammo_flags[unique_id] = false
                    end
                end
            else
                -- 由于在游玩中菜单功能可能处于被关停状态，我们将其暂时退回 true，防止中途切开由于0子弹跳触发
                player_low_ammo_flags[unique_id] = true
            end

            -- ===== 玩法2：全队低血量状态捕捉 =====
            local health_extension = ScriptUnit.has_extension(player_unit, "health_system")
            if health_extension then
                -- current_health_percent 会返回类似 0.60 这样的小数
                local status_hp, hp_percent = pcall(health_extension.current_health_percent, health_extension)
                if status_hp and hp_percent then
                    -- 只要有人血量爬到了 50%(0.5) 及其以上, 则本次不可能触发 "全队低下警报"
                    if hp_percent >= 0.5 then
                        all_below_50 = false
                        any_above_50 = true
                    end
                else
                    -- 若无法取得健康度则默认排除当前条件的触发
                    all_below_50 = false
                end
            else
                all_below_50 = false
            end
        end
    end

    -- ====== 分析一轮收集后的全局健康值信息 ======
    if any_player_valid then
        if mod:get("enable_health_alert") then
            -- 若循环遍历结束后 "没有破坏全队全低指标" (所有人确实全掉到 0.5 下)
            if all_below_50 then
                -- 看一眼系统处于待命期还是处于正在发报防沉迷期
                if not team_low_health_flag then
                    team_low_health_flag = true
                    local color_tag = get_alert_color("health")
                    send_team_chat(color_tag .. "危险：当前所有玩家的血量均低于 50%%，请注意血量！{#reset()}")
                    send_debug_chat("[血量监控] 所有玩家血量均低于 50%%")
                end
            -- 不是全低时，如果在搜集期抓到有人高于 50％ 则解锁重灾标识准备下一次报信
            elseif any_above_50 then
                team_low_health_flag = false
            end
        else
            -- 玩家关停设置时设 true 重置状态
            team_low_health_flag = true
        end
    else
        -- 队伍没人时清空
        team_low_health_flag = true
        player_low_ammo_flags = {}
    end
end