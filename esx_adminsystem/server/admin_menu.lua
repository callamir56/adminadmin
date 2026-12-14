local ESX = exports['es_extended']:getSharedObject()
local hierarchy = {}
local legacy = {
    seniorhelper = 'supporter',
    headhelper = 'moderator',
    senioradmin = 'headadmin',
    developer = 'administrator',
    management = 'manager',
    managers = 'manager',
    leaddeveloper = 'director',
    gamemaster = 'founder',
    owner = 'founder',
    coowner = 'generalmanager',
    superadmin = 'founder'
}

for index, group in ipairs(Config.GroupHierarchy or {}) do
    hierarchy[string.lower(tostring(group))] = index
end

local function getPlayerGroup(xPlayer)
    if not xPlayer then return 'user' end
    local group = xPlayer.getGroup and xPlayer.getGroup() or xPlayer.group or 'user'
    group = string.lower(tostring(group))
    return legacy[group] or group
end

local function getRank(xPlayer)
    return hierarchy[getPlayerGroup(xPlayer)] or hierarchy.user or 1
end

local function getDuty(xPlayer)
    if not xPlayer then return false end
    local state = xPlayer.get and xPlayer.get('aduty')
    return state == true or state == 1 or (xPlayer.aduty == true or xPlayer.aduty == 1)
end

local function actionMinimum(action)
    local mins = {
        selfHeal = 'helper', selfArmor = 'helper', waypoint = 'helper', noclip = 'helper',
        vanish = 'helper', godmode = 'helper', repair = 'helper', fuel = 'helper', flipVehicle = 'helper',
        ['goto'] = 'helper', bring = 'helper', heal = 'helper', revive = 'admin', armor = 'admin',
        freeze = 'admin', kick = 'helper', clearInventory = 'headadmin', spawnVehicle = 'helper',
        deleteVehicle = 'manager', addCurrentVehicle = 'director',
        changeGroup = 'founder', clearAll = 'headadmin', refreshJobs = 'administrator'
    }
    return hierarchy[mins[action] or 'helper'] or 1
end

local function authorized(src, xPlayer, action)
    if not xPlayer or getRank(xPlayer) <= (hierarchy.user or 1) then return false, 'Staff access required.' end
    if action ~= 'duty' and Config.RequireAdminDuty and not getDuty(xPlayer) then
        return false, 'Go on duty before using admin tools.'
    end
    if action ~= 'duty' and getRank(xPlayer) < actionMinimum(action) then
        return false, 'Your rank cannot use this action.'
    end
    return true
end

local function getName(xPlayer)
    if not xPlayer then return 'Unknown' end
    if xPlayer.getName then return xPlayer.getName() end
    return GetPlayerName(xPlayer.source) or 'Unknown'
end

