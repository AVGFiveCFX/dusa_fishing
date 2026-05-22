--[[
    Dusa Fishing — ox_inventory item definitions

    Kurulum:
    1. Bu dosyadaki tabloyu ox_inventory/data/items.lua içine kopyalayın
       (veya items.lua sonuna return öncesi merge edin).
    2. Görselleri ox_inventory/web/images/ altına koyun:
       rod_1.png, rod_2.png, rod_3.png, rod_4.png, worm.png, shrimp_lure.png,
       illegalbait.png, tackle_box.png, fishbait.png
       + balık: mullet.png, perch.png, bass.png, carp.png, trout.png,
         tuna.png, crab.png, lobster.png, turtle.png, octopus.png
    3. dusa_fishing resource adınız farklıysa export satırlarındaki
       'dusa_fishing' kısmını değiştirin.

    Aşağıdaki satırları ox_inventory/data/items.lua içindeki
    return { ... } tablosuna ekleyin (virgülle ayırın).
]]

    -- Fishing rods (use = toggle rod prop)
    ['rod_1'] = {
        label = 'Fishing Rod I',
        weight = 1500,
        stack = false,
        close = true,
        consume = 0,
        description = 'Beginner fishing rod (Level 1+)',
        server = { export = 'dusa_fishing.useRod' },
    },
    ['rod_2'] = {
        label = 'Fishing Rod II',
        weight = 1500,
        stack = false,
        close = true,
        consume = 0,
        description = 'Improved fishing rod (Level 2+)',
        server = { export = 'dusa_fishing.useRod' },
    },
    ['rod_3'] = {
        label = 'Fishing Rod III',
        weight = 1500,
        stack = false,
        close = true,
        consume = 0,
        description = 'Advanced fishing rod (Level 3+)',
        server = { export = 'dusa_fishing.useRod' },
    },
    ['rod_4'] = {
        label = 'Fishing Rod IV',
        weight = 1500,
        stack = false,
        close = true,
        consume = 0,
        description = 'Expert fishing rod (Level 4+)',
        server = { export = 'dusa_fishing.useRod' },
    },

    -- Baits (use = start fishing; item removed by script)
    ['worm'] = {
        label = 'Worm',
        weight = 50,
        stack = true,
        close = true,
        consume = 0,
        description = 'Basic bait for common fish',
        server = { export = 'dusa_fishing.useBait' },
    },
    ['shrimp_lure'] = {
        label = 'Shrimp Lure',
        weight = 80,
        stack = true,
        close = true,
        consume = 0,
        description = 'Lure for better catches',
        server = { export = 'dusa_fishing.useBait' },
    },
    ['illegalbait'] = {
        label = 'Illegal Bait',
        weight = 100,
        stack = true,
        close = true,
        consume = 0,
        description = 'Illegal bait for rare species',
        server = { export = 'dusa_fishing.useBait' },
    },

    -- Gear
    ['tackle_box'] = {
        label = 'Tackle Box',
        weight = 2500,
        stack = false,
        close = true,
        consume = 0,
        description = 'Placeable tackle box with stash',
        server = { export = 'dusa_fishing.useTackleBox' },
    },
    ['fishbait'] = {
        label = 'Fish Bait',
        weight = 50,
        stack = true,
        close = true,
        consume = 0,
        description = 'Bait from tackle bucket (not used by default fishing baits)',
    },

    -- Catchable fish (sell at fisher NPC)
    ['mullet'] = {
        label = 'Mullet',
        weight = 800,
        stack = true,
        close = true,
        description = 'A common ocean fish',
    },
    ['perch'] = {
        label = 'Perch',
        weight = 600,
        stack = true,
        close = true,
        description = 'A common freshwater fish',
    },
    ['bass'] = {
        label = 'Bass',
        weight = 900,
        stack = true,
        close = true,
        description = 'A rare bass',
    },
    ['carp'] = {
        label = 'Carp',
        weight = 1000,
        stack = true,
        close = true,
        description = 'A rare carp',
    },
    ['trout'] = {
        label = 'Trout',
        weight = 850,
        stack = true,
        close = true,
        description = 'A rare trout',
    },
    ['tuna'] = {
        label = 'Tuna',
        weight = 2000,
        stack = true,
        close = true,
        description = 'An epic tuna',
    },
    ['crab'] = {
        label = 'Crab',
        weight = 1200,
        stack = true,
        close = true,
        description = 'An epic crab',
    },
    ['lobster'] = {
        label = 'Lobster',
        weight = 1500,
        stack = true,
        close = true,
        description = 'A legendary lobster',
    },
    ['turtle'] = {
        label = 'Turtle',
        weight = 3000,
        stack = true,
        close = true,
        description = 'A protected turtle',
    },
    ['octopus'] = {
        label = 'Octopus',
        weight = 1800,
        stack = true,
        close = true,
        description = 'A legendary octopus',
    },
