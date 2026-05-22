local spawnedTackleNetIds = {}

RegisterNetEvent('dusa_fishing:pickupBaitBucket', function(pickupData)
    local playerSource = source
    local playerPed = GetPlayerPed(playerSource)
    local netId = pickupData.netId
    local tackleEntity = NetworkGetEntityFromNetworkId(netId)

    if tackleEntity == 0 then
        return
    end

    if #(GetEntityCoords(playerPed) - GetEntityCoords(tackleEntity)) > 2.0 then
        return
    end

    Framework.AddItem(playerSource, 'tackle_box', 1)
    Wait(200)
    DeleteEntity(tackleEntity)

    local remainingNetIds = {}
    for index = 1, #spawnedTackleNetIds do
        if spawnedTackleNetIds[index] ~= netId then
            remainingNetIds[#remainingNetIds + 1] = spawnedTackleNetIds[index]
        end
    end
    spawnedTackleNetIds = remainingNetIds
end)

RegisterNetEvent('dusa_fishing:grabBaitFromBucket', function(bucketData)
    local playerSource = source
    local playerPed = GetPlayerPed(playerSource)
    local netId = bucketData.netId
    local bucketEntity = NetworkGetEntityFromNetworkId(netId)

    if bucketEntity == 0 then
        return
    end

    local entityState = Entity(bucketEntity).state
    local baitCount = entityState.bait

    if baitCount <= 0 then
        return
    end

    if #(GetEntityCoords(playerPed) - GetEntityCoords(bucketEntity)) > 2.0 then
        return
    end

    entityState.bait = baitCount - 1
    Framework.AddItem(playerSource, 'fishbait', 1)
end)

RegisterNetEvent('dusa_fishing:spawnNewTackle', function(placementCoords, modelHash)
    local playerSource = source
    local playerPed = GetPlayerPed(playerSource)
    local player = Framework.GetPlayer(playerSource)

    if #(GetEntityCoords(playerPed) - placementCoords) > 2.0 then
        return
    end

    local tackleEntity = CreateObjectNoOffset(modelHash, placementCoords.x, placementCoords.y, placementCoords.z, true, true, false)
    FreezeEntityPosition(tackleEntity, true)

    Entity(tackleEntity).state.owner = playerPed

    local netId = NetworkGetNetworkIdFromEntity(tackleEntity)
    spawnedTackleNetIds[#spawnedTackleNetIds + 1] = netId

    TriggerClientEvent('dusa_fishing:createTackleTarget', playerSource, netId, playerSource)

    local stashLabel = 'Tackle Box-' .. player.Identifier
    Framework.RegisterStash(stashLabel, 10, 100000, true)
    Framework.RemoveItem(playerSource, 'tackle_box', 1)
end)

if Bridge.Inventory == 'ox_inventory' then
    exports('useTackleBox', function(eventName, _, inventoryData)
        local playerSource = inventoryData.id
        if eventName == 'usingItem' then
            local player = Framework.GetPlayer(playerSource)
            if player then
                TriggerClientEvent('dusa_fishing:placeTackle', playerSource)
            end
        end
    end)
else
    Framework.CreateUseableItem('tackle_box', function(playerSource)
        local player = Framework.GetPlayer(playerSource)
        if player then
            TriggerClientEvent('dusa_fishing:placeTackle', playerSource)
        end
    end)
end
