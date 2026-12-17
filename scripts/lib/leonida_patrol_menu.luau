-- Leonida Patrol: the F4 menu (Extensions & Custom Menus), rebuilt 2026-12-12.
-- Four pages: duty, settings, places (stations, car shop, my positions, teleport), XP and money. The test pages only
-- exist while "Show test menus" is on. The bridge knows no sub-pages: every page is one line in vise-menu's list.
-- Nothing is built at load: one stage per tick, because every entry costs VM steps (20000 per handler and tick).
-- Callbacks only set flags (menu_bridge swallows their errors); the work happens in the main tick.
-- Part of leonida_patrol.luau; the main script calls the returned function once.

return function(M: any)
    local C: any, V: any = M.C, M.V
    local log, want = M.log, M.want
    local MenuBridge = M.MenuBridge

    local bridge: any = nil
    local raw_seen: any = nil
    local duty: any, settings: any, places: any = nil, nil, nil
    local tests: any, tools: any = nil, nil
    local stages: { () -> () } = {}
    local sync_t = 0.0
    V.menu_ready = false
    V.dev_menus = vise.storage.get("dev_menus") == true

    -- vise-menu keeps the state of a toggle by its id and ignores what the script says afterwards ("On duty" read OFF
    -- on duty, 2026-12-12). So a toggle gets a new id whenever the script changes it, and once per script start.
    local gen = (tonumber(vise.storage.get("menu_gen")) or 0) % 100000
    local function fresh_id(page: any, item: any, key: string)
        gen += 1
        item.id = key .. ".g" .. tostring(gen)
        page._items_by_id[item.id] = item
    end
    local function switch(page: any, key: string, label: string, about: string, value: boolean, fn: (boolean) -> ())
        page:add_toggle(key, label, about, value, fn)
        fresh_id(page, page._items_by_id[key], key)
    end
    local function set_switch(page: any, key: string, value: boolean)
        local item = page ~= nil and page._items_by_id[key] or nil
        if item ~= nil and item.value ~= value then
            item.value = value
            fresh_id(page, item, key)
            bridge._dirty = true
        end
    end

    local function build_duty()
        duty = bridge:add_menu("leonida_patrol", "Leonida Patrol", "Ваша смена: дежурство, звонки, дублер, радиосвязь.")
        duty:add_action("duty", "Заступить на смену", "Alt+P, F3 или LB + D-pad вниз (в участке или в любом месте при быстрой смене).", function()
            want("duty")
        end)
        duty:add_action("callout_now", "Запросить у диспетчера вызов", "Следующий вызов поступит сразу.", function()
            want("callout")
        end)
        duty:add_action("accept", "Примите ожидающий вызов", "Alt+Y или крестовина вправо во время ожидания вызова.", function()
            want("accept")
        end)
        duty:add_action("traffic_stop", "Остановите машину впереди", "Alt+R или крестовина влево.", function()
            want("stop")
        end)
        duty:add_action("end_callout", "Завершить вызов или остановку", "Alt+X или LB+крестовина влево.", function()
            want("end")
        end)
        duty:add_action("backup", "Запросить подкрепление", "Альт+Б. Выберите полицию, скорую помощь или эвакуатор.", function()
            V.want_backup = true
        end)
        duty:add_action("transport", "Вызов транспорта для заключенных", "Alt+T или RB+крестовина вправо.", function()
            want("transport")
        end)
        duty:add_action("dismiss_partner", "Отправить напарника", "Чтобы получить напарника, поговорите с пешим офицером.", function()
            V.want_dismiss = true
        end)
        duty:add_action("restock", "Откройте раздевалку", "Броня, патроны, ремонт и ваша патрульная машина. На смене, в участке.", function()
            V.want_restock = true
        end)
    end

    local function build_radio()
        for _, t in {
            { "r_code4", "Рация: место безопасно", "Код 4. Подкрепление может уехать.", "code4" },
            { "r_status", "Рация: запросить статус", "Диспетчер сообщит, какой вызов вы ведёте.", "status" },
            { "r_inservice", "Рация: вернуться к службе", "10-8. Вы свободны для следующего вызова.", "inservice" },
            { "r_copy", "Рация: принято", "10-4.", "copy" },
        } do
            local code = t[4]
            duty:add_action(t[1], t[2], t[3], function()
                V.radio_want = code
            end)
        end
    end

    local function build_help()
        duty:add_action("controls", "Показать все элементы управления", "Закройте это меню, чтобы прочитать их.", function()
            V.controls_want = true
        end)
        duty:add_action("intro", "Введение: начать или остановить", "Пять небольших задач, которые покажут вам работу.", function()
            V.intro_want = "toggle"
        end)
    end

    local function build_settings()
        settings = bridge:add_menu("leonida_patrol_settings", "Leonida Patrol: настройки", "Вызовы, голос, HUD, форма.")
        local function keep(key: string, flag: string): (boolean) -> ()
            return function(on: boolean)
                V[flag] = on
                vise.storage.set(key, on)
            end
        end
        switch(settings, "quick_duty", "Быстрая смена с любой точки (F3)", "Начинать и завершать смену в любом месте по F3 или LB + D-pad вниз, не приезжая в участок.", V.quick_duty ~= false, function(on: boolean)
            V.quick_duty = on
            vise.storage.set("quick_duty", on)
        end)
        switch(settings, "callouts", "Вызовы от диспетчера", "Случайные вызовы поступают во время смены.", M.get("callouts"), function(on: boolean)
            want("set_callouts", on)
        end)
        switch(settings, "voice", "Голос диспетчера", "Диспетчер говорит по рации (русская озвучка).", V.voice_enabled, function(on: boolean)
            V.voice_enabled = on
            vise.storage.set("dispatch_voice", on)
            if not on then
                V.voice_queue = {}
            end
        end)
        switch(settings, "r_chatter", "Рация других экипажей", "Иногда короткие сообщения от других экипажей.", V.radio_chatter,
            keep("radio_chatter", "radio_chatter"))
        switch(settings, "hud", "HUD патруля", "Alt+H.", M.get("hud"), function(on: boolean)
            want("set_hud", on)
        end)
        switch(settings, "own_suspects", "Диспетчер создаёт своих подозреваемых", "Машина или человек для вызова создаются под вызов. Выкл.: случайная машина или прохожий рядом, как раньше.", C.SUSPECT_OWN == true, function(on: boolean)
            C.SUSPECT_OWN = on
            vise.storage.set("own_suspects", on)
        end)
        switch(settings, "icons", "Значки участков", "Щит или звезда над каждым участком.", M.get("icons"), function(on: boolean)
            want("set_icons", on)
        end)
        switch(settings, "animals", "Без животных на смене", "Блокирует появление новых животных на смене (фильтр спавна VISE 0.5.0). Уже появившиеся остаются.", V.animal_filter == true,
            keep("animal_filter", "animal_filter"))
        settings:add_action("screen", "Размер экрана значков: " .. M.screen_name(), "Измените его, если значки станций расположены не на том месте.", function()
            V.screen_preset = V.screen_preset % #C.SCREEN_PRESETS + 1
            vise.storage.set("icon_screen_preset", V.screen_preset)
            settings:set_label("screen", "Размер экрана значков: " .. M.screen_name())
            V.want_screen_read = true
        end)
    end

    local function build_uniform()
        switch(settings, "uniform", "Форма на смене", "На смене вы носите полицейскую форму, сохраняя своё лицо. Вне смены — своя одежда.", V.uniform_enabled, function(on: boolean)
            V.uniform_enabled = on
            vise.storage.set("uniform_on_duty", on)
            if on and V.morph_enabled then
                V.morph_enabled = false
                vise.storage.set("morph_on_duty", false)
            end
        end)
        settings:add_action("save_look", "Форма: взять то, что надето сейчас", "Именно такой вид вы получаете при дежурстве, пока игра не перезапустится.", function()
            V.save_look_want = true
        end)
        settings:add_action("forget_look", "Форма: вернуть стандартную", "Забывает сохранённый образ формы.", function()
            V.forget_look_want = true
        end)
        switch(settings, "morph", "Играть за офицера (эксперимент)", "Вы берёте ближайшего офицера на смене. Может вылететь игра; не сохраняйтесь, пока вы офицер.", V.morph_enabled, function(on: boolean)
            V.morph_enabled = on
            vise.storage.set("morph_on_duty", on)
            if on and V.uniform_enabled then
                V.uniform_enabled = false
                vise.storage.set("uniform_on_duty", false)
            end
        end)
        switch(settings, "dev", "Показать тестовые меню", "Добавляет две страницы для тестов мода.", V.dev_menus, function(on: boolean)
            V.dev_menus = on
            vise.storage.set("dev_menus", on)
        end)
    end

    local function build_places()
        places = bridge:add_menu("leonida_patrol_places", "Leonida Patrol: места", "Ваши позиции, автомагазин, станции, телепорт.")
        places:add_action("save_pos", "Сохранить мою позицию", "Запоминает, где вы стоите и куда смотрите.", function()
            V.place_want = "save"
        end)
        places:add_action("drop_pos", "Удалить последнюю сохраненную позицию", "", function()
            V.place_want = "drop"
        end)
        places:add_action("shop_spot", "Разместите здесь магазин патрульных машин.", "Автомобили появляются там, где вы стоите, и выглядят так же, как и вы.", function()
            V.shop_set_want = true
        end)
        places:add_action("add_police", "Добавьте сюда полицейский участок", "Нажмите дважды для подтверждения.", function()
            want("station", "police")
        end)
        places:add_action("add_sheriff", "Добавьте сюда отдел шерифа", "Нажмите дважды для подтверждения.", function()
            want("station", "sheriff")
        end)
        places:add_action("remove_station", "Удалить ближайшую станцию", "В пределах 60 м. Нажмите дважды для подтверждения.", function()
            want("remove_station")
        end)
        V.places_page = places -- the teleport module adds one entry per station
    end

    local function build_cheats()
        local cheats = bridge:add_menu("leonida_patrol_cheats", "Leonida Patrol: XP и деньги", "Плюс-минус XP и жалованье.")
        for _, t in {
            { "c_xp_p100", "Выдать 100 XP", "xp", 100 }, { "c_xp_p1000", "Выдать 1000 XP", "xp", 1000 },
            { "c_xp_m100", "Забрать 100 XP", "xp", -100 }, { "c_xp_m1000", "Забрать 1000 XP", "xp", -1000 },
            { "c_xp_reset", "Сбросить XP в 0", "xp", nil },
            { "c_pay_p100", "Выдать $100", "pay", 100 }, { "c_pay_p1000", "Выдать $1000", "pay", 1000 },
            { "c_pay_m100", "Забрать $100", "pay", -100 }, { "c_pay_m1000", "Забрать $1000", "pay", -1000 },
            { "c_pay_reset", "Сбросить жалованье в $0", "pay", nil },
        } do
            local e = t
            cheats:add_action(e[1], e[2], "", function()
                V.cheat_want = e
            end)
        end
    end

    -- ---------------------------------------------------------------------
    -- Test pages (Settings -> "Show test menus")
    -- ---------------------------------------------------------------------
    local function build_tests()
        tests = bridge:add_menu("leonida_patrol_test", "Leonida Patrol: тестовые вызовы", "Сразу запросить вызов (на смене).")
        for _, t in {
            { "t_flee", "Водитель: сразу сбегает", "Срывается при остановке или увидев мигалки.", "traffic", "flee_early" },
            { "t_late", "Водитель: остановится, потом сбежит", "Уезжает, когда вы подходите.", "traffic", "flee_late" },
            { "t_stall", "Водитель: игнорирует вас", "Едет дальше, пока не включена сирена.", "traffic", "stall" },
            { "t_comply", "Водитель: подчиняется", "Останавливается и ждёт.", "traffic", "comply" },
            { "t_armed", "Водитель: вооружён", "Останавливается, затем нападает или бежит.", "robbery", "comply", true },
            { "t_shoplift", "Пеший: подчиняется", "Подойдите и поговорите.", "shoplift", "comply" },
            { "t_foot_flee", "Пеший: убегает", "Срывается с места, когда вы ближе 11 м.", "shoplift", "flee_early" },
            { "t_drunk", "Пеший: отказывается говорить", "", "drunk", "stall" },
            { "t_far", "Далеко: угнанная машина", "В 300 м – 1,5 км.", "stolen", "far" },
            { "t_foot_far", "Далеко: нарушение порядка", "В баре, магазине или на АЗС.", "disturbance", "far" },
        } do
            local e = t
            tests:add_action(e[1], e[2], e[3], function()
                V.test = { kind = e[4], mood = e[5], label = e[2], armed = e[6] }
                log("test menu: clicked '" .. e[2] .. "'")
            end)
        end
    end
    -- one entry per call type, with the call's own behaviour
    local function build_calls(from: number, to: number)
        for i = from, math.min(to, #C.CALLOUTS) do
            local k = C.CALLOUTS[i]
            local kind_id, title = k.id, k.title
            tests:add_action("ta_" .. kind_id, "Вызов: " .. title, "", function()
                V.test = { kind = kind_id, mood = nil, label = title }
            end)
        end
    end

    local function build_tools()
        tools = bridge:add_menu("leonida_patrol_tools", "Leonida Patrol: инструменты", "Автомобильные детали и эксперименты. Может вести себя плохо.")
        for i, part in C.POLICE_PARTS do
            local at = i
            tools:add_action("ppart_" .. tostring(at), "Деталь автомобиля выкл./вкл.: " .. part.name, "", function()
                V.part_want = at
            end)
        end
        for _, t in {
            { "modcmp", "Детали машины: сравнить с обычной", "Встаньте рядом с патрульной машиной. Нажмите ещё раз для остановки.", "compare" },
            { "modtest_next", "Детали машины: снимать по одной", "6 с на каждую. Нажмите ещё раз для остановки.", "auto" },
            { "modtest_restore", "Детали машины: вернуть все", "", "restore" },
        } do
            local what = t[4]
            tools:add_action(t[1], t[2], t[3], function()
                V.modtest_want = what
            end)
        end
        tools:add_action("modscan", "Автозапчасти: записать список в журнал", "", function()
            V.modscan_want = true
        end)
    end
    local function build_experiments()
        tools:add_action("native_ping", "Родной плагин: ping", "Ответ в журнале.", function()
            V.native_ping_want = true
        end)
        tools:add_action("native_give_test", "Вооруженный человек нападает на меня (5 с)", "Ближайший человек в радиусе 25 м, настоящие выстрелы.", function()
            V.native_fight_want = true
        end)
        tools:add_action("native_ped_fight", "Вооруженный человек нападает на другого (5 с)", "Оба в пределах 25 м, офицеров нет.", function()
            V.native_fight_want = "ped"
        end)
        tools:add_action("group_test", "Офицер присоединяется к моей группе/уходит", "Ближайший пеший офицер в радиусе 25 м.", function()
            V.group_want = true
        end)
        tools:add_action("combat_test", "Партнер нападает на подозреваемого (5 с)", "Нужен партнер и звонок. Может привести к сбою игры.", function()
            V.want_combat_test = true
        end)
    end

    -- the test pages come and go with the switch
    local dev_built, dev_listed = false, false
    local function update_dev()
        if V.dev_menus and not dev_built then
            dev_built, dev_listed = true, true
            table.insert(stages, build_tests)
            for from = 1, #C.CALLOUTS, 10 do
                local at = from
                table.insert(stages, function()
                    build_calls(at, at + 9)
                end)
            end
            table.insert(stages, build_tools)
            table.insert(stages, build_experiments)
        elseif dev_built and #stages == 0 and V.dev_menus ~= dev_listed then
            dev_listed = V.dev_menus
            for _, p in { tests, tools } do
                if p ~= nil then
                    local at = table.find(bridge._shared, p)
                    if dev_listed and at == nil then
                        table.insert(bridge._shared, p)
                    elseif not dev_listed and at ~= nil then
                        table.remove(bridge._shared, at)
                    end
                end
            end
            bridge._dirty = true
        end
    end

    -- Every tick. True while a stage was built: the main tick does nothing else then (step budget).
    function V.menu_build(): boolean
        if bridge == nil then
            bridge = MenuBridge.new()
            -- The last click stays in the command file: without this a new script version would run it again. Compare the
            -- text, not the number: vise-menu counts from 1 again every game start (2026-12-12).
            pcall(function()
                raw_seen = vise.menu.poll_cmd()
            end)
            for _, f in { build_duty, build_radio, build_help, build_settings, build_uniform, build_places, build_cheats } do
                table.insert(stages, f)
            end
        end
        if #stages == 0 then
            if not V.menu_ready then
                V.menu_ready = true
                vise.storage.set("menu_gen", gen + 50) -- room for the switches changed while playing
            end
            update_dev()
        end
        local f = table.remove(stages, 1)
        if f == nil then
            return false
        end
        local ok, err = pcall(f)
        if not ok then
            log("menu: a page could not be built: " .. tostring(err))
        end
        return true
    end

    -- every tick once the pages exist: clicks in, changes out
    function V.menu_tick(dt: number)
        local ok, raw = pcall(vise.menu.poll_cmd)
        if ok and type(raw) == "string" and #raw > 0 and raw ~= raw_seen then
            raw_seen = raw
            bridge._last_seq = 0 -- accept the click whatever its number is
            bridge:dispatch_command_json(raw)
        end
        sync_t += dt
        if sync_t < 0.25 then
            return
        end
        sync_t = 0.0
        if duty ~= nil then
            duty:set_label("duty", if M.get("duty") then "Сдать смену" else "Заступить на смену")
        end
        set_switch(settings, "hud", M.get("hud"))
        set_switch(settings, "uniform", V.uniform_enabled == true)
        set_switch(settings, "morph", V.morph_enabled == true)
        if bridge:is_dirty() then
            bridge:sync(false)
        end
    end
end
