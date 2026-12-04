Astro.Collectible.BIRTHRIGHT_KEEPER = Isaac.GetItemIdByName("Keeper's Frame")

Astro:AddCallback(
    Astro.Callbacks.MOD_INIT,
    function(_)
        if EID then
            Astro.EID:AddCollectible(
                Astro.Collectible.BIRTHRIGHT_KEEPER,
                "키퍼의 액자",
                "더욱 탐욕스러워졌어!",
                "적 처치 시 2초 후 사라지는 동전을 뿌립니다." ..
                "#{{Shop}}상점과 {{SecretRoom}}비밀방에서 Greed/Super Greed가 등장하지 않습니다." ..
                "#이미 Greed를 처치하였을 경우 재입장 시 상점이 복원됩니다." ..
                "#{{Shop}} 상점을 열쇠 소모 없이 열 수 있습니다."
            )

            Astro.EID:AddCollectible(
                Astro.Collectible.BIRTHRIGHT_KEEPER,
                "Keeper's Frame", "",
                "Enemies drop coins that disappear in 2 seconds" ..
                "#Greed and Super Greed no longer appear in {{Shop}} Shops or {{SecretRoom}} Secret Rooms" ..
                "#{{Shop}} Lets Isaac open Shops for free",
                nil, "en_us"
            )
        end
    end
)

local function tryFalseSurpriseMiniboss()
    local level = Game():GetLevel()

    for i = 0, 169 do
        local room = level:GetRoomByIdx(i)

        if room.Data then
            if room.Data.Type == RoomType.ROOM_SECRET or room.Data.Type == RoomType.ROOM_SHOP then
                room.SurpriseMiniboss = false
            end
        end
    end
end

Astro:AddCallback(
    ModCallbacks.MC_POST_NEW_LEVEL,
    function()
        if Astro:HasCollectible(Astro.Collectible.BIRTHRIGHT_KEEPER) then 
            tryFalseSurpriseMiniboss()
        end
    end
)

Astro:AddCallback(
    Astro.Callbacks.POST_PLAYER_COLLECTIBLE_ADDED,
    ---@param player EntityPlayer
    ---@param collectibleType CollectibleType
    function(_, player, collectibleType)
        tryFalseSurpriseMiniboss()
    end,
    Astro.Collectible.BIRTHRIGHT_KEEPER
)

Astro:AddCallback(
    ModCallbacks.MC_POST_NEW_ROOM,
    function()
        if Astro:HasCollectible(Astro.Collectible.BIRTHRIGHT_KEEPER) then
            for _, value in pairs(Astro:GetDoors()) do
                local door = value ---@type GridEntityDoor

                if door:IsRoomType(RoomType.ROOM_SHOP) then
                    door:SetLocked(false)
                end
            end
        end
    end
)

-- decompiled code by Guantol-Lemat
Astro:AddCallback(
    ModCallbacks.MC_POST_NPC_INIT,
    ---@param npc EntityNPC
    function(_, npc)
        if not Astro:HasCollectible(Astro.Collectible.BIRTHRIGHT_KEEPER) then return end
        if npc.Variant > 2 then return end

        npc:Morph(EntityType.ENTITY_SHOPKEEPER, npc.Variant + 3, npc.SubType, -1)
    end,
    EntityType.ENTITY_SHOPKEEPER
)
