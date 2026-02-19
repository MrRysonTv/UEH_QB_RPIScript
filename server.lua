-- ############################################################
-- ## Uhrig QB RP Interactions - SERVER
-- ## Verantwortlich für:
-- ## - Commands (/me /do /try /roll)
-- ## - Distanzcheck (wer darf es sehen)
-- ## - Job Restriction (optional)
-- ############################################################

local QBCore = exports['qb-core']:GetCoreObject()

local function dbg(msg)
    if Config.Debug then
        print(("[UHRIG][QB-RP][SERVER] %s"):format(msg))
    end
end

-- ############################################################
-- ## Helper: Job Check (optional)
-- ############################################################
local function isJobAllowed(src)
    if not Config.RestrictToJobs then return true end

    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return false end

    local jobName = Player.PlayerData.job and Player.PlayerData.job.name or nil
    if not jobName then return false end

    return Config.AllowedJobs[jobName] == true
end

-- ############################################################
-- ## Helper: Distanz zwischen 2 Spielern
-- ############################################################
local function getDistance(a, b)
    local pedA = GetPlayerPed(a)
    local pedB = GetPlayerPed(b)
    if not pedA or not pedB then return 9999.0 end

    local ca = GetEntityCoords(pedA)
    local cb = GetEntityCoords(pedB)
    return #(ca - cb)
end

-- ############################################################
-- ## Helper: Broadcast an Spieler in der Nähe
-- ############################################################
local function sendToNearby(src, msgType, message, color)
    local players = QBCore.Functions.GetPlayers()

    for _, pid in ipairs(players) do
        if getDistance(src, pid) <= Config.MaxDistance then
            TriggerClientEvent('uhrig_qb_rp:display', pid, src, msgType, message, color)
        end
    end
end

-- ############################################################
-- ## /me -> RP Action
-- ############################################################
RegisterCommand("me", function(source, args)
    if not (Config.EnableScript and Config.EnableCommands.me) then return end
    if not isJobAllowed(source) then return end

    local text = table.concat(args, " ")
    if text == nil or text == "" then return end

    sendToNearby(source, "me", text, Config.Colors.me)
end, false)

-- ############################################################
-- ## /do -> Situation
-- ############################################################
RegisterCommand("do", function(source, args)
    if not (Config.EnableScript and Config.EnableCommands.doo) then return end
    if not isJobAllowed(source) then return end

    local text = table.concat(args, " ")
    if text == nil or text == "" then return end

    sendToNearby(source, "do", text, Config.Colors.doo)
end, false)

-- ############################################################
-- ## /try -> Erfolg / Fehlschlag
-- ############################################################
RegisterCommand("try", function(source, args)
    if not (Config.EnableScript and Config.EnableCommands.tryy) then return end
    if not isJobAllowed(source) then return end

    local text = table.concat(args, " ")
    if text == nil or text == "" then return end

    local roll = math.random(1, 100)
    local success = roll <= (Config.TrySuccessChance or 50)

    local color = success and Config.Colors.try_success or Config.Colors.try_fail
    local result = success and "Erfolg" or "Fehlschlag"

    sendToNearby(source, "try", ("%s (%s)"):format(text, result), color)
end, false)

-- ############################################################
-- ## /roll -> Würfel
-- ############################################################
RegisterCommand("roll", function(source)
    if not (Config.EnableScript and Config.EnableCommands.roll) then return end
    if not isJobAllowed(source) then return end

    local min = Config.RollMin or 1
    local max = Config.RollMax or 100
    if max < min then max = min end

    local number = math.random(min, max)
    sendToNearby(source, "roll", ("würfelt eine %d"):format(number), Config.Colors.roll)
end, false)

dbg("Server gestartet")
