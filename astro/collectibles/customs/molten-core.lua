Astro.Collectible.MOLTEN_CORE = Isaac.GetItemIdByName("Molten Core")

Astro:AddCallback(
    Astro.Callbacks.MOD_INIT,
    function()
        if EID then
            Astro.EID:AddCollectible(
                Astro.Collectible.MOLTEN_CORE,
                "초고열 용광로",
                "",
                "사용 시 소지중인 장신구를 흡수해 효과를 영구적으로 얻습니다." ..
                "#흡수된 장신구는 {{ColorGold}}황금{{CR}} 형태로 흡수됩니다."
            )

            Astro.EID:AddCollectible(
                Astro.Collectible.MOLTEN_CORE,
                "Molten Core", "",
                "{{Trinket}} Consumes Isaac's held trinkets and grants its {{ColorGold}}golden{{CR}} effects permanently",
                nil, "en_us"
            )
        end
    end
)
--[[
-- 지속 시간(초). 0으로 설정하면 해당 연출을 끕니다.
local LAVA_SECONDS = 5
local SOUND_SECONDS = 5
local SOUND_VOLUME = 1

local FLOW_RADIUS = 4 -- 사용 지점에서 퍼지는 최대 칸 수
local LAVA_VARIANT = Isaac.GetEntityVariantByName("Astro Molten Core Lava")
local LAVA_SOUND = Isaac.GetSoundIdByName("AstroMoltenCoreLava")
local lava = Sprite()
lava:Load("gfx/ui/molten-core-lava.anm2", true)
local effect

-- 사용 시 한 번만 이동 가능한 칸을 탐색합니다. 첫 칸은 실제 사용 위치에서 자랍니다.
local function BuildFlow(room, origin)
    local start = room:GetGridIndex(origin)
    local cells = { { pos = room:GetGridPosition(start), depth = 0, tile = 0, angle = 0 } }
    local visited = { [start] = true }
    local directions = { Vector(0, 40), Vector(-40, 0), Vector(0, -40), Vector(40, 0) }
    local head = 1
    while head <= #cells do
        local cell = cells[head]
        head = head + 1
        if cell.depth < FLOW_RADIUS then
            for side, delta in ipairs(directions) do
                local pos = cell.pos + delta
                if room:IsPositionInRoom(pos, 0) then
                    local index = room:GetGridIndex(pos)
                    if not visited[index] and room:GetGridCollisionAtPos(pos) == GridCollisionClass.COLLISION_NONE then
                        visited[index] = true
                        local depth = cell.depth + 1
                        cells[#cells + 1] = {
                            pos = pos, depth = depth, angle = (side - 1) * 90,
                            tile = 1 + (index + depth) % 3, offset = delta * -0.5
                        }
                    end
                end
            end
        end
    end
    cells[1].offset = origin - cells[1].pos
    return cells
end

local function RemoveFlow()
    if effect.anchor and effect.anchor:Exists() then effect.anchor:Remove() end
    effect.anchor = nil
end

local function StopLava()
    if not effect then return end
    if effect.playing then SFXManager():Stop(LAVA_SOUND) end
    RemoveFlow()
    effect = nil
end

local function StartLava(origin)

    local game = Game()
    local frame = game:GetFrameCount()
    if effect and effect.start == frame then return end
    StopLava()
    local visualFrames = math.max(0, math.floor(LAVA_SECONDS * 30 + 0.5))
    local soundFrames = math.max(0, math.floor(SOUND_SECONDS * 30 + 0.5))
    local playing = soundFrames > 0 and LAVA_SOUND > 0
    if visualFrames == 0 and not playing then return end
    effect = {
        start = frame, visualFrames = visualFrames, soundFrames = soundFrames,
        playing = playing
    }
    if visualFrames > 0 then
        effect.cells = BuildFlow(game:GetRoom(), origin)
        effect.anchor = Isaac.Spawn(EntityType.ENTITY_EFFECT, LAVA_VARIANT, 0, origin, Vector.Zero, nil)
        effect.anchor.DepthOffset = -9999
    end
    if playing then
        SFXManager():Play(LAVA_SOUND, SOUND_VOLUME, 0, true, 1)
    end
end

Astro:AddCallback(ModCallbacks.MC_POST_UPDATE, function()
    if not effect then return end
    local elapsed = Game():GetFrameCount() - effect.start
    if effect.playing then
        local remaining = effect.soundFrames - elapsed
        if remaining <= 0 then
            SFXManager():Stop(LAVA_SOUND)
            effect.playing = false
        elseif remaining < 12 then
            SFXManager():AdjustVolume(LAVA_SOUND, SOUND_VOLUME * remaining / 12)
        end
    end
    if elapsed >= effect.visualFrames then
        if effect.anchor then RemoveFlow() end
        if not effect.playing then effect = nil end
    end
end)

-- 바닥 가까이에 둔 투명 효과 하나로 전체 용암을 그립니다.
Astro:AddCallback(ModCallbacks.MC_POST_EFFECT_RENDER, function(_, anchor, offset)
    if not effect or not effect.anchor or effect.anchor.InitSeed ~= anchor.InitSeed then return end
    local elapsed = Game():GetFrameCount() - effect.start
    if elapsed < 0 or elapsed >= effect.visualFrames then return end

    local alpha = math.min(0.9, (elapsed + 1) / 6, (effect.visualFrames - elapsed) / 20)
    lava.Color = Color(1, 1, 1, alpha)
    local frame = math.floor(elapsed / 2)
    local progress = (elapsed + 1) * (FLOW_RADIUS + 1) / (effect.visualFrames * 0.8)
    for _, cell in ipairs(effect.cells) do
        if cell.depth >= progress then break end
        local fill = math.min(1, progress - cell.depth)
        local pos = cell.pos
        if fill < 1 then pos = pos + cell.offset * (1 - fill) end
        lava.Scale = Vector(cell.depth == 0 and fill or 1, fill)
        lava.Rotation = cell.angle
        lava:SetFrame("Idle", ((frame - cell.depth * 4) % 32) * 4 + cell.tile)
        lava:Render(Isaac.WorldToRenderPosition(pos) + offset)
    end
end, LAVA_VARIANT)

Astro:AddCallback(ModCallbacks.MC_POST_NEW_ROOM, StopLava)
Astro:AddCallback(ModCallbacks.MC_PRE_GAME_EXIT, StopLava)
]]

Astro:AddCallback(
    ModCallbacks.MC_USE_ITEM,
    ---@param collectibleID CollectibleType
    ---@param rngObj RNG
    ---@param playerWhoUsedItem EntityPlayer
    ---@param useFlags UseFlag
    ---@param activeSlot ActiveSlot
    ---@param varData integer
    function(_, collectibleID, rngObj, playerWhoUsedItem, useFlags, activeSlot, varData)
        for _ = 1, 2 do
            local trinket = playerWhoUsedItem:GetTrinket(0)
            
            if trinket ~= 0 then
                playerWhoUsedItem:TryRemoveTrinket(trinket)
                Astro:SmeltTrinket(playerWhoUsedItem, trinket | TrinketType.TRINKET_GOLDEN_FLAG)
            end
        end

        StartLava(playerWhoUsedItem.Position)

        if SoundEffect.SOUND_SMELTER then
            SFXManager():Play(SoundEffect.SOUND_SMELTER)
        end

        return {
            Discharge = true,
            Remove = false,
            ShowAnim = true,
        }
    end,
    Astro.Collectible.MOLTEN_CORE
)
