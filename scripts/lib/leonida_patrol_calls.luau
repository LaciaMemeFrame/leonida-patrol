-- Leonida Patrol: the dispatch calls, as data. Loaded by leonida_patrol.luau
-- with require(); add a call here, no code needed.
--
-- Fields of a call:
--   id            unique word; the radio plays "kind_<id>" if that clip exists
--   title, brief  what dispatch says (brief ending " near you." / " in your area."
--                 is rewritten to name the place when the call is across the map)
--   weight        how often it comes up compared to the others (default 1)
--   flee          chance the driver does not simply comply (see moods)
--   moods         optional exact chances { flee_early, flee_late, stall }; the rest
--                 complies. Without it the moods come from flee.
--   warrant, contraband   chances for the driver's record
--   stolen, dui, violation  flags the record and the citation checks use
--   start_pursuit the chase starts as soon as the suspect is found
--   record        fixed record fields, e.g. { license = "Suspended" }
--   far           false = always near the player (default: a place 300 m - 1.5 km away)
--   places        kinds of place the call happens at: gas, shop, bank, bar, auto, gym
--   day, night    weight factor by the game clock (night = 21:00 - 5:00)
--   twists        { { chance, after, text, record, mood } }: dispatch passes on a new
--                 report while you look for the suspect (one per call)
-- scene        "accident": no suspect; two traffic cars are staged as a crash (lib/leonida_patrol_scene.luau)
-- Calls on foot (lib/leonida_patrol_foot.luau):
--   on_foot       the suspect is a pedestrian; walk up and talk
--   crime         "theft" | "drunk" | "disturbance" | "suspicious"
--   drunk         the person has been drinking (like dui, without the car)
--   carry_item    { text, arrest, theft, chance }: what a frisk finds
--   arrest_chance chance the crime alone justifies an arrest (e.g. threats)
return {
    {
        id = "traffic", title = "Нарушение правил дорожного движения", weight = 3,
        brief = "Водитель только что проехал на красный свет рядом с вами.",
        flee = 0.08, warrant = 0.08, contraband = 0.2, violation = true,
        twists = { { chance = 0.2, text = "Звонивший добавляет: водитель выглядел пьяным.", record = { bac = 0.11, dui = true } } },
    },
    {
        id = "reckless", title = "Опасный водитель", weight = 2,
        brief = "Водитель превышает скорость и виляет между машинами рядом с вами.",
        moods = { flee_early = 0.2, flee_late = 0.1, stall = 0.2 },
        warrant = 0.1, contraband = 0.25, violation = true,
    },
    {
        id = "stolen", title = "Украденный автомобиль", weight = 2,
        brief = "В вашем районе был замечен угнанный автомобиль.",
        flee = 0.5, warrant = 0.15, contraband = 0.3, stolen = true, night = 1.5,
        twists = { { chance = 0.3, text = "Обновление: угнанная машина использовалась при ограблении. Подозреваемый может сбежать.",
            mood = "flee_early", record = { warrant = true, warrant_for = "Armed robbery" } } },
    },
    {
        id = "dui", title = "Возможно нетрезвый водитель", weight = 2,
        brief = "Звонящие сообщают, что машина виляет по полосам.",
        moods = { flee_early = 0.1, flee_late = 0.1, stall = 0.25 },
        warrant = 0.05, contraband = 0.15, dui = true, night = 3, day = 0.5,
    },
    {
        id = "hitrun", title = "Скрылся с места ДТП", weight = 1.5,
        brief = "Машина скрылась с места ДТП рядом с вами.",
        moods = { flee_early = 0.35, flee_late = 0.2, stall = 0.1 },
        warrant = 0.15, contraband = 0.2, violation = true,
        twists = { { chance = 0.3, text = "Свидетель: от водителя пахло алкоголем.", record = { bac = 0.13, dui = true } } },
    },
    {
        id = "suspended", title = "Приостановленная лицензия", weight = 1.5,
        brief = "Камера зафиксировала водителя с приостановленными правами в вашем районе.",
        moods = { flee_early = 0.1, flee_late = 0.15, stall = 0.15 },
        warrant = 0.1, contraband = 0.15, record = { license = "Suspended" },
    },
    {
        id = "expired", title = "Срок регистрации истек", weight = 1.5,
        brief = "Считыватель номеров заметил рядом с вами машину с просроченной регистрацией.",
        moods = { flee_early = 0.05, flee_late = 0.05, stall = 0.2 },
        warrant = 0.05, contraband = 0.1, record = { registration = "Expired" },
    },
    {
        id = "fugitive", title = "Подозреваемый в розыске", weight = 1.2,
        brief = "Замечен водитель с действующим ордером на арест.",
        flee = 0.4, warrant = 1.0, contraband = 0.4,
    },
    {
        id = "pursuit", title = "Идёт преследование", weight = 1,
        brief = "Подразделениям нужна помощь: подозреваемый скрывается на большой скорости.",
        flee = 1.0, warrant = 0.5, contraband = 0.5, start_pursuit = true,
    },
    {
        id = "robbery", title = "Подозреваемый в вооруженном ограблении", weight = 1, night = 1.5,
        brief = "Магазин только что ограбили. Подозреваемый уехал на машине и может быть вооружён.",
        moods = { flee_early = 0.55, flee_late = 0.25, stall = 0.05 },
        warrant = 0.7, contraband = 0.6, stolen = true,
        record = { warrant = true, warrant_for = "Вооруженное ограбление", carry = { text = "заряженный пистолет", arrest = true } },
        twists = { { chance = 0.5, text = "Обновление: подозреваемый, вероятно, вооружён. Будьте осторожны.", mood = "flee_early" } },
    },
    {
        -- Always ends in a shoot-out: the driver pulls over, gets a pistol from the native plugin and shoots at you
        -- (record.shoots, see lib/leonida_patrol_armed.luau). Without the plugin it is a fist fight.
        id = "shooter", title = "Стрелок: стрельба", weight = 0.7, night = 1.3,
        brief = "Из машины стреляли. Водитель вооружён и опасен. Подходите осторожно.",
        flee = 0.0, warrant = 1.0, contraband = 0.0,
        record = { warrant = true, warrant_for = "Нападение с оружием", armed = true, shoots = true,
            carry = { text = "заряженный пистолет", arrest = true } },
    },
    {
        id = "roadrage", title = "Дорожная ярость", weight = 1.2,
        brief = "Рядом с вами на дороге дерутся два водителя.",
        moods = { flee_early = 0.1, flee_late = 0.3, stall = 0.3 },
        warrant = 0.05, contraband = 0.2, violation = true,
        twists = { { chance = 0.35, text = "Звонивший: водитель вытащил что-то похожее на пистолет.",
            record = { contraband = { text = "незарегистрированный пистолет", arrest = true } } } },
    },
    {
        id = "racing", title = "Уличные гонки", weight = 1, night = 3, day = 0.3,
        brief = "Звонящие сообщают, что рядом на улице гоняются две машины.",
        moods = { flee_early = 0.55, flee_late = 0.15, stall = 0.1 },
        warrant = 0.1, contraband = 0.2, violation = true,
    },
    {
        id = "driveoff", title = "Отъезд с АЗС", weight = 1.3, places = { "gas" },
        brief = "Водитель заправился и уехал, не заплатив, рядом с вами.",
        moods = { flee_early = 0.25, flee_late = 0.2, stall = 0.25 },
        warrant = 0.1, contraband = 0.15, violation = true,
    },
    {
        id = "accident", title = "Дорожно-транспортное происшествие", weight = 1.6, scene = "accident",
        brief = "Сообщается, что рядом с вами произошло столкновение двух автомобилей. Кто-то может пострадать.",
        warrant = 0.05, contraband = 0.05,
    },

    -- on foot ------------------------------------------------------------------
    {
        id = "shoplift", title = "Кража в магазине", weight = 2, on_foot = true, day = 1.5, night = 0.6,
        brief = "Магазин сообщает о воришке, который только что вышел рядом с вами.",
        places = { "shop", "gas" }, crime = "theft",
        moods = { stall = 0.3 }, warrant = 0.15, contraband = 0.1,
        carry_item = { text = "неоплаченный товар из магазина", arrest = true, theft = true, chance = 0.8 },
    },
    {
        id = "drunk", title = "Появление в пьяном виде", weight = 1.5, on_foot = true, night = 2.5, day = 0.4,
        brief = "Пьяный человек беспокоит людей рядом с вами.",
        places = { "bar" }, crime = "drunk", drunk = true,
        moods = { stall = 0.4 }, warrant = 0.05, contraband = 0.1,
        twists = { { chance = 0.3, text = "Звонивший: человек просто кого-то толкнул.", record = { crime_arrest = true } } },
    },
    {
        id = "disturbance", title = "Нарушение порядка", weight = 1.5, on_foot = true, night = 1.5,
        brief = "Рядом кто-то кричит и угрожает людям.",
        places = { "bar", "shop", "gas" }, crime = "disturbance", arrest_chance = 0.4,
        moods = { stall = 0.5 }, warrant = 0.1, contraband = 0.15,
    },
    {
        id = "suspicious", title = "Подозрительный человек", weight = 1.2, on_foot = true, night = 1.5,
        brief = "Звонящие сообщают, что кто-то просматривает припаркованные в вашем районе автомобили.",
        places = { "bank", "shop", "gas", "auto" }, crime = "suspicious",
        moods = { stall = 0.3 }, warrant = 0.3, contraband = 0.35,
        carry_item = { text = "отмычка и отвёртка", arrest = false, chance = 0.4 },
    },
    {
        -- наша фишка из Police Patrol: уличная кража с потерпевшим
        id = "theft", title = "Кража на улице", weight = 1.4, on_foot = true, day = 1.2, night = 0.8,
        brief = "У прохожего только что выхватили сумку рядом с вами.",
        places = { "shop", "bank", "gas", "auto" }, crime = "theft",
        moods = { stall = 0.25 }, warrant = 0.1, contraband = 0.05, arrest_chance = 0.55,
        carry_item = { text = "чужая сумка с кошельком", arrest = true, theft = true, chance = 0.9 },
        twists = { { chance = 0.3, text = "Очевидец: подозреваемый побежал в сторону парка.", mood = "flee_early" } },
    },
    {
        id = "weapon", title = "Человек с пистолетом", weight = 0.9, on_foot = true, night = 1.5,
        brief = "Звонящие сообщают, что рядом с вами мужчина показывает пистолет.",
        places = { "bar", "shop", "gas" }, crime = "disturbance", arrest_chance = 0.6,
        moods = { stall = 0.5 }, warrant = 0.2, contraband = 0.2,
        carry_item = { text = "заряженный пистолет без разрешения", arrest = true, chance = 0.85 },
        twists = { { chance = 0.4, text = "Обновление: мужчина возбуждён и всё ещё вооружён. Подходите осторожно.", record = { crime_arrest = true } } },
    },
    {
        id = "dealing", title = "Наркотическая активность", weight = 1, on_foot = true, night = 2, day = 0.5,
        brief = "Звонящие сообщают, что рядом с вами люди обмениваются пакетами.",
        places = { "bank", "shop", "gas", "bar" }, crime = "suspicious",
        moods = { stall = 0.4 }, warrant = 0.25, contraband = 0.3,
        carry_item = { text = "пакетик таблеток без рецепта", arrest = true, chance = 0.6 },
    },
    {
        id = "trespass", title = "Незаконное проникновение", weight = 1, on_foot = true,
        brief = "Владелец сообщает о человеке, находящемся рядом с вами в частной собственности.",
        places = { "auto", "shop", "bank" }, crime = "disturbance", arrest_chance = 0.25,
        moods = { stall = 0.4 }, warrant = 0.1, contraband = 0.1,
    },
}
