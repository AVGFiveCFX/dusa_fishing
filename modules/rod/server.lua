if not rawget(_G, 'lib') then
    include('ox_lib', 'init')
end

if not lib then
    return
end

Rod = {}

math.randomseed(os.time())

function SortBaitsByPrice(baitA, baitB)
    return baitA.price < baitB.price
end

table.sort(config.baits, SortBaitsByPrice)

for _, zoneConfig in ipairs(config.fishingZones) do
    if zoneConfig.includeOutside then
        for _, outsideFish in ipairs(config.outside.fishList) do
            table.insert(zoneConfig.fishList, outsideFish)
        end
    end
end

function SelectFishFromList(fishList, baitItem, playerLevel)
    local eligibleFish = {}
    local totalChance = 0

    for _, fishEntry in ipairs(fishList) do
        local fishName = fishEntry

        if type(fishEntry) == 'table' and fishEntry.name then
            fishName = fishEntry.name
        end

        local requiredLevel = fishEntry.minLevel

        if type(fishEntry) == 'table' and fishEntry.minLevel then
            requiredLevel = fishEntry.minLevel
        else
            requiredLevel = config.fish[fishName].requiredLevel
        end

        if playerLevel >= requiredLevel then
            local fishConfig = config.fish[fishName]

            if lib.table.contains(fishConfig.baits, baitItem) then
                table.insert(eligibleFish, {
                    name = fishName,
                    chance = fishConfig.chance,
                })
                totalChance = totalChance + fishConfig.chance
            end
        end
    end

    if #eligibleFish == 0 then
        return nil
    end

    totalChance = math.floor(totalChance)
    local roll = math.random(totalChance)
    local chanceFloor = 1
    local baitIncrease = config.baits[baitItem].increase

    for fishIndex = 1, #eligibleFish do
        local fishChance = eligibleFish[fishIndex].chance + baitIncrease

        if roll >= chanceFloor and roll < chanceFloor + fishChance then
            return eligibleFish[fishIndex].name
        end

        chanceFloor = chanceFloor + fishChance
    end

    return eligibleFish[1].name
end

Framework.OnPlayerLoaded = function(playerSource)
    Player(playerSource).state.isUsedBait = false
end

RegisterServerEvent('fishing:server:resourceStarted', function()
    pcall(Framework.OnPlayerLoaded, source)
end)

local playersUsingRod = {}

if Bridge.Inventory == 'ox_inventory' then
    exports('useRod', function(eventName, itemData, inventoryData)
        local playerSource = inventoryData.id
        local itemName = itemData.name

        if eventName == 'usingItem' then
            for _, rodConfig in pairs(config.fishingRods) do
                if rodConfig.item == itemName then
                    local player = Framework.GetPlayer(playerSource)
                    local playerLevel = levels[player.Identifier].level

                    if playerLevel >= rodConfig.minLevel then
                        TriggerClientEvent('dusa_fishing:ToggleRod', playerSource, rodConfig.model, rodConfig.minLevel)
                        playersUsingRod[playerSource] = true
                    else
                        TriggerClientEvent(
                            'dusa_fishing:ShowNotification',
                            playerSource,
                            locale('notify_not_enough_level', rodConfig.minLevel),
                            'error'
                        )
                    end
                end
            end
        end
    end)

    exports('useBait', function(eventName, itemData, inventoryData)
        local playerSource = inventoryData.id

        if eventName == 'usingItem' then
            for _, baitConfig in pairs(config.baits) do
                if baitConfig.item == itemData.name then
                    local player = Framework.GetPlayer(playerSource)
                    local identifier = player.Identifier

                    if not Player(playerSource).state.isUsingRod then
                        TriggerClientEvent(
                            'dusa_fishing:ShowNotification',
                            playerSource,
                            locale('equip_rod_firstly'),
                            'error'
                        )
                        return
                    end

                    if Player(playerSource).state.isUsedBait then
                        TriggerClientEvent(
                            'dusa_fishing:ShowNotification',
                            playerSource,
                            locale('already_used_bait'),
                            'error'
                        )
                        return
                    end

                    local playerLevel = levels[identifier].level

                    if playerLevel >= baitConfig.minLevel then
                        Rod.StartFishing(playerSource, baitConfig.item)
                    else
                        TriggerClientEvent(
                            'dusa_fishing:ShowNotification',
                            playerSource,
                            locale('notify_not_enough_level', baitConfig.minLevel),
                            'error'
                        )
                    end
                end
            end
        end
    end)
