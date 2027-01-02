---

local MAX_ROW_NUM = 3

local ANIMATION_REPEAT_COUNT = 3

---



---@alias RerollConditionResult { reroll: boolean, newItem: CollectibleType, modifierName: string, isUpgrade?: boolean }

---@type (fun(selectedCollectible: CollectibleType, itemPoolType: ItemPoolType, decrease: boolean, seed: integer): boolean | RerollConditionResult[])[]
Astro.RerollConditions = {}

local rerollTable = {}
local upgradeLimits = require("astro.collectibles.upgrade-limits")

---@param condition fun(selectedCollectible: CollectibleType, itemPoolType: ItemPoolType, decrease: boolean, seed: integer): boolean | RerollConditionResult
function Astro:AddRerollCondition(condition)
    table.insert(Astro.RerollConditions, condition)
end

---@param selectedCollectible CollectibleType
---@param itemPoolType ItemPoolType
---@param decrease boolean
---@param seed integer
---@return RerollConditionResult
local function CheckReroll(selectedCollectible, itemPoolType, decrease, seed)
    local result = {
        newItem = nil,
        reroll = false,
        modifierName = nil
    }

    for _, condition in ipairs(Astro.RerollConditions) do
        local conditionResult = condition(selectedCollectible, itemPoolType, decrease, seed)

        if type(conditionResult) == 'boolean' then
            result.reroll = conditionResult or result.reroll
        elseif type(conditionResult) == 'table' then
            local conditionResult = conditionResult --[[@as RerollConditionResult]]
            local ticket
            if conditionResult.isUpgrade and decrease then
                ticket = upgradeLimits.Prepare(selectedCollectible, conditionResult.newItem, itemPoolType, seed)
            end
            if not conditionResult.isUpgrade or ticket then
                if conditionResult.newItem then
                    result.newItem = conditionResult.newItem
                    result.upgradeTicket = ticket
                end
                result.reroll = conditionResult.reroll or result.reroll
                result.modifierName = conditionResult.modifierName or result.modifierName
            end
        end
    end

    return result
end

Astro:AddCallback(
    ModCallbacks.MC_POST_GET_COLLECTIBLE,
    ---@param selectedCollectible CollectibleType
    ---@param itemPoolType ItemPoolType
    ---@param decrease boolean
    ---@param seed integer
    function(_, selectedCollectible, itemPoolType, decrease, seed)
        local rerollConditionResult = CheckReroll(selectedCollectible, itemPoolType, decrease, seed)

        if not rerollConditionResult.reroll then return end
        local item = Isaac.GetItemConfig():GetCollectible(selectedCollectible)
        if item:HasTags(ItemConfig.TAG_QUEST) == false and selectedCollectible ~= CollectibleType.COLLECTIBLE_BREAKFAST then
            local newCollectable = rerollConditionResult.newItem
            if not newCollectable then
                local rng = RNG()
                rng:SetSeed(seed, 35)
                newCollectable = Game():GetItemPool():GetCollectible(itemPoolType, decrease, rng:Next())
            end

            if rerollConditionResult.upgradeTicket then
                upgradeLimits.Reserve(rerollConditionResult.upgradeTicket)
            end

            if rerollTable[newCollectable] then
                rerollTable[newCollectable].checked = nil
                table.insert(rerollTable[newCollectable], selectedCollectible)
            else
                rerollTable[newCollectable] = { selectedCollectible }
            end

            print((rerollConditionResult.modifierName or '???') .. ": " .. selectedCollectible .. " -> " .. newCollectable)

            return newCollectable
        end
    end
)

--#region Render

---@type {target: EntityPickup, sprite: Sprite, loops: number}[]
local rerollAnimationList = {}

local function ClearAnimations()
    rerollTable = {}
    rerollAnimationList = {}
end

