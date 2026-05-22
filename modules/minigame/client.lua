local minigameActive = false

function CalculateThrowDistanceFromScore(score)
    local minDistance = 3.0
    local maxDistance = 30.0
    return minDistance + ((maxDistance - minDistance) * (score / 100))
end

local Minigame = {}

function Minigame.Start(fishData)
    if not minigameActive then
        minigameActive = true
        LocalPlayer.state:set('currentFish', fishData, true)
        client.OpenMinigame()
    end
end

RegisterNetEvent('dusa_fishing:StartFishing', Minigame.Start)

function Minigame.ThrowRod(score)
    local throwDistance = CalculateThrowDistanceFromScore(score)
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    Rod.ThrowLine(playerCoords, throwDistance)
end

function Minigame.End(data, cb)
    if minigameActive then
        if not data.score then
            data.score = 0
        end
        minigameActive = false
        client.CloseMenu()
        Minigame.ThrowRod(data.score)
    end
    cb('ok')
end

RegisterNUICallback('minigameEnd', Minigame.End)

return Minigame
