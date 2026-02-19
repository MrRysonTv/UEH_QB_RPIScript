Config = {}

-- ############################################################
-- ## Allgemein
-- ############################################################
Config.EnableScript = true
Config.Debug = false

-- ############################################################
-- ## Anzeige
-- ############################################################
Config.MaxDistance = 15.0          -- Sichtweite für andere Spieler
Config.DisplayTimeMs = 7000        -- Wie lange Text angezeigt wird
Config.MaxStack = 3               -- Wie viele Texte gleichzeitig pro Spieler (gegen Spam)

-- ############################################################
-- ## Cooldowns (Anti-Spam)
-- ############################################################
Config.CooldownMs = 2000          -- Cooldown pro Spieler pro Command

-- ############################################################
-- ## /try & /roll
-- ############################################################
Config.TrySuccessChance = 50      -- Prozent (0-100)
Config.RollMin = 1
Config.RollMax = 100

-- ############################################################
-- ## Darstellung: 3D Text
-- ############################################################
Config.Use3DText = true
Config.TextHeight = 1.0           -- Höhe über dem Kopf
Config.TextScale = 0.35
Config.TextFont = 4

-- ############################################################
-- ## Farben (RGB)
-- ############################################################
Config.Colors = {
    me = {255, 255, 255},
    doo = {0, 200, 255},
    try_success = {0, 255, 0},
    try_fail = {255, 0, 0},
    roll = {255, 200, 0}
}

-- ############################################################
-- ## Optional: Command Enable/Disable
-- ############################################################
Config.EnableCommands = {
    me = true,
    doo = true,
    tryy = true,  -- absichtlich tryy als key, damit "try" nicht mit Lua reserved kollidiert
    roll = true
}

-- ############################################################
-- ## Optional: Job Restrictions (wenn leer -> alle dürfen)
-- ## Beispiel: Config.AllowedJobs = { ['police']=true, ['ambulance']=true }
-- ############################################################
Config.RestrictToJobs = false
Config.AllowedJobs = {
    -- ['police'] = true,
}