else
    SetTimeout(2000, function()
        for _, rodConfig in pairs(config.fishingRods) do
            Framework.CreateUseableItem(rodConfig.item, function(playerSource)
                local player = Framework.GetPlayer(playerSource)
                local playerLevel = levels[player.Identifier].level

                if playerLevel >= rodConfig.minLevel then
                    TriggerClientEvent('dusa_fishing:ToggleRod', playerSource, rodConfig.model, rodConfig.minLevel)
                    playersUsingRod[playerSource] = true
                else
                    TriggerClientEvent(
                        'dusa_fishing:ShowNotification',
                        playerSource,
                        locale('notify_not_enough_level', rodConfig.minLevel),
                        'error'
                    )
                end
            end)
        end
    end)

    CreateThread(function()
        for _, baitConfig in pairs(config.baits) do
            Framework.CreateUseableItem(baitConfig.item, function(playerSource)
                local player = Framework.GetPlayer(playerSource)
                local identifier = player.Identifier

                if not Player(playerSource).state.isUsingRod then
                    TriggerClientEvent(
                        'dusa_fishing:ShowNotification',
                        playerSource,
                        locale('equip_rod_firstly'),
                        'error'
                    )
                    return
                end

                if Player(playerSource).state.isUsedBait then
                    TriggerClientEvent(
                        'dusa_fishing:ShowNotification',
                        playerSource,
                        locale('already_used_bait'),
                        'error'
                    )
                    return
                end

                local playerLevel = levels[identifier].level

                if playerLevel >= baitConfig.minLevel then
                    Rod.StartFishing(playerSource, baitConfig.item)
                else
                    TriggerClientEvent(
                        'dusa_fishing:ShowNotification',
                        playerSource,
                        locale('notify_not_enough_level', baitConfig.minLevel),
                        'error'
                    )
                end
            end)
        end
    end)
end

function Rod.StartFishing(playerSource, baitItem)
    local player = Framework.GetPlayer(playerSource)
    local identifier = player.Identifier
    local playerLevel = levels[identifier].level
    local hasWater, currentZone = lib.callback.await('dusa_fishing:getCurrentZone', playerSource)

    if not hasWater then
        playersUsingRod[playerSource] = nil
        return
    end

    if currentZone then
        local zoneConfig = config.fishingZones[currentZone.index]
        local zoneLocation = zoneConfig.locations[currentZone.locationIndex]
        local playerCoords = GetEntityCoords(GetPlayerPed(playerSource))

        if #(playerCoords - zoneLocation) > zoneConfig.radius then
            playersUsingRod[playerSource] = nil
            return
        end
    end

    local fishList

    if currentZone then
        local zoneConfig = config.fishingZones[currentZone.index]
        fishList = zoneConfig.fishList
    end

    if not fishList then
        fishList = config.outside.fishList
    end

    if Framework.GetItemCount(playerSource, baitItem) <= 0 then
        TriggerClientEvent('dusa_fishing:ShowNotification', playerSource, locale('no_bait'), 'error')
        playersUsingRod[playerSource] = nil
        return
    end

    local selectedFish = SelectFishFromList(fishList, baitItem, playerLevel)

    if not selectedFish then
        TriggerClientEvent(
            'dusa_fishing:ShowNotification',
            playerSource,
            locale('notify_zone_not_enough_level', 1),
            'error'
        )
        playersUsingRod[playerSource] = nil
        return
    end

    Player(playerSource).state.isUsedBait = true
    Framework.RemoveItem(playerSource, baitItem, 1)
    TriggerClientEvent('dusa_fishing:StartFishing', playerSource, config.fish[selectedFish])
    playersUsingRod[playerSource] = nil
end

RegisterServerEvent('dusa_fishing:server:StartFishing', Rod.StartFishing)

RegisterServerEvent('dusa_fishing:AddCaughtFish')

AddEventHandler('dusa_fishing:AddCaughtFish', function()
    local playerSource = source
    local player = Framework.GetPlayer(playerSource)
    local fishName = string.lower(Player(playerSource).state.currentFish.name)
    local sellPrice = ServerConfig.Sell.Prices[fishName]

    if not sellPrice then
        lib.print.error(
            '[CHEATER WARNING] player tried to add another item (game id, name, rp name, identifier)',
            playerSource,
            player.Name,
            player.Firstname .. ' ' .. player.Lastname,
            player.Identifier
        )
        BanDropExploiter(playerSource, 'Player tried to add another item')
        return
    end

    AddXP(config.fish[fishName].xpreward)
    Framework.AddItem(playerSource, fishName, 1)
    Player(playerSource).state.isUsedBait = false
end)

lib.callback.register('dusa_fishing:createSynchronizedRod', function(playerSource, modelHash, spawnCoords)
    local rodEntity = CreateObjectNoOffset(modelHash, spawnCoords.x, spawnCoords.y, spawnCoords.z, true, true, false)
    local netId = NetworkGetNetworkIdFromEntity(rodEntity)

    Player(playerSource).state.isUsingRod = true
    Player(playerSource).state.isUsedBait = false

    return netId
end)

RegisterServerEvent('dusa_fishing:removeSynchronizedObject', function(netIdA, netIdB, netIdC)
    local playerSource = source
    TriggerClientEvent('dusa_fishing:deleteObject', -1, playerSource, netIdA, netIdB, netIdC)
end)

return Rod
