ServerConfig = {}

--[[
    Logging: false | 'discord' | 'fivemerr' | 'fivemanage'
]]
ServerConfig.LogService = false

ServerConfig.Discord = {
    Webhook = '',
    Title = 'Dusa Fishing',
    Color = 16711680,
    TagEveryone = false,
}

--[[
    Anti-exploit actions (see server.lua SecureCheck / BanDropExploiter)
]]
ServerConfig.BanExploiter = false
ServerConfig.DropExploiter = true

ServerConfig.BanFunction = function(source, reason)
    -- Example: exports['your-ac']:banPlayer(source, reason)
end

--[[
    Max distance (meters) from fisher NPC locations (config.ped.locations)
]]
ServerConfig.DistanceChecks = {
    fisher = 5.0,
}

--[[
    Filled at runtime when a client loads (lib.callback dusa_fishing:shopCfg).
    Used to validate buy prices against config.shop.
]]
ServerConfig.Shop = {}

--[[
    Fish sell prices and per-transaction cap (see modules/shop/server.lua)
]]
ServerConfig.Sell = {
    LimitMoney = 50000,
    Prices = {
        ['mullet'] = 50,
        ['perch'] = 50,
        ['bass'] = 50,
        ['carp'] = 50,
        ['trout'] = 50,
        ['tuna'] = 100,
        ['crab'] = 100,
        ['lobster'] = 100,
        ['turtle'] = 100,
        ['octopus'] = 100,
    },
}
