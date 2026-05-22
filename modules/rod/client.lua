if not rawget(_G, 'lib') then
    include('ox_lib', 'init')
end

if not lib then
    return
end

inWater = false
rodThrowingActive = false

LocalPlayer.state:set('isUsingRod', false, true)

Rod = {
    Object = nil,
    Rope = {},
}

local rodModelHashes = {
    -2028271961,
    -1799118344,
    -1434071684,
    701123491,
}

function PickRandomRodModel(modelList)
    local randomIndex = math.random(1, #modelList)
    local selectedModel = nil
    for _ = 1, #modelList do
        selectedModel = modelList[randomIndex]
    end
    return selectedModel
end

function DisableRodCombatControls()
    CreateThread(function()
        while LocalPlayer.state.isUsingRod do
            Wait(0)
            DisableControlAction(0, 24, true)
            DisableControlAction(0, 25, true)
        end
    end)
end

function Rod.Toggle(rodModel, rodLevel)
    LocalPlayer.state.rodLevel = rodLevel

    if LocalPlayer.state.isUsingRod then
        Rod.Delete()
    else
        Rod.Create(rodModel)
        DisableRodCombatControls()
    end
end

RegisterNetEvent('dusa_fishing:ToggleRod', Rod.Toggle)

function Rod.Create(rodModel)
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)

    if not rodModel then
        rodModel = PickRandomRodModel(rodModelHashes)
    end

    lib.requestModel(rodModel)

    Rod.Object = CreateObjectNoOffset(rodModel, playerCoords, true, true, false)
    NetworkRegisterEntityAsNetworked(Rod.Object)

    LocalPlayer.state:set('isUsingRod', true, true)
    LocalPlayer.state:set('isUsedBait', false, true)
    Rod.LoadRope()
end

function Rod.LoadRope()
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local rodCoords = GetEntityCoords(Rod.Object)

    lib.requestModel('prop_pool_ball_01')

    Rod.RopeObject = CreateObjectNoOffset('prop_pool_ball_01', playerCoords, false, true, false)
    SetEntityAlpha(Rod.RopeObject, 0, false)

    local ropeObjectCoords = GetEntityCoords(Rod.RopeObject)

    if not RopeAreTexturesLoaded() then
        RopeLoadTextures()
    end

    Rod.Rope = AddRope(0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 50.0, 5, 0.3, 0.25, 0.0, false, false, false, 1.0, false, 0)

    while not DoesRopeExist(Rod.Rope) do
        Wait(100)
    end

    RopeDrawShadowEnabled(true)
    StartRopeWinding(Rod.Rope)
    RopeForceLength(Rod.Rope, 0.3)
    StopRopeWinding(Rod.Rope)

    AttachEntitiesToRope(
        Rod.Rope,
        Rod.RopeObject,
        Rod.Object,
        ropeObjectCoords.x,
        ropeObjectCoords.y,
        ropeObjectCoords.z - 0.05,
        rodCoords.x,
        rodCoords.y,
        rodCoords.z + 2.65,
        0.3,
        0,
        0
    )

    AttachEntityToEntity(
        Rod.Object,
        playerPed,
        GetPedBoneIndex(playerPed, 18905),
        0.1,
        0.05,
        0,
        80.0,
        120.0,
        160.0,
        true,
        true,
        false,
        true,
        1,
        true
    )
end

function Rod.Delete()
    if not Rod.Object then
        return
    end

    if Rod.Rope and DoesRopeExist(Rod.Rope) then
        DeleteRope(Rod.Rope)
        Rod.Rope = nil
    end

    DeleteEntity(Rod.Object)
    Rod.Object = nil

    if Rod.RopeObject then
        DeleteEntity(Rod.RopeObject)
        Rod.RopeObject = nil
    end

    ClearPedTasks(cache.ped)
    LocalPlayer.state:set('isUsingRod', false, true)
    LocalPlayer.state:set('isUsedBait', false, true)
    rodThrowingActive = false
    Hook.FinishMinigame(false)
end

throwAttemptCount = 0

