Astro.Collectible.VIRGO_EX = Isaac.GetItemIdByName("Virgo EX")

---

local INVINCIBLE_COOLDOWN = 120 * 30

local DAMAGE_UP_INCREMENT = 0.6

local NOTICE_FRAMES = 3 * 30

local COUNTDOWN_FRAMES = 5 * 30

local COUNTDOWN = { ko_kr = "초 처녀자리 활성화까지 ", en_us = "Virgo EX activation: " }

---

Astro:AddCallback(
    Astro.Callbacks.MOD_INIT,
    function(_)
        if EID then
            Astro.EID:AddCollectible(
                Astro.Collectible.VIRGO_EX,
                "초 처녀자리",
                "하늘을 우러러 한 점 부끄럼 없이",
                "{{Collectible654}} 능력치 감소 알약 사용 시 {{DamageSmall}}최종 공격력이 +" .. DAMAGE_UP_INCREMENT .. " 증가하며;" ..
                "#{{ArrowGrayRight}} 비 능력치 관련 부정 알약 사용 시 블랙하트를 1개 드랍합니다." ..
                "#패널티 피격 시 피해를 무시하고 10초 동안 무적이 됩니다." ..
                "#{{TimerSmall}} (쿨타임 " .. string.format("%.f", INVINCIBLE_COOLDOWN / 30) .. "초)",
                -- 중첩 시
                "중첩 시 공격력, 블랙하트 소환 개수, 무적 시간이 합연산으로 증가"
            )
            
            Astro.EID:AddCollectible(
                Astro.Collectible.VIRGO_EX,
                "Virgo EX",
                "",
                "↑ {{Damage}} Eating a stat down pill grants +" .. DAMAGE_UP_INCREMENT .. " damage" ..
                "#{{BlackHeart}} Eating other bad pills spawns a Black Heart" ..
                "#Ignores penalty damage and becomes invincible for 10 seconds" ..
                "#{{Timer}} " .. string.format("%.f", INVINCIBLE_COOLDOWN / 30) .. " seconds cooldown",
                nil, "en_us"
            )

            ----

            ---@param player EntityPlayer
            ---@param condition string
            ---@param horse number
            local function GetVirgoExText(player, condition, horse)
                local eidKor = EID:getLanguage() == "ko_kr"
                local virgoNum = player:GetCollectibleNum(Astro.Collectible.VIRGO_EX)

                local dmgIncrease = DAMAGE_UP_INCREMENT * horse * virgoNum
                if dmgIncrease == math.floor(dmgIncrease) then
                    dmgIncrease = string.format("%.f", dmgIncrease)
                end

                if condition == "Damage" then
                    return eidKor and ("{{DamageSmall}}공격력 +" .. dmgIncrease) or ("↑ {{Damage}} +" .. dmgIncrease .. " Damage")
                elseif condition == "BlackHeart" then
                    return eidKor and ("{{BlackHeart}}블랙하트 " .. virgoNum .. "개 드랍") or ("Spawns " .. virgoNum .. " {{BlackHeart}} Black heart(s)")
                end
            end

            local function VirgoExModifierCondition(descObj)
                if descObj.ObjType == 5 and descObj.ObjVariant == PickupVariant.PICKUP_PILL then
                    local numPlayers = Game():GetNumPlayers()
                    for i = 0, numPlayers - 1 do
                        local player = Isaac.GetPlayer(i)
                        if player:HasCollectible(Astro.Collectible.VIRGO_EX) or (EID.absorbedItems[tostring(i)] and EID.absorbedItems[tostring(i)][tostring(Astro.Collectible.VIRGO_EX)]) then
                            return true
                        end
                    end
                end
            end 

            local function VirgoExModifierCallback(descObj)
                local adjustedID = EID:getAdjustedSubtype(descObj.ObjType, descObj.ObjVariant, descObj.ObjSubType)
		        local horse = descObj.ObjSubType > 2048 and 2 or 1
                local data = EID.pillMetadata[adjustedID-1]

                if data ~= nil then
                    local damageUp = string.find(data.class,"3") and string.find(data.class,"-")

                    if adjustedID - 1 == PillEffect.PILLEFFECT_SHOT_SPEED_DOWN then
                        damageUp = true
                    end
                    local blackHeart = (string.find(data.class, "2") or string.find(data.class, "1")) and (string.find(data.class, "-") or adjustedID -1  == PillEffect.PILLEFFECT_IM_EXCITED)

                    local text = ""
                    local numPlayers = Game():GetNumPlayers()
                    for i = 0, numPlayers do
                        local player = Isaac.GetPlayer(i - 1)

                        if damageUp then
                            text = GetVirgoExText(player, "Damage", horse)
                        elseif blackHeart then
                            text = GetVirgoExText(player, "BlackHeart", horse)
                        end
                    end

                    if text ~= "" then
                        local iconStr = "#{{Collectible" .. Astro.Collectible.VIRGO_EX .. "}} "
                        EID:appendToDescription(descObj, iconStr..text)
                    end
                end

                return descObj
            end

            EID:addDescriptionModifier("Virgo EX Modifier", VirgoExModifierCondition, VirgoExModifierCallback)
        end
    end
)


