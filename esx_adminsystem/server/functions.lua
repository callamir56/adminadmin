-- Compatibility for old ESX versions
AdminTags = {}


-- Build linear group inheritance (helper <- seniorhelper <- ... <- owner).
-- This only matters for OTHER ACE-based resources; esx_adminsystem's own
-- commands use a server-side group check and do NOT depend on ACE at all.
-- NOTE: for the principal sync in /addadmin (and on player load) to reach
-- other ACE-based resources, add these lines to server.cfg:
--   add_ace resource.esx_adminsystem command.add_principal allow
--   add_ace resource.esx_adminsystem command.remove_principal allow
CreateThread(function ()
    local lastAdd = ""
    for _, value in ipairs(Config.AllowAa) do
        local current = string.lower(tostring(value))
        if lastAdd ~= "" then
            ExecuteCommand(string.format("add_principal group.%s group.%s", current, lastAdd))
        end
        lastAdd = current
    end
end)

ESX.RegisterServerCallback("esx_aduty:checkAdmin", function(source, callback, args)
    local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer ~= nil then
    callback(xPlayer.getGroup() ~= "user")
	end
end)

function onloadTag()
    if source == "" and source == nil then return end
    local src = tonumber(source)
    if AdminTags[src] then
        AdminTags[src] = nil
    end
end

AddEventHandler("esx:playerDropped", onloadTag)
AddEventHandler("esx:playerLogout", onloadTag)

RegisterNetEvent("sv:loadtagforme", function ()
    if source == "" and source == nil then return end
    local src = tonumber(source)
    TriggerClientEvent("updatetag", src, AdminTags)
    -- FIX: send the LIVE on-duty list (AdminsOnDuty in server/main.lua) so
    -- overhead tags ("GROUP | Firstname Lastname") restore on resource restart.
    if type(AdminsOnDuty) == "table" then
        TriggerClientEvent("admin:updateAdmins", src, AdminsOnDuty)
    end
end)
