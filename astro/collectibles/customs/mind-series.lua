---

local AMPLIFYING_MIND_CHANGE_CHANCE = 0.2

local DELAY_FRAME = 30

local DAMAGE_INCREMENT = 0.0084

local SPEED_INCREMENT = 0.001425

local TEARS_INCREMENT = 0.002375

local LUCK_INCREMENT = 0.00957

local PENALTY_TIME = 60 * 30

-- 증폭하는 마음 최초 획득 시 다음 스테이지 시작방에 소환될 마인드 아이템 4개 좌표 (그리드 인덱스)
-- 35 (5,2) / 39 (9,2) / 95 (5,6) / 99 (9,6)
local AMPLIFYING_MIND_SPAWN_GRIDS = {
    { index = 35, item = "CALM_MIND" },
    { index = 39, item = "BLUE_MIND" },
    { index = 95, item = "LUCKY_MIND" },
    { index = 99, item = "SWIFT_MIND" },
}

---

Astro.Collectible.AMPLIFYING_MIND = Isaac.GetItemIdByName("Amplifying Mind")
Astro.Collectible.CALM_MIND = Isaac.GetItemIdByName("Calm Mind")
Astro.Collectible.SWIFT_MIND = Isaac.GetItemIdByName("Swift Mind")
Astro.Collectible.BLUE_MIND = Isaac.GetItemIdByName("Blue Mind")
Astro.Collectible.LUCKY_MIND = Isaac.GetItemIdByName("Lucky Mind")
Astro.Collectible.QUANTUM_MIND = Isaac.GetItemIdByName("Quantum Mind")

