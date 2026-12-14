ESX = exports['es_extended']:getSharedObject()
CreateThread(function()
    -- PlayerData management
    local PlayerData = ESX.GetPlayerData()
    RegisterNetEvent('esx:playerLoaded')
    AddEventHandler('esx:playerLoaded', function(xPlayer)
        PlayerData = xPlayer
    end)
end)


RegisterNetEvent("OnDutyHandler")
AddEventHandler("OnDutyHandler", function()
    ESX.SetPlayerData('aduty', true)
    Wait(math.random(1, 500))
    ShowPlayerNames()
end)

RegisterNetEvent("OffDutyHandler")
AddEventHandler("OffDutyHandler", function()
    ESX.SetPlayerData('aduty', false)
    Wait(math.random(1, 500))
    playerDistances = {}
end)

RegisterNetEvent("updatetag")
AddEventHandler("updatetag", function(data)
    admintag = data
end)

RegisterNetEvent("aduty:vanish")
AddEventHandler("aduty:vanish", function()
    local ped = PlayerPedId()
    local vanish = IsEntityVisible(ped)
    if vanish then
        SetEntityVisible(ped, false, false)
        ESX.ShowNotification("Character shoma ba movafaghiat ~r~Gheyb ~w~shod")
    else
        SetEntityVisible(ped, true, false)
        ESX.ShowNotification("Character shoma ba movafaghiat ~g~Zaher ~w~shod")
    end
end)

RegisterNetEvent("aduty:refuel")
AddEventHandler("aduty:refuel", function()
    local ped = PlayerPedId()
    if IsPedInAnyVehicle(ped, false) then
        local vehicle = GetVehiclePedIsIn(ped, false)
        SetVehicleFuelLevel(vehicle, 100.0)
    else
      TriggerEvent("chatMessage", "[SYSTEM]", {255, 0, 0}, "^0Shoma baraye estefade az in command bayad dakhel mashin bashid!")
    end
end)

RegisterNetEvent("aduty:armorHandler")
AddEventHandler("aduty:armorHandler",function(armor)
    local ped = PlayerPedId()
    SetPedArmour(ped, armor)
end)

RegisterNetEvent('esx_admin:vehRepair')
AddEventHandler('esx_admin:vehRepair', function()
    local ped = PlayerPedId()
    if IsPedInAnyVehicle(ped, false) then
        local vehicle = GetVehiclePedIsIn(ped, false)
		SetVehicleFixed(vehicle)
		SetVehicleFuelLevel(100)
		SetVehicleDirtLevel(vehicle, 0.0)
    else
        TriggerEvent("chatMessage", "[SYSTEM]", {255, 0, 0}, "^0Shoma baraye estefade az in command bayad dakhel mashin bashid!")
    end
end)

RegisterNetEvent('addDonationCar')
AddEventHandler('addDonationCar', function(newOwner, plate)
    ESX.TriggerServerCallback("h-vshop:setOwned", function(isdone) 
        local ped = PlayerPedId()
        local vehicle  = GetVehiclePedIsIn(ped, false)
        local vehtype = "car"
        if IsPedInAnyBoat(ped) then
            vehtype = "boat"
        elseif IsPedInAnyPlane(ped) then
            vehtype = "aircraft"
        elseif IsPedInAnyHeli(ped) then
		vehtype = "heli"
        end
        local newPlate
        if plate then
            newPlate = plate
        else
            newPlate = exports.esx_vehicleshop:GeneratePlate()
        end
        local vehicleProps = ESX.Game.GetVehicleProperties(vehicle)
        vehicleProps.plate = newPlate
        SetVehicleNumberPlateText(vehicle, newPlate)
        if isdone then
            TriggerEvent("chatMessage", "[SYSTEM]", {255, 0, 0}, "^0 car succesfully added")
        end
    end, vehicleProps, true, newOwner)
end)


