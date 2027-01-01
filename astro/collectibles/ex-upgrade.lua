---

---@class UpgradeItem
---@field Id CollectibleType
---@field Chance number

---@type UpgradeItem[]
Astro.PLANETARIUM_UPGRADE_LIST = {
    [CollectibleType.COLLECTIBLE_SOL] = { Id = Astro.Collectible.SOL_EX, Chance = 0 },
    [CollectibleType.COLLECTIBLE_LUNA] = { Id = Astro.Collectible.LUNA_EX, Chance = 0 },
    [CollectibleType.COLLECTIBLE_MERCURIUS] = { Id = Astro.Collectible.MERCURIUS_EX, Chance = 0 },
    [CollectibleType.COLLECTIBLE_VENUS] = { Id = Astro.Collectible.VENUS_EX, Chance = 0 },
    [CollectibleType.COLLECTIBLE_TERRA] = { Id = Astro.Collectible.TERRA_EX, Chance = 0 },
    [CollectibleType.COLLECTIBLE_MARS] = { Id = Astro.Collectible.MARS_EX, Chance = 0 },
    [CollectibleType.COLLECTIBLE_JUPITER] = { Id = Astro.Collectible.JUPITER_EX, Chance = 0 },
    [CollectibleType.COLLECTIBLE_SATURNUS] = { Id = Astro.Collectible.SATURNUS_EX, Chance = 0 },
    [CollectibleType.COLLECTIBLE_URANUS] = { Id = Astro.Collectible.URANUS_EX, Chance = 0 },
    [CollectibleType.COLLECTIBLE_NEPTUNUS] = { Id = Astro.Collectible.NEPTUNUS_EX, Chance = 0 },
    [CollectibleType.COLLECTIBLE_PLUTO] = { Id = Astro.Collectible.PLUTO_EX, Chance = 0 },
    -- 위의 행성은 별도의 업그레이드 로직을 따름 (초행성은 특정방에서만 등장함)
    [CollectibleType.COLLECTIBLE_AQUARIUS] = { Id = Astro.Collectible.AQUARIUS_EX, Chance = 0 },
    [CollectibleType.COLLECTIBLE_PISCES] = { Id = Astro.Collectible.PISCES_EX, Chance = 0 },
    [CollectibleType.COLLECTIBLE_ARIES] = { Id = Astro.Collectible.ARIES_EX, Chance = 0 },
    [CollectibleType.COLLECTIBLE_TAURUS] = { Id = Astro.Collectible.TAURUS_EX, Chance = 0 },
    [CollectibleType.COLLECTIBLE_GEMINI] = { Id = Astro.Collectible.GEMINI_EX, Chance = 0 },
    [CollectibleType.COLLECTIBLE_CANCER] = { Id = Astro.Collectible.CANCER_EX, Chance = 0 },
    [CollectibleType.COLLECTIBLE_LEO] = { Id = Astro.Collectible.LEO_EX, Chance = 0 },
    [CollectibleType.COLLECTIBLE_VIRGO] = { Id = Astro.Collectible.VIRGO_EX, Chance = 0 },
    [CollectibleType.COLLECTIBLE_LIBRA] = { Id = Astro.Collectible.LIBRA_EX, Chance = 0 },
    [CollectibleType.COLLECTIBLE_SCORPIO] = { Id = Astro.Collectible.SCORPIO_EX, Chance = 0 },
    [CollectibleType.COLLECTIBLE_SAGITTARIUS] = { Id = Astro.Collectible.SAGITTARIUS_EX, Chance = 0 },
    [CollectibleType.COLLECTIBLE_CAPRICORN] = { Id = Astro.Collectible.CAPRICORN_EX, Chance = 0 },
    -- 위의 별자리는 자동으로 업그레이드 되지 않음
    [CollectibleType.COLLECTIBLE_SACRED_HEART] = { Id = Astro.Collectible.ASTRO_SACRED_HEART, Chance = 0.1 },
    [CollectibleType.COLLECTIBLE_GODHEAD] = { Id = Astro.Collectible.ASTRO_GODHEAD, Chance = 0.3 },
    [CollectibleType.COLLECTIBLE_STAR_OF_BETHLEHEM] = { Id = Astro.Collectible.ASTRO_STAR_OF_BETHLEHEM, Chance = 0.4 },
    [CollectibleType.COLLECTIBLE_WE_NEED_TO_GO_DEEPER] = { Id = Astro.Collectible.WE_NEED_TO_GO_DEEPER_ASTRO, Chance = 0.5 },

}

