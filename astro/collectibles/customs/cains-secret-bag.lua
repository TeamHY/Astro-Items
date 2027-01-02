Astro.Collectible.CAINS_SECRET_BAG = Isaac.GetItemIdByName("Cain's Secret Bag")

Astro:AddCallback(
    Astro.Callbacks.MOD_INIT,
    function()
        if EID then
            Astro.EID:AddCollectible(
                Astro.Collectible.CAINS_SECRET_BAG,
                "카인의 비밀 주머니",
                "비밀 한가득",
                "소지 중일 때:" ..
                "#{{IND}}↑ {{LuckSmall}} 행운 +1" ..
                "#사용 시 방 안의 아이템을 {{IsaacsRoom}}클로버룸 아이템으로 바꿉니다." ..
                "#{{Coin}} 아이템이 없는 방에서 사용 시 행운 동전을 하나 드랍합니다." ..
                "#스테이지 진입 시 충전량이 모두 채워집니다."
            )
            Astro.EID:AddCollectible(
                Astro.Collectible.CAINS_SECRET_BAG,
                "Cain's Secret Bag", "",
                "While held:" ..
                "#{{IND}}↑ {{Luck}} +1 Luck" ..
                "#Rerolls pedestal items in the room into {{IsaacsRoom}} Clover Room pool items" ..
                "#{{Luck}} Spawns a Lucky Penny even if there are no pedestal items" ..
                "#Fully recharges on entering a new floor",
                nil, "en_us"
            )
        end
    end
)

Astro:AddCallback(
    ModCallbacks.MC_EVALUATE_CACHE,
    function(_, player, cacheFlag)
        if cacheFlag == CacheFlag.CACHE_LUCK and player:HasCollectible(Astro.Collectible.CAINS_SECRET_BAG) then
            player.Luck = player.Luck + 1
        end
    end,
    CacheFlag.CACHE_LUCK
)

Astro:AddCallback(
    ModCallbacks.MC_POST_NEW_LEVEL,
    function(_)
        for i = 1, Game():GetNumPlayers() do
            local player = Isaac.GetPlayer(i - 1)

            for j = 0, ActiveSlot.SLOT_POCKET2 do
                if player:GetActiveItem(j) == Astro.Collectible.CAINS_SECRET_BAG then
                    -- if player:GetPlayerType() == Astro.Players.WATER_ENCHANTRESS and player:HasCollectible(CollectibleType.COLLECTIBLE_BIRTHRIGHT) then
                    --     player:AddCollectible(CollectibleType.COLLECTIBLE_BATTERY)
                    --     player:SetActiveCharge(100, j)
                    --     player:RemoveCollectible(CollectibleType.COLLECTIBLE_BATTERY)
                    -- else
                        player:SetActiveCharge(50, j)
                    -- end
                end
            end
        end
    end
)

Astro:AddCallback(
    ModCallbacks.MC_USE_ITEM,
    function(_, collectibleID, rngObj, playerWhoUsedItem, useFlags)
        if useFlags & UseFlag.USE_CARBATTERY ~= 0 then return end

        local pool = {}
        for _, entity in ipairs(Isaac.FindByType(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COLLECTIBLE)) do
            local pickup = entity:ToPickup()
            if pickup and pickup:Exists() and not pickup:IsDead() and pickup.SubType > 0 then
                if #pool == 0 then pool = Astro:CreateBarrenPool() end
                local newItem = table.remove(pool, rngObj:RandomInt(#pool) + 1)
                local price, autoPrice = pickup.Price, pickup.AutoUpdatePrice
                local shopId, options = pickup.ShopItemId, pickup.OptionsPickupIndex

                pickup:Morph(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COLLECTIBLE, newItem, true)
                pickup.ShopItemId = shopId
                pickup.Price = price
                pickup.AutoUpdatePrice = autoPrice
                pickup.OptionsPickupIndex = options
                pickup.Touched = false
            end
        end

        Astro:Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COIN, CoinSubType.COIN_LUCKYPENNY, playerWhoUsedItem.Position)

        return {
            Discharge = true,
            Remove = false,
            ShowAnim = true,
        }
    end,
    Astro.Collectible.CAINS_SECRET_BAG
)
