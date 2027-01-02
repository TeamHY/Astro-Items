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
                "{{Fear}} 캐릭터와 가까이 있는 적을 도망가게 합니다." ..
                "#{{CursedRoom}} 가능한 경우 스테이지에 저주방이 1개 더 생성되며 맵에 저주방의 위치를 보여줍니다." ..
                "#{{CursedRoom}} 저주방의 구조가 특수하게 변경되며 변경된 저주방에서 {{Coin}}동전이 제공됩니다."
            )

            Astro.EID:AddCollectible(
                ITEM_ID,
                "Bisque Doll", "",
                "{{Fear}} Fears enemies in a small radius around Isaac" ..
                "#{{CursedRoom}} Spawns an additional Curse Room each floor and reveals its locations on the map" ..
                "#Improves Curse Room layouts and rewards" ..
                "#{{Coin}} Spawns a coin in every Curse Room",
                nil, "en_us"
            )
        end
    end
)

local curseRooms, roomCount = {}, -1
Astro:AddCallback(ModCallbacks.MC_POST_NEW_ROOM, function()
    roomCount = -1
end)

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

        if roomCount ~= rooms.Size then
            roomCount = rooms.Size
            curseRooms = {}
            for i = 0, roomCount - 1 do
                local index = rooms:Get(i).SafeGridIndex
                local room = level:GetRoomByIdx(index)
                if room.Data and room.Data.Type == RoomType.ROOM_CURSE then
                    curseRooms[#curseRooms + 1] = index
                end
            end
        end

        for _, index in ipairs(curseRooms) do
            local room = level:GetRoomByIdx(index)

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
