-- ############################################################
-- ## Uhrig QB RP Interactions - CLIENT
-- ## Verantwortlich für:
-- ## - 3D Text Darstellung
-- ## - Cooldown / Anti-Spam (clientseitig zusätzlich)
-- ## - Text-Stacking pro Spieler
-- ############################################################

local cooldownUntil = 0

-- pro Sender (ServerId) speichern wir eine Liste von Texten
local active = {}  -- active[senderId] = { {msg="", color={}, expires=..., offset=...}, ... }

local function dbg(msg)
    if Config.Debug then
        print(("[UHRIG][QB-RP][CLIENT] %s"):format(msg))
    end
end

-- ############################################################
-- ## Helper: 3D Text zeichnen
-- ############################################################
local function DrawText3D(coords, text, color)
    local onScreen, x, y = World3dToScreen2d(coords.x, coords.y, coords.z)
    if not onScreen then return end

    SetTextScale(Config.TextScale or 0.35, Config.TextScale or 0.35)
    SetTextFont(Config.TextFont or 4)
    SetTextProportional(1)
    SetTextColour(color[1], color[2], color[3], 215)
    SetTextCentre(1)
    SetTextEntry("STRING")
    AddTextComponentString(text)
    DrawText(x, y)
end

-- ############################################################
-- ## Event: Anzeige empfangen
-- ############################################################
RegisterNetEvent('uhrig_qb_rp:display', function(senderServerId, msgType, message, color)
    if not (Config.EnableScript and Config.Use3DText) then return end

    -- Anti-Spam: globaler Cooldown auf diesem Client (optional)
    local now = GetGameTimer()
    if now < cooldownUntil then
        return
    end
    cooldownUntil = now + (Config.CooldownMs or 2000)

    if not active[senderServerId] then
        active[senderServerId] = {}
    end

    -- Stack-Limit pro Spieler
    local list = active[senderServerId]
    if #list >= (Config.MaxStack or 3) then
        table.remove(list, 1)
    end

    -- Offset damit mehrere Zeilen untereinander stehen
    local offset = (#list) * 0.12

    table.insert(list, {
        msg = message,
        color = color,
        expires = now + (Config.DisplayTimeMs or 7000),
        offset = offset
    })

    dbg(("Text erhalten von %s (%s)"):format(senderServerId, msgType))
end)

-- ############################################################
-- ## Render Loop: aktive Texte zeichnen
-- ############################################################
CreateThread(function()
    while true do
        Wait(0)

        if not (Config.EnableScript and Config.Use3DText) then
            goto continue
        end

        local now = GetGameTimer()

        for senderId, list in pairs(active) do
            local player = GetPlayerFromServerId(senderId)
            if player ~= -1 then
                local ped = GetPlayerPed(player)
                local baseCoords = GetEntityCoords(ped) + vector3(0.0, 0.0, Config.TextHeight or 1.0)

                -- abgelaufene Texte entfernen + neu-offsetten
                for i = #list, 1, -1 do
                    if now > list[i].expires then
                        table.remove(list, i)
                    end
                end

                -- offsets neu vergeben nach cleanup
                for i = 1, #list do
                    list[i].offset = (i - 1) * 0.12
                end

                -- zeichnen
                for i = 1, #list do
                    local item = list[i]
                    DrawText3D(baseCoords + vector3(0.0, 0.0, item.offset), item.msg, item.color)
                end
            end

            -- wenn Liste leer -> key entfernen
            if #list == 0 then
                active[senderId] = nil
            end
        end

        ::continue::
    end
end)