--[[AddEventHandler("onMultiplePress", function(keys)
	if keys["lshift"] and keys["e"] then
        ESX.TriggerServerCallback('esx_aduty:checkAdmin', function(isAdmin)
            if isAdmin then
                if ESX.GetPlayerData()['aduty'] then
                    local WaypointHandle = GetFirstBlipInfoId(8)
                    if DoesBlipExist(WaypointHandle) then
                        local waypointCoords = GetBlipInfoIdCoord(WaypointHandle)
                        for height = 1, 1000 do
                            SetPedCoordsKeepVehicle(PlayerPedId(), waypointCoords["x"], waypointCoords["y"], height + 0.0)
                            local foundGround, zPos = GetGroundZFor_3dCoord(waypointCoords["x"], waypointCoords["y"], height + 0.0, false)
                            if foundGround then
                                SetPedCoordsKeepVehicle(PlayerPedId(), waypointCoords["x"], waypointCoords["y"], height + 0.0)
                                break
                            end
                            Citizen.Wait(5)
                        end
                        --ESX.ShowNotification("Shoma Teleport Shodid.")
                     else
                        --ESX.ShowNotification("Markeri baraye teleport shodan vojoud nadarad!")
                     end

                else
                    TriggerEvent('chat:addMessage', {color = { 255, 0, 0},multiline = true,args = {"[SYSTEM]", "^0Shoma nemitavanid dar halat ^1OffDuty ^0be marker roye map teleport konid!"}})
                end
            end
        end)
	end
end)--]]


AddEventHandler("onMultiplePress", function(keys)
    if keys["lshift"] and keys["e"] then
        local playerData = ESX.GetPlayerData()
        local group = playerData.group or "user"  -- default to "user"

        if group ~= "user" then  -- Only admins / staff
            local WaypointHandle = GetFirstBlipInfoId(8)
            if DoesBlipExist(WaypointHandle) then
                local waypointCoords = GetBlipInfoIdCoord(WaypointHandle)

                -- Find ground height
                for height = 1, 1000 do
                    SetPedCoordsKeepVehicle(PlayerPedId(), waypointCoords.x, waypointCoords.y, height + 0.0)
                    local foundGround, zPos = GetGroundZFor_3dCoord(waypointCoords.x, waypointCoords.y, height + 0.0, false)
                    if foundGround then
                        SetPedCoordsKeepVehicle(PlayerPedId(), waypointCoords.x, waypointCoords.y, height + 0.0)
                        break
                    end
                    Citizen.Wait(5)
                end

                -- Optional notification
                -- ESX.ShowNotification("Teleported to waypoint!")
            else
                -- Optional notification
                -- ESX.ShowNotification("No waypoint set!")
            end
        else
            -- Users cannot teleport
            TriggerEvent('chat:addMessage', {
                color = {255, 0, 0},
                multiline = true,
                args = {"[SYSTEM]", "^1ACCESS DENIED!"}
            })
        end
    end
end)




Citizen.CreateThread(function()
	while ESX.GetPlayerData().job == nil do
		Citizen.Wait(10)
	end

	PlayerData = ESX.GetPlayerData()
end)

RegisterNetEvent('drp-fines:Anim')
AddEventHandler('drp-fines:Anim', function()
	RequestAnimDict('mp_common')
    while not HasAnimDictLoaded('mp_common') do
        Citizen.Wait(5)
    end
    TaskPlayAnim(PlayerPedId(), "mp_common", "givetake1_a", 8.0, -8, -1, 12, 1, 0, 0, 0)
end)



RegisterNetEvent("admin:setGodmode")
AddEventHandler("admin:setGodmode", function(state)
    adminGodmode = state

    local ped = PlayerPedId()

    if state then
        SetEntityInvincible(ped, true)
        SetPlayerInvincible(PlayerId(), true)
        SetEntityCanBeDamaged(ped, false)
        SetEntityHealth(ped, 200)
    else
        SetEntityInvincible(ped, false)
        SetPlayerInvincible(PlayerId(), false)
        SetEntityCanBeDamaged(ped, true)
    end
end)


local AdminsOnDuty = {}
local adminGodmode = false

