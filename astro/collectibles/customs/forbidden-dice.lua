Astro.Collectible.FORBIDDEN_DICE = Isaac.GetItemIdByName("Forbidden Dice")

Astro:AddCallback(
    Astro.Callbacks.MOD_INIT,
    function()
        if EID then
            Astro.EID:AddCollectible(
                Astro.Collectible.FORBIDDEN_DICE,
                "금지된 주사위",
                "싫은 건 굴릴래!",
                "{{Trinket88}} 사용 시 그 방의 아이템을 다른 패시브 아이템으로 바꿉니다." ..
                "#!!! {{Collectible642}}매직 스킨의 페널티는 무시할 수 없습니다."
            )

            Astro.EID:AddCollectible(
                Astro.Collectible.FORBIDDEN_DICE,
                "Forbidden Dice", "",
                "{{Trinket88}} Rerolls pedestal items in the room into passive items" ..
                "#!!! Does not bypass the {{Collectible642}} Magic Skin penalty",
                nil, "en_us"
            )
        end
    end
)

Astro:AddCallback(
    ModCallbacks.MC_USE_ITEM,
    ---@param collectibleID CollectibleType
    ---@param rngObj RNG
    ---@param playerWhoUsedItem EntityPlayer
    ---@param useFlags UseFlag
    ---@param activeSlot ActiveSlot
    ---@param varData integer
    function(_, collectibleID, rngObj, playerWhoUsedItem, useFlags, activeSlot, varData)
        local itemPool = Game():GetItemPool()
        local room = Game():GetRoom()
        
        local entities = Isaac.GetRoomEntities()

        for _, entity in ipairs(entities) do
            if entity.Type == EntityType.ENTITY_PICKUP and entity.Variant == PickupVariant.PICKUP_COLLECTIBLE and entity.SubType ~= 0 then
                ---@type CollectibleType?
                local item = nil

                while not item do
                    local itemPoolType = itemPool:GetPoolForRoom(room:GetType(), rngObj:GetSeed())

                    if itemPoolType == ItemPoolType.POOL_NULL then
                        itemPoolType = ItemPoolType.POOL_TREASURE
                    end

                    item = itemPool:GetCollectible(itemPoolType, true, rngObj:GetSeed(), CollectibleType.COLLECTIBLE_BREAKFAST)

                    if item == CollectibleType.COLLECTIBLE_BREAKFAST or item == CollectibleType.COLLECTIBLE_MAGIC_SKIN then
                        break
                    end

                    if Isaac.GetItemConfig():GetCollectible(item).Type == ItemType.ITEM_ACTIVE then
                        print("Forbidden Dice: " .. item)
                        item = nil
                    end
                end

                entity:ToPickup():Morph(entity.Type, entity.Variant, item, true)
                entity:ToPickup().Touched = false
                
                Game():SpawnParticles(entity.Position, EffectVariant.POOF01, 1, 0)
                SFXManager():Play(910)
            end
        end

        return {
            Discharge = true,
            Remove = false,
            ShowAnim = true,
        }
    end,
    Astro.Collectible.FORBIDDEN_DICE
)