local function collectData(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or getRank(xPlayer) <= (hierarchy.user or 1) then return nil end
    local players, staffOnline = {}, 0
    for _, player in ipairs(ESX.GetExtendedPlayers()) do
        local group = getPlayerGroup(player)
        players[#players + 1] = { id = tonumber(player.source), name = getName(player), group = group }
        if getRank(player) > (hierarchy.user or 1) then staffOnline = staffOnline + 1 end
    end
    table.sort(players, function(a, b) return a.id < b.id end)
    return {
        name = getName(xPlayer),
        rank = getPlayerGroup(xPlayer),
        duty = getDuty(xPlayer),
        players = players,
        online = #players,
        staffOnline = staffOnline
    }
end

ESX.RegisterServerCallback('esx_adminsystem:menu:getData', function(src, cb)
    local data = collectData(src)
    if not data then
        cb({ ok = false, message = 'Staff access required.' })
        return
    end
    cb({ ok = true, data = data })
end)

RegisterNetEvent('esx_adminsystem:menu:action', function(payload)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if type(payload) ~= 'table' then return end
    local action = tostring(payload.action or '')
    if #action > 40 then return end

    local allowed, reason = authorized(src, xPlayer, action)
    if not allowed then
        TriggerClientEvent('esx_adminsystem:menu:toast', src, reason)
        return
    end

    if action == 'duty' then
        local enable = not getDuty(xPlayer)
        if xPlayer.set then xPlayer.set('aduty', enable) end
        if enable then
            AdminsOnDuty[src] = { id = src, name = getName(xPlayer), rank = getPlayerGroup(xPlayer) }
        else
            AdminsOnDuty[src] = nil
        end
        TriggerClientEvent('showun:sett', src, enable)
        TriggerClientEvent('admin:setGodmode', src, enable)
        TriggerClientEvent('admin:updateAdmins', -1, AdminsOnDuty)
        TriggerEvent('mc-admin/server/set-duty-state', src, enable)
        TriggerClientEvent('mc-admin/client/set-duty-state', src, enable)
        TriggerClientEvent('esx_adminsystem:menu:toast', src, enable and 'You are now on duty.' or 'You are now off duty.')
        return
    end

    local clientActions = {
        selfHeal = true, selfArmor = true, waypoint = true, noclip = true, vanish = true,
        godmode = true, repair = true, fuel = true, flipVehicle = true, spawnVehicle = true,
        deleteVehicle = true, addCurrentVehicle = true
    }

    if clientActions[action] then
        local extra = {}
        if action == 'spawnVehicle' then
            local model = tostring(payload.model or ''):lower()
            if not model:match('^[a-z0-9_]+$') or #model < 2 or #model > 32 then
                TriggerClientEvent('esx_adminsystem:menu:toast', src, 'Enter a valid vehicle model name.')
                return
            end
            extra.model = model
        elseif action == 'addCurrentVehicle' then
            local targetId = tonumber(payload.target)
            if not targetId or not ESX.GetPlayerFromId(targetId) then
                TriggerClientEvent('esx_adminsystem:menu:toast', src, 'Select a valid owner ID.')
                return
            end
            extra.target = targetId
        end
        TriggerClientEvent('esx_adminsystem:menu:clientAction', src, action, extra)
        return
    end

    if action == 'clearAll' then
        TriggerClientEvent('chat:clear', -1)
        TriggerClientEvent('esx_adminsystem:menu:toast', src, 'Server chat cleared.')
        return
    elseif action == 'refreshJobs' then
        ESX.RefreshJobs()
        TriggerClientEvent('esx_adminsystem:menu:toast', src, 'Job data refreshed.')
        return
    end

    local targetId = tonumber(payload.target)
    local target = targetId and ESX.GetPlayerFromId(targetId)
    if not target then
        TriggerClientEvent('esx_adminsystem:menu:toast', src, 'Select a valid online player first.')
        return
    end

    if action == 'changeGroup' then
        local group = string.lower(tostring(payload.group or ''))
        local allowedGroups = {}
        for _, configured in ipairs(Config.AllowedSetGroups or {}) do
            allowedGroups[string.lower(tostring(configured))] = true
        end
        if not allowedGroups[group] or group == 'user' then
            TriggerClientEvent('esx_adminsystem:menu:toast', src, 'Choose a valid staff rank.')
            return
        end
        if getRank(target) >= (hierarchy.founder or math.huge) then
            TriggerClientEvent('esx_adminsystem:menu:toast', src, 'Founder accounts cannot be changed from the menu.')
            return
        end
        target.setGroup(group)
        target.showNotification('Your admin rank was set to ' .. group .. '.')
        TriggerClientEvent('esx_adminsystem:menu:toast', src, getName(target) .. ' is now ' .. group .. '.')
    elseif action == 'goto' then
        xPlayer.setCoords(target.getCoords())
        TriggerClientEvent('esx_adminsystem:menu:toast', src, 'Teleported to ' .. getName(target) .. '.')
    elseif action == 'bring' then
        target.setCoords(xPlayer.getCoords())
        target.showNotification('An admin brought you to their location.')
        TriggerClientEvent('esx_adminsystem:menu:toast', src, getName(target) .. ' was brought to you.')
    elseif action == 'heal' then
        TriggerClientEvent('esx_basicneeds:healPlayer', target.source)
        target.showNotification('You were healed by an admin.')
        TriggerClientEvent('esx_adminsystem:menu:toast', src, getName(target) .. ' was healed.')
    elseif action == 'revive' then
        TriggerClientEvent('esx_ambulancejob:revive', target.source)
        TriggerClientEvent('esx_adminsystem:menu:toast', src, 'Revive requested for ' .. getName(target) .. '.')
    elseif action == 'armor' then
        TriggerClientEvent('aduty:armorHandler', target.source, 100)
        TriggerClientEvent('esx_adminsystem:menu:toast', src, 'Armor set for ' .. getName(target) .. '.')
    elseif action == 'freeze' then
        local frozen = not (target.get and target.get('adminMenuFrozen'))
        if target.set then target.set('adminMenuFrozen', frozen) end
        TriggerClientEvent('esx:freezePlayer', target.source, frozen and 'freeze' or 'unfreeze')
        TriggerClientEvent('esx_adminsystem:menu:toast', src, getName(target) .. (frozen and ' frozen.' or ' unfrozen.'))
    elseif action == 'kick' then
        local reasonText = tostring(payload.reason or 'Kicked by an administrator')
        reasonText = reasonText:gsub('[\r\n]', ' '):sub(1, 120)
        target.kick(reasonText)
        TriggerClientEvent('esx_adminsystem:menu:toast', src, getName(target) .. ' was kicked.')
    elseif action == 'clearInventory' then
        if target.inventory and target.setInventoryItem then
            for _, item in pairs(target.inventory) do
                if item and item.name and (item.count or 0) > 0 then target.setInventoryItem(item.name, 0) end
            end
            TriggerClientEvent('esx_adminsystem:menu:toast', src, 'Inventory cleared for ' .. getName(target) .. '.')
        else
            TriggerClientEvent('esx_adminsystem:menu:toast', src, 'Inventory API is not available.')
        end
    else
        TriggerClientEvent('esx_adminsystem:menu:toast', src, 'Unknown action.')
    end
end)

RegisterNetEvent('esx_adminsystem:menu:saveVehicle', function(targetId, props)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    local allowed = authorized(src, xPlayer, 'addCurrentVehicle')
    if not allowed or type(props) ~= 'table' then return end

    targetId = tonumber(targetId)
    local target = targetId and ESX.GetPlayerFromId(targetId)
    if not target then
        TriggerClientEvent('esx_adminsystem:menu:toast', src, 'Owner is not online.')
        return
    end

    local plate = tostring(props.plate or ''):upper():gsub('[^A-Z0-9]', ''):sub(1, 8)
    if #plate < 3 or type(props.model) ~= 'number' then
        TriggerClientEvent('esx_adminsystem:menu:toast', src, 'Vehicle data is invalid.')
        return
    end
    props.plate = plate

    local exists = MySQL.scalar.await('SELECT 1 FROM owned_vehicles WHERE plate = ? LIMIT 1', { plate })
    if exists then
        TriggerClientEvent('esx_adminsystem:menu:toast', src, 'This plate is already registered.')
        return
    end

    local encoded = json.encode(props)
    if not encoded or #encoded > 20000 then
        TriggerClientEvent('esx_adminsystem:menu:toast', src, 'Vehicle data is too large.')
        return
    end

    MySQL.insert.await('INSERT INTO owned_vehicles (owner, plate, vehicle, stored, type, job) VALUES (?, ?, ?, ?, ?, NULL)', {
        target.identifier, plate, encoded, 1, 'car'
    })
    TriggerClientEvent('esx_adminsystem:menu:toast', src, 'Vehicle assigned to ' .. getName(target) .. '.')
end)
