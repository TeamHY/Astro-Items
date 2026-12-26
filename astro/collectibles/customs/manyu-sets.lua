---
local REINCARNATION_ITEMS = {
    CollectibleType.COLLECTIBLE_1UP,
}

local REINCARNATION_DAMAGE_MULTIPLIER = 1.1

local REINCARNATION_TEARS_MULTIPLIER = 1.1

local REINCARNATION_RANGE_MULTIPLIER = 1.1

local REINCARNATION_SPEED_MULTIPLIER = 1.1

local REINCARNATION_SHOTSPEED_MULTIPLIER = 1.1

local REINCARNATION_LUCK_MULTIPLIER = 1.1

-- 마트료시카 공격력 증가량
local MATRYOSHKA_DAMAGE = 0.05

-- 마트료시카 연사 증가량
local MATRYOSHKA_FIRE_DELAY = 0.05

-- 마트료시카 이동 속도 증가량
local MATRYOSHKA_SPEED = 0.05

-- 마트료시카 행운 증가량
local MATRYOSHKA_LUCK = 0.05

-- 미니 상자가 등장할 확률 (0 ~ 1)
local MATRYOSHKA_CHANCE = 0.4

-- 처비의 꼬리 소지 시 미니 상자가 등장할 확률 (0 ~ 1)
local MATRYOSHKA_WITH_CHUBBYS_TAIL_CHANCE = 0.2

-- 효과음 볼륨
local MATRYOSHKA_SOUND_VOLUME = 1.0
---

local isc = require("astro.lib.isaacscript-common")

Astro.Collectible.REINCARNATION = Isaac.GetItemIdByName("Reincarnation")
Astro.Collectible.MATRYOSHKA = Isaac.GetItemIdByName("Matryoshka")
Astro.Collectible.SAMSARA = Isaac.GetItemIdByName("Samsara")

-- 만유의 생멸셋 목록
local MANYU_SET_LIST = {
    Astro.Collectible.REINCARNATION,
    Astro.Collectible.MATRYOSHKA,
    Astro.Collectible.SAMSARA
}

local chubbyUpSound = Isaac.GetSoundIdByName('ChubbyUp')

if EID then    -- 우선순위 문제로 분리
    local manyuIcon = Sprite()
    manyuIcon:Load("gfx/ui/eid/astro_transform.anm2", true)
    EID:addIcon("TransformManyu", "Transformation2", 0, 16, 16, 0, -1, manyuIcon)
    EID:createTransformation("TransformManyu", "Cycle of Life")

    EID:assignTransformation("collectible", Astro.Collectible.REINCARNATION, "TransformManyu")
    EID:assignTransformation("collectible", Astro.Collectible.MATRYOSHKA, "TransformManyu")
    EID:assignTransformation("collectible", Astro.Collectible.SAMSARA, "TransformManyu")
end

Astro:AddCallback(
    Astro.Callbacks.MOD_INIT,
    function(_)
        if EID then
            Astro.EID:AddCollectible(
                Astro.Collectible.REINCARNATION,
                "리인카네이션",
                "회귀의 생명",
                "스테이지 당 한번 사망 시 그 방에서 즉시 체력 0.5로 부활합니다." ..
                "#부활 시마다 모든 능력치가 " .. string.format("%.1f", REINCARNATION_DAMAGE_MULTIPLIER) .. "배 증가합니다." ..
                "#다음 게임에서 랜덤 부활류 아이템 중 하나를 소환합니다.",
                -- 중첩 시
                "중첩 시 능력치 상승량이 증가"
            )
            
            Astro.EID:AddCollectible(
                Astro.Collectible.REINCARNATION,
                "Reincarnation", "",
                "Grants an extra life that revives Isaac in the same room with half a heart once per floor" ..
                "#Upon each resurrection, all stats increase by " .. string.format("%.1f", REINCARNATION_DAMAGE_MULTIPLIER) .. " times" ..
                "#Grants a random revive item at the start of the next run",
                -- Stacks
                "Stacks increase stat boosts",
                "en_us"
            )

            ----

            Astro.EID:AddCollectible(
                Astro.Collectible.MATRYOSHKA,
                "마트료시카",
                "무한한 탄생",
                "{{Chest}} 일반상자를 열 때 40%의 확률로 작은 상자를 소환합니다." ..
                "#상자를 열 때마다 {{DamageSmall}}공격력, {{TearsSmall}}연사, {{SpeedSmall}}이동속도, {{LuckSmall}}행운 중 하나 +0.05" ..
                "#{{ArrowGrayRight}} 중첩이 가능하며 다음 증가량부터 적용됩니다." ..
                "#!!! 상자에서 받침대 아이템이 등장할 경우 무효과"
            )
            EID:addCondition(
                "5.100." .. tostring(Astro.Collectible.MATRYOSHKA),
                { "5.100." .. tostring(Astro.Collectible.CHUBBYS_TAIL) },
                "작은 상자 소환 확률이 20%로 감소",
                nil, "ko_kr", nil
            )

            Astro.EID:AddCollectible(
                Astro.Collectible.MATRYOSHKA,
                "Matryoshka", "",
                "{{Chest}} 40% chance to spawn a small chest when opening a chest" ..
                "#↑ When opening a chest, one of the following increases by +0.05:" ..
                "#{{Speed}} Speed" ..
                "#{{Tears}} Fire rate" ..
                "#{{Damage}} Damage" ..
                "#{{Luck}} Luck" ..
                "#!!! If a pedestal item appears in the chest, it has no effect",
                -- Stacks
                "Stackbale",
                "en_us"
            )
            EID:addCondition(
                "5.100." .. tostring(Astro.Collectible.MATRYOSHKA),
                { "5.100." .. tostring(Astro.Collectible.CHUBBYS_TAIL) },
                "Chest spawn chance reduced to 20%",
                nil, "en_us", nil
            )

            ----

            local AstroFight_SAMSARA = ""
            if Astro.Fight then
                AstroFight_SAMSARA = "#Astrobirth의 NextBan 시스템이 무효화됩니다."
            end

            Astro.EID:AddCollectible(
                Astro.Collectible.SAMSARA,
                "삼사라",
                "윤회하는 시간",
                "{{Collectible522}} 방마다 최대 1번 적 처치시 3초간 캐릭터에게 날아오는 적의 탄환을 붙잡습니다." ..
                "#{{ArrowGrayRight}} 3초가 끝나면 붙잡은 탄환을 다시 되돌려 발사합니다." .. AstroFight_SAMSARA,
                -- 중첩 시
                "중첩 시 중첩된 수만큼 발동"
            )

            Astro.EID:AddCollectible(
                Astro.Collectible.SAMSARA,
                "Samsara", "",
                "{{Collectible522}} Once per room, killing an enemy stops all enemy projectiles that come close to Isaac for 3 seconds and throws them away from him afterwards",
                -- Stacks
                "Stackable",
                "en_us"
            )
        end
    end
)

