-- 확률 업그레이드 공통 한도: -1 = 무제한, 0 = 비활성화
local MAX_UPGRADES_PER_STAGE = 1
local MAX_UPGRADES_PER_RUN = 3

local limits = {}
local pending = {}

-- 포겟미로 층의 시드가 바뀌어도 같은 층으로 취급한다.
local function StageKey(run)
    local level = Game():GetLevel()
    local path = level:GetStageType() >= StageType.STAGETYPE_REPENTANCE and "alt" or "main"
    return string.format("%d:%s:%d:%d", run.cycle, path, level:GetStage(), level:IsAscent() and 1 or 0)
end

local function GetState()
    if not Astro.SaveManager.IsLoaded() then return end
    local permanent = Astro.SaveManager.GetRunSave(nil, true)
    local current = Astro.SaveManager.GetRunSave()
    if not permanent or not current then return end

    -- 횟수는 모래시계로 복구하지 않고, 현재 시점에 등장한 기록만 되돌린다.
    permanent.upgradeLimits = permanent.upgradeLimits or { total = 0, stages = {}, rolls = {} }
    current.upgradeTimeline = current.upgradeTimeline or { cycle = 0, seen = {} }
    return permanent.upgradeLimits, current.upgradeTimeline
end

Astro:AddCallback(ModCallbacks.MC_USE_ITEM, function()
    local _, run = GetState()
    if run then run.restart = true end
end, CollectibleType.COLLECTIBLE_R_KEY)

Astro:AddCallback(ModCallbacks.MC_POST_NEW_LEVEL, function()
    local _, run = GetState()
    if run and run.restart then
        if Game():GetLevel():GetStage() == LevelStage.STAGE1_1 then
            run.cycle = run.cycle + 1
        end
        run.restart = nil
    end
end)

-- 실제 받침대가 생기기 전에도 동시 추첨이 한도를 초과하지 않도록 자리를 예약한다.
function limits.Prepare(original, upgraded, pool, seed)
    local counts, run = GetState()
    if not counts then return end
    local room = Game():GetRoom():GetDecorationSeed()
    local stage = StageKey(run)
    local key = string.format("%s:%d:%d:%d:%d:%d", stage, room, pool, seed, original, upgraded)
    local replay = counts.rolls[key] and not run.seen[key]
    local reserved = 0
    for _, entry in ipairs(pending) do
        if entry.key == key then return end
        if not entry.replay then reserved = reserved + 1 end
    end

    if not replay then
        if counts.rolls[key] then return end
        if MAX_UPGRADES_PER_RUN >= 0 and counts.total + reserved >= MAX_UPGRADES_PER_RUN then return end
        if MAX_UPGRADES_PER_STAGE >= 0 and (counts.stages[stage] or 0) + reserved >= MAX_UPGRADES_PER_STAGE then return end
    end

    return { key = key, stage = stage, room = room, id = upgraded, replay = replay }
end