local lastCooldownFrame = 0
local timerColor = KColor(1, 1, 1, 1)
local timerFont = Font()

local function getLanguage()
    if REPENTANCE_PLUS and Options.Language == "kr" then
        return "ko_kr"
    else
        return "en_us"
    end
end

if getLanguage() == "ko_kr" then
    timerFont:Load("font/teammeatex/teammeatexkr.fnt")
else
    timerFont:Load("font/teammeatex/teammeatex12.fnt")
end

------ 기존 초 양자리 ------
Astro:AddCallback(
    Astro.Callbacks.POST_PLAYER_TAKE_PENALTY,
    ---@param player EntityPlayer
    function(_, player)
        if player:HasCollectible(Astro.Collectible.VIRGO_EX) then
            local data = player:GetData()
            if data._ASTRO_VirgoEX == nil then
                data._ASTRO_VirgoEX = {
                    CooldownTime = 0
                }
            end

            local frameCount = Game():GetFrameCount()
            if data._ASTRO_VirgoEX.CooldownTime <= frameCount then
                local timer = data._ASTRO_VirgoEX
                timer.CooldownTime = frameCount + INVINCIBLE_COOLDOWN
                timer.LastBeep = nil
                lastCooldownFrame = timer.CooldownTime
                local hitTime = math.floor(Game().TimeCounter / 30)
                timer.Notice = string.format(getLanguage() == "ko_kr" and "%02d:%02d 활성화" or "%02d:%02d activated", math.floor(hitTime / 60), hitTime % 60)

                for _ = 1, player:GetCollectibleNum(Astro.Collectible.VIRGO_EX) do
                    player:UseActiveItem(CollectibleType.COLLECTIBLE_BOOK_OF_SHADOWS, false)
                end

                return false
            end
        end
    end
)