--#region Reincarnation

Astro:AddCallback(
    ModCallbacks.MC_POST_GAME_STARTED,
    ---@param isContinued boolean
    function(_, isContinued)
        if not isContinued and Astro.Data.RunReincarnation then
            local player = Isaac.GetPlayer()
            local rng = player:GetCollectibleRNG(Astro.Collectible.REINCARNATION)

            local item = Astro:GetRandomCollectibles(REINCARNATION_ITEMS, rng, 1)[1]
            Astro:SpawnCollectible(item, player.Position)

            Astro.Data.RunReincarnation = false
        end
    end
)

local function GetCurrentStageCheck()
    local level = Game():GetLevel()
    return tostring(level:GetStage()) .. "." .. tostring(level:GetStageType())
end

---@param player EntityPlayer
local function ApplyReincarnationEffect(player)
    local stageCheck = GetCurrentStageCheck()
    local data = Astro:GetPersistentPlayerData(player)

    data.reincarnationHistory = data.reincarnationHistory or {}
    data.reincarnationHistory[stageCheck] = data.reincarnationHistory[stageCheck] or false

    if not data.reincarnationHistory[stageCheck] then
        player:GetEffects():AddCollectibleEffect(Astro.Collectible.REINCARNATION)
    else
        player:GetEffects():RemoveCollectibleEffect(Astro.Collectible.REINCARNATION, -1)
    end
end

Astro:AddCallbackCustom(
    isc.ModCallbackCustom.POST_PLAYER_COLLECTIBLE_ADDED,
    function(_, player, collectibleType)
        if collectibleType == Astro.Collectible.REINCARNATION then
            Astro.Data.RunReincarnation = true
            ApplyReincarnationEffect(player)
        end
    end
)

Astro:AddCallback(
    ModCallbacks.MC_POST_NEW_LEVEL,
    function(_)
        for i = 1, Game():GetNumPlayers() do
            local player = Isaac.GetPlayer(i - 1)
            if player:HasCollectible(Astro.Collectible.REINCARNATION) then
                ApplyReincarnationEffect(player)
            end
        end
    end
)

if REPENTOGON then
    Astro:AddCallback(
        ModCallbacks.MC_PRE_TRIGGER_PLAYER_DEATH,
        ---@param player EntityPlayer
        function(_, player)
            if player:GetEffects():HasCollectibleEffect(Astro.Collectible.REINCARNATION) then
                local stageCheck = GetCurrentStageCheck()
                local data = Astro:GetPersistentPlayerData(player)

                data.reincarnationHistory = data.reincarnationHistory or {}
                data.reincarnationHistory[stageCheck] = data.reincarnationHistory[stageCheck] or false

                if not data.reincarnationHistory[stageCheck] then
                    data.reincarnationHistory[stageCheck] = true
                    data.reincarnationUsedCount = (data.reincarnationUsedCount or 0) + player:GetCollectibleNum(Astro.Collectible.REINCARNATION)

                    player:AddCacheFlags(CacheFlag.CACHE_ALL, true)
                    player:GetEffects():RemoveCollectibleEffect(Astro.Collectible.REINCARNATION)
                    player:SetMinDamageCooldown(120)
                    return false
                end
            end
        end
    )
else
    Astro:AddCallback(
        ModCallbacks.MC_ENTITY_TAKE_DMG,
        ---@param entity Entity
        ---@param amount number
        ---@param damageFlags number
        ---@param source EntityRef
        ---@param countdownFrames number
        function(_, entity, amount, damageFlags, source, countdownFrames)
            local player = entity:ToPlayer()
            local currentHP = player:GetHearts() + player:GetSoulHearts() + player:GetEternalHearts() + player:GetBoneHearts()

            if player:GetEffects():HasNullEffect(NullItemID.ID_LOST_CURSE) then
                currentHP = 0
            end

            if amount >= currentHP then
                if player:GetEffects():HasCollectibleEffect(Astro.Collectible.REINCARNATION) then
                    local stageCheck = GetCurrentStageCheck()
                    local data = Astro:GetPersistentPlayerData(player)

                    data.reincarnationHistory = data.reincarnationHistory or {}
                    data.reincarnationHistory[stageCheck] = data.reincarnationHistory[stageCheck] or false

                    if not data.reincarnationHistory[stageCheck] then
                        data.reincarnationHistory[stageCheck] = true
                        data.reincarnationUsedCount = (data.reincarnationUsedCount or 0) + player:GetCollectibleNum(Astro.Collectible.REINCARNATION)

                        player:AddCacheFlags(CacheFlag.CACHE_ALL)
                        player:EvaluateItems()
                        player:GetEffects():RemoveCollectibleEffect(Astro.Collectible.REINCARNATION)
                        Astro:FakeDeath(player, 120, nil, Astro.Collectible.REINCARNATION)
                        return false
                    end
                end
            end
        end,
        EntityType.ENTITY_PLAYER
    )
end

Astro:AddCallback(
    ModCallbacks.MC_EVALUATE_CACHE,
    ---@param player EntityPlayer
    ---@param cacheFlag CacheFlag
    function(_, player, cacheFlag)
        local data = Astro:GetPersistentPlayerData(player)

        if data and data.reincarnationUsedCount then
            if cacheFlag == CacheFlag.CACHE_DAMAGE then
                player.Damage = player.Damage * (REINCARNATION_DAMAGE_MULTIPLIER ^ data.reincarnationUsedCount)
            elseif cacheFlag == CacheFlag.CACHE_FIREDELAY then
                player.MaxFireDelay = player.MaxFireDelay / (REINCARNATION_TEARS_MULTIPLIER ^ data.reincarnationUsedCount)
            elseif cacheFlag == CacheFlag.CACHE_RANGE then
                player.TearRange = player.TearRange * (REINCARNATION_RANGE_MULTIPLIER ^ data.reincarnationUsedCount)
            elseif cacheFlag == CacheFlag.CACHE_SPEED then
                player.MoveSpeed = player.MoveSpeed * (REINCARNATION_SPEED_MULTIPLIER ^ data.reincarnationUsedCount)
            elseif cacheFlag == CacheFlag.CACHE_SHOTSPEED then
                player.ShotSpeed = player.ShotSpeed * (REINCARNATION_SHOTSPEED_MULTIPLIER ^ data.reincarnationUsedCount)
            elseif cacheFlag == CacheFlag.CACHE_LUCK then
                player.Luck = player.Luck * (REINCARNATION_LUCK_MULTIPLIER ^ data.reincarnationUsedCount)
            end
        end
    end
)

