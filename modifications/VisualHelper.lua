-- Author: sky.
-- Description: Local skin and nickname visual changer for SA-MP (No SAMPFUNCS required)

script_name("VisualHelper")
script_author("sky.")
script_version("1.0")

local customSkins = {}
local myCustomSkin = nil
local originalNames = {}
local creator = "sky."

function main()
    -- Ждем полной загрузки SA-MP
    while not isSampAvailable() do wait(100) end

    -- Регистрация команд
    sampRegisterChatCommand("fskin", cmd_fskin)
    sampRegisterChatCommand("oskin", cmd_oskin)
    sampRegisterChatCommand("oname", cmd_oname)
    sampRegisterChatCommand("myname", cmd_myname)
    sampRegisterChatCommand("vhelp", cmd_vhelp)

    -- Неброский вывод в консоль SF/Moonloader (не спамит в общий чат)
    print("[VisualHelper] Loaded. Created by " .. creator)
    
    -- Аккуратное приветствие в чат при входе
    sampAddChatMessage("{808080}[VisualHelper] {C0C0C0}Успешно запущен. Меню помощи: {FFFFFF}/vhelp", -1)

    while true do
        wait(500) -- Проверка каждые полсекунды для оптимизации
        if sampIsAvailable() then
            -- Своевременное поддержание локального скина игрока
            if myCustomSkin then
                if getCharModel(PLAYER_PED) ~= myCustomSkin then
                    changeSkin(PLAYER_PED, myCustomSkin)
                end
            end

            -- Поддержание локальных скинов других игроков
            for id, skinId in pairs(customSkins) do
                if sampIsPlayerConnected(id) then
                    local exists, ped = sampGetCharHandleBySampPlayerId(id)
                    if exists and doesCharExist(ped) then
                        if getCharModel(ped) ~= skinId then
                            changeSkin(ped, skinId)
                        end
                    end
                else
                    customSkins[id] = nil -- Автоочистка, если игрок вышел
                end
            end

            -- Автоочистка никнеймов вышедших игроков
            for id in pairs(originalNames) do
                if not sampIsPlayerConnected(id) then
                    originalNames[id] = nil
                end
            end
        end
    end
end

-- Безопасная прогрузка и смена модели скина
function changeSkin(ped, skinId)
    if skinId >= 0 and skinId <= 311 then
        if not isModelLoaded(skinId) then
            requestModel(skinId)
            loadAllModelsNow()
        end
        if isModelLoaded(skinId) then
            setCharModel(ped, skinId)
            markModelAsNoLongerNeeded(skinId)
        end
    end
end

-- Локальный скин себе
function cmd_fskin(arg)
    local skinId = tonumber(arg)
    local _, myId = sampGetPlayerIdByCharHandle(PLAYER_PED)
    
    if not skinId then
        myCustomSkin = nil
        if myId then
            changeSkin(PLAYER_PED, sampGetPlayerSkin(myId))
            sampAddChatMessage("{808080}[VisualHelper] {C0C0C0}Ваш визуальный скин сброшен на серверный.", -1)
        end
    else
        if skinId >= 0 and skinId <= 311 then
            myCustomSkin = skinId
            changeSkin(PLAYER_PED, skinId)
            sampAddChatMessage("{808080}[VisualHelper] {C0C0C0}Ваш визуальный скин изменен на ID " .. skinId, -1)
        else
            sampAddChatMessage("{808080}[VisualHelper] {FF6347}Неверный ID скина (0-311).", -1)
        end
    end
end

