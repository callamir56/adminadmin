
AdminTags = {}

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

    if type(AdminsOnDuty) == "table" then
        TriggerClientEvent("admin:updateAdmins", src, AdminsOnDuty)
    end
end)