--#endregion

--#region Matryoshka

local CHEST_VARIANTS = {
    PickupVariant.PICKUP_CHEST,
    PickupVariant.PICKUP_LOCKEDCHEST,
    PickupVariant.PICKUP_REDCHEST,
    PickupVariant.PICKUP_BOMBCHEST,
    PickupVariant.PICKUP_ETERNALCHEST,
    PickupVariant.PICKUP_SPIKEDCHEST,
    PickupVariant.PICKUP_MIMICCHEST,
    PickupVariant.PICKUP_OLDCHEST,
    PickupVariant.PICKUP_WOODENCHEST,
    PickupVariant.PICKUP_MEGACHEST,
    PickupVariant.PICKUP_HAUNTEDCHEST,
    PickupVariant.PICKUP_MOMSCHEST
}

Astro:AddCallback(
    ModCallbacks.MC_POST_GAME_STARTED,
    ---@param isContinued boolean
    function(_, isContinued)
        if not isContinued then
            Astro.Data.Matryoshka = {
                RoomClearCount = 0,
                Damage = 0,
                FireDelay = 0,
                Speed = 0,
                Luck = 0
            }
        else
            for i = 1, Game():GetNumPlayers() do
                local player = Isaac.GetPlayer(i - 1)

                if player:HasCollectible(Astro.Collectible.MATRYOSHKA) then
                    player:AddCacheFlags(CacheFlag.CACHE_DAMAGE)
                    player:AddCacheFlags(CacheFlag.CACHE_FIREDELAY)
                    player:AddCacheFlags(CacheFlag.CACHE_SPEED)
                    player:AddCacheFlags(CacheFlag.CACHE_LUCK)
                    player:EvaluateItems()
                end
            end
        end
    end
)

Astro:AddCallback(
    ModCallbacks.MC_POST_PICKUP_UPDATE,
    ---@param pickup EntityPickup
    function(_, pickup)
        if Astro:Contain(CHEST_VARIANTS, pickup.Variant) then
            local data = pickup:GetData()

            if data["isMatryoshka"] and pickup:GetSprite():IsPlaying("Open") then
                local isRun = false

                for i = 1, Game():GetNumPlayers() do
                    local player = Isaac.GetPlayer(i - 1)

                    if Astro.Data.Matryoshka ~= nil and player:HasCollectible(Astro.Collectible.MATRYOSHKA) then
                        if not isRun then
                            local rng = player:GetCollectibleRNG(Astro.Collectible.MATRYOSHKA)
                            local random = rng:RandomInt(4)
                            local matryoshkaNum = player:GetCollectibleNum(Astro.Collectible.MATRYOSHKA)

                            if random == 0 then
                                Astro.Data.Matryoshka.Damage = Astro.Data.Matryoshka.Damage + MATRYOSHKA_DAMAGE * matryoshkaNum
                            elseif random == 1 then
                                Astro.Data.Matryoshka.FireDelay = Astro.Data.Matryoshka.FireDelay + MATRYOSHKA_FIRE_DELAY * matryoshkaNum
                            elseif random == 2 then
                                Astro.Data.Matryoshka.Speed = Astro.Data.Matryoshka.Speed + MATRYOSHKA_SPEED * matryoshkaNum
                            elseif random == 3 then
                                Astro.Data.Matryoshka.Luck = Astro.Data.Matryoshka.Luck + MATRYOSHKA_LUCK * matryoshkaNum
                            end

                            if pickup.Variant == PickupVariant.PICKUP_CHEST then
                                local spawnChance = Astro:HasCollectible(Astro.Collectible.CHUBBYS_TAIL) and MATRYOSHKA_WITH_CHUBBYS_TAIL_CHANCE or MATRYOSHKA_CHANCE

                                if rng:RandomFloat() < spawnChance then
                                    local chest = Isaac.Spawn(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_CHEST, 1, pickup.Position, Vector(0, 0), nil)
                                    chest.SpriteScale = chest.SpriteScale * 0.75 -- TODO: 점점 더 작아지게
                                end
                            end

                            SFXManager():Play(chubbyUpSound, MATRYOSHKA_SOUND_VOLUME)

                            isRun = true
                        end

                        player:AddCacheFlags(CacheFlag.CACHE_DAMAGE)
                        player:AddCacheFlags(CacheFlag.CACHE_FIREDELAY)
                        player:AddCacheFlags(CacheFlag.CACHE_SPEED)
                        player:AddCacheFlags(CacheFlag.CACHE_LUCK)
                        player:EvaluateItems()
                    end
                end

                data["isMatryoshka"] = false
            elseif data["isMatryoshka"] == nil and not pickup:GetSprite():IsPlaying("Open") then
                data["isMatryoshka"] = true
            end
        end
    end
)

Astro:AddCallback(
    ModCallbacks.MC_EVALUATE_CACHE,
    ---@param player EntityPlayer
    ---@param cacheFlag CacheFlag
    function(_, player, cacheFlag)
        if player:HasCollectible(Astro.Collectible.MATRYOSHKA) and Astro.Data.Matryoshka ~= nil then
            if cacheFlag == CacheFlag.CACHE_DAMAGE then
                player.Damage = player.Damage + Astro.Data.Matryoshka.Damage
            elseif cacheFlag == CacheFlag.CACHE_FIREDELAY then
                player.MaxFireDelay = Astro:AddTears(player.MaxFireDelay, Astro.Data.Matryoshka.FireDelay)
            elseif cacheFlag == CacheFlag.CACHE_SPEED then
                player.MoveSpeed = player.MoveSpeed + Astro.Data.Matryoshka.Speed
            elseif cacheFlag == CacheFlag.CACHE_LUCK then
                player.Luck = player.Luck + Astro.Data.Matryoshka.Luck
            end
        end
    end
)


--#endregion

--#region Samsara

Astro:AddCallback(
    ModCallbacks.MC_POST_NEW_ROOM,
    function(_)
        for i = 1, Game():GetNumPlayers() do
            local player = Isaac.GetPlayer(i - 1)
            local data = player:GetData()

            data["samsaraRemaining"] = (data["samsaraRemaining"] or 0) + player:GetCollectibleNum(Astro.Collectible.SAMSARA)
        end
    end
)

