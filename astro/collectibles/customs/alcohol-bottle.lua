Astro.Collectible.ALCOHOL_BOTTLE = Isaac.GetItemIdByName("Alcohol Bottle")

local ALCOHOL_MULTIPLIER = 1.2
local ALCOHOL_CHANCE = 0.1115

Astro:AddCallback(
    Astro.Callbacks.MOD_INIT,
    function(_)
        if EID then
            Astro.EID:AddCollectible(
                Astro.Collectible.ALCOHOL_BOTTLE,
                "술병",
                "그의 낙",
                "↑ {{TearsSmall}}연사 배율 x1.2" ..
                "#클리어한 방에 다시 입장할 때 " .. string.format("%.2f", ALCOHOL_CHANCE * 100) .. "% 확률로 그 방을 다시 시작합니다." ..
                "#다시 시작 시 캐릭터가 10초간 무적 상태가 됩니다.",
                -- 중첩 시
                "연사 배율 중첩 가능" ..
                "#중첩 시 방 재시작 확률 증가"
            )

            Astro.EID:AddCollectible(
                Astro.Collectible.ALCOHOL_BOTTLE,
                "Alcohol Bottle",
                "",
                "↑ {{Tears}} x1.2 Tears multiplier" ..
                "#" .. string.format("%.2f", ALCOHOL_CHANCE * 100) .. "% chance to restart a room and respawn all enemies when entering a cleared room" ..
                "#Make Isaac invincible for 10 seconds upon restart",
                -- Stacks
                "Tears multiplier stackable" ..
                "#Increases chance of restarting the room when stacked",
                "en_us"
            )
        end
    end
)

-- https://github.com/TeamHY/Astrobirth/issues/910
local function CheckKillSwitch()
    local room = Game():GetRoom()
    local width = room:GetGridWidth()
    local height = room:GetGridHeight()
    
    for i = 0, width * height - 1 do
        local gridEntity = room:GetGridEntity(i)
        local plate = gridEntity and gridEntity:ToPressurePlate()
        
        if plate and plate:GetVariant() == 9 then
            return true
        end
    end

    return false
end

local function RestartRoom(level, currentRoom, player)
    currentRoom:RespawnEnemies()

    local writableRoomDesc = level:GetRoomByIdx(level:GetCurrentRoomIndex())
    writableRoomDesc.Flags = writableRoomDesc.Flags | RoomDescriptor.FLAG_NO_REWARD
    currentRoom:Update()

    player:AnimateCollectible(Astro.Collectible.ALCOHOL_BOTTLE)
    player:UseActiveItem(CollectibleType.COLLECTIBLE_BOOK_OF_SHADOWS, UseFlag.USE_NOANIM | UseFlag.USE_NOANNOUNCER)
end

Astro:AddCallback(
    ModCallbacks.MC_POST_NEW_ROOM,
    function()
        local game = Game()
        local level = game:GetLevel()
        local currentRoom = level:GetCurrentRoom()

        if not currentRoom:IsClear() then return end
        if currentRoom:GetType() == RoomType.ROOM_BOSS then return end

        for i = 1, game:GetNumPlayers() do
            local player = Isaac.GetPlayer(i - 1)

            if player:HasCollectible(Astro.Collectible.ALCOHOL_BOTTLE) then
                local num = player:GetCollectibleNum(Astro.Collectible.ALCOHOL_BOTTLE)
                local chance = ALCOHOL_CHANCE * num

                local rng = player:GetCollectibleRNG(Astro.Collectible.ALCOHOL_BOTTLE)
                local float = rng:RandomFloat()
                
                if float < chance and not CheckKillSwitch() then
                    if Astro.Fight and Astro.Fight.RunAlcoholBottleRestart then
                        Astro.Fight:RunAlcoholBottleRestart(RestartRoom, level, currentRoom, player)
                    else
                        RestartRoom(level, currentRoom, player)
                    end

                    local sfx = SFXManager()
                    if SoundEffect.SOUND_BOOK_SHADOWS_START and sfx:IsPlaying(SoundEffect.SOUND_BOOK_SHADOWS_START) then
                        sfx:Stop(SoundEffect.SOUND_BOOK_SHADOWS_START)
                        sfx:Play(SoundEffect.SOUND_VAMP_GULP)
                    end

                    break
                end
            end
        end
    end
)

Astro:AddCallback(
    ModCallbacks.MC_EVALUATE_CACHE,
    ---@param player EntityPlayer
    ---@param cacheFlag CacheFlag
    function(_, player, cacheFlag)
        if player:HasCollectible(Astro.Collectible.ALCOHOL_BOTTLE) then
            if cacheFlag == CacheFlag.CACHE_FIREDELAY then
                player.MaxFireDelay = (player.MaxFireDelay + 1) / (ALCOHOL_MULTIPLIER ^ player:GetCollectibleNum(Astro.Collectible.ALCOHOL_BOTTLE)) - 1
            end
        end
    end
)

Astro:AddCallback(
    Astro.Callbacks.POST_PLAYER_COLLECTIBLE_ADDED,
    ---@param player EntityPlayer
    ---@param collectibleType CollectibleType
    function(_, player, collectibleType)
        local alcoholNum = player:GetCollectibleNum(Astro.Collectible.ALCOHOL_BOTTLE)
        local gbOffset = math.max(0.6, 1 - (0.2 * alcoholNum))

        player:AddEntityFlags(EntityFlag.FLAG_CONFUSION)
        player:SetColor(Color(1, gbOffset, gbOffset, 1), -1, 1, false, false)
    end,
    Astro.Collectible.ALCOHOL_BOTTLE
)