Astro:AddCallback(ModCallbacks.MC_PRE_GAME_EXIT, ClearAnimations)
Astro:AddCallback(Astro.SaveManager.SaveCallbacks.PRE_GLOWING_HOURGLASS_RESET, ClearAnimations)
Astro:AddCallback(ModCallbacks.MC_POST_NEW_ROOM, function()
    -- Rolls for the incoming room may precede this callback.
    for id, queue in pairs(rerollTable) do
        if queue.checked then rerollTable[id] = nil end
    end
end)


---@param collectible CollectibleType
---@return Sprite
local function CreateRerollAnimationSprite(collectible)
    local itemConfig = Isaac.GetItemConfig()
    local itemConfigitem = itemConfig:GetCollectible(collectible)

    local sprite = Sprite()
    sprite:Load("gfx/reroll_collectible.anm2", false)
    sprite:ReplaceSpritesheet(0, itemConfigitem.GfxFileName)
    sprite:LoadGraphics()
    sprite:Play("Idle", true)

    return sprite
end

Astro:AddCallback(
    ModCallbacks.MC_POST_UPDATE,
    function(_)
        for i, value in ipairs(rerollAnimationList) do
            local sprite = value.sprite

            if not sprite:IsFinished("Idle") then
                sprite:Update()
            end
        end

        local pending = upgradeLimits.HasPending()
        if not next(rerollTable) and not pending then return end
        local entities
        if pending then
            -- Keep the original entity order for competing upgrade reservations.
            entities = Isaac.GetRoomEntities()
            upgradeLimits.FinishUpdate(entities)
            if not next(rerollTable) then return end
        else
            entities = Isaac.FindByType(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COLLECTIBLE)
        end
        for _, queue in pairs(rerollTable) do queue.checked = true end

        for _, entity in ipairs(entities) do
            local pickup = entity:ToPickup()

            if pickup and pickup.Variant == PickupVariant.PICKUP_COLLECTIBLE then
                local collectible = pickup.SubType

                if rerollTable[collectible] then
                    for _, c in ipairs(rerollTable[collectible]) do
                        table.insert(rerollAnimationList, { target = pickup, sprite = CreateRerollAnimationSprite(c), loops = ANIMATION_REPEAT_COUNT })
                    end

                    rerollTable[collectible] = nil
                end
            end
        end
    end
)

Astro:AddCallback(
    ModCallbacks.MC_POST_RENDER,
    function(_)
        if #rerollAnimationList == 0 then return end
        local updatedAnimationList = {}

        ---@type { [integer]: {target: EntityPickup, sprite: Sprite, loops: number}[] }
        local groupedAnimations = {}

        for _, value in ipairs(rerollAnimationList) do
            local target = value.target

            if not target:Exists() then
                goto continue
            end

            if not groupedAnimations[target.InitSeed] then
                groupedAnimations[target.InitSeed] = {}
            end

            table.insert(groupedAnimations[target.InitSeed], value)

            ::continue::
        end

        for _, list in pairs(groupedAnimations) do
            for i, value in ipairs(list) do
                local target = value.target
                local sprite = value.sprite

                if target:Exists() then
                    if not sprite:IsFinished("Idle") then
                        local rowNum = math.floor((i - 1) / MAX_ROW_NUM) == math.floor(#list / MAX_ROW_NUM) and #list % MAX_ROW_NUM or MAX_ROW_NUM
                        local xOffset = (((i - 1) % MAX_ROW_NUM) + 0.5 - rowNum / 2) * 50
                        local yOffset = -((math.floor((i - 1) / MAX_ROW_NUM) * 50) + 80)
                        local position = Astro:ToScreen(target.Position + Vector(xOffset, yOffset))

                    sprite:Render(position, Vector.Zero, Vector.Zero)
                        table.insert(updatedAnimationList, value)
                    else
                        value.loops = value.loops - 1

                        if value.loops > 0 then
                            table.insert(updatedAnimationList, value)
                            sprite:Play("Idle", true)
                        end
                    end
                end
            end
        end

        rerollAnimationList = updatedAnimationList
    end
)

--#endregion
