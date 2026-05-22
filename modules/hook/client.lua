Hook = {}

hookMinigameActive = false
hookMinigameResult = nil
hookFishAttached = false
hookCatchProgress = 0

function UpdateHookDisplay(screenData)
    SendNUIMessage({
        action = 'updatePosition',
        data = {
            x = screenData.x,
            y = screenData.y,
        },
    })
    SendNUIMessage({
        action = 'updateDistance',
        data = screenData.distance,
    })
end

function Hook.StartMinigame(difficulty, castDistance)
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)

    Functions.Navigate('hook')
    hookCatchProgress = 0
    hookMinigameActive = true
    hookFishAttached = false

    Hook.SetDifficulty(difficulty)

    SetNuiFocus(true, false)
    SetNuiFocusKeepInput(true)

    local castCoords = GetOffsetFromEntityInWorldCoords(playerPed, 0.0, castDistance, 0.0)
    local headCoords = GetPedBoneCoords(PlayerPedId(), 31086, 0.0, 0.0, 0.0)
    local _, waterDepth = TestVerticalProbeAgainstAllWater(headCoords.x, headCoords.y, headCoords.z, 1)
    local _, screenX, screenY = GetScreenCoordFromWorldCoord(castCoords.x, castCoords.y, castCoords.z - waterDepth)
    local castLength = #(playerCoords - castCoords)

    SendNUIMessage({
        action = 'startFishing',
        data = true,
    })

    while hookMinigameActive do
        Wait(10)

        local progressOffset = hookCatchProgress / 100
        local dynamicDistance = castLength - (castLength * progressOffset) + 1
        castCoords = GetOffsetFromEntityInWorldCoords(playerPed, 0, dynamicDistance, -0.5)

        _, screenX, screenY = GetScreenCoordFromWorldCoord(castCoords.x, castCoords.y, castCoords.z)
        local distanceToCast = #(playerCoords - castCoords)

        if not hookFishAttached then
            hookFishAttached = true
            Rod.AttachFish(castCoords)
            UpdateHookDisplay({
                x = screenX,
                y = screenY,
                distance = distanceToCast,
            })
        else
            Rod.ReduceRopeLength(hookCatchProgress)
            UpdateHookDisplay({
                x = screenX,
                y = screenY,
                distance = distanceToCast,
            })
        end
    end

    return hookMinigameResult
end

function Hook.SetDifficulty(difficulty)
    if not difficulty then
        difficulty = 'medium'
    end

    local difficultySettings

    if difficulty == 'easy' then
        difficultySettings = {
            downSpeed = 150,
            upSpeed = 50,
            scaleSpeed = 30,
        }
    elseif difficulty == 'medium' then
        difficultySettings = {
            downSpeed = 100,
            upSpeed = 50,
            scaleSpeed = 20,
        }
    elseif difficulty == 'hard' then
        difficultySettings = {
            downSpeed = 60,
            upSpeed = 50,
            scaleSpeed = 20,
        }
    end

    if difficultySettings then
        SendNUIMessage({
            action = 'setDifficulty',
            data = difficultySettings,
        })
    end
end

RegisterNUICallback('updateProgress', function(progress, cb)
    hookCatchProgress = progress
    cb('ok')
end)

RegisterNUICallback('updateGameStatus', function(status, cb)
    if status == 'success' then
        hookMinigameResult = true
    else
        hookMinigameResult = false
    end
    Hook.FinishMinigame(hookMinigameResult)
    cb('ok')
end)

RegisterNUICallback('exitFishing', function(_, cb)
    Hook.FinishMinigame(false)
    LocalPlayer.state:set('isUsedBait', false, true)
    cb('ok')
end)

function Hook.FinishMinigame(wasSuccessful)
    LocalPlayer.state:set('isUsedBait', false, true)
    hookMinigameResult = wasSuccessful
    hookMinigameActive = false
    hookCatchProgress = 0
    SetNuiFocusKeepInput(false)
    Functions.CUI()
end

return Hook
