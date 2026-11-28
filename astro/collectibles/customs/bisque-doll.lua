local hiddenItemManager = require("astro.lib.hidden_item_manager")

Astro.Collectible.BISQUE_DOLL = Isaac.GetItemIdByName("Bisque Doll")
local ITEM_ID = Astro.Collectible.BISQUE_DOLL

local HIDDEN_ITEMS = {
    CollectibleType.COLLECTIBLE_VOODOO_HEAD,
    CollectibleType.COLLECTIBLE_2SPOOKY,
}

Astro:AddCallback(
    Astro.Callbacks.MOD_INIT,
    function()
        if EID then
            Astro.EID:AddCollectible(
                ITEM_ID,
                "비스크 돌",
                "저주받은 인형",
                "{{Collectible599}} Voodoo Head와 {{Collectible554}} 2Spooky 효과가 적용됩니다." ..
                "#{{CursedRoom}} 스테이지의 저주방 위치를 보여줍니다." ..
                "#Conjoined 세트에 포함됩니다.",
                -- 중첩 시
                "중첩 시 Conjoined 세트 카운트가 중첩된 수만큼 증가"
            )

            Astro.EID:AddCollectible(
                ITEM_ID,
                "Bisque Doll", "",
                "{{Collectible599}} Grants the Voodoo Head and {{Collectible554}} 2Spooky effects" ..
                "#{{CursedRoom}} Reveals the location of Curse Rooms on the floor" ..
                "#Counts toward the Conjoined transformation",
                -- Stacks
                "Each copy counts toward the Conjoined transformation",
                "en_us"
            )
        end
    end
)

Astro:AddCallback(
    ModCallbacks.MC_POST_PEFFECT_UPDATE,
    ---@param player EntityPlayer
    function(_, player)
        local count = player:HasCollectible(ITEM_ID) and 1 or 0

        for _, collectible in ipairs(HIDDEN_ITEMS) do
            hiddenItemManager:CheckStack(player, collectible, count, "ASTRO_BISQUE_DOLL")

            if count > 0 then
                player:RemoveCostume(Isaac.GetItemConfig():GetCollectible(collectible))
            end
        end

        if count == 0 then
            return
        end

        local level = Game():GetLevel()
        local rooms = level:GetRooms()
        local updated = false

        for i = 0, rooms.Size - 1 do
            local room = level:GetRoomByIdx(rooms:Get(i).SafeGridIndex)

            if room.Data and room.Data.Type == RoomType.ROOM_CURSE and room.DisplayFlags & RoomDescriptor.DISPLAY_ICON == 0 then
                room.DisplayFlags = room.DisplayFlags | RoomDescriptor.DISPLAY_BOX | RoomDescriptor.DISPLAY_ICON
                updated = true
            end
        end

        if updated then
            level:UpdateVisibility()
        end
    end
)