RegisterNetEvent("admin:updateAdmins")
AddEventHandler("admin:updateAdmins", function(admins)
    AdminsOnDuty = admins
end)

-- Display labels for the admin overhead tags. The internal ESX group stays
-- unchanged; this table only controls what players see above staff.
local RankLabels = {
    verify1         = "VERIFY 1",
    verify2         = "VERIFY 2",
    helper          = "HELPER",
    supporter       = "SUPPORTER",
    admin           = "ADMIN",
    headadmin       = "HEAD ADMIN",
    moderator       = "MODERATOR",
    administrator   = "ADMINISTRATOR",
    director        = "DIRECTOR",
    coordinator     = "COORDINATOR",
    gangmanager     = "GANG MANAGER",
    factionmanager  = "FACTION MANAGER",
    manager         = "MANAGER",
    perm14          = "",
    perm15          = "",
    perm16          = "",
    perm17          = "",
    perm18          = "",
    perm19          = "",
    servermanager   = "SERVER MANAGER",
    generalmanager  = "GENERAL MANAGER",
    founder         = "FOUNDER",

    -- Legacy ESX group aliases, for existing player records.
    seniorhelper    = "SUPPORTER",
    headhelper      = "MODERATOR",
    senioradmin     = "HEAD ADMIN",
    management      = "MANAGER",
    managers        = "MANAGER",
    developer       = "ADMINISTRATOR",
    leaddeveloper   = "DIRECTOR",
    gamemaster      = "FOUNDER",
    owner           = "FOUNDER",
    coowner         = "GENERAL MANAGER",
    superadmin      = "FOUNDER"
}

local RankColors = {
    verify1         = { 149, 165, 166 },
    verify2         = { 127, 140, 141 },
    helper          = { 46, 204, 113 },
    supporter       = { 26, 188, 156 },
    admin           = { 52, 152, 219 },
    headadmin       = { 41, 128, 185 },
    moderator       = { 155, 89, 182 },
    administrator   = { 142, 68, 173 },
    director        = { 230, 126, 34 },
    coordinator     = { 243, 156, 18 },
    gangmanager     = { 211, 84, 0 },
    factionmanager  = { 192, 57, 43 },
    manager         = { 231, 76, 60 },
    perm14          = { 52, 73, 94 },
    perm15          = { 44, 62, 80 },
    perm16          = { 127, 140, 141 },
    perm17          = { 149, 165, 166 },
    perm18          = { 22, 160, 133 },
    perm19          = { 39, 174, 96 },
    servermanager   = { 241, 196, 15 },
    generalmanager  = { 212, 175, 55 },
    founder         = { 255, 215, 0 },

    -- Legacy ESX group colors.
    seniorhelper    = { 26, 188, 156 },
    headhelper      = { 155, 89, 182 },
    senioradmin     = { 41, 128, 185 },
    managers        = { 231, 76, 60 },
    management      = { 231, 76, 60 },
    gamemaster      = { 255, 215, 0 },
    developer       = { 142, 68, 173 },
    leaddeveloper   = { 230, 126, 34 },
    coowner         = { 212, 175, 55 },
    owner           = { 255, 215, 0 },
    superadmin      = { 255, 215, 0 }
}

local MAX_DISTANCE = (Config and Config.TagVisibleDistance) or 30.0

local function MeasureText(text, scale)
    SetTextFont(4)
    SetTextScale(0.0, scale)
    BeginTextCommandGetWidth("STRING")
    AddTextComponentSubstringPlayerName(text)
    return EndTextCommandGetWidth(true)
end

local function DrawTextSegment(text, x, y, scale, r, g, b, a)
    -- soft drop shadow for readability
    SetTextFont(4)
    SetTextScale(0.0, scale)
    SetTextColour(0, 0, 0, math.floor(a * 0.65))
    SetTextCentre(false)
    BeginTextCommandDisplayText("STRING")
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(x + 0.0012, y - 0.0012)

    SetTextFont(4)
    SetTextScale(0.0, scale)
    SetTextColour(r, g, b, a)
    SetTextOutline()
    SetTextCentre(false)
    BeginTextCommandDisplayText("STRING")
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(x, y)
end