Astro:AddCallback(
    ModCallbacks.MC_POST_NPC_DEATH,
    ---@param entityNPC EntityNPC
    function(_, entityNPC)
        for i = 1, Game():GetNumPlayers() do
            local player = Isaac.GetPlayer(i - 1)
            local data = player:GetData()

            if player:HasCollectible(Astro.Collectible.SAMSARA) and data["samsaraRemaining"] and data["samsaraRemaining"] > 0 and entityNPC.Type ~= EntityType.ENTITY_FIREPLACE then
                player:UseActiveItem(CollectibleType.COLLECTIBLE_TELEKINESIS, false)

                data["samsaraRemaining"] = data["samsaraRemaining"] - 1
            end
        end
    end
)

--#endregion

Astro:AddCallback(
    ModCallbacks.MC_POST_GAME_STARTED,
    ---@param isContinued boolean
    function(_, isContinued)
        if not isContinued then
            Astro.Data.ManyuSet = 0
        end
    end
)

Astro:AddCallbackCustom(
    isc.ModCallbackCustom.POST_PLAYER_COLLECTIBLE_ADDED,
    ---@param player EntityPlayer
    ---@param collectibleType CollectibleType
    function(_, player, collectibleType)
        if Astro:Contain(MANYU_SET_LIST, collectibleType) and Astro:IsFirstAdded(collectibleType) then
            Astro.Data.ManyuSet = Astro.Data.ManyuSet + 1

            if Astro.Data.ManyuSet == 3 then
                for i = 1, Game():GetNumPlayers() do
                    local player = Isaac.GetPlayer(i - 1)

                    player:AddCacheFlags(CacheFlag.CACHE_ALL)
                    player:EvaluateItems()
                end

                local Flavor
                if Options.Language == "kr" or REPKOR then
                    Flavor = "만유의 생멸!"
                else
                    Flavor = "Cycle of Life!"
                end

                SFXManager():Play(SoundEffect.SOUND_POWERUP_SPEWER)
                Game():GetHUD():ShowItemText(Flavor)
            end
        end
    end
)

Astro:AddCallback(
    ModCallbacks.MC_GET_TRINKET,
    ---@param trinket TrinketType
    ---@param rng RNG
    function(_, trinket, rng)
        if Astro.Data and Astro.Data.ManyuSet and Astro.Data.ManyuSet >= 3 then
            if not Astro:IsGoldenTrinketType(trinket) then
                return trinket + Astro.GOLDEN_TRINKET_OFFSET
            end
        end
    end
)

---

local game = Game()

---@return boolean
local function IsManyuActive()
    return Astro.Data ~= nil and Astro.Data.ManyuSet ~= nil and Astro.Data.ManyuSet >= 3
end

local MANYU_PREFIX = "{{ColorGold}}만유의 생멸 추가 효과 : "

local MANYU_LUCK_LINE = "#!!! {{ColorGold}}{{LuckSmall}}행운 수치 비례: 행운 %d 이상일 때 100%% 확률 (행운 1당 +1%%p)"

local MANYU_PENNY_LINE = "효과가 1번 더 발동합니다. 동전 가치를 반영하지 않습니다."

