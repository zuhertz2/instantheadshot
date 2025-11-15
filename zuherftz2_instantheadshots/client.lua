local HEAD_BONES = {
    31086,
    12844,  
    119     
}

local function isHeadBone(bone)
    for _, v in ipairs(HEAD_BONES) do
        if bone == v then return true end
    end
    return false
end

local function isFirearm(weaponHash)
    local firearmGroups = {
        `GROUP_PISTOL`,
        `GROUP_SMG`,
        `GROUP_RIFLE`,
        `GROUP_SHOTGUN`,
        `GROUP_SNIPER`,
        `GROUP_HEAVY`,
        `GROUP_MG`
    }
    
    for _, group in ipairs(firearmGroups) do
        if GetWeapontypeGroup(weaponHash) == group then
            return true
        end
    end
    
    return false
end

AddEventHandler('gameEventTriggered', function(eventName, args)
    if eventName ~= "CEventNetworkEntityDamage" then return end

    local victim = args[1]
    local attacker = args[2]
    local weaponHash = args[7] 

    if not victim or victim == 0 then return end
    if not IsEntityAPed(victim) then return end

    local playerPed = PlayerPedId()
    if victim ~= playerPed then return end

    if not weaponHash or weaponHash == 0 then return end
    if not isFirearm(weaponHash) then 
        --print(string.format("Waffe %s ist keine Schusswaffe", weaponHash))
        return 
    end
    Citizen.CreateThread(function()
        local boneFound = nil
        for i = 1, 6 do
            local ok, bone = GetPedLastDamageBone(playerPed)
            if ok and bone and bone ~= 0 then
                boneFound = bone
                break
            end
            Wait(1)
        end

        if boneFound and isHeadBone(boneFound) then
            --print(string.format("Kopftreffer mit Waffe %s", weaponHash))
            SetEntityHealth(playerPed, 0)
            SetPlayerHealthRechargeMultiplier(PlayerId(), 0.0)
        end
    end)
end)