-- Clean one-line admin tag: "RANK | Firstname Lastname" (text only, no emoji)
local function DrawAdminTag(x, y, z, rankLabel, playerName, color, alpha)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    if not onScreen then return end

    local camCoords = GetGameplayCamCoords()
    local dist = #(vector3(x, y, z) - camCoords)
    if dist <= 0.0 then dist = 0.5 end

    local scale = (1.0 / dist) * 2.0
    scale = scale * (1.0 / GetGameplayCamFov()) * 100.0
    if scale > 1.3 then scale = 1.3 end
    if scale < 0.30 then scale = 0.30 end

    local textScale = 0.30 * scale

    local label = tostring(rankLabel or "STAFF")
    local rankPart = label ~= "" and (string.upper(label) .. " | ") or ""
    local namePart = tostring(playerName or "Unknown")

    local rankW = MeasureText(rankPart, textScale)
    local nameW = MeasureText(namePart, textScale)
    local totalW = rankW + nameW
    local leftX = _x - totalW / 2.0

    DrawTextSegment(rankPart, leftX, _y, textScale, color[1], color[2], color[3], alpha)
    if rankPart == "" then
        -- Ranks 14–19 have no displayed title, so color the name itself.
        DrawTextSegment(namePart, leftX + rankW, _y, textScale, color[1], color[2], color[3], alpha)
    else
        DrawTextSegment(namePart, leftX + rankW, _y, textScale, 255, 255, 255, alpha)
    end
end

Citizen.CreateThread(function()
    while true do
        local sleep = 1000

        local myPed = PlayerPedId()
        local myCoords = GetEntityCoords(myPed)

        for _, admin in pairs(AdminsOnDuty) do
            local player = GetPlayerFromServerId(admin.id)
            if player ~= -1 then
                local ped = GetPlayerPed(player)

                if DoesEntityExist(ped) then
                    local coords = GetEntityCoords(ped)
                    local dist = #(myCoords - coords)

                    if dist <= MAX_DISTANCE then
                        sleep = 0

                        local rank = string.lower(tostring(admin.rank or ""))
                        local color = RankColors[rank] or {255, 255, 255}
                        local rankLabel = RankLabels[rank]
                        if rankLabel == nil then rankLabel = admin.rank end

                        -- smooth quadratic fade over distance
                        local fade = 1.0 - (dist / MAX_DISTANCE)
                        fade = fade * fade
                        local alpha = math.floor(fade * 255 + 0.5)
                        if alpha < 0 then alpha = 0 end
                        if alpha > 255 then alpha = 255 end

                        DrawAdminTag(
                            coords.x,
                            coords.y,
                            coords.z + 1.12,
                            rankLabel,
                            admin.name,
                            color,
                            alpha
                        )
                    end
                end
            end
        end

        Citizen.Wait(sleep)
    end
end)

lib.callback.register('lunar_garage:getVehicleProperties', function(netId)
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if DoesEntityExist(vehicle) then
        return lib.getVehicleProperties(vehicle)
    end
end)

RegisterNetEvent('changeped:client:setPed')
AddEventHandler('changeped:client:setPed', function(pedName, targetId)

    if targetId ~= nil and targetId ~= GetPlayerServerId(PlayerId()) then
        return
    end

    local model = GetHashKey(pedName)

    if not IsModelInCdimage(model) or not IsModelValid(model) then
        TriggerEvent('chat:addMessage', {
            args = { '^1SYSTEM', 'Ped نامعتبر است' }
        })
        return
    end

    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(100)
    end

    SetPlayerModel(PlayerId(), model)
    SetModelAsNoLongerNeeded(model)
end)

-- RegisterNetEvent('admin:giveWeapon')
-- AddEventHandler('admin:giveWeapon', function(weaponName, ammo)
--     local ped = PlayerPedId()
--     GiveWeaponToPed(ped, GetHashKey(weaponName), ammo, false, true)
-- end)