local MANYU_TRINKET_EID = {
    [TrinketType.TRINKET_UMBILICAL_CORD] = "#!!! " .. MANYU_PREFIX .. "획득 시 사라지고 {{Collectible100}}Little Steven을 획득합니다.",
    [TrinketType.TRINKET_MISSING_PAGE] = "#!!! " .. MANYU_PREFIX .. "획득 시 사라지고 {{Collectible35}}The Necronomicon을 소환합니다.",
    [TrinketType.TRINKET_RED_PATCH] = "#!!! " .. MANYU_PREFIX .. "획득 시 사라지고 {{Collectible157}}Bloody Lust을 소환합니다.",
    [TrinketType.TRINKET_SUPER_MAGNET] = "#!!! " .. MANYU_PREFIX .. "획득 시 사라지고 {{Collectible617}}Lodestone을 소환합니다.",
    [TrinketType.TRINKET_BROKEN_ANKH] = "#!!! " .. MANYU_PREFIX .. "획득 시 사라지고 {{Collectible161}}Ankh을 소환합니다.",
    [TrinketType.TRINKET_FADED_POLAROID] = "#!!! " .. MANYU_PREFIX .. "획득 시 사라지고 {{Collectible327}}The Polaroid과 {{Collectible328}}The Negative를 소환합니다. 하나를 선택하면 나머지는 사라집니다.",
    [TrinketType.TRINKET_LOUSE] = "#!!! " .. MANYU_PREFIX .. "획득 시 사라지고 {{Collectible234}}Infestation 2를 소환합니다.",
    [TrinketType.TRINKET_BROKEN_SYRINGE] = "#!!! " .. MANYU_PREFIX .. "획득 시 사라지고 랜덤한 주사기 아이템 2개를 소환합니다. 하나를 선택하면 나머지는 사라집니다.",
    [TrinketType.TRINKET_LIBERTY_CAP] = "#!!! " .. MANYU_PREFIX .. "획득 시 사라지고 {{Collectible12}}Magic Mushroom 또는 {{Collectible71}}Mini Mush를 소환합니다.",
    [TrinketType.TRINKET_USED_DIAPER] = "#!!! " .. MANYU_PREFIX .. "획득 시 사라지고 {{Collectible9}}Skatole을 소환합니다.",
    [TrinketType.TRINKET_POKER_CHIP] = "#!!! " .. MANYU_PREFIX .. "획득 시 사라지고 {{Collectible199}}Mom's Key를 소환합니다.",
    [TrinketType.TRINKET_TORN_POCKET] = "#!!! " .. MANYU_PREFIX .. "획득 시 사라지고 {{Collectible416}}Deep Pockets을 소환합니다.",
    [TrinketType.TRINKET_AZAZELS_STUMP] = "#!!! " .. MANYU_PREFIX .. "획득 시 사라지고 {{Collectible118}}Brimstone을 소환합니다.",
    [TrinketType.TRINKET_CRICKET_LEG] = "#!!! " .. MANYU_PREFIX .. "획득 시 사라지고 {{Collectible248}}Hive Mind를 소환합니다.",
    [TrinketType.TRINKET_STRANGE_KEY] = "#!!! " .. MANYU_PREFIX .. "획득 시 사라지고 {{Collectible297}}Pandora's Box를 소환합니다.",
    [TrinketType.TRINKET_SHORT_FUSE] = "#!!! " .. MANYU_PREFIX .. "획득 시 사라지고 {{Collectible517}}Fast Bombs을 소환합니다.",
    [TrinketType.TRINKET_WISH_BONE] = "#!!! " .. MANYU_PREFIX .. "획득 시 사라지고 {{Collectible515}}Mystery Gift를 소환합니다.",
    [TrinketType.TRINKET_PURPLE_HEART] = "#↑ " .. MANYU_PREFIX .. "{{DamageSmall}}공격력 x1.2",
    [TrinketType.TRINKET_PINKY_EYE] = "#!!! " .. MANYU_PREFIX .. "100%로 발동합니다.",
    [TrinketType.TRINKET_PUSH_PIN] = "#!!! " .. MANYU_PREFIX .. "100%로 발동합니다.",
    [TrinketType.TRINKET_SUPER_BALL] = "#" .. MANYU_PREFIX .. "25%의 확률로 적용됩니다." .. string.format(MANYU_LUCK_LINE, 75),
    [TrinketType.TRINKET_BRAIN_WORM] = "#" .. MANYU_PREFIX .. "눈물을 발사할 때 50%의 확률로 유도 효과가 생깁니다." .. string.format(MANYU_LUCK_LINE, 50),
    [TrinketType.TRINKET_BLACK_LIPSTICK] = "#" .. MANYU_PREFIX .. "스테이지를 넘어갈 때마다 {{BlackHeart}}블랙하트를 하나 드랍합니다.",
    [TrinketType.TRINKET_RUSTED_KEY] = "#" .. MANYU_PREFIX .. "스테이지를 넘어갈 때마다 {{GoldenKey}}황금열쇠를 하나 드랍합니다.",
    [TrinketType.TRINKET_SAFETY_CAP] = "#" .. MANYU_PREFIX .. "스테이지를 넘어갈 때마다 {{Pill1}}Gulp! 알약을 하나 드랍합니다.",
    [TrinketType.TRINKET_ACE_SPADES] = "#" .. MANYU_PREFIX .. "스테이지를 넘어갈 때마다 {{Card}}카드를 하나 생성합니다.",
    [TrinketType.TRINKET_MATCH_STICK] = "#" .. MANYU_PREFIX .. "스테이지를 넘어갈 때마다 {{Bomb}}기가 폭탄을 하나 드랍합니다.",
    [TrinketType.TRINKET_THE_TWINS] = "#" .. MANYU_PREFIX .. "스테이지를 넘어갈 때마다 {{Card92}}Soul of Lilith를 하나 드랍합니다.",
    [TrinketType.TRINKET_STUD_FINDER] = "#" .. MANYU_PREFIX .. "스테이지를 넘어갈 때마다 {{LadderRoom}}사다리방으로 가는 다락문을 생성합니다.",
    [TrinketType.TRINKET_KARMA] = "#" .. MANYU_PREFIX .. "스테이지를 넘어갈 때마다 행운이 1 증가합니다.",
    [TrinketType.TRINKET_MONKEY_PAW] = "#" .. MANYU_PREFIX .. "스테이지를 넘어갈 때마다 {{BlackHeart}}블랙하트를 셋 드랍합니다.",
    [TrinketType.TRINKET_BLOODY_PENNY] = "#" .. MANYU_PREFIX .. MANYU_PENNY_LINE .. string.format(MANYU_LUCK_LINE, 75),
    [TrinketType.TRINKET_BURNT_PENNY] = "#" .. MANYU_PREFIX .. MANYU_PENNY_LINE .. string.format(MANYU_LUCK_LINE, 75),
    [TrinketType.TRINKET_FLAT_PENNY] = "#" .. MANYU_PREFIX .. MANYU_PENNY_LINE .. string.format(MANYU_LUCK_LINE, 75),
    [TrinketType.TRINKET_COUNTERFEIT_PENNY] = "#" .. MANYU_PREFIX .. MANYU_PENNY_LINE .. string.format(MANYU_LUCK_LINE, 75),
    [TrinketType.TRINKET_ROTTEN_PENNY] = "#" .. MANYU_PREFIX .. "효과가 1번 더 발동합니다.",
    [TrinketType.TRINKET_BLESSED_PENNY] = "#" .. MANYU_PREFIX .. MANYU_PENNY_LINE .. string.format(MANYU_LUCK_LINE, 88),
    [TrinketType.TRINKET_BAT_WING] = "#" .. MANYU_PREFIX .. "비행 능력을 얻습니다.",
    [TrinketType.TRINKET_TEMPORARY_TATTOO] = "#" .. MANYU_PREFIX .. "{{ChallengeRoom}} 소지 중일 때 도전방/보스도전방에 항상 입장할 수 있습니다.#{{ColorGold}}맵에 {{ChallengeRoom}}도전방/보스도전방의 위치가 표시됩니다.",
    [TrinketType.TRINKET_FRAGMENTED_CARD] = "#" .. MANYU_PREFIX .. "맵에 비밀방/일급비밀방의 위치가 표시됩니다.",
    [TrinketType.TRINKET_BROKEN_PADLOCK] = "#" .. MANYU_PREFIX .. "방 클리어 시 마다 {{Collectible175}}Dad's Key 효과를 발동합니다.",
    [TrinketType.TRINKET_ADOPTION_PAPERS] = "#" .. MANYU_PREFIX .. "{{Shop}}상점에 {{Card92}}Soul of Lilith를 하나 생성합니다.",
    [TrinketType.TRINKET_GOLDEN_HORSE_SHOE] = "#" .. MANYU_PREFIX .. "{{TreasureRoom}}보물방에 보상을 하나 추가로 생성합니다.",
    [TrinketType.TRINKET_SIGIL_OF_BAPHOMET] = "#" .. MANYU_PREFIX .. "클리어 되지않은 방 입장 시 10% 확률로 {{Collectible58}}Book of Shadows 효과를 발동합니다." .. string.format(MANYU_LUCK_LINE, 90),
    [TrinketType.TRINKET_BLACK_FEATHER] = "#" .. MANYU_PREFIX .. "{{DevilRoom}}악마방 입장 시 공격력 +2 증가합니다.",
}

---@param subType integer
---@return integer
local function GetBaseTrinket(subType)
    if subType >= Astro.GOLDEN_TRINKET_OFFSET then
        return subType - Astro.GOLDEN_TRINKET_OFFSET
    end

    return subType
end

if EID then
    EID:addDescriptionModifier(
        "AstroManyuGolden",
        function(descObj)
            return IsManyuActive()
                and descObj.ObjType == EntityType.ENTITY_PICKUP
                and descObj.ObjVariant == PickupVariant.PICKUP_TRINKET
                and MANYU_TRINKET_EID[GetBaseTrinket(descObj.ObjSubType)] ~= nil
        end,
        function(descObj)
            EID:appendToDescription(descObj, MANYU_TRINKET_EID[GetBaseTrinket(descObj.ObjSubType)])
            return descObj
        end
    )
end