local function RenderVirgoTimer(player, frame)
    local timer = player:GetData()._ASTRO_VirgoEX
    if not timer then return end

    local remaining = timer.CooldownTime - frame
    if remaining <= 0 then return end

    local text, seconds
    if remaining > INVINCIBLE_COOLDOWN - NOTICE_FRAMES then
        text = timer.Notice
    elseif remaining <= COUNTDOWN_FRAMES then
        seconds = math.ceil(remaining / 30)
        text = COUNTDOWN[getLanguage()] .. tostring(seconds)
    end
    if not text or not player:HasCollectible(Astro.Collectible.VIRGO_EX) then return end

    if seconds and timer.LastBeep ~= seconds then
        timer.LastBeep = seconds
        SFXManager():Play(Astro.SoundEffect.VIRGO_EX_COUNTDOWN)
    end

    -- 머리 위 기본 안내와 큐브 옵션의 마지막 줄 위에 표시합니다.
    local rows = 1
    if Game():GetRoom():IsClear() then
        local data = Astro:GetPersistentPlayerData(player)
        if data and data.mapleCube then
            rows = math.max(rows, #data.mapleCube)
        end
    end

    local ptscale = Isaac.GetScreenPointScale()
    local fontScale = ptscale % 3 == 0 and 2/3 or 0.75

    local position = Astro:ToScreen(player.Position)
    timerFont:DrawStringScaledUTF8(text, position.X - 100, position.Y - 46 - rows * 10, fontScale, fontScale, timerColor, 200, true)
end

Astro:AddCallback(
    ModCallbacks.MC_POST_RENDER,
    function()
        if lastCooldownFrame == 0 then return end

        local game = Game()
        local frame = game:GetFrameCount()
        if frame >= lastCooldownFrame then
            lastCooldownFrame = 0
            return
        end

        for i = 0, game:GetNumPlayers() - 1 do
            RenderVirgoTimer(Isaac.GetPlayer(i), frame)
        end
    end
)

------ 위조 박사학위  ------
local damageUpPillEffects = {
    PillEffect.PILLEFFECT_HEALTH_DOWN,   -- 6
    PillEffect.PILLEFFECT_RANGE_DOWN,   -- 11
    PillEffect.PILLEFFECT_SPEED_DOWN,   -- 13
    PillEffect.PILLEFFECT_TEARS_DOWN,   -- 15
    PillEffect.PILLEFFECT_LUCK_DOWN,   -- 17
    PillEffect.PILLEFFECT_SHOT_SPEED_DOWN,   -- 47
    PillEffect.PILLEFFECT_EXPERIMENTAL,   -- 49
}

local blackHeartPillEffects = {
    PillEffect.PILLEFFECT_PARALYSIS,   -- 22
    PillEffect.PILLEFFECT_AMNESIA,   -- 25
    PillEffect.PILLEFFECT_WIZARD,   -- 27
    PillEffect.PILLEFFECT_ADDICTED,   -- 29
    PillEffect.PILLEFFECT_QUESTIONMARK,   -- 31
    PillEffect.PILLEFFECT_RETRO_VISION,   -- 37
    PillEffect.PILLEFFECT_IM_EXCITED,   -- 42
}

Astro:AddCallback(
    ModCallbacks.MC_POST_GAME_STARTED,
    ---@param isContinued boolean
    function(_, isContinued)
        lastCooldownFrame = 0
        if not isContinued then
            Astro.Data.VirgoEXFalsePHD = {
                Damage = 0,
            }
        else
            for i = 1, Game():GetNumPlayers() do
                local player = Isaac.GetPlayer(i - 1)
    
                if player:HasCollectible(Astro.Collectible.VIRGO_EX) then
                    player:AddCacheFlags(CacheFlag.CACHE_DAMAGE)
                    player:EvaluateItems()
                end
            end
        end
    end
)
Astro:AddCallback(
    ModCallbacks.MC_POST_PEFFECT_UPDATE,
    ---@param player EntityPlayer
    function(_, player)
        local data = player:GetData()
        data._ASTRO_lastHeldPillColor = player:GetPill(0) or data._ASTRO_lastHeldPillColor or 0
    end
)

Astro:AddCallback(
    ModCallbacks.MC_USE_PILL,
    ---@param pillEffect PillEffect
    ---@param player EntityPlayer
    ---@param flag UseFlags
    function(_, pillEffect, player, flag)
        if player:HasCollectible(Astro.Collectible.VIRGO_EX) then
            for i = 1, player:GetCollectibleNum(Astro.Collectible.VIRGO_EX) do
                local horsePillRepeat = 1
                local data = player:GetData()
                local storedColor = data._ASTRO_lastHeldPillColor or 0
                if (storedColor & PillColor.PILL_GIANT_FLAG) ~= 0 and not (flag & UseFlag.USE_NOHUD) ~= 0 then
                    horsePillRepeat = 2
                end

                for j = 1, horsePillRepeat do
                    for k, damageUpPillEffect in ipairs(damageUpPillEffects) do
                        if pillEffect == damageUpPillEffect then
                            Astro.Data.VirgoEXFalsePHD.Damage = Astro.Data.VirgoEXFalsePHD.Damage + DAMAGE_UP_INCREMENT
                            player:AddCacheFlags(CacheFlag.CACHE_DAMAGE)
                            player:EvaluateItems()
                        end
                    end

                    for l, blackHeartPillEffect in ipairs(blackHeartPillEffects) do
                        if pillEffect == blackHeartPillEffect then
                            Astro:Spawn(5, 10, 6, player.Position)
                        end
                    end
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
        if player:HasCollectible(Astro.Collectible.VIRGO_EX) and Astro.Data.VirgoEXFalsePHD ~= nil then
            if cacheFlag == CacheFlag.CACHE_DAMAGE then
                player.Damage = player.Damage + Astro.Data.VirgoEXFalsePHD.Damage
            end
        end
    end
)
