Astro.Collectible.FORBIDDEN_DICE = Isaac.GetItemIdByName("Forbidden Dice")

Astro:AddCallback(
    Astro.Callbacks.MOD_INIT,
    function()
        if EID then
            Astro.EID:AddCollectible(
                Astro.Collectible.FORBIDDEN_DICE,
                "금지된 주사위",
                "싫은 건 굴릴래!",
                "{{Trinket88}} 사용 시 그 방의 아이템을 다른 패시브 아이템으로 바꿉니다."
            )

            Astro.EID:AddCollectible(
                Astro.Collectible.FORBIDDEN_DICE,
                "Forbidden Dice", "",
                "{{Trinket88}} Rerolls pedestal items in the room into passive items",
                nil, "en_us"
            )

            ---@param id CollectibleType
            local function ForbiddenDiceModifierCondition(descObj)
                if descObj.ObjType == 5 and descObj.ObjVariant == 100 and descObj.ObjVariant == CollectibleType.COLLECTIBLE_MAGIC_SKIN then
                    local numPlayers = Game():GetNumPlayers()
                    for i = 0, numPlayers - 1 do
                        local player = Isaac.GetPlayer(i)
                        if player:HasCollectible(Astro.Collectible.FORBIDDEN_DICE) or (EID.absorbedItems[tostring(i)] and EID.absorbedItems[tostring(i)][tostring(Astro.Collectible.FORBIDDEN_DICE)]) then
                            return true
                        end
                    end
                end
            end

            local function ForbiddenDiceModifierCallback(descObj)
                local iconStr = "#{{Collectible" .. Astro.Collectible.FORBIDDEN_DICE .. "}} "
                local text = EID:getLanguage() == "ko_kr" and "{{ColorError}}리롤 불가능{{CR}}" or "{{ColorError}}Cannot reroll{{CR}}"
                EID:appendToDescription(descObj, iconStr .. text)
                return descObj
            end

            EID:addDescriptionModifier("Forbidden Dice Modifier", ForbiddenDiceModifierCondition, ForbiddenDiceModifierCallback)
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
