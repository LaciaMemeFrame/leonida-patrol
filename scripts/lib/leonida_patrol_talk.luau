-- Leonida Patrol: what people say and how they behave when they are stopped.
-- Every person gets a personality (polite, annoyed, panicked, cocky, tired, chatty,
-- drunk) the first time they talk. It colours every answer. A person who lies tells
-- a different story when asked twice; an honest one sticks to it. More questions than
-- before, answers drawn from bigger pools, an opening line when a person on foot stops,
-- and a chance that a guilty person on foot runs (see lib/leonida_patrol_foot.luau).
-- Replaces V.answer (checks module) and V.foot_answer (foot module); loaded after both.

type Record = any

return function(M: any)
    local C: any, V: any = M.C, M.V
    local pick, rand, log = M.pick, M.rand, M.log

    -- ---------------------------------------------------------------------
    -- Personalities
    -- ---------------------------------------------------------------------
    C.PERSONAS = {
        polite = {
            pre = { "", "", "Конечно, офицер. ", "Да, сэр. ", "Разумеется. " },
            tell = { "" },
            open = { "Да, офицер? Я могу помочь?", "Добрый вечер, офицер.", "Добрый вечер. Что-то случилось?" },
            flee = 0.6,
        },
        annoyed = {
            pre = { "Серьёзно? ", "Эх. ", "Ну вот ещё... ", "Мы правда это делаем? ", "" },
            tell = { " (закатывает глаза)", " (скрещивает руки)", "" },
            open = { "Что теперь?", "Есть проблема?", "Мне некогда, офицер." },
            flee = 0.9,
        },
        panicked = {
            pre = { "Я-я... ", "О боже, ", "Пожалуйста, ", "Э-э... ", "" },
            tell = { " (руки дрожат)", " (голос срывается)", " (постоянно оглядывается)", " (потеет)" },
            open = { "Я ничего не делал! ...Клянусь.", "О нет. Нет, нет, нет.", "Это из-за... нет, не может быть." },
            flee = 1.6,
        },
        cocky = {
            pre = { "Хех. ", "Слушай, приятель, ", "Расслабься, офицер. ", "Ты знаешь, кто я? Нет? ", "" },
            tell = { " (ухмыляется)", " (откидывается назад)", " (пожимает плечами)" },
            open = { "Я могу вам чем-то помочь?", "У тебя ко мне проблема?", "Давай быстрее." },
            flee = 0.8,
        },
        tired = {
            pre = { "*вздыхает* ", "Долгий день... ", "Честно? ", "Мм. ", "" },
            tell = { " (трёт глаза)", " (зевает)", "" },
            open = { "Что такое?", "Пожалуйста, побыстрее.", "Да? Что происходит?" },
            flee = 0.3,
        },
        chatty = {
            pre = { "О, ", "Значит, забавная история: ", "Ну, ", "Понимаете, ", "" },
            tell = { "", "" },
            tail = { " Кстати, как ваша ночь, офицер?", " Хорошая сегодня погода, да?", " Я много говорю, когда нервничаю, извините.",
                "", "" },
            open = { "Привет, офицер! Отличный вечер, правда?", "О, привет! А мы как раз о вас думали. Не в том смысле!" },
            flee = 0.5,
        },
        drunk = {
            pre = { "Ик... ", "Э-э-эй, офицер... ", "Тсс, ", "А-а, ", "" },
            tell = { " (шатается, говорит заплетающимся языком)", " (на что-то опирается)", " (смеётся без причины)" },
            open = { "Э-э-эй... офицер...", "Ого. Привет.", "Уже... уже так поздно?" },
            flee = 0.5,
        },
    }

    local function persona_of(r: Record): string
        if r.persona ~= nil and C.PERSONAS[r.persona] ~= nil then
            return r.persona
        end
        local p: string
        if r.bac ~= nil and r.bac >= 0.05 and rand() < 0.7 then
            p = "drunk"
        else
            local nervous = r.nervous == true
            local bag = {
                { "polite", 0.24 }, { "annoyed", 0.18 }, { "panicked", if nervous then 0.30 else 0.06 },
                { "cocky", 0.14 }, { "tired", 0.12 }, { "chatty", 0.12 },
            }
            local total = 0.0
            for _, e in bag do
                total += e[2]
            end
            local roll = rand() * total
            p = "polite"
            for _, e in bag do
                roll -= e[2]
                if roll < 0 then
                    p = e[1]
                    break
                end
            end
        end
        r.persona = p
        return p
    end
    V.persona_of = persona_of

    -- wraps an answer in the person's manner
    local function style(r: Record, text: string): string
        local P = C.PERSONAS[persona_of(r)]
        local out = pick(P.pre) .. text
        if P.tail ~= nil then
            out ..= pick(P.tail)
        end
        local tell = pick(P.tell)
        if tell == "" and r.nervous and rand() < 0.5 then
            tell = " (избегает смотреть в глаза)"
        end
        return out .. tell
    end

    -- what the person said before about `key`; an honest person repeats it, a liar
    -- often tells something else (the officer can catch that)
    local function memo(r: Record, key: string, pool: { string }): (string, boolean)
        r.said = r.said or {}
        local prev = r.said[key]
        if prev ~= nil and (r.honest or rand() < 0.35) then
            return prev, false
        end
        local choice = pick(pool)
        for _ = 1, 4 do
            if choice ~= prev then
                break
            end
            choice = pick(pool)
        end
        r.said[key] = choice
        return choice, prev ~= nil and choice ~= prev
    end

    local SLIP = " (мнётся, история меняется)"

    -- ---------------------------------------------------------------------
    -- Car stops
    -- ---------------------------------------------------------------------
    C.QUESTIONS = {
        "Знаете, почему я вас остановил?",
        "Куда вы направляетесь?",
        "Вы сегодня пили?",
        "В машине есть что-то запрещённое?",
        "Это ваша машина?",
        "Откуда вы едете?",
        "С кем вы были сегодня?",
        "Вы уверены?",
    }

    local DEST = { "Просто еду домой.", "На работу.", "Забираю друга.", "Купить поесть.", "В спортзал.",
        "К сестре.", "В магазин, молоко кончилось.", "Встречаюсь кое с кем в центре.", "Скоро начинается ночная смена.",
        "Да никуда, просто катаюсь." }
    local FROM = { "С работы.", "От друга.", "Из спортзала.", "Был на ужине.", "От родителей.",
        "Из ресторана в центре.", "С пляжа.", "Навещал кое-кого.", "Из церкви, как ни странно.",
        "Из торгового центра." }
    local WITH = { "Ни с кем, я один.", "С парой друзей.", "С девушкой.", "С коллегами.", "С братом.",
        "Не с кем вы не знакомы.", "Ребёнок был со мной раньше.", "С коллегой с работы." }
    local WHY_NO = { "Понятия не имею, офицер.", "Я превысил скорость?", "Я ничего не нарушал.",
        "Задний фонарь? Он давно барахлит.", "Честно, без понятия.", "Я пропустил знак?",
        "С машиной что-то не так?", "Все так ехали." }
    local WHY_YES = { "Да... знаю, я виноват.", "Свет уже был красным. Я знаю.",
        "Слишком поздно заметил ваши мигалки, извините.", "Наверное, из-за того, как я ехал, да." }
    local DRINK_YES = { "Пару пива.", "Два... может, три бокала.", "Просто вино за ужином.", "Немного выпил у друга." }
    local DRINK_NO = { "Нет, ничего, клянусь.", "Только воду.", "Ни капли.", "Сегодня я за рулём, я не пью." }
    local DRINK_LITE = { "Одно пиво за ужином, давно.", "Бокал вина, давно.", "Пиво, около обеда." }
    local DRINK_CLEAN = { "Нет, офицер.", "Никогда за рулём.", "Только кофе.", "Я не пью." }
    local NOTHING = { "Нет, ничего.", "Обыскивайте, если хотите, там ничего нет.", "Конечно нет.", "Что? Нет." }
    local OWN_YES = { "Да, она моя.", "Да. Регистрация в бардачке.", "Да, она у меня много лет.",
        "Моя, а что?" }
    local OWN_STOLEN_HONEST = { "Это... машина друга.", "Я её одолжил. Вроде того.", "Это машина двоюродного брата. Он разрешил." }
    local OWN_STOLEN_LIE = { "Да, моя.", "Конечно, моя.", "Купил в прошлом году." }

    function V.answer(r: Record, kind: any, q: number): string
        r.said = r.said or {}
        local text: string
        local slip = false
        if q == 1 then
            if kind.violation and r.honest then
                text = pick(WHY_YES)
            else
                text = pick(WHY_NO)
            end
        elseif q == 2 then
            text, slip = memo(r, "dest", DEST)
        elseif q == 3 then
            if r.bac >= 0.05 then
                text = pick(if r.honest then DRINK_YES else DRINK_NO) .. " (невнятная речь, запах алкоголя)"
            elseif r.bac > 0 then
                text = pick(DRINK_LITE)
            else
                text = pick(DRINK_CLEAN)
            end
        elseif q == 4 then
            local item = r.contraband or r.carry
            if item ~= nil and r.honest then
                text = pick({ "...там %s.", "Хорошо, хорошо. %s. Это не моё.", "Я должен сказать вам: там %s." })
                text = string.format(text, item.text)
            else
                text = pick(NOTHING)
            end
        elseif q == 5 then
            if r.stolen then
                text = pick(if r.honest then OWN_STOLEN_HONEST else OWN_STOLEN_LIE) .. " (владелец не установлен)"
            else
                text = pick(OWN_YES)
            end
        elseif q == 6 then
            text, slip = memo(r, "from", FROM)
        elseif q == 7 then
            text, slip = memo(r, "with", WITH)
        else
            -- "Are you sure about that?" asks the last question again
            local last = r.last_q
            if last == nil or last == 8 then
                text = "Уверен в чем?"
            elseif r.honest or rand() < 0.5 then
                text = pick({ "Да, я уверен.", "Да. Почему ты продолжаешь спрашивать?", "Я уже говорил тебе." })
            else
                -- a liar wavers: the memo draws a new story for destination / origin / company
                local key = if last == 2 then "dest" elseif last == 6 then "from" elseif last == 7 then "with" else nil
                if key ~= nil then
                    r.said[key] = nil
                    local pool = if key == "dest" then DEST elseif key == "from" then FROM else WITH
                    text = "...На самом деле, " .. pick(pool)
                    slip = true
                else
                    text = pick({ "Да, уверен.", "Ага. Да, думаю, да." }) .. " (отводит взгляд)"
                end
            end
        end
        if q ~= 8 then
            r.last_q = q
        end
        return style(r, text) .. (if slip then SLIP else "")
    end

    -- ---------------------------------------------------------------------
    -- People on foot
    -- ---------------------------------------------------------------------
    C.FOOT_QUESTIONS = {
        "Что вы здесь делаете?",
        "Вы пили?",
        "Брали что-нибудь из магазина?",
        "При вас есть что-то запрещённое?",
        "Где вы живёте?",
        "Вы видели, что здесь случилось?",
        "Вы уверены?",
    }

    local DOING = {
        default = { "Ничего, офицер.", "Просто гуляю.", "Иду по своим делам.", "Иду на встречу с другом.",
            "Жду автобус.", "Вышел подышать." },
        suspicious = { "Просто жду друга.", "Ищу свою машину.", "Гуляю.", "Потерял ключи где-то здесь.",
            "Стоять здесь — преступление?" },
        disturbance_honest = { "Это он начал, я просто за себя постоял.", "Они сами напрашивались.",
            "Ладно, я повысил голос. Извините." },
        disturbance = { "Я не кричал. Я всегда так говорю.", "Здесь ничего не произошло.", "Спрашивайте у них, не у меня." },
        drunk = { "Просто наслаждаюсь ночью.", "Иду домой. Когда-нибудь.", "Хорошо провожу время, вот и всё." },
        theft = { "Делаю покупки. Как все.", "Я просто вышел из магазина.", "Кое-что искал." },
    }
    local STORE_NO = { "Нет, я ничего не брал.", "Посмотрите камеры, я заплатил.", "Конечно нет.", "Я только посмотрел." }
    local STORE_YES = { "...Я собирался заплатить.", "Оно само упало в сумку, клянусь.", "Ладно. У меня не было денег." }
    local SAW = { "Я ничего не видел.", "Кто-то кричал, потом всё стихло.", "Кто-то убежал в ту сторону.",
        "Я только что подошёл.", "Я в это не вмешиваюсь." }
    local FOOT_LIE_LIVE = { "Где-то здесь.", "Недалеко отсюда.", "В паре кварталов.", "Э-э, пока живу у друга." }

    function V.foot_answer(r: Record, q: number): string
        r.said = r.said or {}
        local text: string
        local slip = false
        if q == 1 then
            local crime = r.crime
            if crime == "disturbance" then
                text = pick(if r.honest then DOING.disturbance_honest else DOING.disturbance)
            elseif crime == "suspicious" then
                text = pick(DOING.suspicious)
            elseif crime == "drunk" then
                text = pick(DOING.drunk)
            elseif crime == "theft" then
                text = pick(DOING.theft)
            else
                text = pick(DOING.default)
            end
        elseif q == 2 then
            if r.bac >= 0.05 then
                text = pick(if r.honest then { "Пара пива в баре, и что?", "Немного. Свободная страна.",
                    "Может, лишнего." } else { "Ни капли.", "Только газировку.", "Нет." }) .. " (невнятная речь, запах алкоголя)"
            else
                text = pick({ "Нет, офицер.", "Только кофе.", "Не сегодня вечером.", "Нет. Почему я выгляжу пьяным?" })
            end
        elseif q == 3 then
            if r.carry ~= nil and r.carry.theft then
                text = pick(if r.honest then STORE_YES else STORE_NO)
            else
                text = pick(STORE_NO)
            end
        elseif q == 4 then
            if r.carry ~= nil and r.honest then
                text = pick({ "...У меня есть %s.", "Ладно. %s. Не делайте из этого проблему.", "У меня в кармане: %s." })
                text = string.format(text, r.carry.text)
            else
                text = pick({ "Нет, ничего.", "Обыскивайте, если хотите.", "Я чист.", "На что вы намекаете?" })
            end
        elseif q == 5 then
            if r.honest ~= false and (r.honest or r.warrant ~= true) then
                text = "Живу по адресу " .. tostring(r.address) .. "."
            else
                text, slip = memo(r, "live", FOOT_LIE_LIVE)
            end
        elseif q == 6 then
            text, slip = memo(r, "saw", SAW)
        else
            local last = r.last_q
            if last == nil or last == 7 then
                text = "Уверен в чем?"
            elseif r.honest or rand() < 0.5 then
                text = pick({ "Да, я уверен.", "Да. Почему ты продолжаешь спрашивать?", "Я уже говорил тебе." })
            else
                local key = if last == 5 then "live" elseif last == 6 then "saw" else nil
                if key ~= nil then
                    r.said[key] = nil
                    local pool = if key == "live" then FOOT_LIE_LIVE else SAW
                    text = "...На самом деле, " .. pick(pool)
                    slip = true
                else
                    text = pick({ "Да, уверен.", "Ага. Да, думаю, да." }) .. " (отводит взгляд)"
                end
            end
        end
        if q ~= 7 then
            r.last_q = q
        end
        return style(r, text) .. (if slip then SLIP else "")
    end

    -- the first words of a person on foot who stops for the officer
    function V.opener(r: Record): string
        return pick(C.PERSONAS[persona_of(r)].open)
    end

    -- ---------------------------------------------------------------------
    -- Does a person on foot run? Guilty and scared people do, now and then.
    -- ---------------------------------------------------------------------
    -- readiness to run, 0..0.65 (used by lib/leonida_patrol_mind.luau as the person's stress limit)
    function V.foot_flee_will(r: Record): number
        local guilty = r.carry ~= nil or r.crime_arrest == true or (r.bac ~= nil and r.bac >= C.LEGAL_BAC)
            or r.crime == "disturbance" or r.warrant == true
        local chance = if guilty then 0.3 else 0.03
        if r.warrant == true then
            chance += 0.2
        end
        if r.crime_arrest == true then
            chance += 0.15
        end
        chance *= C.PERSONAS[persona_of(r)].flee
        return math.min(chance, 0.65)
    end

    function V.roll_foot_flee(r: Record): boolean
        local guilty = r.carry ~= nil or r.crime_arrest == true or (r.bac ~= nil and r.bac >= C.LEGAL_BAC)
            or r.crime == "disturbance" or r.warrant == true
        local chance = if guilty then 0.3 else 0.03
        if r.warrant == true then
            chance += 0.2
        end
        if r.crime_arrest == true then
            chance += 0.15
        end
        chance *= C.PERSONAS[persona_of(r)].flee
        local run = rand() < math.min(chance, 0.65)
        log(string.format("foot flee roll: %s, persona %s, chance %.2f", tostring(run), tostring(r.persona), chance))
        return run
    end
end