Astro:AddCallback(
    Astro.Callbacks.MOD_INIT,
    function()
        if EID then
            Astro.EID:AddCollectible(
                Astro.Collectible.AMPLIFYING_MIND,
                "증폭하는 마음",
                "의지",
                "{{Quality0}}/{{Quality1}}등급 아이템 등장 시 " .. string.format("%.f", AMPLIFYING_MIND_CHANGE_CHANCE) .. "% 확률로 아래 아이템 중 하나로 바꿉니다." ..
                "#!!! 소지중일 때 아래 아이템들의 효과 두 배:" ..
                "#{{ArrowGrayRight}} {{Collectible" .. Astro.Collectible.CALM_MIND .. "}} Calm Mind {{ColorGray}}(공격력 증가){{CR}}" ..
                "#{{ArrowGrayRight}} {{Collectible" .. Astro.Collectible.BLUE_MIND .. "}} Blue Mind {{ColorGray}}(연사 증가){{CR}}" ..
                "#{{ArrowGrayRight}} {{Collectible" .. Astro.Collectible.SWIFT_MIND .. "}} Swift Mind {{ColorGray}}(이동속도 증가){{CR}}" ..
                "#{{ArrowGrayRight}} {{Collectible" .. Astro.Collectible.LUCKY_MIND .. "}} Lucky Mind {{ColorGray}}(행운 증가){{CR}}" ..
                "#{{ArrowGrayRight}} {{Collectible" .. Astro.Collectible.QUANTUM_MIND .. "}} Quantum Mind" ..
                "#획득 이후 다음 스테이지 진입 시 위 아이템 4개를 소환하며;" ..
                "#{{ArrowGrayRight}} 하나를 획득하면 나머지는 사라집니다."
            )
            Astro.EID:AddCollectible(
                Astro.Collectible.AMPLIFYING_MIND,
                "Amplifying Mind", "",
                string.format("%.f", AMPLIFYING_MIND_CHANGE_CHANCE) .. "% chance to reroll {{Quality0}}/{{Quality1}} items into one of below" ..
                "#!!! Doubles effects of below while held:" ..
                "#{{ArrowGrayRight}} {{Collectible" .. Astro.Collectible.CALM_MIND .. "}} Calm Mind {{ColorGray}}(Damage up){{CR}}" ..
                "#{{ArrowGrayRight}} {{Collectible" .. Astro.Collectible.BLUE_MIND .. "}} Blue Mind {{ColorGray}}(Fire rate up){{CR}}" ..
                "#{{ArrowGrayRight}} {{Collectible" .. Astro.Collectible.SWIFT_MIND .. "}} Swift Mind {{ColorGray}}(Speed up){{CR}}" ..
                "#{{ArrowGrayRight}} {{Collectible" .. Astro.Collectible.LUCKY_MIND .. "}} Lucky Mind {{ColorGray}}(Luck up){{CR}}" ..
                "#{{ArrowGrayRight}} {{Collectible" .. Astro.Collectible.QUANTUM_MIND .. "}} Quantum Mind" ..
                "#Entering the next floor after picking up this item spawns the 4 items above" ..
                "#Only one can be taken",
                nil, "en_us"
            )

            Astro.EID:AddCollectible(
                Astro.Collectible.CALM_MIND,
                "침착한 정신",
                "압도적인 힘",
                "{{Timer}} 1초마다 {{DamageSmall}}공격력 +" .. DAMAGE_INCREMENT ..
                "#{{ArrowGrayRight}} 시작방에서는 증가하지 않습니다." ..
                "#{{ArrowGrayRight}} 패널티 피격 시 " .. string.format("%.f", PENALTY_TIME / 30) .. "분간 증가하지 않습니다.",
                -- 중첩 시
                "중첩 가능, 다음 증가량부터 적용"
            )
            Astro.EID:AddCollectible(
                Astro.Collectible.CALM_MIND,
                "Calm Mind", "",
                "↑ {{Damage}} +" .. DAMAGE_INCREMENT .. " Damage every second" ..
                "#Doesn't increase in starting room" ..
                "#Doesn't increase for " .. string.format("%.f", PENALTY_TIME / 30) .. " minute on penalty hit",
                -- Stacks
                "Stackable", "en_us"
            )

            Astro.EID:AddCollectible(
                Astro.Collectible.SWIFT_MIND,
                "신속한 정신",
                "토끼처럼 가볍게",
                "{{Timer}} 1초마다 {{SpeedSmall}}이동속도 +" .. SPEED_INCREMENT ..
                "#{{ArrowGrayRight}} 시작방에서는 증가하지 않습니다." ..
                "#{{ArrowGrayRight}} 패널티 피격 시 " .. string.format("%.f", PENALTY_TIME / 30) .. "분간 증가하지 않습니다.",
                -- 중첩 시
                "중첩 가능, 다음 증가량부터 적용"
            )
            Astro.EID:AddCollectible(
                Astro.Collectible.SWIFT_MIND,
                "Swift Mind", "",
                "↑ {{Speed}} +" .. SPEED_INCREMENT .. " Speed every second" ..
                "#Doesn't increase in starting room" ..
                "#Doesn't increase for " .. string.format("%.f", PENALTY_TIME / 30) .. " minute on penalty hit",
                -- Stacks
                "Stackable", "en_us"
            )

            Astro.EID:AddCollectible(
                Astro.Collectible.BLUE_MIND,
                "우울한 정신",
                "누가 양파를 써나?",
                "{{Timer}} 1초마다 {{TearsSmall}}연사 +" .. TEARS_INCREMENT ..
                "#{{ArrowGrayRight}} 시작방에서는 증가하지 않습니다." ..
                "#{{ArrowGrayRight}} 패널티 피격 시 " .. string.format("%.f", PENALTY_TIME / 30) .. "분간 증가하지 않습니다.",
                -- 중첩 시
                "중첩 가능, 다음 증가량부터 적용"
            )
            Astro.EID:AddCollectible(
                Astro.Collectible.BLUE_MIND,
                "Blue Mind", "",
                "↑ {{Tears}} +" .. TEARS_INCREMENT .. " Tears every second" ..
                "#Doesn't increase in starting room" ..
                "#Doesn't increase for " .. string.format("%.f", PENALTY_TIME / 30) .. " minute on penalty hit",
                -- Stacks
                "Stackable", "en_us"
            )

            Astro.EID:AddCollectible(
                Astro.Collectible.LUCKY_MIND,
                "행운의 정신",
                "행운을 빌어요",
                "{{Timer}} 1초마다 {{LuckSmall}}행운 +" .. LUCK_INCREMENT ..
                "#{{ArrowGrayRight}} 시작방에서는 증가하지 않습니다." ..
                "#{{ArrowGrayRight}} 패널티 피격 시 " .. string.format("%.f", PENALTY_TIME / 30) .. "분간 증가하지 않습니다.",
                -- 중첩 시
                "중첩 가능, 다음 증가량부터 적용"
            )
            Astro.EID:AddCollectible(
                Astro.Collectible.LUCKY_MIND,
                "Lucky Mind", "",
                "↑ {{Luck}} +" .. LUCK_INCREMENT .. " Luck every second" ..
                "#Doesn't increase in starting room" ..
                "#Doesn't increase for " .. string.format("%.f", PENALTY_TIME / 30) .. " minute on penalty hit",
                -- Stacks
                "Stackable", "en_us"
            )

            Astro.EID:AddCollectible(
                Astro.Collectible.QUANTUM_MIND,
                "퀀텀 마인드",
                "집합체",
                "사용 시 그 방의 아이템을 아래 아이템 중 하나로 변경:" ..
                "#{{ArrowGrayRight}} {{Collectible" .. Astro.Collectible.CALM_MIND .. "}} Calm Mind {{ColorGray}}(공격력 증가){{CR}}" ..
                "#{{ArrowGrayRight}} {{Collectible" .. Astro.Collectible.BLUE_MIND .. "}} Blue Mind {{ColorGray}}(연사 증가){{CR}}" ..
                "#{{ArrowGrayRight}} {{Collectible" .. Astro.Collectible.SWIFT_MIND .. "}} Swift Mind {{ColorGray}}(이동속도 증가){{CR}}" ..
                "#{{ArrowGrayRight}} {{Collectible" .. Astro.Collectible.LUCKY_MIND .. "}} Lucky Mind {{ColorGray}}(행운 증가){{CR}}" ..
                "#!!! 동일한 아이템이 여러 개 등장할 수 있으며 {{SpeedSmall}}이동속도가 2.0 이상일 경우 {{Collectible" .. Astro.Collectible.SWIFT_MIND .. "}}Swift Mind는 등장하지 않습니다."
            )
            Astro.EID:AddCollectible(
                Astro.Collectible.QUANTUM_MIND,
                "Quantam Mind", "",
                "Rerolls items in the room into one of:" ..
                "#{{ArrowGrayRight}} {{Collectible" .. Astro.Collectible.CALM_MIND .. "}} Calm Mind {{ColorGray}}(Damage up){{CR}}" ..
                "#{{ArrowGrayRight}} {{Collectible" .. Astro.Collectible.BLUE_MIND .. "}} Blue Mind {{ColorGray}}(Fire rate up){{CR}}" ..
                "#{{ArrowGrayRight}} {{Collectible" .. Astro.Collectible.SWIFT_MIND .. "}} Swift Mind {{ColorGray}}(Speed up){{CR}}" ..
                "#{{ArrowGrayRight}} {{Collectible" .. Astro.Collectible.LUCKY_MIND .. "}} Lucky Mind {{ColorGray}}(Luck up){{CR}}" ..
                "#!!! Multiple same items possible; no {{Collectible" .. Astro.Collectible.SWIFT_MIND .. "}} Swift Mind if {{Speed}} 2.0+",
                nil, "en_us"
            )

            EID:addPlayerCondition(
                "5.100." .. tostring(Astro.Collectible.QUANTUM_MIND),
                { Astro.Players.LEAH },
                "사용 후 충전량을 6칸 보존",
                nil, "ko_kr", nil
            )
        end

        Astro:AddRerollCondition(
            function(selectedCollectible, itemPoolType, decrease, seed)
                if Astro:HasCollectible(Astro.Collectible.AMPLIFYING_MIND) then
                    local itemConfigItem = Isaac.GetItemConfig():GetCollectible(selectedCollectible)

                    if itemConfigItem.Quality >= 2 then
                        return false
                    end

                    local rng = Isaac.GetPlayer():GetCollectibleRNG(Astro.Collectible.AMPLIFYING_MIND)
                    local mindSeries = {
                        Astro.Collectible.CALM_MIND,
                        Astro.Collectible.SWIFT_MIND,
                        Astro.Collectible.BLUE_MIND,
                        Astro.Collectible.LUCKY_MIND
                    }

                    if rng:RandomFloat() < AMPLIFYING_MIND_CHANGE_CHANCE then
                        return {
                            reroll = true,
                            newItem = mindSeries[rng:RandomInt(#mindSeries) + 1],
                            modifierName = "Amplifying Mind"
                        }
                    end
                end

                return false
            end
        )
    end
)

--- 다음 스테이지 시작방 소환용 헬퍼 함수
local function GetNextOptionsPickupIndex()
    local maxIndex = 0
    for _, entity in ipairs(Isaac.GetRoomEntities()) do
        if entity.Type == EntityType.ENTITY_PICKUP and entity.Variant == PickupVariant.PICKUP_COLLECTIBLE then
            local pickup = entity:ToPickup()
            if pickup and pickup.OptionsPickupIndex > maxIndex then
                maxIndex = pickup.OptionsPickupIndex
            end
        end
    end
    return maxIndex + 1
end

local function GetMindSeriesItemId(key)
    if key == "CALM_MIND" then
        return Astro.Collectible.CALM_MIND
    elseif key == "BLUE_MIND" then
        return Astro.Collectible.BLUE_MIND
    elseif key == "LUCKY_MIND" then
        return Astro.Collectible.LUCKY_MIND
    elseif key == "SWIFT_MIND" then
        return Astro.Collectible.SWIFT_MIND
    end
    return nil
end

local function TrySpawnAmplifyingMindChoice()
    local game = Game()
    local level = game:GetLevel()
    local room = game:GetRoom()

    -- 시작방(인덱스 84)이 아니면 실행하지 않음
    if level:GetCurrentRoomIndex() ~= 84 then
        return
    end

    local currentStage = level:GetStage()
    local currentStageType = level:GetStageType()

    for i = 0, game:GetNumPlayers() - 1 do
        local player = Isaac.GetPlayer(i)
        local data = Astro:GetPersistentPlayerData(player)

        if data and data["mindSeries"] then
            local spawnState = data["mindSeries"].amplifyingMindSpawnState

            -- 이미 소환되었거나 대기 상태가 아니면 패스
            if spawnState and spawnState.pending and not spawnState.spawned then
                -- 획득했던 같은 스테이지가 아닌, 다음 스테이지(또는 다른 스테이지)로 넘어온 경우에만 소환
                if spawnState.acquiredStage ~= currentStage or spawnState.acquiredStageType ~= currentStageType then
                    local optionsIndex = GetNextOptionsPickupIndex()

                    for _, entry in ipairs(AMPLIFYING_MIND_SPAWN_GRIDS) do
                        local itemId = GetMindSeriesItemId(entry.item)
                        if itemId then
                            local pos = room:GetGridPosition(entry.index)
                            local pickup = Isaac.Spawn(
                                EntityType.ENTITY_PICKUP,
                                PickupVariant.PICKUP_COLLECTIBLE,
                                itemId,
                                pos,
                                Vector.Zero,
                                nil
                            ):ToPickup()

                            if pickup then
                                pickup.OptionsPickupIndex = optionsIndex
                            end
                        end
                    end

                    -- 게임 중 1회만 발동되도록 상태 확정 (이어하기 시에도 유지)
                    spawnState.pending = false
                    spawnState.spawned = true
                    break
                end
            end
        end
    end
end

Astro:AddCallback(
    ModCallbacks.MC_POST_NEW_LEVEL,
    function()
        TrySpawnAmplifyingMindChoice()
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
        local mindSeries = {
            Astro.Collectible.CALM_MIND,
            Astro.Collectible.SWIFT_MIND,
            Astro.Collectible.BLUE_MIND,
            Astro.Collectible.LUCKY_MIND
        }

        if playerWhoUsedItem.MoveSpeed >= 2 then
            mindSeries = {
                Astro.Collectible.CALM_MIND,
                Astro.Collectible.BLUE_MIND,
                Astro.Collectible.LUCKY_MIND
            }
        end

        local entities = Isaac.GetRoomEntities()

        for _, entity in ipairs(entities) do
            if entity.Type == EntityType.ENTITY_PICKUP and entity.Variant == PickupVariant.PICKUP_COLLECTIBLE then
                local pickup = entity:ToPickup()

                if pickup.SubType ~= 0 then
                    local item = Astro:GetRandomCollectibles(mindSeries, rngObj, 1, Astro.Collectible.MIRROR_DICE, true)[1]

                    if not item then
                        return {
                            Discharge = false,
                            Remove = false,
                            ShowAnim = false,
                        }
                    end
    
                    pickup:Morph(pickup.Type, pickup.Variant, item, true)
                    if item == Astro.Collectible.CALM_MIND then
                        Game():SpawnParticles(pickup.Position + Vector(0, -11), EffectVariant.HALO, 1, 0, Color(1, 1, 1, 0.75, 0.75, 0, 0.25), nil, 9)
                    elseif item == Astro.Collectible.SWIFT_MIND then
                        local color = Color(1, 1, 1, 1, 1, 1, 1)
                        color:SetTint(0, -0.75, -0.75, 3)
                        Game():SpawnParticles(pickup.Position + Vector(0, -11), EffectVariant.HALO, 1, 0, Color(1, -1, -1, 1), nil, 9)
                    elseif item == Astro.Collectible.BLUE_MIND then
                        Game():SpawnParticles(pickup.Position + Vector(0, -11), EffectVariant.HALO, 1, 0, nil, nil, 9)
                    elseif item == Astro.Collectible.LUCKY_MIND then
                        Game():SpawnParticles(pickup.Position + Vector(0, -11), EffectVariant.HALO, 1, 0, Color(1, 1, 0.75, 0.75, 0.5, 0.5), nil, 9)
                    end
                    
                    local sfx = SFXManager()
                    if SoundEffect.SOUND_ITEM_RAISE and sfx:IsPlaying(SoundEffect.SOUND_ITEM_RAISE) then
                        sfx:Stop(SoundEffect.SOUND_ITEM_RAISE)
                    end
                    sfx:Play(SoundEffect.SOUND_SOUL_PICKUP, 0.75)
                end
            end
        end

        if playerWhoUsedItem:GetPlayerType() == Astro.Players.LEAH and not playerWhoUsedItem:HasCollectible(CollectibleType.COLLECTIBLE_BATTERY) then
            for i = 0, ActiveSlot.SLOT_POCKET2 do
                if playerWhoUsedItem:GetActiveItem(i) == Astro.Collectible.QUANTUM_MIND then
                    playerWhoUsedItem:SetActiveCharge(6, i)
                end
            end

            return {
                Discharge = false,
                Remove = false,
                ShowAnim = true,
            }
        end

        return {
            Discharge = true,
            Remove = false,
            ShowAnim = true,
        }
    end,
    Astro.Collectible.QUANTUM_MIND
)

Astro:AddCallback(
    ModCallbacks.MC_POST_PEFFECT_UPDATE,
    ---@param player EntityPlayer
    function(_, player)
        local data = Astro:GetPersistentPlayerData(player)

        if data then
            if not data["mindSeries"] then
                data["mindSeries"] = {
                    damage = 0,
                    speed = 0,
                    tears = 0,
                    luck = 0,
                    penaltyTime = 0,
                    amplifyingMindSpawnState = {
                        pending = false,
                        spawned = false,
                        acquiredStage = -1,
                        acquiredStageType = -1
                    }
                }
            elseif not data["mindSeries"].amplifyingMindSpawnState then
                data["mindSeries"].amplifyingMindSpawnState = {
                    pending = false,
                    spawned = false,
                    acquiredStage = -1,
                    acquiredStageType = -1
                }
            end

            -- 증폭하는 마음 최초 획득 감지 (아직 대기 전 & 소환 전일 때만)
            local spawnState = data["mindSeries"].amplifyingMindSpawnState
            if not spawnState.pending and not spawnState.spawned and player:HasCollectible(Astro.Collectible.AMPLIFYING_MIND) then
                local level = Game():GetLevel()
                spawnState.pending = true
                spawnState.acquiredStage = level:GetStage()
                spawnState.acquiredStageType = level:GetStageType()
            end
    
            if Game():GetLevel():GetCurrentRoomIndex() ~= 84 and Game():GetFrameCount() % DELAY_FRAME == 0 and data["mindSeries"].penaltyTime < Game():GetFrameCount() then
                local isRequiredEvaluation = false

                local amplifyingMindMultiplier = player:HasCollectible(Astro.Collectible.AMPLIFYING_MIND) and 2 or 1
    
                if player:HasCollectible(Astro.Collectible.CALM_MIND) then
                    data["mindSeries"].damage = data["mindSeries"].damage + DAMAGE_INCREMENT * player:GetCollectibleNum(Astro.Collectible.CALM_MIND) * amplifyingMindMultiplier
        
                    player:AddCacheFlags(CacheFlag.CACHE_DAMAGE)
                    isRequiredEvaluation = true
                end
    
                if player:HasCollectible(Astro.Collectible.SWIFT_MIND) then
                    data["mindSeries"].speed = data["mindSeries"].speed + SPEED_INCREMENT * player:GetCollectibleNum(Astro.Collectible.SWIFT_MIND) * amplifyingMindMultiplier
        
                    player:AddCacheFlags(CacheFlag.CACHE_SPEED)
                    isRequiredEvaluation = true
                end
    
                if player:HasCollectible(Astro.Collectible.BLUE_MIND) then
                    data["mindSeries"].tears = data["mindSeries"].tears + TEARS_INCREMENT * player:GetCollectibleNum(Astro.Collectible.BLUE_MIND) * amplifyingMindMultiplier
        
                    player:AddCacheFlags(CacheFlag.CACHE_FIREDELAY)
                    isRequiredEvaluation = true
                end
    
                if player:HasCollectible(Astro.Collectible.LUCKY_MIND) then
                    data["mindSeries"].luck = data["mindSeries"].luck + LUCK_INCREMENT * player:GetCollectibleNum(Astro.Collectible.LUCKY_MIND) * amplifyingMindMultiplier
        
                    player:AddCacheFlags(CacheFlag.CACHE_LUCK)
                    isRequiredEvaluation = true
                end
    
                if isRequiredEvaluation then
                    player:EvaluateItems()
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
        local data = Astro:GetPersistentPlayerData(player)

        if data and data["mindSeries"] then
            if cacheFlag == CacheFlag.CACHE_DAMAGE then
                player.Damage = player.Damage + data["mindSeries"].damage
            elseif cacheFlag == CacheFlag.CACHE_SPEED then
                player.MoveSpeed = player.MoveSpeed + data["mindSeries"].speed
            elseif cacheFlag == CacheFlag.CACHE_FIREDELAY then
                player.MaxFireDelay = Astro:AddTears(player.MaxFireDelay, data["mindSeries"].tears)
            elseif cacheFlag == CacheFlag.CACHE_LUCK then
                player.Luck = player.Luck + data["mindSeries"].luck
            end
        end
    end
)

Astro:AddCallback(
    Astro.Callbacks.POST_PLAYER_TAKE_PENALTY,
    ---@param player EntityPlayer
    function(_, player)
        local data = Astro:GetPersistentPlayerData(player)

        if data and data["mindSeries"] then
            data["mindSeries"].penaltyTime = Game():GetFrameCount() + PENALTY_TIME
        end
    end
)