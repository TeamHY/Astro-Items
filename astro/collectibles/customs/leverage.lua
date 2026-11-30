---

local SUCCESS_CHANCE = 0.5

local VI_DURATION = 60 * 30 -- 성공 시 사용 금지 (프레임)

local SIDECAR_DURATION = 60 * 30 -- 누적 실패 시 사용 금지 (프레임)

local SIDECAR_FAIL_COUNT = 3

local LOSS_MIN = 10 -- 실패 시 공격력 배율 감소 (%)

local LOSS_MAX = 50

local LIQUIDATION_LOSS = 50 -- 누적 하락률이 이 값을 넘으면 아이템 제거

local LIQUIDATION_LUCK = -10

local CIRCUIT_BREAKER_LOSS = 40 -- 한 번에 이 값 이상 떨어지면 이번 스테이지 사용 중지

local SUCCESS_SOUND = SoundEffect.SOUND_THUMBSUP

local FAIL_SOUND = SoundEffect.SOUND_BOSS2INTRO_ERRORBUZZ

local LIQUIDATION_SOUND = SoundEffect.SOUND_THUMBS_DOWN

local translationTable = {
    ["CIRCUIT_BREAKER_TRIGGER"] = {
        ["ko_kr"] = "손실률이 너무 큽니다! 서킷브레이커를 발동합니다",
        ["en_us"] = "The loss rate is too high! The circuit breaker is being triggered"
    },
    ["CIRCUIT_BREAKER_RELEASED"] = {
        ["ko_kr"] = "서킷브레이커가 해제되었습니다",
        ["en_us"] = "The circuit breaker has been released"
    },
    ["LOCKED"] = {
        ["ko_kr"] = "매매가 중지된 상태입니다 (%s초 남음)",
        ["en_us"] = "Trading has been suspended (%s seconds remaining)"
    },
    ["UNLOCKED"] = {
        ["ko_kr"] = "VI/사이드카가 해제되었습니다",
        ["en_us"] = "VI/The sidecar has been released"
    },
    ["SUCCESS"] = {
        ["ko_kr"] = "투자 성공! 변동성이 커 VI를 발동합니다 (%s초 동안 사용불능)",
        ["en_us"] = "Success! Trading paused for %s sec due to high volatility"
    },
    ["FAILURE"] = {
        ["ko_kr"] = "투자 실패... (-%s％, 누적 %s％)",
        ["en_us"] = "Failed... (-%s％, total: %s％)"
    },
    ["LIQUIDATION"] = {
        ["ko_kr"] = "손실률이 %s％를 넘었습니다. 아이템을 강제 청산합니다",
        ["en_us"] = "Loss exceeded %s％. Item forcibly liquidated"
    },
    ["SIDECAR"] = {
        ["ko_kr"] = "%s회 실패. 사이드카를 발동합니다 (%s초 동안 사용불능)",
        ["en_us"] = "Sidecar triggered after %s failures (Unavailable for %s sec)"
    },
}

---

Astro.Collectible.LEVERAGE = Isaac.GetItemIdByName("Leverage")
local ITEM_ID = Astro.Collectible.LEVERAGE

local SUCCESS_COLOR = { 1, 0.3, 0.3 }
local FAIL_COLOR = { 0.4, 0.6, 1 }

Astro:AddCallback(
    Astro.Callbacks.MOD_INIT,
    function()
        if EID then
            Astro.EID:AddCollectible(
                ITEM_ID,
                "레버리지",
                "고위험 고수익",
                "!!! 사용 시 50% 확률로:" ..
                "#{{ArrowGrayRight}} 그 방의 아이템, 픽업을 4배로 복사하거나;" ..
                "#{{ArrowGrayRight}} 그 스테이지에서 {{DamageSmall}}공격력 배율이 " .. LOSS_MIN .. "% ~ " .. LOSS_MAX .. "% 감소합니다. (합연산 누적)#" ..
                SIDECAR_FAIL_COUNT .. "회 실패 시 잠시동안 사용할 수 없으며, 한 번에 " .. CIRCUIT_BREAKER_LOSS .. "% 이상 감소하면 그 스테이지에서 사용할 수 없습니다." ..
                "#!!! 공격력 감소율이 " .. LIQUIDATION_LOSS .. "%를 넘으면 아이템이 제거되며, 영구적으로 {{LuckSmall}}행운이 " .. -LIQUIDATION_LUCK .. " 감소합니다."
            )

            Astro.EID:AddCollectible(
                ITEM_ID,
                "Leverage", "",
                math.floor(SUCCESS_CHANCE * 100) .. "% chance to quadruple all items, pickups and chests in room#" ..
                math.floor(SUCCESS_CHANCE * 100) .. "% chance to {{Damage}} Damage multiplier -" .. LOSS_MIN .. "~" .. LOSS_MAX .. "% for the floor (stacks additively)" ..
                "#" .. SIDECAR_FAIL_COUNT .. " failures on a floor lock the item for a while" ..
                "#Losing " .. CIRCUIT_BREAKER_LOSS .. "% or more at once locks the item for the floor" ..
                "#!!! Over " .. LIQUIDATION_LOSS .. "% total loss removes the item and permanently gives {{Luck}} " .. -LIQUIDATION_LUCK .. " Luck",
                nil, "en_us"
            )
        end
    end
)

---@param player EntityPlayer
local function GetData(player)
    local data = Astro.SaveManager.GetRunSave(player)

    data.Leverage = data.Leverage or {
        Loss = 0,
        Fails = 0,
        LockUntil = 0,
        LockNotified = true,
        CircuitBreaker = false,
        Liquidations = 0,
    }

    return data.Leverage
