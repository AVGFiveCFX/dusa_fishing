if not lib then
    return
end

Fishing = {}
fishingRopeData = {}

local playerState = LocalPlayer.state
local rodBaitReady = false
local zoneBlips = {}
local fishingZones = {}
local currentZoneInfo = nil

playerState.rod = nil
playerState.lastFish = nil

SetTimeout(250, function()
    lib.callback.await('dusa_fishing:shopCfg', false, config.shop)
end)

CreateThread(function()
    if not Framework.Player.Loaded and cache.ped then
        pcall(Framework.OnPlayerLoaded)
    end
end)

function Framework.OnPlayerLoaded()
    Framework.Player.Loaded = true
    TriggerServerEvent('fishing:server:resourceStarted')
    lib.callback('dusa_fishing:getLevel', 100, updated)
end

function SortBaitsByPrice(baitA, baitB)
    return baitA.price < baitB.price
end

table.sort(config.baits, SortBaitsByPrice)

function UpdateFishingZoneBlips(playerLevel)
    for _, blipEntry in ipairs(zoneBlips) do
        RemoveBlip(blipEntry.normal)
        RemoveBlip(blipEntry.radius)
    end

    table.wipe(zoneBlips)

    for zoneIndex, zoneConfig in ipairs(config.fishingZones) do
        if zoneConfig.blip and zoneConfig.blip.enabled then
            if playerLevel >= zoneConfig.minLevel then
                for _, locationCoords in ipairs(zoneConfig.locations) do
                    local normalBlip = Functions.createBlip(locationCoords, {
                        name = zoneConfig.blip.name,
                        sprite = zoneConfig.blip.sprite,
                        color = 0,
                        scale = zoneConfig.blip.scale,
                    })

                    local radiusBlip = Functions.createRadiusBlip(
                        locationCoords,
                        zoneConfig.radius,
                        zoneConfig.blip.color
                    )

                    table.insert(zoneBlips, {
                        normal = normalBlip,
                        radius = radiusBlip,
                    })
                end
            end
        end
    end
end

function SetupFishingZones(playerLevel)
    for _, zoneHandle in ipairs(fishingZones) do
        zoneHandle:remove()
    end

    table.wipe(fishingZones)

    if not playerLevel then
        playerLevel = 1
    end

    for zoneIndex, zoneConfig in ipairs(config.fishingZones) do
        if playerLevel >= zoneConfig.minLevel then
            for locationIndex, locationCoords in ipairs(zoneConfig.locations) do
                local zoneHandle = lib.zones.sphere({
                    coords = locationCoords,
                    radius = zoneConfig.radius,
                    debug = config.debugzone,
                    onEnter = function()
                        if currentZoneInfo and currentZoneInfo.index == zoneIndex then
                            if currentZoneInfo.locationIndex == locationIndex then
                                return
                            end
                        end

                        currentZoneInfo = {
                            index = zoneIndex,
                            locationIndex = locationIndex,
                        }

                        if zoneConfig.message then
                            Functions.Notify(zoneConfig.message.enter, 'success')
                        end
                    end,
                    onExit = function()
                        local shouldClearZone = false

                        if currentZoneInfo and currentZoneInfo.index == zoneIndex then
                            if currentZoneInfo.locationIndex == locationIndex then
                                shouldClearZone = true
                            end
                        end

                        if not shouldClearZone then
                            return
                        end

                        currentZoneInfo = nil

                        if zoneConfig.message then
                            Functions.Notify(zoneConfig.message.exit, 'inform')
                        end
                    end,
                })

                table.insert(fishingZones, zoneHandle)
            end
        end
    end
end

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then
        return
    end

    Rod.Delete()
    DeleteEntity(fish_obj)
    DeleteObject(fish_obj)
    DeleteEntity(playerState.rod)
    DeleteObject(playerState.rod)
    DeleteEntity(ball)
    DeleteObject(ball)
    playerState.rod = nil
end)

function Update(playerLevel)
    UpdateFishingZoneBlips(playerLevel)
    SetupFishingZones(playerLevel)
end

function CreateLegacyRodObjects()
    local rodModels = {
        -2028271961,
        -1799118344,
        -1434071684,
        701123491,
    }

    local selectedRodModel = rodModels[math.random(1, 4)]

    lib.requestModel(selectedRodModel)

    local playerCoords = GetEntityCoords(cache.ped)
    local handBoneIndex = GetPedBoneIndex(cache.ped, 18905)

    rodObject = CreateObject(selectedRodModel, playerCoords.x, playerCoords.y, playerCoords.z, true, true, false)
    ballObj = CreateObject(-1388647941, playerCoords.x, playerCoords.y, playerCoords.z, true, true, false)
    physicCan = CreateObject(1786752042, playerCoords.x, playerCoords.y, playerCoords.z, true, true, false)
    physicCan_2 = CreateObject(1786752042, playerCoords.x, playerCoords.y, playerCoords.z, true, true, false)

    AttachEntityToEntity(
        physicCan_2,
        rodObject,
        0,
        0.0,
        0.0,
        2.7,
        0.0,
        0.0,
        0.0,
        true,
        true,
        false,
        true,
        1,
        true
    )

    AttachEntityToEntity(
        physicCan,
        ballObj,
        0,
        0.0,
        0.0,
        0.0,
        0.0,
        0.0,
        0.0,
        true,
        true,
        false,
        true,
        1,
        true
    )

    AttachEntityToEntity(
        ballObj,
        rodObject,
        0,
        0.0,
        0.0,
        2.7,
        0.0,
        0.0,
        0.0,
        true,
        true,
        false,
        true,
        1,
        true
    )

    AttachEntityToEntity(
        rodObject,
        cache.ped,
        handBoneIndex,
        0.1,
        0.05,
        0.0,
        70.0,
        120.0,
        160.0,
        true,
        true,
        false,
        true,
        1,
        true
    )

    SetEntityCollision(rodObject, true, true)
    SetModelAsNoLongerNeeded(selectedRodModel)

    return rodObject
