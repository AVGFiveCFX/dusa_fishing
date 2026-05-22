levels = {}

if not rawget(_G, 'lib') then
    include('ox_lib', 'init')
end

if not lib then
    return
end

MySQL.ready(function()
    local storedLevels = db.getLevels()
    for _, row in ipairs(storedLevels) do
        local decodedLevel = json.decode(row.level)
        levels[row.identifier] = {
            xp = decodedLevel.xp,
            level = decodedLevel.level,
        }
    end
end)

AddEventHandler('txAdmin:events:serverShuttingDown', db.saveLevels)

AddEventHandler('txAdmin:events:scheduledRestart', function(eventData)
    if eventData.secondsRemaining ~= 60 then
        return
    end
    db.saveLevels(levels)
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName == cache.resource then
        db.saveLevels(levels)
    end
end)

function CreateDefaultPlayerLevel(identifier)
    levels[identifier] = {
        xp = 1.0,
        level = 1,
    }
    db.createPlayer(identifier, json.encode(levels[identifier]))
end

lib.callback.register('dusa_fishing:getLevel', function(source)
    local player = Framework.GetPlayer(source)
    if not player then
        return
    end
    local identifier = player.Identifier
    if not levels[identifier] then
        CreateDefaultPlayerLevel(identifier)
    end
    return levels[identifier]
end)

function AddXP(xpAmount)
    local player = Framework.GetPlayer(source)
    local identifier = player.Identifier
    local previousXP = math.floor(levels[identifier].xp)
    local currentLevel = levels[identifier].level
    local newXP = math.floor(previousXP + xpAmount)

    for _, levelEntry in pairs(config.levelSystem) do
        if currentLevel == levelEntry.level then
            if newXP > levelEntry.xp then
                if currentLevel == #config.levelSystem then
                    return
                end
                if previousXP < levelEntry.xp then
                    local xpToCap = levelEntry.xp - previousXP
                    newXP = previousXP + xpToCap
                    levels[identifier].xp = newXP + 0.0
                    db.savePlayerLevel(identifier, levels[identifier])
                    TriggerClientEvent('dusa_fishing:ShowNotification', source, locale('added_xp', levelEntry.xp - previousXP), 'success')
                    TriggerClientEvent('dusa_fishing:updateLevel', source, levels[identifier])
                    return
                end
                previousXP = levelEntry.xp
                TriggerClientEvent('dusa_fishing:ShowNotification', source, locale('already_max_xp', xpAmount), 'success')
                return
            end
        end
    end

    levels[identifier].xp = newXP + 0.0
    db.savePlayerLevel(identifier, levels[identifier])
    TriggerClientEvent('dusa_fishing:ShowNotification', source, locale('added_xp', xpAmount), 'success')
    TriggerClientEvent('dusa_fishing:updateLevel', source, levels[identifier])
end

RegisterNetEvent('dusa_fishing:addXP', AddXP)

function UpgradeLevel(targetLevel)
    local playerSource = source
    local player = Framework.GetPlayer(playerSource)
    local identifier = player.Identifier

    if targetLevel > #config.levelSystem then
        TriggerClientEvent('dusa_fishing:ShowNotification', playerSource, locale('you_already_max_level'), 'error')
        return
    end

    levels[identifier].level = targetLevel
    levels[identifier].xp = 1.0

    if targetLevel <= 4 then
        local previousRodItem = 'rod_' .. (targetLevel - 1)
        if Framework.GetItem(playerSource, previousRodItem) then
            Framework.RemoveItem(playerSource, previousRodItem, 1)
        end
        Framework.AddItem(playerSource, 'rod_' .. targetLevel, 1)
    end

    db.savePlayerLevel(identifier, levels[identifier])
    TriggerClientEvent('dusa_fishing:updateLevel', playerSource, levels[identifier])
end

RegisterNetEvent('dusa_fishing:upgradeLevel', UpgradeLevel)