end

---@param player EntityPlayer
local function UpdateCache(player)
    player:AddCacheFlags(CacheFlag.CACHE_DAMAGE | CacheFlag.CACHE_LUCK)
    player:EvaluateItems()
end

---@param data table
---@param frames integer
local function Lock(data, frames)
    data.LockUntil = math.max(data.LockUntil, Game():GetFrameCount() + frames)
    data.LockNotified = false
end

---@param frames integer
local function ToSeconds(frames)
    return math.ceil(frames / 30)
end

---@param key string
---@return string
local function GetString(key)
    local lang = "en_us"

    if EID and EID:getLanguage() == "ko_kr" then
        lang = "ko_kr"
    end
    
    return translationTable[key][lang]
end

Astro:AddCallback(
    ModCallbacks.MC_USE_ITEM,
    ---@param collectibleID CollectibleType
    ---@param rngObj RNG
    ---@param playerWhoUsedItem EntityPlayer
    function(_, collectibleID, rngObj, playerWhoUsedItem)
        local data = GetData(playerWhoUsedItem)
        local remaining = data.LockUntil - Game():GetFrameCount()

        if data.CircuitBreaker or remaining > 0 then
            if data.CircuitBreaker then
                Astro:ShowNotification(GetString("CIRCUIT_BREAKER_TRIGGER"), FAIL_COLOR)
            else
                Astro:ShowNotification(string.format(GetString("LOCKED"), ToSeconds(remaining)), FAIL_COLOR)
            end

            return {
                Discharge = false,
                Remove = false,
                ShowAnim = false,
            }
        end

        if rngObj:RandomFloat() < SUCCESS_CHANCE then
            local flags = UseFlag.USE_NOANIM | UseFlag.USE_NOCOSTUME | UseFlag.USE_NOANNOUNCER

            playerWhoUsedItem:UseActiveItem(CollectibleType.COLLECTIBLE_DIPLOPIA, flags)
            playerWhoUsedItem:UseActiveItem(CollectibleType.COLLECTIBLE_DIPLOPIA, flags)

            Lock(data, VI_DURATION)

            SFXManager():Play(SUCCESS_SOUND)
            Astro:ShowNotification(string.format(GetString("SUCCESS"), ToSeconds(VI_DURATION)), SUCCESS_COLOR)

            return true
        end

        local loss = LOSS_MIN + rngObj:RandomInt(LOSS_MAX - LOSS_MIN + 1)

        data.Loss = data.Loss + loss
        data.Fails = data.Fails + 1

        Astro:ShowNotification(string.format(GetString("FAILURE"), loss, data.Loss), FAIL_COLOR)

        if data.Loss > LIQUIDATION_LOSS then
            data.Liquidations = data.Liquidations + 1
            playerWhoUsedItem:RemoveCollectible(ITEM_ID)

            SFXManager():Play(LIQUIDATION_SOUND)
            Astro:ShowNotification(string.format(GetString("LIQUIDATION"), LIQUIDATION_LOSS), FAIL_COLOR)
        else
            SFXManager():Play(FAIL_SOUND)

            if loss >= CIRCUIT_BREAKER_LOSS then
                data.CircuitBreaker = true
                Astro:ShowNotification(GetString("CIRCUIT_BREAKER_TRIGGER"), FAIL_COLOR)
            end

            if data.Fails >= SIDECAR_FAIL_COUNT then
                Lock(data, SIDECAR_DURATION)
                Astro:ShowNotification(string.format(GetString("SIDECAR"), data.Fails, ToSeconds(SIDECAR_DURATION)), FAIL_COLOR)
            end
        end

        UpdateCache(playerWhoUsedItem)

        return true
    end,
    ITEM_ID
)

Astro:AddCallback(
    ModCallbacks.MC_POST_NEW_LEVEL,
    function(_)
        for i = 1, Game():GetNumPlayers() do
            local player = Isaac.GetPlayer(i - 1)
            local data = GetData(player)

            if data.Loss > 0 or data.Fails > 0 or data.CircuitBreaker then
                if data.CircuitBreaker then
                    Astro:ShowNotification(GetString("CIRCUIT_BREAKER_RELEASED"), SUCCESS_COLOR)
                end

                data.Loss = 0
                data.Fails = 0
                data.CircuitBreaker = false

                UpdateCache(player)
            end
        end
    end
)

Astro:AddCallback(
    ModCallbacks.MC_POST_PEFFECT_UPDATE,
    ---@param player EntityPlayer
    function(_, player)
        local data = GetData(player)

        if not data.LockNotified and Game():GetFrameCount() >= data.LockUntil then
            data.LockNotified = true

            if player:HasCollectible(ITEM_ID) then
                Astro:ShowNotification(GetString("UNLOCKED"), SUCCESS_COLOR)
            end
        end
    end
)

Astro:AddPriorityCallback(
    ModCallbacks.MC_EVALUATE_CACHE,
    ---@diagnostic disable-next-line: param-type-mismatch
    Astro.CallbackPriority.MULTIPLY,
    ---@param player EntityPlayer
    ---@param cacheFlag CacheFlag
    function(_, player, cacheFlag)
        local data = GetData(player)

        if cacheFlag == CacheFlag.CACHE_DAMAGE and data.Loss > 0 then
            player.Damage = player.Damage * math.max(1 - data.Loss / 100, 0)
        elseif cacheFlag == CacheFlag.CACHE_LUCK and data.Liquidations > 0 then
            player.Luck = player.Luck + LIQUIDATION_LUCK * data.Liquidations
        end
    end
)
