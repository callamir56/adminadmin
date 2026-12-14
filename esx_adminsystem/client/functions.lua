-- Compatibility for old ESX versions
admintag = {}
playersInfo = {}
playerDistances = {}
local firstsp = true
local showIds = false

CreateThread(function()
    if firstsp then
        ESX.SetPlayerData('aduty', false)
        firstsp = false
        TriggerServerEvent("sv:loadtagforme")
    end
end)

function DrawText3D(x, y, z, text, r, g, b)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    local px, py, pz = table.unpack(GetGameplayCamCoords())
    local dist = GetDistanceBetweenCoords(px, py, pz, x, y, z, 1)

    local scale = (1 / dist) * 2
    local fov = (1 / GetGameplayCamFov()) * 100
    local scale = scale * fov

    if onScreen then
        SetTextScale(0.0 * scale, 0.55 * scale)
        SetTextFont(0)
        SetTextProportional(1)
        SetTextColour(r, g, b, 255)
        SetTextDropshadow(0, 0, 0, 0, 255)
        SetTextEdge(2, 0, 0, 0, 150)
        SetTextDropShadow()
        SetTextOutline()
        SetTextEntry("STRING")
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(_x, _y)
    end
end

function ShowPlayerNames()
    CreateThread(function()
        while ESX.GetPlayerData()['aduty'] do
            if ShowID then
                for id = 0, 255 do
                    if GetPlayerPed(id) ~= GetPlayerPed( -1) then
                        x1, y1, z1 = table.unpack(GetEntityCoords(GetPlayerPed( -1), true))
                        x2, y2, z2 = table.unpack(GetEntityCoords(GetPlayerPed(id), true))
                        distance = math.floor(GetDistanceBetweenCoords(x1, y1, z1, x2, y2, z2, true))
                        playerDistances[id] = distance
                    end
                end
            end
            Wait(5000)
        end
    end)
	
    CreateThread(function()
        Wait(200)
    
        local playerDistances = {} -- Initialize the playerDistances table
    
        while ESX.GetPlayerData()['aduty'] do
            for id = 0, 255 do
                if NetworkIsPlayerActive(id) then
                    if GetPlayerPed(id) ~= PlayerPedId() then
                        -- Check if playerDistances[id] is not nil before accessing it
                        if playerDistances[id] ~= nil and playerDistances[id] < 50 then
                            x2, y2, z2 = table.unpack(GetEntityCoords(GetPlayerPed(id), true))
                            if NetworkIsPlayerTalking(id) then
                                DrawText3D(x2, y2, z2 + 1.5, GetPlayerServerId(id) .. " | " .. GetPlayerName(id), 255, 0, 0)
                            else
                                DrawText3D(x2, y2, z2 + 1.5, GetPlayerServerId(id) .. " | " .. GetPlayerName(id), 255, 255, 255)
                            end
                        end
                    end
                end
            end
            Wait(0)
        end
    end)
    

    CreateThread( function()
        while true do
            Wait(5000)
            if ESX.GetPlayerData()['aduty'] then
                ResetPlayerStamina(PlayerId())
                SetEntityInvincible(PlayerPedId(), true)
                SetPlayerInvincible(PlayerId(), true)
                SetPedCanRagdoll(PlayerPedId(), false)
                ClearPedBloodDamage(PlayerPedId())
                ResetPedVisibleDamage(PlayerPedId())
                ClearPedLastWeaponDamage(PlayerPedId())
                SetEntityProofs(PlayerPedId(), true, true, true, true, true, true, true, true)
                SetEntityCanBeDamaged(PlayerPedId(), false)
            else
                SetEntityInvincible(PlayerPedId(), false)
                SetPlayerInvincible(PlayerId(), false)
                SetPedCanRagdoll(PlayerPedId(), true)
                ClearPedLastWeaponDamage(PlayerPedId())
                SetEntityProofs(PlayerPedId(), false, false, false, false, false, false, false, false)
                SetEntityCanBeDamaged(PlayerPedId(), true)
                break
            end
        end
    end)
end


RegisterNetEvent('showun:sett')
AddEventHandler('showun:sett', function(state)
    showIds = state
end)

CreateThread(function()
    while true do
        Wait(0)

        if not showIds then
            goto continue
        end

        local myPed = PlayerPedId()
        local myCoords = GetEntityCoords(myPed)

        for _, player in ipairs(GetActivePlayers()) do
            local ped = GetPlayerPed(player)

            if ped ~= myPed then
                local coords = GetEntityCoords(ped)
                local dist = #(myCoords - coords)

                -- ✅ HARD LIMIT: 5 METERS ONLY
                if dist <= 5.0 then
                    local serverId = GetPlayerServerId(player)
                    DrawText3D(
                        coords.x,
                        coords.y,
                        coords.z + 1.0,
                        tostring(serverId)
                    )
                end
            end
        end

        ::continue::
    end
end)

function DrawText3D(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    if not onScreen then return end

    SetTextScale(0.35, 0.35)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 215)
    SetTextOutline()
    SetTextCentre(true)

    SetTextEntry("STRING")
    AddTextComponentString(text)
    DrawText(_x, _y)
end