---@type UpgradeItem[]
Astro.PLANET_UPGRADE_LIST = {
    [CollectibleType.COLLECTIBLE_SOL] = { Id = Astro.Collectible.SOL_EX, Chance = 0.3 },
    [CollectibleType.COLLECTIBLE_LUNA] = { Id = Astro.Collectible.LUNA_EX, Chance = 0.3 },
    [CollectibleType.COLLECTIBLE_MERCURIUS] = { Id = Astro.Collectible.MERCURIUS_EX, Chance = 0.3 },
    [CollectibleType.COLLECTIBLE_VENUS] = { Id = Astro.Collectible.VENUS_EX, Chance = 0.3 },
    [CollectibleType.COLLECTIBLE_TERRA] = { Id = Astro.Collectible.TERRA_EX, Chance = 0.3 },
    [CollectibleType.COLLECTIBLE_MARS] = { Id = Astro.Collectible.MARS_EX, Chance = 0.3 },
    [CollectibleType.COLLECTIBLE_JUPITER] = { Id = Astro.Collectible.JUPITER_EX, Chance = 0.3 },
    [CollectibleType.COLLECTIBLE_SATURNUS] = { Id = Astro.Collectible.SATURNUS_EX, Chance = 0.3 },
    [CollectibleType.COLLECTIBLE_URANUS] = { Id = Astro.Collectible.URANUS_EX, Chance = 0.3 },
    [CollectibleType.COLLECTIBLE_NEPTUNUS] = { Id = Astro.Collectible.NEPTUNUS_EX, Chance = 0.3 },
    [CollectibleType.COLLECTIBLE_PLUTO] = { Id = Astro.Collectible.PLUTO_EX, Chance = 0.3 },
}

