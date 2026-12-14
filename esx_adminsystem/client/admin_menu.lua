local ESX = exports['es_extended']:getSharedObject()
local menuOpen = false

local function setMenu(open, data)
    menuOpen = open
    SetNuiFocus(open, open)
    SetNuiFocusKeepInput(false)
    SendNUIMessage({ type = open and 'open' or 'close', data = data })
end

local function fetchMenuData(cb)
    ESX.TriggerServerCallback('esx_adminsystem:menu:getData', function(response)
        if cb then cb(response) end
    end)
end

RegisterCommand('esx_adminmenu', function()
    if menuOpen then
        setMenu(false)
        return
    end
    fetchMenuData(function(response)
        if not response or not response.ok then
            ESX.ShowNotification(response and response.message or 'Admin access required.')
            return
        end
        setMenu(true, response.data)
    end)
end, false)

RegisterKeyMapping('esx_adminmenu', 'Open the admin control center', 'keyboard', 'F4')

RegisterNUICallback('close', function(_, cb)
    setMenu(false)
    cb({ ok = true })
end)

RegisterNUICallback('getData', function(_, cb)
    fetchMenuData(function(response)
        if response and response.ok then
            SendNUIMessage({ type = 'data', data = response.data })
        end
        cb(response or { ok = false, message = 'Unable to refresh data.' })
    end)
end)

RegisterNUICallback('action', function(data, cb)
    if type(data) ~= 'table' or type(data.action) ~= 'string' then
        cb({ ok = false, message = 'Invalid action.' })
        return
    end
    TriggerServerEvent('esx_adminsystem:menu:action', data)
    cb({ ok = true, message = 'Action sent.' })
end)

RegisterNetEvent('esx_adminsystem:menu:toast', function(message)
    SendNUIMessage({ type = 'toast', message = tostring(message or '') })
    if tostring(message or ''):find('duty', 1, true) then
        fetchMenuData(function(response)
            if response and response.ok then SendNUIMessage({ type = 'data', data = response.data }) end
        end)
    end
end)

local function getVehicle()
    local ped = PlayerPedId()
    if not IsPedInAnyVehicle(ped, false) then return nil end
    return GetVehiclePedIsIn(ped, false)
end

local function teleportToWaypoint()
    local blip = GetFirstBlipInfoId(8)
    if not DoesBlipExist(blip) then
        SendNUIMessage({ type = 'toast', message = 'Set a waypoint on the map first.' })
        return
    end
    local coords = GetBlipInfoIdCoord(blip)
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    local entity = vehicle ~= 0 and vehicle or ped
    local ground = false
    for height = 1000, 0, -25 do
        SetEntityCoordsNoOffset(entity, coords.x, coords.y, height + 0.0, false, false, false)
        local found, z = GetGroundZFor_3dCoord(coords.x, coords.y, height + 0.0, false)
        if found then
            SetEntityCoords(entity, coords.x, coords.y, z + 1.0, false, false, false, true)
            ground = true
            break
        end
        Wait(0)
    end
    if not ground then SetEntityCoords(entity, coords.x, coords.y, 100.0, false, false, false, true) end
end

RegisterNetEvent('esx_adminsystem:menu:clientAction', function(action, data)
    local ped = PlayerPedId()
    if action == 'selfHeal' then
        SetEntityHealth(ped, GetEntityMaxHealth(ped))
        ClearPedBloodDamage(ped)
        ResetPedVisibleDamage(ped)
    elseif action == 'selfArmor' then
        SetPedArmour(ped, 100)
    elseif action == 'waypoint' then
        teleportToWaypoint()
    elseif action == 'noclip' then
        TriggerEvent('esx:noclip')
    elseif action == 'vanish' then
        TriggerEvent('aduty:vanish')
    elseif action == 'godmode' then
        adminMenuGodmode = not adminMenuGodmode
        SetEntityInvincible(ped, adminMenuGodmode)
        SetPlayerInvincible(PlayerId(), adminMenuGodmode)
        SetEntityCanBeDamaged(ped, not adminMenuGodmode)
        SendNUIMessage({ type = 'toast', message = adminMenuGodmode and 'God mode enabled.' or 'God mode disabled.' })
    elseif action == 'repair' then
        local vehicle = getVehicle()
        if not vehicle then SendNUIMessage({ type = 'toast', message = 'Get in a vehicle first.' }); return end
        SetVehicleFixed(vehicle)
        SetVehicleDeformationFixed(vehicle)
        SetVehicleDirtLevel(vehicle, 0.0)
        SetVehicleFuelLevel(vehicle, 100.0)
    elseif action == 'fuel' then
        local vehicle = getVehicle()
        if not vehicle then SendNUIMessage({ type = 'toast', message = 'Get in a vehicle first.' }); return end
        SetVehicleFuelLevel(vehicle, 100.0)
    elseif action == 'flipVehicle' then
        local vehicle = getVehicle()
        if not vehicle then SendNUIMessage({ type = 'toast', message = 'Get in a vehicle first.' }); return end
        local coords = GetEntityCoords(vehicle)
        SetEntityCoords(vehicle, coords.x, coords.y, coords.z + 1.0, false, false, false, true)
        SetEntityRotation(vehicle, 0.0, 0.0, GetEntityHeading(vehicle), 2, true)
    elseif action == 'deleteVehicle' then
        local vehicle = getVehicle()
        if not vehicle then SendNUIMessage({ type = 'toast', message = 'Get in a vehicle first.' }); return end
        SetEntityAsMissionEntity(vehicle, true, true)
        DeleteVehicle(vehicle)
    elseif action == 'addCurrentVehicle' then
        local vehicle = getVehicle()
        if not vehicle then SendNUIMessage({ type = 'toast', message = 'Get in a vehicle first.' }); return end
        local props = ESX.Game.GetVehicleProperties(vehicle)
        if not props then SendNUIMessage({ type = 'toast', message = 'Could not read vehicle data.' }); return end
        TriggerServerEvent('esx_adminsystem:menu:saveVehicle', tonumber(data and data.target), props)
    elseif action == 'spawnVehicle' then
        local modelName = tostring(data and data.model or '')
        local hash = joaat(modelName)
        if not IsModelInCdimage(hash) or not IsModelAVehicle(hash) then
            SendNUIMessage({ type = 'toast', message = 'Vehicle model was not found.' })
            return
        end
        RequestModel(hash)
        local timeout = GetGameTimer() + 10000
        while not HasModelLoaded(hash) and GetGameTimer() < timeout do Wait(10) end
        if not HasModelLoaded(hash) then
            SendNUIMessage({ type = 'toast', message = 'Vehicle model failed to load.' })
            return
        end
        local coords = GetEntityCoords(ped)
        local heading = GetEntityHeading(ped)
        local current = getVehicle()
        if current then SetEntityAsMissionEntity(current, true, true); DeleteVehicle(current) end
        local vehicle = CreateVehicle(hash, coords.x, coords.y, coords.z, heading, true, false)
        SetEntityAsMissionEntity(vehicle, true, true)
        SetPedIntoVehicle(ped, vehicle, -1)
        SetVehicleDirtLevel(vehicle, 0.0)
        SetModelAsNoLongerNeeded(hash)
    end
end)

AddEventHandler('onClientResourceStop', function(resource)
    if resource == GetCurrentResourceName() and menuOpen then
        SetNuiFocus(false, false)
    end
end)