end

function Fishing.UseRod()
    if playerState.rod ~= nil then
        DeleteEntity(playerState.rod)
        DeleteObject(playerState.rod)
        playerState.rod = nil
    else
        playerState.rod = CreateLegacyRodObjects()

        local waterPromise = promise.new()
        local waterCheckInterval = SetInterval(function()
            if IsEntityInWater(ballObj) then
                rodBaitReady = true
                waterPromise:resolve(true)
            end
        end, 100)

        Citizen.Await(waterPromise)

        if waterCheckInterval then
            ClearInterval(waterCheckInterval)
            waterCheckInterval = nil
        end
    end
end

function CreateFishMarkerObject(coords, waterDepth)
    local fishMarkerModel = -1917876823

    lib.requestModel(fishMarkerModel)

    local fishMarkerObject = CreateObject(
        fishMarkerModel,
        coords.x,
        coords.y,
        coords.z - waterDepth,
        true,
        true,
        false
    )

    SetModelAsNoLongerNeeded(fishMarkerModel)
    SetEntityDrawOutline(fishMarkerObject, true)
    SetEntityDrawOutlineColor(247, 232, 8)

    return fishMarkerObject
end

function CheckFishingWater()
    if IsPedSwimming(cache.ped) or IsPedInAnyVehicle(cache.ped, true) then
        return false
    end

    local headCoords = GetPedBoneCoords(cache.ped, 31086, 0.0, 0.0, 0.0)
    local probeCoords = GetOffsetFromEntityInWorldCoords(cache.ped, 0.0, 45.0, -27.5)
    local hasWater = TestProbeAgainstAllWater(
        headCoords.x,
        headCoords.y,
        headCoords.z,
        probeCoords.x,
        probeCoords.y,
        probeCoords.z
    )

    if not hasWater then
        Functions.Notify(locale('no_water'), 'error')
    end

    return hasWater, probeCoords
end

lib.callback.register('dusa_fishing:getCurrentZone', function()
    return CheckFishingWater(), currentZoneInfo
end)

function SetFishingRagdoll(canRagdoll)
    SetPedCanRagdoll(cache.ped, canRagdoll)
    SetPedCanRagdollFromPlayerImpact(cache.ped, canRagdoll)
    SetPedRagdollOnCollision(cache.ped, canRagdoll)
end

local castLineStarted = false

function Fishing.Fish(castCoords)
    local zoneConfig = config.fishingZones[currentZoneInfo]

    if not zoneConfig then
        zoneConfig = config.outside
    end

    lib.requestAnimDict('mini@tennis')
    lib.requestAnimDict('amb@world_human_stand_fishing@idle_a')
    SetFishingRagdoll(false)

    while not HasAnimDictLoaded('mini@tennis') do
        Wait(100)
    end

    local castPromise = promise.new()

    local cancelInterval = SetInterval(function()
        if IsControlPressed(0, 38) then
            return
        end

        if castLineStarted then
            if IsEntityPlayingAnim(PlayerPedId(), 'mini@tennis', 'forehand_ts_md_far', 3) then
                return
            end

            if IsEntityPlayingAnim(PlayerPedId(), 'amb@world_human_stand_fishing@idle_a', 'idle_c', 3) then
                return
            end
        end

        lib.hideTextUI()
        castPromise:resolve(false)
    end, 100)

    CreateThread(function()
        TriggerServerEvent('dusa_fishing:s:throwLine', castCoords, zoneConfig)
        castLineStarted = true
    end)

    Citizen.Await(castPromise)

    if cancelInterval then
        ClearInterval(cancelInterval)
        cancelInterval = nil
    end

    DeleteEntity(object)
    ClearPedTasks(cache.ped)
    SetFishingRagdoll(true)
    castLineStarted = false
end

function Fishing.CreateFish(castCoords, waterDepth)
    if rodBaitReady then
        fish_obj = CreateFishMarkerObject(castCoords, waterDepth)

        DetachEntity(physicCan, false, true)
        DeleteObject(ballObj)
        DeleteEntity(ballObj)

        AttachEntityToEntity(
            physicCan,
            fish_obj,
            0,
            0.0,
            0.0,
            0.0,
            0.0,
            0.0,
            0.0,
            true,
            true,
            false,
            true,
            1,
            true
        )
    end
end

exports('CreateFish', Fishing.CreateFish)

function createRope()
    local ropeStartCoords = GetEntityCoords(physicCan_2, false)
    local ropeEndCoords = GetEntityCoords(physicCan)

    if not RopeAreTexturesLoaded() then
        RopeLoadTextures()
    end

    local ropeHandle = AddRope(
        0.0,
        0.0,
        0.0,
        0.0,
        0.0,
        0.0,
        50.0,
        5,
        50.0,
        0.25,
        0.0,
        false,
        false,
        false,
        1.0,
        false,
        0
    )

    while not DoesRopeExist(ropeHandle) do
        Wait(100)
    end

    fishingRopeData.rope = ropeHandle

    RopeDrawShadowEnabled(true)
    StartRopeWinding(ropeHandle)
    RopeForceLength(ropeHandle, 0.3)

    AttachEntitiesToRope(
        ropeHandle,
        physicCan,
        physicCan_2,
        ropeEndCoords[1],
        ropeEndCoords[2],
        ropeEndCoords[3] - 0.05,
        ropeStartCoords[1],
        ropeStartCoords[2],
        ropeStartCoords[3] + 2.5,
        0.3,
        0,
        0
    )

    return ropeHandle
end

return Fishing
