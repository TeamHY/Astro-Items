---

local REQUIRED_COUNT = 3

local DAMAGE_INCREMENT = 7

local TEARS_INCREMENT = 0.7

local LUCK_INCREMENT = 7

local RANGE_INCREMENT = 7

local SPEED_INCREMENT = 0.7

local FIRST_HIT_DAMAGE = 7 -- 몬스터당 1회

local CRIT_CHANCE = 0.07

local CRIT_MULTIPLIER = 0.5 -- 0.5 = x1.5

---

local ONION_SET_LIST = {
    CollectibleType.COLLECTIBLE_SAD_ONION,
    CollectibleType.COLLECTIBLE_DEAD_ONION,
    Astro.Collectible.ANGRY_ONION,
    Astro.Collectible.HAPPY_ONION,
    -- Astro.Collectible.LIBRA_EX, -- 순서 문제로 별도 처리
}

local CRIT_SOUND = Isaac.GetSoundIdByName("OnionCrit")
local CRIT_EFFECT_VARIANT = Isaac.GetEntityVariantByName("Onion Crit")

local function IsActive()
    return (Astro.Data.OnionSet or 0) >= REQUIRED_COUNT
end

Astro:AddCallback(
    Astro.Callbacks.MOD_INIT,
    function()
        if EID then
            local onionIcon = Sprite()
            onionIcon:Load("gfx/ui/eid/astro_transform.anm2", true)
            EID:addIcon("TransformOnion", "Transformation1", 0, 16, 16, 0, -1, onionIcon)
            EID:createTransformation("TransformOnion", "Onion")

            for _, collectibleType in ipairs(ONION_SET_LIST) do
                EID:assignTransformation("collectible", collectibleType, "TransformOnion")
            end

            EID:assignTransformation("collectible", Astro.Collectible.LIBRA_EX, "TransformOnion")
        end
    end
)

Astro:AddCallback(
    ModCallbacks.MC_POST_GAME_STARTED,
    ---@param isContinued boolean
    function(_, isContinued)
        if not isContinued then
            Astro.Data.OnionSet = 0
        end
    end
)

Astro.TransformationOnion = {}

function Astro.TransformationOnion:AddCount()
    Astro.Data.OnionSet = (Astro.Data.OnionSet or 0) + 1

    if Astro.Data.OnionSet == REQUIRED_COUNT then
        local flavor
        if Options.Language == "kr" or REPKOR then
            flavor = "양파!!!"
        else
            flavor = "Onion!!!"
        end

        SFXManager():Play(SoundEffect.SOUND_POWERUP_SPEWER)
        Game():GetHUD():ShowItemText(flavor)

        for i = 1, Game():GetNumPlayers() do
            local player = Isaac.GetPlayer(i - 1)

            player:AddCacheFlags(CacheFlag.CACHE_DAMAGE | CacheFlag.CACHE_FIREDELAY | CacheFlag.CACHE_LUCK | CacheFlag.CACHE_RANGE | CacheFlag.CACHE_SPEED)
            player:EvaluateItems()
        end
    end
end

Astro:AddCallback(
    Astro.Callbacks.POST_PLAYER_COLLECTIBLE_ADDED,
    ---@param player EntityPlayer
    ---@param collectibleType CollectibleType
    function(_, player, collectibleType)
        if Astro:Contain(ONION_SET_LIST, collectibleType) and Astro:IsFirstAdded(collectibleType) then
            Astro.TransformationOnion:AddCount()
        end
    end
)

Astro:AddCallback(
    ModCallbacks.MC_EVALUATE_CACHE,
    ---@param player EntityPlayer
    ---@param cacheFlag CacheFlag
    function(_, player, cacheFlag)
        if not IsActive() then
            return
        end

        if cacheFlag == CacheFlag.CACHE_DAMAGE then
            player.Damage = player.Damage + DAMAGE_INCREMENT
        elseif cacheFlag == CacheFlag.CACHE_FIREDELAY then
            player.MaxFireDelay = Astro:AddTears(player.MaxFireDelay, TEARS_INCREMENT)
        elseif cacheFlag == CacheFlag.CACHE_LUCK then
            player.Luck = player.Luck + LUCK_INCREMENT
        elseif cacheFlag == CacheFlag.CACHE_RANGE then
            player.TearRange = player.TearRange + RANGE_INCREMENT * 40
        elseif cacheFlag == CacheFlag.CACHE_SPEED then
            player.MoveSpeed = player.MoveSpeed + SPEED_INCREMENT
        end
    end
)

Astro:AddCallback(
    Astro.Callbacks.PLAYER_DEAL_DMG,
    ---@param entity Entity
    ---@param amount number
    ---@param damageFlags number
    ---@param player EntityPlayer
    ---@param countdownFrames number
    function(_, entity, amount, damageFlags, player, countdownFrames)
        if not IsActive() then
            return
        end

        local entityData = entity:GetData()

        if not entityData.OnionSetFirstHit then
            entityData.OnionSetFirstHit = true
            entity:TakeDamage(FIRST_HIT_DAMAGE, 0, EntityRef(player), 0)
        end

        local rng = player:GetCollectibleRNG(CollectibleType.COLLECTIBLE_SAD_ONION)

        if rng:RandomFloat() < CRIT_CHANCE then
            entity:TakeDamage(amount * CRIT_MULTIPLIER, 0, EntityRef(player), 0)
            SFXManager():Play(CRIT_SOUND)

            local crit = Isaac.Spawn(
                EntityType.ENTITY_EFFECT,
                CRIT_EFFECT_VARIANT,
                0,
                entity.Position - Vector(0, entity.SpriteScale.Y * 48 + 10),
                Vector.Zero,
                player
            )
            crit.SpriteScale = entity.SpriteScale
        end
    end
)

Astro:AddCallback(
    ModCallbacks.MC_POST_EFFECT_UPDATE,
    ---@param effect EntityEffect
    function(_, effect)
        if effect.FrameCount > 15 then
            effect:Remove()
        end
    end,
    CRIT_EFFECT_VARIANT
)
