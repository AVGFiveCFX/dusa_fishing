if not rawget(_G, 'lib') then
    include('ox_lib', 'init')
end

if not lib then
    return
end

IsPlacingPreview = false
placementPreviewObject = nil

Tackle = {}

RegisterNetEvent('dusa_fishing:pickupBucket', function(targetData)
    Target.RemoveEntity(targetData.parameters.netId, {
        locale('open_tackle'),
        locale('pick_tackle'),
    })

    if lib.progressBar({
        duration = 2000,
        label = locale('picking_up'),
        useWhileDead = false,
        canCancel = true,
        disable = { car = true },
    }) then
        TriggerServerEvent('dusa_fishing:pickupBaitBucket', {
            netId = targetData.parameters.netId,
        })
    end
end)

function CancelPlacement()
    IsPlacingPreview = false
    DeleteObject(placementPreviewObject)
    placementPreviewObject = nil
    lib.hideTextUI()
end

function PlaceSpawnedObject(placementCoords, modelHash)
    LocalPlayer.state.invHotkeys = false
    lib.hideTextUI()

    if lib.progressCircle({
        duration = 2000,
        position = 'bottom',
        useWhileDead = false,
        canCancel = true,
        disable = { car = true },
    }) then
        FreezeEntityPosition(placementPreviewObject, true)
        IsPlacingPreview = false
        TriggerServerEvent('dusa_fishing:spawnNewTackle', placementCoords, modelHash)
        DeleteObject(placementPreviewObject)
        placementPreviewObject = nil
        HasAlreadyPlacedTable = true
        LocalPlayer.state.invHotkeys = true
    else
        CancelPlacement()
        LocalPlayer.state.invHotkeys = true
    end
end

function CreatePreviewedObject(modelHash, enforceDistance)
    IsPlacingPreview = true
    lib.requestModel(modelHash)

    placementPreviewObject = CreateObject(modelHash, GetEntityCoords(cache.ped), true, true, false)
    SetEntityAlpha(placementPreviewObject, 150, false)
    SetEntityCollision(placementPreviewObject, false, false)
    FreezeEntityPosition(placementPreviewObject, true)
    lib.showTextUI(locale('place_tackle') .. '\n' .. locale('cancel_tackle'))

    while IsPlacingPreview do
        local hit, _, hitCoords = lib.raycast.cam(1, 4)

        if hit then
            SetEntityCoords(placementPreviewObject, hitCoords.x, hitCoords.y, hitCoords.z)
            PlaceObjectOnGroundProperly(placementPreviewObject)

            local distanceFromPlayer = #(hitCoords - GetEntityCoords(cache.ped))

            if IsControlJustPressed(0, 44) then
                CancelPlacement()
            end

            if IsControlJustPressed(0, 38) then
                if not enforceDistance then
                    PlaceSpawnedObject(hitCoords, modelHash)
                    return
                end

                if distanceFromPlayer < 3.5 then
                    PlaceSpawnedObject(hitCoords, modelHash)
                else
                    lib.notify({
                        title = 'Placement',
                        description = 'you may not place this object here...',
                        style = {
                            backgroundColor = '#141517',
                            color = '#909296',
                        },
                        icon = 'xmark',
                        iconColor = 'red',
                    })
                end
            end
        end

        Wait(1)
    end
end

function Tackle.CreateTarget(netId, ownerSource)
    while not NetworkDoesNetworkIdExist(netId) do
        Wait(10)
    end

    local targetOptions = {
        {
            label = locale('open_tackle'),
            icon = 'fas fa-box-open',
            onSelect = function()
                Framework.OpenStash('Tackle Box-' .. Framework.Player.Identifier)
            end,
            parameters = {
                netId = netId,
                source = ownerSource,
            },
        },
        {
            label = locale('pick_tackle'),
            icon = 'fas fa-arrow-rotate-left',
            event = 'dusa_fishing:pickupBucket',
            parameters = {
                netId = netId,
            },
        },
    }

    if #targetOptions == 0 then
        targetOptions = { targetOptions }
    end

    local entity = NetworkGetEntityFromNetworkId(netId)
    Target.AddEntity(entity, targetOptions)
end

RegisterNetEvent('dusa_fishing:createTackleTarget', Tackle.CreateTarget)

function Tackle.Place()
    if IsPlacingPreview then
        return
    end
    CreatePreviewedObject('prop_lm_fishingbox1', true)
end

RegisterNetEvent('dusa_fishing:placeTackle', Tackle.Place)

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        CancelPlacement()
    end
end)

return Tackle
