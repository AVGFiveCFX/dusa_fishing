currentPlayerLevel = 1
currentPlayerXP = 1.0

if not rawget(_G, 'lib') then
    include('ox_lib', 'init')
end

if not lib then
    return
end

function updated(levelData)
    if not levelData then
        return
    end
    currentPlayerLevel = levelData.level
    currentPlayerXP = levelData.xp
    Update(currentPlayerLevel)
end

RegisterNetEvent('dusa_fishing:updateLevel', updated)

function GetCurrentLevel()
    return math.floor(currentPlayerLevel)
end

function GetCurrentXP()
    return math.floor(currentPlayerXP)
end

function GetLeftEXP()
    local playerLevel = GetCurrentLevel()
    local playerXP = GetCurrentXP()
    local nextLevelData = config.levelSystem[playerLevel + 1]
    if not nextLevelData then
        return 0
    end
    return nextLevelData.xp - playerXP
end