---@param player EntityPlayer
---@param collectibleType CollectibleType
---@param offset Vector
---@return EntityPickup
local function SpawnManyuReward(player, collectibleType, offset)
    local currentRoom = game:GetLevel():GetCurrentRoom()

    return Isaac.Spawn(
        EntityType.ENTITY_PICKUP,
        PickupVariant.PICKUP_COLLECTIBLE,
        collectibleType,
        currentRoom:FindFreePickupSpawnPosition(player.Position + offset, Astro.GRID_SIZE, true),
        Vector.Zero,
        nil
    ):ToPickup()
end

local MANYU_SYRINGES = {
    CollectibleType.COLLECTIBLE_VIRUS,
    CollectibleType.COLLECTIBLE_ROID_RAGE,
    CollectibleType.COLLECTIBLE_GROWTH_HORMONES,
    CollectibleType.COLLECTIBLE_SPEED_BALL,
    CollectibleType.COLLECTIBLE_EXPERIMENTAL_TREATMENT,
    CollectibleType.COLLECTIBLE_SYNTHOIL,
    CollectibleType.COLLECTIBLE_ADRENALINE,
    CollectibleType.COLLECTIBLE_EUTHANASIA,
}

local MANYU_SIMPLE_REWARDS = {
    [TrinketType.TRINKET_MISSING_PAGE] = CollectibleType.COLLECTIBLE_NECRONOMICON,
    [TrinketType.TRINKET_RED_PATCH] = CollectibleType.COLLECTIBLE_BLOODY_LUST,
    [TrinketType.TRINKET_SUPER_MAGNET] = CollectibleType.COLLECTIBLE_LODESTONE,
    [TrinketType.TRINKET_BROKEN_ANKH] = CollectibleType.COLLECTIBLE_ANKH,
    [TrinketType.TRINKET_LOUSE] = CollectibleType.COLLECTIBLE_INFESTATION_2,
}

local MANYU_NEAR_REWARDS = {
    [TrinketType.TRINKET_USED_DIAPER] = CollectibleType.COLLECTIBLE_SKATOLE,
    [TrinketType.TRINKET_POKER_CHIP] = CollectibleType.COLLECTIBLE_MOMS_KEY,
    [TrinketType.TRINKET_TORN_POCKET] = CollectibleType.COLLECTIBLE_DEEP_POCKETS,
    [TrinketType.TRINKET_AZAZELS_STUMP] = CollectibleType.COLLECTIBLE_BRIMSTONE,
    [TrinketType.TRINKET_CRICKET_LEG] = CollectibleType.COLLECTIBLE_HIVE_MIND,
    [TrinketType.TRINKET_STRANGE_KEY] = CollectibleType.COLLECTIBLE_BLUE_BOX,
    [TrinketType.TRINKET_SHORT_FUSE] = CollectibleType.COLLECTIBLE_FAST_BOMBS,
    [TrinketType.TRINKET_WISH_BONE] = CollectibleType.COLLECTIBLE_MYSTERY_GIFT,
}