---@type UpgradeItem[]
Astro.UPGRADE_LIST = {
    [CollectibleType.COLLECTIBLE_DEATHS_LIST] = { Id = Astro.Collectible.BLACK_LIST, Chance = 0.2 },
    [CollectibleType.COLLECTIBLE_MAW_OF_THE_VOID] = { Id = Astro.Collectible.MAW_OF_THE_VOID_EX, Chance = 0.5 },
    [CollectibleType.COLLECTIBLE_BLACK_CANDLE] = { Id = Astro.Collectible.PURPLE_CANDLE, Chance = 0.5 },
    [CollectibleType.COLLECTIBLE_ROCKET_IN_A_JAR] = { Id = Astro.Collectible.SUPER_ROCKET_IN_A_JAR, Chance = 0.5 },
    [CollectibleType.COLLECTIBLE_HUMBLEING_BUNDLE] = { Id = Astro.Collectible.STEAM_BUNDLE, Chance = 0.3 },
    [CollectibleType.COLLECTIBLE_LIL_CHEST] = { Id = Astro.Collectible.BIG_CHEST, Chance = 0.5 },
    [CollectibleType.COLLECTIBLE_CRICKETS_HEAD] = { Id = Astro.Collectible.MAXS_HEAD, Chance = 0.3 },
    [CollectibleType.COLLECTIBLE_BIRTHRIGHT] = { Id = Astro.Collectible.LEGACY, Chance = 0.1 },
    [CollectibleType.COLLECTIBLE_D4] = { Id = Astro.Collectible.MEGA_D4, Chance = 0.0 },
    [CollectibleType.COLLECTIBLE_D6] = { Id = Astro.Collectible.MEGA_D6, Chance = 0.1 },
    [CollectibleType.COLLECTIBLE_D8] = { Id = Astro.Collectible.MEGA_D8, Chance = 0.3 },
    [CollectibleType.COLLECTIBLE_MIDAS_TOUCH] = { Id = Astro.Collectible.MARIGOLD, Chance = 0.3 },
    [CollectibleType.COLLECTIBLE_MY_LITTLE_UNICORN] = { Id = Astro.Collectible.BICORN, Chance = 0.3 },
    [CollectibleType.COLLECTIBLE_EUTHANASIA] = { Id = Astro.Collectible.LIFE_SUSTAINING_TREATMENT, Chance = 0.3 },
    --[CollectibleType.COLLECTIBLE_HOURGLASS] = { Id = Astro.Collectible.CHRONOS, Chance = 0.1 },
    [Astro.Collectible.AMAZING_CHAOS_SCROLL] = { Id = Astro.Collectible.AMAZING_CHAOS_SCROLL_OF_GOODNESS, Chance = 0.4 },
    [CollectibleType.COLLECTIBLE_MAGIC_MUSHROOM] = { Id = Astro.Collectible.RAINBOW_MUSHROOM, Chance = 0.5 },
    [CollectibleType.COLLECTIBLE_HIVE_MIND] = { Id = Astro.Collectible.OVERMIND, Chance = 0.5 },
    [CollectibleType.COLLECTIBLE_SMALL_ROCK] = { Id = Astro.Collectible.DAVIDS_STONE, Chance = 0.5 },
    [CollectibleType.COLLECTIBLE_GUPPYS_COLLAR] = { Id = Astro.Collectible.GUPPYS_NAME_TAG, Chance = 0.7 },
    [CollectibleType.COLLECTIBLE_EXPERIMENTAL_TREATMENT] = { Id = Astro.Collectible.EXPERIMENTAL_SERUM, Chance = 0.7 },
    [Astro.Collectible.RED_CUBE] = { Id = Astro.Collectible.BLACK_CUBE, Chance = 0.5 },
    [CollectibleType.COLLECTIBLE_SINUS_INFECTION] = { Id = Astro.Collectible.ACUTE_SINUSITIS, Chance = 0.5 },
    [CollectibleType.COLLECTIBLE_CHAMPION_BELT] = { Id = Astro.Collectible.TYRANTS_BELT, Chance = 0.3 },
    [CollectibleType.COLLECTIBLE_ROSARY] = { Id = Astro.Collectible.LUXURY_ROSARY, Chance = 0.5 },
    --[CollectibleType.COLLECTIBLE_LUMP_OF_COAL] = { Id = Astro.Collectible.MINERAL_SHARD, Chance = 0.3 },
    [CollectibleType.COLLECTIBLE_LEAD_PENCIL] = { Id = Astro.Collectible.QUILL_PEN, Chance = 0.5 },
    [CollectibleType.COLLECTIBLE_SERPENTS_KISS] = { Id = Astro.Collectible.SERPENTS_KISS_EX, Chance = 0.5 },
    [CollectibleType.COLLECTIBLE_HOLY_LIGHT] = { Id = Astro.Collectible.DIVINE_LIGHT, Chance = 0.3 },
    [CollectibleType.COLLECTIBLE_APPLE] = { Id = Astro.Collectible.GOLDEN_APPLE, Chance = 0.2 },
    [CollectibleType.COLLECTIBLE_TOUGH_LOVE] = { Id = Astro.Collectible.GOLD_TOOTH, Chance = 0.2 },
    [CollectibleType.COLLECTIBLE_MARK] = { Id = Astro.Collectible.SEVEN_SEVEN_SEVEN, Chance = 0.3 },
    [CollectibleType.COLLECTIBLE_PACT] = { Id = Astro.Collectible.LIBERATION, Chance = 0.3 },
    [CollectibleType.COLLECTIBLE_MARBLES] = { Id = Astro.Collectible.GIANT_MARBLE, Chance = 0.5 },
    [CollectibleType.COLLECTIBLE_BOMBER_BOY] = { Id = Astro.Collectible.WATER_BALLOON, Chance = 0.8 },
    [Astro.Collectible.UNHOLY_MANTLE] = { Id = CollectibleType.COLLECTIBLE_HOLY_MANTLE, Chance = 0.1 },
    [Astro.Collectible.FALLEN_ORB] = { Id = CollectibleType.COLLECTIBLE_SACRED_ORB, Chance = 0.1 },
    [Astro.Collectible.WARD] = { Id = Astro.Collectible.PINK_WARD, Chance = 0.3 },
    [Astro.Collectible.QUBIT_DICE] = { Id = Astro.Collectible.HYPER_QUANTUM_DICE, Chance = 0.1 },
    [CollectibleType.COLLECTIBLE_20_20] = { Id = Astro.Collectible.AI_GLASSES, Chance = 0.1 },
    [CollectibleType.COLLECTIBLE_DUALITY] = { Id = Astro.Collectible.SIGIL_OF_DUALITY, Chance = 0.3 },
    [CollectibleType.COLLECTIBLE_ERASER] = { Id = Astro.Collectible.LOVE_LETTER, Chance = 0.5 },
    [CollectibleType.COLLECTIBLE_PURGATORY] = { Id = Astro.Collectible.LIMBO, Chance = 0.5 },
    [CollectibleType.COLLECTIBLE_PLAYDOUGH_COOKIE] = { Id = Astro.Collectible.RGB, Chance = 0.4 },
    [CollectibleType.COLLECTIBLE_SMELTER] = { Id = Astro.Collectible.MOLTEN_CORE, Chance = 0.5 },
    [CollectibleType.COLLECTIBLE_MOMS_COIN_PURSE] = { Id = Astro.Collectible.MOMS_GIANT_COIN_PURSE, Chance = 0.3 },
    [CollectibleType.COLLECTIBLE_VOODOO_HEAD] = { Id = Astro.Collectible.BISQUE_DOLL, Chance = 0.5 },
    [CollectibleType.COLLECTIBLE_CROOKED_PENNY] = { Id = Astro.Collectible.LEVERAGE, Chance = 0.5 },
    [CollectibleType.COLLECTIBLE_INFESTATION] = { Id = Astro.Collectible.ENTOMA_VASILISSA_ZETA, Chance = 0.1 },
    [CollectibleType.COLLECTIBLE_REMOTE_DETONATOR] = { Id = Astro.Collectible.COIN_DETONATOR, Chance = 0.3 },
}

