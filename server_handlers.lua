-- ## Server sided event handlers (integrations / logging)

---@param source number
---@param cart table
---@param paymentType string
---@param result { success: boolean, total: number, items: table, message: string }
AddEventHandler('dusa_fishing:handler:ItemPurchased', function(source, cart, paymentType, result)
end)

---@param source number
---@param cart table
---@param result { success: boolean, total: number, items: table, message: string }
AddEventHandler('dusa_fishing:handler:ItemSold', function(source, cart, result)
end)

RegisterNetEvent('dusa_fishing:s:throwLine', function(castCoords)
    local playerSource = source
    local playerPed = GetPlayerPed(playerSource)

    if not playerPed or playerPed == 0 then
        return
    end

    if type(castCoords) ~= 'vector3' then
        if type(castCoords) == 'table' and castCoords.x and castCoords.y and castCoords.z then
            castCoords = vector3(castCoords.x + 0.0, castCoords.y + 0.0, castCoords.z + 0.0)
        else
            BanDropExploiter(playerSource, 'Invalid cast coordinates')
            return
        end
    end

    if #(GetEntityCoords(playerPed) - castCoords) > 50.0 then
        BanDropExploiter(playerSource, 'Cast position too far from player')
    end
end)
