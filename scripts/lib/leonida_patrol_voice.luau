-- Leonida Patrol: dispatch and officer radio voice clips.
-- Part of leonida_patrol.luau (moved out to stay under the script size
-- limit). The main script calls the returned function once, at the place
-- the code used to stand, with the helpers it needs.

type Record = any

return function(M: any)
    local C: any, V: any = M.C, M.V
    local log = M.log
    local player_ped = M.player_ped
    local pos = M.pos

    -- ---------------------------------------------------------------------------
    -- Dispatch voice: radio clips (Piper voice en_US-lessac-high + ffmpeg radio
    -- effect, made by tools/make_dispatch_voice.py) in leonida_patrol/voice/.
    -- vise.audio.play plays one sound at a time (a new call cuts the old one), so
    -- the clips of a message are queued and started one after another by length.
    -- ---------------------------------------------------------------------------
    C.VOICE_DIR = "leonida_patrol/voice/"
    C.VOICE_GAP_S = 0.06
    C.VOICE_PLACE_M = 2500 -- farther than this from every place: "near your position"
    C.VOICE_LEN = {
        accept_1 = 4.09,
        accept_2 = 3.57,
        ask_1 = 4.22,
        ask_2 = 5.05,
        ch_d1 = 5.66,
        ch_d2 = 5.80,
        ch_d3 = 5.57,
        ch_dcopy_1 = 1.66,
        ch_dcopy_2 = 1.66,
        ch_dcopy_3 = 1.66,
        ch_dcopy_4 = 1.66,
        ch_dcopy_5 = 1.66,
        ch_u1_1 = 5.33,
        ch_u1_10 = 6.90,
        ch_u1_2 = 6.04,
        ch_u1_3 = 5.52,
        ch_u1_4 = 6.77,
        ch_u1_5 = 4.97,
        ch_u1_6 = 5.04,
        ch_u1_7 = 4.96,
        ch_u1_8 = 5.69,
        ch_u1_9 = 5.44,
        ch_u2_1 = 5.18,
        ch_u2_10 = 6.73,
        ch_u2_2 = 5.87,
        ch_u2_3 = 5.36,
        ch_u2_4 = 6.61,
        ch_u2_5 = 4.80,
        ch_u2_6 = 4.88,
        ch_u2_7 = 4.79,
        ch_u2_8 = 5.53,
        ch_u2_9 = 5.27,
        ch_u3_1 = 5.12,
        ch_u3_10 = 6.66,
        ch_u3_2 = 5.80,
        ch_u3_3 = 5.32,
        ch_u3_4 = 6.54,
        ch_u3_5 = 4.76,
        ch_u3_6 = 4.82,
        ch_u3_7 = 4.74,
        ch_u3_8 = 5.47,
        ch_u3_9 = 5.23,
        ch_u4_1 = 5.39,
        ch_u4_10 = 6.98,
        ch_u4_2 = 6.09,
        ch_u4_3 = 5.58,
        ch_u4_4 = 6.87,
        ch_u4_5 = 5.02,
        ch_u4_6 = 5.09,
        ch_u4_7 = 5.01,
        ch_u4_8 = 5.74,
        ch_u4_9 = 5.53,
        ch_u5_1 = 4.81,
        ch_u5_10 = 6.36,
        ch_u5_2 = 5.51,
        ch_u5_3 = 5.00,
        ch_u5_4 = 6.25,
        ch_u5_5 = 4.40,
        ch_u5_6 = 4.51,
        ch_u5_7 = 4.43,
        ch_u5_8 = 5.16,
        ch_u5_9 = 4.91,
        copy_1 = 1.66,
        copy_2 = 1.66,
        custody = 3.76,
        gone_1 = 3.20,
        gone_2 = 3.65,
        id_clear_1 = 3.75,
        id_clear_2 = 3.97,
        id_clear_3 = 3.84,
        id_clear_4 = 3.28,
        id_license_1 = 3.33,
        id_license_2 = 2.63,
        id_license_3 = 2.88,
        id_license_4 = 4.08,
        id_wanted_1 = 5.50,
        id_wanted_2 = 4.43,
        id_wanted_3 = 4.20,
        id_wanted_4 = 4.87,
        intro_1 = 3.47,
        intro_2 = 3.77,
        j_0 = 1.25,
        j_1 = 1.29,
        j_2 = 1.24,
        j_3 = 1.27,
        j_4 = 1.49,
        j_5 = 1.32,
        j_6 = 1.41,
        j_7 = 1.22,
        j_8 = 1.42,
        j_9 = 1.43,
        j_a = 1.02,
        j_b = 1.14,
        j_c = 1.19,
        j_clear = 2.96,
        j_cmd_hands = 3.67,
        j_cmd_out = 5.68,
        j_cmd_still = 4.25,
        j_custody = 3.57,
        j_d = 1.15,
        j_e = 1.14,
        j_end = 1.53,
        j_enroute = 4.09,
        j_f = 1.18,
        j_g = 1.15,
        j_h = 1.19,
        j_id_1 = 4.22,
        j_id_2 = 4.14,
        j_id_3 = 3.40,
        j_id_4 = 3.15,
        j_j = 1.31,
        j_k = 1.22,
        j_l = 1.13,
        j_m = 1.11,
        j_n = 1.13,
        j_off_duty = 3.37,
        j_on_duty = 3.55,
        j_p = 1.20,
        j_place_airport = 3.18,
        j_place_ambrosia = 2.35,
        j_place_balsero = 2.29,
        j_place_big_pine = 2.15,
        j_place_buckskin = 2.11,
        j_place_capri = 2.05,
        j_place_civic = 2.93,
        j_place_dalton = 2.71,
        j_place_downtown = 2.28,
        j_place_draper = 2.76,
        j_place_gloriana = 2.49,
        j_place_grayson = 2.22,
        j_place_hamlet = 2.21,
        j_place_key_lento = 2.23,
        j_place_la_perle = 2.15,
        j_place_leonard = 2.90,
        j_place_millport = 2.15,
        j_place_mountainside = 2.66,
        j_place_none = 3.08,
        j_place_ocean_beach = 2.39,
        j_place_port_gellhorn = 2.68,
        j_place_ranchers = 2.24,
        j_place_salton = 2.18,
        j_place_vice_beach = 2.29,
        j_place_vice_city = 2.40,
        j_place_vice_dale = 2.32,
        j_place_waning_sands = 2.67,
        j_pursuit = 3.78,
        j_r = 1.11,
        j_s = 1.18,
        j_stop = 3.94,
        j_t = 1.20,
        j_tag = 1.36,
        j_u = 1.02,
        j_v = 1.16,
        j_w = 1.54,
        j_x = 1.26,
        j_y = 1.42,
        j_z = 1.31,
        kind_accident = 3.45,
        kind_dui = 3.49,
        kind_fugitive = 2.74,
        kind_pursuit = 2.76,
        kind_stolen = 2.14,
        kind_theft = 6.97,
        kind_traffic = 3.69,
        off_duty = 3.93,
        on_duty = 4.38,
        place_airport = 2.95,
        place_ambrosia = 2.14,
        place_balsero = 2.08,
        place_big_pine = 1.96,
        place_buckskin = 1.89,
        place_capri = 1.85,
        place_civic = 2.73,
        place_dalton = 2.49,
        place_downtown = 2.07,
        place_draper = 2.54,
        place_gloriana = 2.28,
        place_grayson = 2.02,
        place_hamlet = 2.01,
        place_key_lento = 2.04,
        place_la_perle = 1.96,
        place_leonard = 2.68,
        place_millport = 1.96,
        place_mountainside = 2.44,
        place_none = 1.89,
        place_ocean_beach = 2.18,
        place_port_gellhorn = 2.48,
        place_ranchers = 2.03,
        place_salton = 1.97,
        place_vice_beach = 2.10,
        place_vice_city = 2.21,
        place_vice_dale = 2.13,
        place_waning_sands = 2.46,
        plate_clear = 5.10,
        plate_issue = 4.25,
        plate_stolen = 5.05,
        pursuit = 6.94,
    }

    -- area names with points (districts from vise-menu's world POI catalog plus the
    -- impound places); the nearest point names the area
    C.VOICE_PLACES = {
        { "ambrosia", -2677.4, 3248.9 }, { "ambrosia", -2888.3, 4299.7 },
        { "balsero", -2863.7, 780.9 }, { "big_pine", -4700.0, -2460.5 },
        { "buckskin", -4225.3, 923.3 }, { "capri", -4377.8, -1893.2 },
        { "capri", -6477.0, 489.9 }, { "capri", -7095.4, 248.7 },
        { "civic", -1585.4, -167.4 }, { "civic", -2146.2, -776.7 },
        { "dalton", 1771.8, -887.5 }, { "downtown", 36.3, 134.9 },
        { "draper", -7412.7, 5068.4 }, { "gloriana", 672.5, -1838.8 },
        { "grayson", -5766.7, 6596.1 }, { "grayson", -7309.1, 4865.8 },
        { "hamlet", -2237.9, -3328.7 }, { "hamlet", -2678.0, -3583.6 },
        { "key_lento", -2779.9, -6201.7 }, { "la_perle", -637.0, 1944.5 },
        { "millport", -735.4, 6163.7 }, { "mountainside", -3137.5, 6953.7 },
        { "ocean_beach", 1419.7, 1321.0 }, { "port_gellhorn", -1540.5, 1195.4 },
        { "port_gellhorn", -5613.1, 5045.0 }, { "port_gellhorn", -6246.4, 3168.4 },
        { "ranchers", -1448.5, 6525.1 }, { "salton", -1327.8, -423.7 },
        { "vice_beach", 1352.7, 2245.7 }, { "vice_beach", 1344.9, 2573.6 },
        { "vice_beach", 1464.0, 381.6 }, { "airport", -2208.1, 149.9 },
        { "waning_sands", -293.0, 3651.2 }, { "vice_city", -1253.7, -1382.9 },
        { "vice_dale", -743.0, 719.2 }, { "leonard", 146.1, 4096.9 },
    }
    V.voice_enabled = vise.storage.get("dispatch_voice") ~= false
    V.voice_queue = {} :: { string }
    V.voice_wait = 0.0
    V.voice_broken = false

    -- clip id for the area around a world point
    function V.voice_place(x: number, y: number): string
        local best, best_d = "none", C.VOICE_PLACE_M
        for _, pl in C.VOICE_PLACES do
            local d = math.sqrt((pl[2] - x) ^ 2 + (pl[3] - y) ^ 2)
            if d < best_d then
                best, best_d = pl[1], d
            end
        end
        return "place_" .. best
    end

    -- one of stem_1 .. stem_n (default 2)
    function V.voice_pick(stem: string, n: number?): string
        return stem .. "_" .. tostring(math.random(1, n or 2))
    end

    -- replace whatever is being said with these clips (append = after it)
    function V.say(ids_in: { string }, append: boolean?)
        if not V.voice_enabled or V.voice_broken or type(vise.audio) ~= "table" then
            return
        end
        -- only clips that exist (a new call without its "kind_" clip must not
        -- switch the voice off for the session)
        local ids: { string } = {}
        for _, id in ids_in do
            if C.VOICE_LEN[id] ~= nil then
                table.insert(ids, id)
            end
        end
        if append and #V.voice_queue > 0 then
            for _, id in ids do
                table.insert(V.voice_queue, id)
            end
            return
        end
        if append and V.voice_wait > 0 then
            V.voice_queue = table.clone(ids) -- starts once the current clip is done
            return
        end
        V.voice_queue = table.clone(ids)
        V.voice_wait = 0
    end

    C.PLACE_NAMES = {
        ambrosia = "Амброзия", balsero = "Бальсеро", big_pine = "Биг-Пайн", buckskin = "Басккин-Свэмп",
        capri = "Капри", civic = "Вайс-Сивик-Центр", dalton = "Далтон-Айленд", downtown = "Даунтаун",
        draper = "Дрейпер-Айленд", gloriana = "Глориана-Ки", grayson = "Грейсон", hamlet = "Хамлет",
        key_lento = "Ки-Ленто", la_perle = "Ла-Перль", millport = "Миллпорт", mountainside = "Маунтинсайд",
        ocean_beach = "Оушен-Бич", port_gellhorn = "Порт-Геллхорн", ranchers = "Ранчерс", salton = "Салтон",
        vice_beach = "Вайс-Бич", airport = "Аэропорт Вайс-Сити", waning_sands = "Уэйнинг-Сэндс",
        vice_city = "Вайс-Сити", vice_dale = "Вайс-Дейл", leonard = "Округ Леонард",
    }

    -- the area's name around the player, for text
    function V.voice_place_name(): string
        return C.PLACE_NAMES[V.area_of(player_ped())] or "Леонида"
    end

    -- the area id around the player ("none" when far from every named place)
    function V.area_of(me: string?): string
        if me == nil then
            return "none"
        end
        local x, y = pos(me)
        if x == nil or y == nil then
            return "none"
        end
        return string.sub(V.voice_place(x :: number, y :: number), 7) -- strip "place_"
    end

    -- Jason calls the stop in (10-50, area, tag), dispatch answers with the plate
    function V.radio_stop(r: Record)
        local ids = { "j_stop", "j_place_" .. V.area_of(player_ped()), "j_tag" }
        for k = 1, #r.plate do
            local ch = string.lower(string.sub(r.plate, k, k))
            if ch ~= " " then
                table.insert(ids, "j_" .. ch)
            end
        end
        table.insert(ids, "j_end")
        table.insert(ids, V.voice_pick("copy"))
        if r.stolen then
            table.insert(ids, "plate_stolen")
        elseif r.registration ~= "Valid" or r.insurance ~= "Valid" then
            table.insert(ids, "plate_issue")
        else
            table.insert(ids, "plate_clear")
        end
        V.say(ids)
    end

    -- "Ask for ID": the officer calls a wants/warrants check (10-29) in, dispatch answers
    -- by voice (random wording), and the same words appear as text when dispatch speaks.
    V.id_reply = nil :: { wait: number, text: string }?
    function V.radio_id(r: Record)
        if r.wants_run then
            return
        end
        r.wants_run = true
        local reply, text
        if r.warrant then
            reply = V.voice_pick("id_wanted", 4)
            text = "На подозреваемого есть ордер (" .. string.lower(r.warrant_for or "в базе") .. "). Соблюдайте осторожность."
        elseif r.license ~= "Valid" then
            reply = V.voice_pick("id_license", 4)
            text = "Ордеров нет, но права: " .. (if r.license == "None" then "не найдены в базе" else string.lower(r.license)) .. "."
        else
            reply = V.voice_pick("id_clear", 4)
            text = "Проверка чиста. Ордеров и розыска нет."
        end
        local ask = V.voice_pick("j_id", 4)
        local wait = 3.0
        if V.voice_enabled and not V.voice_broken and C.VOICE_LEN[ask] ~= nil then
            wait = C.VOICE_LEN[ask] + C.VOICE_GAP_S + 0.4
            V.say({ ask, reply })
        end
        V.id_reply = { wait = wait, text = text }
        log("radio id: " .. (if r.warrant then "wanted" else "clear/license") .. ", clips " .. ask .. " + " .. reply)
    end

    -- every tick
    function V.update_voice(dt: number)
        local pending = V.id_reply
        if pending ~= nil then
            pending.wait -= dt
            if pending.wait <= 0 then
                V.id_reply = nil
                M.hint("DISPATCH", pending.text, 7)
            end
        end
        if #V.voice_queue == 0 then
            return
        end
        V.voice_wait -= dt
        if V.voice_wait > 0 then
            return
        end
        local id = table.remove(V.voice_queue, 1)
        local ok, played = pcall(vise.audio.play, C.VOICE_DIR .. id .. ".opus")
        if not ok or played ~= true then
            log("dispatch voice: could not play " .. id .. " (" .. tostring(played) .. "), voice off until reload")
            V.voice_broken = true
            V.voice_queue = {}
            return
        end
        V.voice_wait = (C.VOICE_LEN[id] or 1.5) + C.VOICE_GAP_S
    end
end
