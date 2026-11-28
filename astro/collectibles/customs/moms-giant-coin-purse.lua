---

local PILL_COUNT = 4

---

Astro.Collectible.MOMS_GIANT_COIN_PURSE = Isaac.GetItemIdByName("Mom's Giant Coin Purse")
local ITEM_ID = Astro.Collectible.MOMS_GIANT_COIN_PURSE

Astro:AddCallback(
    Astro.Callbacks.MOD_INIT,
    function()
        if EID then
            Astro.EID:AddCollectible(
                ITEM_ID,
                "엄마의 거대 동전 지갑",
                "알약이 한가득",
                "{{Pill1}} 획득 시 랜덤 {{ColorCyan}}말{{CR}}약 " .. PILL_COUNT .. "개를 소환합니다." ..
                "#확인되지 않은 알약의 효과를 알 수 있습니다."
            )

            Astro.EID:AddCollectible(
                ITEM_ID,
                "Mom's Giant Coin Purse", "",
                "{{Pill1}} Spawns " .. PILL_COUNT .. " random horse pills on pickup" ..
                "#Identifies all pills while held",
                nil, "en_us"
            )
        end
    end
)

Astro:AddCallback(
    Astro.Callbacks.POST_PLAYER_COLLECTIBLE_ADDED,
    ---@param player EntityPlayer
    function(_, player)
        for _, entity in ipairs(Isaac.FindByType(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_PILL)) do
            Game():GetItemPool():IdentifyPill(entity.SubType)
        end

        if Astro:IsFirstAdded(ITEM_ID) then
            local itemPool = Game():GetItemPool()
            local rng = player:GetCollectibleRNG(ITEM_ID)

            for _ = 1, PILL_COUNT do
                Astro:Spawn(
                    EntityType.ENTITY_PICKUP,
                    PickupVariant.PICKUP_PILL,
                    itemPool:GetPill(rng:Next()) | PillColor.PILL_GIANT_FLAG,
                    Isaac.GetFreeNearPosition(player.Position, 40)
                )
            end
        end
    end,
    ITEM_ID
)

Astro:AddCallback(
    ModCallbacks.MC_POST_PICKUP_INIT,
    ---@param pickup EntityPickup
    function(_, pickup)
        if Astro:HasCollectible(ITEM_ID) then
            Game():GetItemPool():IdentifyPill(pickup.SubType)
        end
    end,
    PickupVariant.PICKUP_PILL
)
