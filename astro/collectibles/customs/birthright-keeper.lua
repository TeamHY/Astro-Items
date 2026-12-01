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
    ModCallbacks.MC_POST_NPC_DEATH,
    ---@param npc EntityNPC
    function(_, npc)
        if Astro:HasCollectible(Astro.Collectible.BIRTHRIGHT_KEEPER) then
            local game = Game()
            local level = game:GetLevel()
            local roomDesc = level:GetRoomByIdx(level:GetCurrentRoomIndex())
            local success = npc.SpawnGridIndex >= 0 and roomDesc.VisitedCount == 1 or npc:GetEntityFlags() & EntityFlag.FLAG_AMBUSH ~= 0

            local numCoins = 0
            local maxCoins = 8
            local timeout = 0
            local penalty = false
            local rng = npc:GetDropRNG()

            if not success then
                if rng:RandomFloat() < 0.2 then
                    success = true
                    penalty = true
                    maxCoins = 1
                end
            end
            if not success then return end

            if not npc:IsBoss() then
                numCoins = npc:IsChampion() and 2 or 1
                timeout = penalty and 30 or 60
            else
                local floor = level:GetAbsoluteStage()
                floor = level:IsAltStage() and floor + 1 or floor
                numCoins = math.ceil(npc.MaxHitPoints / (floor * 10.0 + 38.0))
                numCoins = math.max(numCoins, 1)
                timeout = penalty and 60 or 90
            end
            numCoins = math.min(numCoins, maxCoins)

            for _ = 1, numCoins do
                local angle = rng:RandomFloat() * math.pi * 2
                local speed = rng:RandomFloat() * 3 + 2
                local velocity = Vector(math.cos(angle), math.sin(angle)) * speed
                local pickup = game:Spawn(
                    EntityType.ENTITY_PICKUP,
                    PickupVariant.PICKUP_COIN,
                    npc.Position,
                    velocity,
                    npc,
                    0,
                    npc.InitSeed
                )
                pickup:ToPickup().Timeout = timeout
            end
        end
    end
)