function limits.Reserve(entry)
    -- 이미 방 안에 있던 같은 아이템이나 복제품을 새 결과로 오인하지 않는다.
    entry.existing = {}
    for _, pickup in ipairs(Isaac.FindByType(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COLLECTIBLE, entry.id)) do
        entry.existing[pickup.InitSeed] = true
    end
    pending[#pending + 1] = entry
end

local function FormatCount(used, limit)
    if limit < 0 then return string.format("%d회(무제한)", used) end
    return string.format("%d/%d회", used, limit)
end

local NOTICE_FRAMES = 8 * 30
local SUCCESS_SOUND = Isaac.GetSoundIdByName("AstroUpgradeSuccess")
local TITLE = "업그레이드 남은 횟수"
local font = Font()
font:Load(Astro.ModPath .. "resources/font/eid_korean_galmoori9.fnt")
local gold = KColor(1, 0.8, 0.4, 1)
local shadow = KColor(0, 0, 0, 0.9)
local notice

local function Remaining(used, limit)
    if limit < 0 then return "무제한" end
    return string.format("%d회", math.max(0, limit - used))
end

local function ShowUpgradeSuccess(stageUsed, totalUsed)
    local text = string.format("스테이지 %s / 게임 %s",
        Remaining(stageUsed, MAX_UPGRADES_PER_STAGE), Remaining(totalUsed, MAX_UPGRADES_PER_RUN))
    notice = {
        untilFrame = Game():GetFrameCount() + NOTICE_FRAMES,
        text = text,
        titleWidth = font:GetStringWidthUTF8(TITLE),
        width = font:GetStringWidthUTF8(text)
    }
    if SUCCESS_SOUND > 0 then SFXManager():Play(SUCCESS_SOUND, 1) end
end

local function ClearNotice()
    notice = nil
end

local function DrawLine(text, width, center, y, scale)
    local x = math.floor(center - width * scale / 2)
    font:DrawStringScaledUTF8(text, x + 1, y + 1, scale, scale, shadow, 0, false)
    font:DrawStringScaledUTF8(text, x, y, scale, scale, gold, 0, false)
end

Astro:AddCallback(ModCallbacks.MC_POST_RENDER, function()
    if not notice then return end
    local game = Game()
    if game:GetFrameCount() >= notice.untilFrame then
        ClearNotice()
        return
    end
    if not game:GetHUD():IsVisible() then return end

    -- 공유 횟수는 대표 캐릭터 위에 한 번만 표시하고 큐브와 초처녀자리 자리를 비운다.
    local player = Isaac.GetPlayer(0)
    if not player or not player.Visible then return end
    local rows = 1
    if game:GetRoom():IsClear() then
        local data = Astro:GetPersistentPlayerData(player)
        if data and data.mapleCube then rows = math.max(rows, #data.mapleCube) end
    end
    local pos = Astro:ToScreen(player.Position)
    local scale = Isaac.GetScreenPointScale() % 3 == 0 and 2/3 or 0.75
    local margin = math.max(notice.titleWidth, notice.width) * scale / 2 + 2
    local center = math.max(margin, math.min(pos.X, Isaac.GetScreenWidth() - margin))
    local y = math.floor(pos.Y - 72 - rows * 10)
    if y < 2 then y = math.floor(pos.Y + 12) end
    DrawLine(TITLE, notice.titleWidth, center, y, scale)
    DrawLine(notice.text, notice.width, center, y + 11, scale)
end)

Astro:AddCallback(ModCallbacks.MC_PRE_GAME_EXIT, ClearNotice)
Astro:AddCallback(ModCallbacks.MC_POST_NEW_LEVEL, ClearNotice)
Astro:AddCallback(Astro.SaveManager.SaveCallbacks.PRE_GLOWING_HOURGLASS_RESET, ClearNotice)

local function Confirm(pickup)
    for i, entry in ipairs(pending) do
        if pickup.SubType == entry.id and not entry.existing[pickup.InitSeed]
            and entry.room == Game():GetRoom():GetDecorationSeed() then
            local counts, run = GetState()
            if not counts or entry.stage ~= StageKey(run) then return end
            if not counts.rolls[entry.key] then
                counts.total = counts.total + 1
                counts.stages[entry.stage] = (counts.stages[entry.stage] or 0) + 1
                counts.rolls[entry.key] = true
                ShowUpgradeSuccess(counts.stages[entry.stage], counts.total)
                Astro:ShowNotification(string.format(
                    "아이템 업그레이드 성공! (이번 스테이지 %s, 이번 게임 %s)",
                    FormatCount(counts.stages[entry.stage], MAX_UPGRADES_PER_STAGE),
                    FormatCount(counts.total, MAX_UPGRADES_PER_RUN)
                ), { 1, 0.8, 0.4 })
            end
            run.seen[entry.key] = true
            table.remove(pending, i)
            for _, other in ipairs(pending) do
                other.existing[pickup.InitSeed] = true
            end
            return
        end
    end
end

Astro:AddCallback(ModCallbacks.MC_POST_PICKUP_INIT, function(_, pickup)
    if #pending > 0 then Confirm(pickup) end
end, PickupVariant.PICKUP_COLLECTIBLE)

local function ClearPending()
    if #pending > 0 then pending = {} end
end

-- D6 등 기존 받침대의 변환은 리롤 연출용 엔티티 목록을 재사용해 확인한다.
function limits.HasPending()
    return #pending > 0
end

function limits.FinishUpdate(entities)
    if #pending == 0 then return end
    for _, entity in ipairs(entities) do
        if entity.Type == EntityType.ENTITY_PICKUP and entity.Variant == PickupVariant.PICKUP_COLLECTIBLE then
            Confirm(entity)
            if #pending == 0 then return end
        end
    end
    -- 실제 등장으로 이어지지 않은 배열 조회는 차감하지 않는다.
    ClearPending()
end

Astro:AddCallback(ModCallbacks.MC_PRE_GAME_EXIT, ClearPending)
Astro:AddCallback(Astro.SaveManager.SaveCallbacks.PRE_GLOWING_HOURGLASS_RESET, ClearPending)

return limits