function Rod.ThrowLine(castCoords, castDistance)
    if rodThrowingActive then
        return
    end

    throwAttemptCount = throwAttemptCount + 1
    rodThrowingActive = true

    StartRopeWinding(Rod.Rope)

    local ropeLength = #(GetEntityCoords(Rod.Object) - castCoords) + 50.0
    RopeForceLength(Rod.Rope, ropeLength)

    Functions.ThrowAnimation()
    Wait(100)
    ThrowBall(Rod.RopeObject, castDistance)
    Functions.FishingAnimation()
    FreezeEntityPosition(PlayerPedId(), false)

    local waterCheckPromise = promise.new()
    local elapsedMs = 0
    local waterCheckInterval = SetInterval(function()
        elapsedMs = elapsedMs + 100

        if IsEntityInWater(Rod.RopeObject) then
            inWater = true
            waterCheckPromise:resolve(true)
            return
        end

        if not LocalPlayer.state.isUsingRod then
            waterCheckPromise:resolve(false)
            return
        end

        if elapsedMs >= 5000 then
            waterCheckPromise:resolve(false)
        end
    end, 100)

    local reachedWater = Citizen.Await(waterCheckPromise)

    if waterCheckInterval then
        ClearInterval(waterCheckInterval)
        waterCheckInterval = nil
    end

    if not reachedWater then
        Functions.Notify(locale('no_water'), 'error')

        if DoesRopeExist(Rod.Rope) then
            StopRopeWinding(Rod.Rope)
            StartRopeWinding(Rod.Rope)
            SetRopeLengthChangeRate(Rod.Rope, 0.0)
            RopeForceLength(Rod.Rope, 0.3)
        end

        DetachEntity(Rod.RopeObject)

        local rodCoords = GetEntityCoords(Rod.Object)
        AttachEntitiesToRope(
            Rod.Rope,
            Rod.RopeObject,
            Rod.Object,
            rodCoords.x,
            rodCoords.y,
            rodCoords.z - 0.05,
            rodCoords.x,
            rodCoords.y,
            rodCoords.z + 2.65,
            0.3,
            0,
            0
        )

        ClearPedTasks(PlayerPedId())
        rodThrowingActive = false
        LocalPlayer.state:set('isUsedBait', false, true)
        return
    end

    Rod.FirstLength = RopeGetDistanceBetweenEnds(Rod.Rope)

    local hookSucceeded = Hook.StartMinigame(
        LocalPlayer.state.currentFish.difficulty,
        castDistance
    )

    if hookSucceeded then
        Rod.Finish(true)
    else
        Functions.Notify(locale('failed_caught_fish'), 'error')
        Rod.Finish(false)
    end
end

RegisterNetEvent('dusa_fishing:c:throw', Rod.ThrowLine)

function Rod.AttachFish(attachCoords)
    local fishModel = LocalPlayer.state.currentFish.model

    if not fishModel then
        fishModel = -1917876823
    end

    if fishModel == 'a_c_fish' or fishModel == 'a_c_stingray' then
        local modelHash = GetHashKey(fishModel)
        RequestModel(modelHash)
        while not HasModelLoaded(modelHash) do
            Wait(1)
        end
    else
        lib.requestModel(fishModel)
    end

    local headCoords = GetPedBoneCoords(cache.ped, 31086, 0.0, 0.0, 0.0)
    local _, waterDepth = TestVerticalProbeAgainstAllWater(headCoords.x, headCoords.y, headCoords.z, 1)

    LocalPlayer.state.lastFish = LocalPlayer.state.currentFish.label

    if fishModel ~= 'a_c_fish' and fishModel ~= 'a_c_stingray' then
        Rod.FishPed = CreateObjectNoOffset(
            fishModel,
            attachCoords.x,
            attachCoords.y,
            attachCoords.z - waterDepth,
            true,
            true,
            false
        )
    end

    if not Rod.FishPed then
        warn('Balık oluşturulmadı', fishModel, cache.ped, fishModel, waterDepth, attachCoords)
    end

    while not DoesEntityExist(Rod.FishPed) do
        Wait(100)
    end

    AttachEntityToEntity(
        Rod.FishPed,
        Rod.RopeObject,
        nil,
        0.0,
        0.0,
        0,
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

    if config.HighlightFish then
        SetEntityDrawOutline(Rod.FishPed, true)
        SetEntityDrawOutlineColor(247, 232, 8)
    end
end

exports('AttachFish', Rod.AttachFish)

function Rod.ReduceRopeLength(catchProgress)
    if RopeGetDistanceBetweenEnds(Rod.Rope) > 2 then
        local newLength = Rod.FirstLength - (Rod.FirstLength * (catchProgress / 100))
        RopeForceLength(Rod.Rope, newLength)
    end
end

exports('ReduceRopeLength', Rod.ReduceRopeLength)

function Rod.Finish(caughtFish)
    if not Rod.FishPed then
        return
    end

    local playerPed = PlayerPedId()
    ClearPedTasks(playerPed)
    SetEntityDrawOutline(Rod.FishPed, false)

    if caughtFish then
        DetachEntity(Rod.FishPed)
        AttachEntityToEntity(
            Rod.FishPed,
            playerPed,
            GetPedBoneIndex(playerPed, 57005),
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

        lib.requestAnimDict('anim@move_m@trash')
        TaskPlayAnim(playerPed, 'anim@move_m@trash', 'pickup', 5.0, 5.0, -1, 1, 0, false, false, false)
        TriggerEvent('dusa_fishing:FishCaught', LocalPlayer.state.currentFish)
        TriggerServerEvent('dusa_fishing:AddCaughtFish')
        Wait(1600)
    end

    DetachEntity(Rod.RopeObject)
    Wait(500)
    DeleteEntity(Rod.FishPed)
    ClearPedTasks(playerPed)

    if DoesRopeExist(Rod.Rope) then
        StopRopeWinding(Rod.Rope)
        StartRopeWinding(Rod.Rope)
        SetRopeLengthChangeRate(Rod.Rope, 0.0)
        RopeForceLength(Rod.Rope, 0.3)
    end

    TriggerEvent('dusa_fishing:handler:FishCaught', LocalPlayer.state.currentFish.name)

    rodThrowingActive = false
    LocalPlayer.state:set('currentFish', nil, true)
    LocalPlayer.state:set('isUsedBait', false, true)
end

return Rod