---@param player EntityPlayer
---@param trinket TrinketType
---@return boolean
local function RunManyuTrinketReward(player, trinket)
    local base = GetBaseTrinket(trinket)
    local up = Vector(0, -Astro.GRID_SIZE)
    local left = Vector(-Astro.GRID_SIZE, -Astro.GRID_SIZE)
    local right = Vector(Astro.GRID_SIZE, -Astro.GRID_SIZE)

    if base == TrinketType.TRINKET_UMBILICAL_CORD then
        player:AddCollectible(CollectibleType.COLLECTIBLE_LITTLE_STEVEN)
        return true
    elseif MANYU_SIMPLE_REWARDS[base] then
        SpawnManyuReward(player, MANYU_SIMPLE_REWARDS[base], up)
        return true
    elseif MANYU_NEAR_REWARDS[base] then
        Astro:SpawnCollectible(MANYU_NEAR_REWARDS[base], player.Position)
        return true
    elseif base == TrinketType.TRINKET_FADED_POLAROID then
        SpawnManyuReward(player, CollectibleType.COLLECTIBLE_POLAROID, left).OptionsPickupIndex = TrinketType.TRINKET_FADED_POLAROID
        SpawnManyuReward(player, CollectibleType.COLLECTIBLE_NEGATIVE, right).OptionsPickupIndex = TrinketType.TRINKET_FADED_POLAROID
        return true
    elseif base == TrinketType.TRINKET_BROKEN_SYRINGE then
        local rng = player:GetTrinketRNG(TrinketType.TRINKET_BROKEN_SYRINGE)
        local syringes = {}

        for _, syringe in ipairs(MANYU_SYRINGES) do
            table.insert(syringes, syringe)
        end

        if Astro.Collectible.MORPHINE then
            table.insert(syringes, Astro.Collectible.MORPHINE)
        end

        local firstIndex = rng:RandomInt(#syringes) + 1
        SpawnManyuReward(player, syringes[firstIndex], left).OptionsPickupIndex = TrinketType.TRINKET_BROKEN_SYRINGE
        table.remove(syringes, firstIndex)

        local secondIndex = rng:RandomInt(#syringes) + 1
        SpawnManyuReward(player, syringes[secondIndex], right).OptionsPickupIndex = TrinketType.TRINKET_BROKEN_SYRINGE
        return true
    elseif base == TrinketType.TRINKET_LIBERTY_CAP then
        local rng = player:GetTrinketRNG(TrinketType.TRINKET_LIBERTY_CAP)
        local mushrooms = {
            CollectibleType.COLLECTIBLE_MAGIC_MUSHROOM,
            CollectibleType.COLLECTIBLE_MINI_MUSH,
        }

        Astro:SpawnCollectible(mushrooms[rng:RandomInt(#mushrooms) + 1], player.Position)
        return true
    end

    return false
end

---@param sprite Sprite
local function SetManyuGolden(sprite)
    local flags = sprite:GetRenderFlags()

    if flags & AnimRenderFlags.GOLDEN == 0 then
        sprite:SetRenderFlags(flags | AnimRenderFlags.GOLDEN | AnimRenderFlags.IGNORE_GAME_TIME)
    end
end

---@param player EntityPlayer
local function ApplyManyuGolden(player)
    if not REPENTOGON then
        return
    end

    SetManyuGolden(player:GetSprite())

    for _, desc in ipairs(player:GetCostumeSpriteDescs()) do
        SetManyuGolden(desc:GetSprite())
    end
end

Astro:AddCallback(
    ModCallbacks.MC_POST_GAME_STARTED,
    ---@param isContinued boolean
    function(_, isContinued)
        if not isContinued then
            Astro.Data.ManyuKarmaLuck = 0
            Astro.Data.ManyuBlackFeatherDamage = 0

            if HY_UTILS then
                for i = 1, game:GetNumPlayers() do
                    HY_UTILS.SetGolden(Isaac.GetPlayer(i - 1), false)
                end
            end
        else
            for i = 1, game:GetNumPlayers() do
                local player = Isaac.GetPlayer(i - 1)

                player:AddCacheFlags(CacheFlag.CACHE_ALL)
                player:EvaluateItems()
            end
        end
    end
)

Astro:AddCallback(
    ModCallbacks.MC_POST_PEFFECT_UPDATE,
    ---@param player EntityPlayer
    function(_, player)
        if HY_UTILS then
            HY_UTILS.SetGolden(player, IsManyuActive())
        end

        if not IsManyuActive() then
            return
        end

        ApplyManyuGolden(player)

        for i = 0, 1 do
            local trinket = player:GetTrinket(i)

            if trinket == 0 then
                break
            end

            if
                (player:HasCollectible(CollectibleType.COLLECTIBLE_MOMS_BOX) or Astro:IsGoldenTrinketType(trinket)) and
                RunManyuTrinketReward(player, trinket)
            then
                player:TryRemoveTrinket(trinket)
                break
            end
        end

        if player:GetTrinketMultiplier(TrinketType.TRINKET_TEMPORARY_TATTOO) > 1 then
            Astro:DisplayRoom(RoomType.ROOM_CHALLENGE)

            local currentRoom = game:GetLevel():GetCurrentRoom()

            for _, value in pairs(Astro:GetDoors()) do
                local door = value ---@type GridEntityDoor

                if currentRoom:IsClear() and door:IsOpen() == false and door.TargetRoomType == RoomType.ROOM_CHALLENGE then
                    door:TryUnlock(Isaac.GetPlayer(), true)
                end
            end
        elseif player:GetTrinketMultiplier(TrinketType.TRINKET_FRAGMENTED_CARD) > 1 then
            Astro:DisplayRoom(RoomType.ROOM_SECRET)
            Astro:DisplayRoom(RoomType.ROOM_SUPERSECRET)
        end
    end
)

Astro:AddCallback(
    ModCallbacks.MC_EVALUATE_CACHE,
    ---@param player EntityPlayer
    ---@param cacheFlag CacheFlag
    function(_, player, cacheFlag)
        if not IsManyuActive() then
            return
        end

        if cacheFlag == CacheFlag.CACHE_DAMAGE then
            if player:GetTrinketMultiplier(TrinketType.TRINKET_PURPLE_HEART) > 1 then
                player.Damage = player.Damage * 1.2
            end

            if player:GetTrinketMultiplier(TrinketType.TRINKET_BLACK_FEATHER) > 1 and Astro.Data.ManyuBlackFeatherDamage then
                player.Damage = player.Damage + Astro.Data.ManyuBlackFeatherDamage
            end
        elseif cacheFlag == CacheFlag.CACHE_LUCK then
            if player:GetTrinketMultiplier(TrinketType.TRINKET_KARMA) > 1 and Astro.Data.ManyuKarmaLuck then
                player.Luck = player.Luck + Astro.Data.ManyuKarmaLuck
            end
        elseif cacheFlag == CacheFlag.CACHE_FLYING then
            if player:GetTrinketMultiplier(TrinketType.TRINKET_BAT_WING) > 1 then
                player.CanFly = true
            end
        elseif cacheFlag == CacheFlag.CACHE_TEARFLAG then
            if player:GetTrinketMultiplier(TrinketType.TRINKET_PINKY_EYE) > 1 then
                player.TearFlags = player.TearFlags | TearFlags.TEAR_POISON
            end

            if player:GetTrinketMultiplier(TrinketType.TRINKET_PUSH_PIN) > 1 then
                player.TearFlags = player.TearFlags | TearFlags.TEAR_SPECTRAL | TearFlags.TEAR_PIERCING
            end
        end
    end
)

Astro:AddCallback(
    ModCallbacks.MC_POST_FIRE_TEAR,
    ---@param tear EntityTear
    function(_, tear)
        if not IsManyuActive() then
            return
        end

        local player = Astro:GetPlayerFromEntity(tear)

        if player == nil then
            return
        end

        if player:GetTrinketMultiplier(TrinketType.TRINKET_PINKY_EYE) > 1 then
            tear.Color = Color(0.4, 0.97, 0.5, 1, 0, 0, 0)
        end

        if player:GetTrinketMultiplier(TrinketType.TRINKET_PUSH_PIN) > 1 then
            if tear.Variant == TearVariant.BLUE then
                tear:ChangeVariant(TearVariant.CUPID_BLUE)
            elseif tear.Variant == TearVariant.BLOOD then
                tear:ChangeVariant(TearVariant.CUPID_BLOOD)
            end

            tear.Color = Color(1.5, 2, 2, 0.5, 0, 0, 0)
        end

        if player:GetTrinketMultiplier(TrinketType.TRINKET_SUPER_BALL) > 1 then
            local rng = player:GetTrinketRNG(TrinketType.TRINKET_SUPER_BALL)

            if rng:RandomFloat() < 0.25 + player.Luck / 100 then
                tear.TearFlags = tear.TearFlags | TearFlags.TEAR_BOUNCE
                tear.Color = Color(1, 1, 0.8, 1, 0.1, 0.1, 0.1)
            end
        end

        if player:GetTrinketMultiplier(TrinketType.TRINKET_BRAIN_WORM) > 1 then
            local rng = player:GetTrinketRNG(TrinketType.TRINKET_BRAIN_WORM)

            if rng:RandomFloat() < 0.5 + player.Luck / 100 then
                tear.TearFlags = tear.TearFlags | TearFlags.TEAR_HOMING
            end
        end
    end
)

---@param position Vector
---@param variant PickupVariant
---@param subType integer
local function SpawnManyuPickup(position, variant, subType)
    local currentRoom = game:GetLevel():GetCurrentRoom()

    Isaac.Spawn(
        EntityType.ENTITY_PICKUP,
        variant,
        subType,
        currentRoom:FindFreePickupSpawnPosition(position, Astro.GRID_SIZE, true),
        Vector.Zero,
        nil
    )
end

Astro:AddCallback(
    ModCallbacks.MC_POST_NEW_LEVEL,
    function()
        if not IsManyuActive() then
            return
        end

        for i = 1, game:GetNumPlayers() do
            local player = Isaac.GetPlayer(i - 1)

            if player:GetTrinketMultiplier(TrinketType.TRINKET_BLACK_LIPSTICK) > 1 then
                SpawnManyuPickup(player.Position, PickupVariant.PICKUP_HEART, HeartSubType.HEART_BLACK)
            end

            if player:GetTrinketMultiplier(TrinketType.TRINKET_RUSTED_KEY) > 1 then
                SpawnManyuPickup(player.Position, PickupVariant.PICKUP_KEY, KeySubType.KEY_GOLDEN)
            end

            if player:GetTrinketMultiplier(TrinketType.TRINKET_SAFETY_CAP) > 1 then
                local pillColor = game:GetItemPool():ForceAddPillEffect(PillEffect.PILLEFFECT_GULP)

                SpawnManyuPickup(player.Position, PickupVariant.PICKUP_PILL, pillColor)
            end

            if player:GetTrinketMultiplier(TrinketType.TRINKET_ACE_SPADES) > 1 then
                SpawnManyuPickup(player.Position, PickupVariant.PICKUP_TAROTCARD, 0)
            end

            if player:GetTrinketMultiplier(TrinketType.TRINKET_MATCH_STICK) > 1 then
                SpawnManyuPickup(player.Position, PickupVariant.PICKUP_BOMB, BombSubType.BOMB_GIGA)
            end

            if player:GetTrinketMultiplier(TrinketType.TRINKET_THE_TWINS) > 1 then
                Astro:SpawnCard(Card.CARD_SOUL_LILITH, player.Position)
            end

            if player:GetTrinketMultiplier(TrinketType.TRINKET_STUD_FINDER) > 1 then
                Isaac.GridSpawn(GridEntityType.GRID_STAIRS, 0, Vector(560, 400), true)
            end

            if player:GetTrinketMultiplier(TrinketType.TRINKET_KARMA) > 1 then
                Astro.Data.ManyuKarmaLuck = (Astro.Data.ManyuKarmaLuck or 0) + 1

                player:AddCacheFlags(CacheFlag.CACHE_LUCK)
                player:EvaluateItems()
            end

            if player:GetTrinketMultiplier(TrinketType.TRINKET_MONKEY_PAW) > 1 then
                for _ = 1, 3 do
                    SpawnManyuPickup(player.Position, PickupVariant.PICKUP_HEART, HeartSubType.HEART_BLACK)
                end
            end
        end
    end
)

local MANYU_PENNY_REWARDS = {
    { Trinket = TrinketType.TRINKET_BLOODY_PENNY, Chance = 0.25, Variant = PickupVariant.PICKUP_HEART, SubType = HeartSubType.HEART_HALF },
    { Trinket = TrinketType.TRINKET_BURNT_PENNY, Chance = 0.25, Variant = PickupVariant.PICKUP_BOMB, SubType = 0 },
    { Trinket = TrinketType.TRINKET_FLAT_PENNY, Chance = 0.25, Variant = PickupVariant.PICKUP_KEY, SubType = 0 },
    { Trinket = TrinketType.TRINKET_COUNTERFEIT_PENNY, Chance = 0.25, Variant = PickupVariant.PICKUP_COIN, SubType = 0 },
    { Trinket = TrinketType.TRINKET_BLESSED_PENNY, Chance = 0.125, Variant = PickupVariant.PICKUP_HEART, SubType = HeartSubType.HEART_HALF_SOUL },
}

Astro:AddCallbackCustom(
    isc.ModCallbackCustom.POST_PICKUP_COLLECT,
    ---@param pickup EntityPickup
    ---@param player EntityPlayer
    function(_, pickup, player)
        if pickup.Variant ~= PickupVariant.PICKUP_COIN or not IsManyuActive() then
            return
        end

        for _, reward in ipairs(MANYU_PENNY_REWARDS) do
            if player:GetTrinketMultiplier(reward.Trinket) > 1 then
                local rng = player:GetTrinketRNG(reward.Trinket)

                if rng:RandomFloat() < reward.Chance + player.Luck / 100 then
                    SpawnManyuPickup(player.Position, reward.Variant, reward.SubType)
                end
            end
        end

        if player:GetTrinketMultiplier(TrinketType.TRINKET_ROTTEN_PENNY) > 1 then
            Isaac.Spawn(EntityType.ENTITY_FAMILIAR, FamiliarVariant.BLUE_FLY, 0, player.Position, Vector.Zero, player)
        end
    end
)

Astro:AddCallback(
    ModCallbacks.MC_PRE_SPAWN_CLEAN_AWARD,
    function()
        if not IsManyuActive() then
            return
        end

        for i = 1, game:GetNumPlayers() do
            local player = Isaac.GetPlayer(i - 1)

            if player:GetTrinketMultiplier(TrinketType.TRINKET_BROKEN_PADLOCK) > 1 then
                player:UseActiveItem(CollectibleType.COLLECTIBLE_DADS_KEY, false, true, false, false)
            end
        end
    end
)

Astro:AddCallback(
    ModCallbacks.MC_POST_NEW_ROOM,
    function()
        if not IsManyuActive() then
            return
        end

        local currentRoom = game:GetLevel():GetCurrentRoom()
        local roomType = currentRoom:GetType()
        local isFirstEnter = currentRoom:GetFrameCount() <= 0 and currentRoom:IsFirstVisit()

        for i = 1, game:GetNumPlayers() do
            local player = Isaac.GetPlayer(i - 1)

            if isFirstEnter then
                if player:GetTrinketMultiplier(TrinketType.TRINKET_ADOPTION_PAPERS) > 1 and roomType == RoomType.ROOM_SHOP then
                    Astro:SpawnCard(Card.CARD_SOUL_LILITH, currentRoom:GetCenterPos())
                elseif player:GetTrinketMultiplier(TrinketType.TRINKET_GOLDEN_HORSE_SHOE) > 1 and roomType == RoomType.ROOM_TREASURE then
                    Astro:SpawnCollectible(CollectibleType.COLLECTIBLE_NULL, currentRoom:GetCenterPos())
                elseif player:GetTrinketMultiplier(TrinketType.TRINKET_BLACK_FEATHER) > 1 and roomType == RoomType.ROOM_DEVIL then
                    Astro.Data.ManyuBlackFeatherDamage = (Astro.Data.ManyuBlackFeatherDamage or 0) + 2

                    player:AddCacheFlags(CacheFlag.CACHE_DAMAGE)
                    player:EvaluateItems()
                end
            end

            if player:GetTrinketMultiplier(TrinketType.TRINKET_SIGIL_OF_BAPHOMET) > 1 and not currentRoom:IsClear() then
                local rng = player:GetTrinketRNG(TrinketType.TRINKET_SIGIL_OF_BAPHOMET)

                if rng:RandomFloat() < 0.1 + player.Luck / 100 then
                    player:UseActiveItem(CollectibleType.COLLECTIBLE_BOOK_OF_SHADOWS, false)
                end
            end
        end
    end
)