-- Локальный скин другому игроку
function cmd_oskin(arg)
    local id, skinId = arg:match("(%d+)%s+(%d+)")
    id = tonumber(id)
    skinId = tonumber(skinId)

    if not id then
        local resetId = tonumber(arg)
        if resetId then
            if sampIsPlayerConnected(resetId) then
                customSkins[resetId] = nil
                local exists, ped = sampGetCharHandleBySampPlayerId(resetId)
                if exists and doesCharExist(ped) then
                    changeSkin(ped, sampGetPlayerSkin(resetId))
                end
                sampAddChatMessage("{808080}[VisualHelper] {C0C0C0}Визуальный скин игрока ID " .. resetId .. " сброшен.", -1)
            else
                sampAddChatMessage("{808080}[VisualHelper] {FF6347}Игрок не в сети.", -1)
            end
            return
        end
        sampAddChatMessage("{808080}[VisualHelper] {FFA500}Используйте: /oskin [ID] [ID скина] {C0C0C0}(или {FFA500}/oskin [ID] {C0C0C0}для сброса)", -1)
        return
    end

    if not sampIsPlayerConnected(id) then
        sampAddChatMessage("{808080}[VisualHelper] {FF6347}Игрок не в сети.", -1)
        return
    end

    if skinId < 0 or skinId > 311 then
        sampAddChatMessage("{808080}[VisualHelper] {FF6347}Неверный ID скина (0-311).", -1)
        return
    end

    customSkins[id] = skinId
    local exists, ped = sampGetCharHandleBySampPlayerId(id)
    if exists and doesCharExist(ped) then
        changeSkin(ped, skinId)
    end
    sampAddChatMessage("{808080}[VisualHelper] {C0C0C0}Визуальный скин игрока ID " .. id .. " изменен на " .. skinId, -1)
end

-- Локальное изменение ника другому игроку
function cmd_oname(arg)
    local id, newName = arg:match("(%d+)%s+(.+)")
    id = tonumber(id)

    if not id then
        local resetId = tonumber(arg)
        if resetId then
            if originalNames[resetId] then
                sampSetPlayerName(resetId, originalNames[resetId])
                originalNames[resetId] = nil
                sampAddChatMessage("{808080}[VisualHelper] {C0C0C0}Никнейм игрока ID " .. resetId .. " сброшен.", -1)
            else
                sampAddChatMessage("{808080}[VisualHelper] {FF6347}У этого игрока никнейм не менялся.", -1)
            end
            return
        end
        sampAddChatMessage("{808080}[VisualHelper] {FFA500}Используйте: /oname [ID] [Новый ник] {C0C0C0}(или {FFA500}/oname [ID] {C0C0C0}для сброса)", -1)
        return
    end

    if not sampIsPlayerConnected(id) then
        sampAddChatMessage("{808080}[VisualHelper] {FF6347}Игрок не в сети.", -1)
        return
    end

    if not originalNames[id] then
        originalNames[id] = sampGetPlayerNickname(id)
    end

    sampSetPlayerName(id, newName)
    sampAddChatMessage("{808080}[VisualHelper] {C0C0C0}Никнейм игрока ID " .. id .. " изменен на " .. newName, -1)
end

-- Локальное изменение ника себе
function cmd_myname(arg)
    local _, myId = sampGetPlayerIdByCharHandle(PLAYER_PED)
    if not myId then return end

    if arg == "" or not arg then
        if originalNames[myId] then
            sampSetPlayerName(myId, originalNames[myId])
            originalNames[myId] = nil
            sampAddChatMessage("{808080}[VisualHelper] {C0C0C0}Ваш визуальный никнейм сброшен.", -1)
        else
            sampAddChatMessage("{808080}[VisualHelper] {FF6347}Ваш никнейм не менялся.", -1)
        end
        return
    end

    if not originalNames[myId] then
        originalNames[myId] = sampGetPlayerNickname(myId)
    end

    sampSetPlayerName(myId, arg)
    sampAddChatMessage("{808080}[VisualHelper] {C0C0C0}Ваш визуальный никнейм изменен на " .. arg, -1)
end

-- Справка по командам
function cmd_vhelp()
    sampAddChatMessage("{808080}========== [VisualHelper Команды] ==========", -1)
    sampAddChatMessage("{FFA500}/fskin [ID скина] {C0C0C0}- Сменить скин себе (без ID — сброс)", -1)
    sampAddChatMessage("{FFA500}/oskin [ID игрока] [ID скина] {C0C0C0}- Сменить скин другому (без ID скина — сброс)", -1)
    sampAddChatMessage("{FFA500}/myname [Новый Ник] {C0C0C0}- Сменить ник себе (без Ника — сброс)", -1)
    sampAddChatMessage("{FFA500}/oname [ID игрока] [Новый Ник] {C0C0C0}- Сменить ник другому (без Ника — сброс)", -1)
    sampAddChatMessage("{808080}============================================", -1)
end