---

local function HasUpgradedPlanet()
    for _, collectible in pairs(Astro.PLANET_UPGRADE_LIST) do
        if Astro:HasCollectible(collectible.Id) then
            return true
        end
    end

    return false
end

local function TryUpgradePlanet(selectedCollectible, seed)
    local upgradeData = Astro.PLANET_UPGRADE_LIST[selectedCollectible]

    if upgradeData and upgradeData.Chance ~= 0 and not HasUpgradedPlanet() then
        local room = Game():GetRoom()
        local roomType = room:GetType()

        if roomType == RoomType.ROOM_SECRET or roomType == RoomType.ROOM_SUPERSECRET or roomType == RoomType.ROOM_PLANETARIUM then
            local rng = RNG()
            rng:SetSeed(seed, 35)

            if rng:RandomFloat() < upgradeData.Chance then
                return upgradeData.Id
            end
        end
    end

    return nil
end

local function TryUpgrade(selectedCollectible, seed)
    local upgradeData = Astro.UPGRADE_LIST[selectedCollectible] or Astro.PLANETARIUM_UPGRADE_LIST[selectedCollectible]

    if upgradeData and upgradeData.Chance ~= 0 then
        local rng = RNG()
        rng:SetSeed(seed, 35)

        if rng:RandomFloat() < upgradeData.Chance then
            return upgradeData.Id
        end
    end

    return nil
end

local function MakeUpgradeDesc(table, id)
    local upgradeChance = string.format("%.f", table[id].Chance * 100)
    local eidObj = EID:getDescriptionObj(5, 100, id)
    local itemIconAndName = "{{Collectible" .. id .."}} {{ColorYellow}}" .. eidObj.Name .. "{{CR}}"
    local craftHint = {
        ["ko_kr"] = "#{{ASTRO_EID_INDICATOR}} " .. itemIconAndName .. " 등장 시 " .. upgradeChance .. "% 확률로 이 아이템으로 업그레이드됨",
        ["en_us"] = "#{{ASTRO_EID_INDICATOR}} " .. upgradeChance .. "% chance to upgrade to this item when " .. itemIconAndName .. " appears"
    }

    return craftHint
end

Astro:AddCallback(
    Astro.Callbacks.MOD_INIT,
    function()
        Astro:AddRerollCondition(
            function(selectedCollectible, itemPoolType, decrease, seed)
                local upgradeId = TryUpgradePlanet(selectedCollectible, seed)

                if upgradeId then
                    return {
                        reroll = true,
                        newItem = upgradeId,
                        isUpgrade = true,
                        modifierName = "Planet Upgrade"
                    }
                end
        
                return false
            end
        )

        Astro:AddRerollCondition(
            function(selectedCollectible, itemPoolType, decrease, seed)
                local upgradeId = TryUpgrade(selectedCollectible, seed)

                if upgradeId then
                    return {
                        reroll = true,
                        newItem = upgradeId,
                        isUpgrade = true,
                        modifierName = "Item Upgrade"
                    }
                end

                return false
            end
        )

        if EID then
            for targetItem, newItem in pairs(Astro.PLANETARIUM_UPGRADE_LIST) do
                if newItem.Chance == 0 then break end

                Astro.EID:AddCraftHint(newItem.Id, MakeUpgradeDesc(Astro.PLANETARIUM_UPGRADE_LIST, targetItem))
            end

            for targetItem, newItem in pairs(Astro.PLANET_UPGRADE_LIST) do
                if newItem.Chance == 0 then break end
                
                Astro.EID:AddCraftHint(newItem.Id, MakeUpgradeDesc(Astro.PLANET_UPGRADE_LIST, targetItem))
            end

            for targetItem, newItem in pairs(Astro.UPGRADE_LIST) do
                if newItem.Chance == 0 then break end
                
                Astro.EID:AddCraftHint(newItem.Id, MakeUpgradeDesc(Astro.UPGRADE_LIST, targetItem))
            end
        end
    end
)
