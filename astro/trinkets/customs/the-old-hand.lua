---

local BASE_CHANCE = 0.1

local LUCK_BONUS = 0.1

---

Astro.Trinket.THE_OLD_HAND = Isaac.GetTrinketIdByName("The Old Hand")

Astro:AddCallback(
    Astro.Callbacks.MOD_INIT,
    function(_)
        if EID then
            Astro.EID:AddTrinket(
                Astro.Trinket.THE_OLD_HAND,
                "낡은 손",
                "",
                "{{Chest}} 갈색상자 등장 시 10%의 확률로 {{OldChest}}오래된상자로 바뀝니다." ..
                "#{{LuckSmall}} 행운 9 이상일 때 100% 확률 (행운 1당 +10%p)"
            )

            Astro.EID:AddTrinket(
                Astro.Trinket.THE_OLD_HAND,
                "The Old Hand",
                "",
                "{{Chest}} 10% chance to turn brown chests into {{OldChest}} old chests when they spawn" ..
                "#{{Luck}} 100% chance at 9 Luck (+10%p per Luck)",
                nil, "en_us"
            )
        end
    end
)

Astro:AddPriorityCallback(
    Astro.Callbacks.CONVERT_BROWN_CHEST,
    Astro.ConvertBrownChestPriority.THE_OLD_HAND,
    ---@return PickupVariant?
    function(_)
        for i = 0, Game():GetNumPlayers() - 1 do
            local player = Isaac.GetPlayer(i)

            if player:HasTrinket(Astro.Trinket.THE_OLD_HAND) then
                local rng = player:GetTrinketRNG(Astro.Trinket.THE_OLD_HAND)

                if rng:RandomFloat() < BASE_CHANCE + player.Luck * LUCK_BONUS then
                    return PickupVariant.PICKUP_OLDCHEST
                end

                break
            end
        end
    end
)
