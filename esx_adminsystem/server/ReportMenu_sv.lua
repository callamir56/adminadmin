local reports = {}
ESX = exports['es_extended']:getSharedObject()
local rcount = 0

local Cowldown = {}
local chats = {}

-- ======= Helpers =======
local function isAdmin(xPlayer)
    if not xPlayer or not xPlayer.getGroup then return false end
    local group = string.lower(tostring(xPlayer.getGroup()))
    for _, g in ipairs(Config.AllowAa or {}) do
        if string.lower(tostring(g)) == group then return true end
    end
    return group == "superadmin" or group == "owner"
end

local function isSuperAdmin(xPlayer)
    if not xPlayer or not xPlayer.getGroup then return false end
    local group = string.lower(tostring(xPlayer.getGroup()))
    return group == "superadmin" or group == "owner" or group == "gamemaster"
end

local function canRespond(identifier)
    for k,v in pairs(reports) do
        if v.respond.identifier == identifier then
            return false
        end
    end
    return true
end

-- ======= Commands =======
RegisterCommand('report', function(source, args)
	local xPlayer = ESX.GetPlayerFromId(source)
    for k,v in pairs(reports) do
        if v.owner.identifier == xPlayer.identifier then
            TriggerClientEvent("esx:showNotification", source, "Shoma Report Darid!")
            return
        end
    end

	if Cowldown[source] ~= nil then 
		if Cowldown[source] <= os.time() then
			TriggerClientEvent('sr_reportsystem:openMenu', source)
			Cowldown[source] = nil
		else
			TriggerClientEvent('chatMessage', source, "[System] ", {255, 0, 0}, "Shoma Be Tazegi Report Dadid ^2"..(Cowldown[source] - os.time()).." s^0 Sabr Konid")
		end
	else
		TriggerClientEvent('sr_reportsystem:openMenu', source)
	end
end) 

RegisterCommand('reports', function(source, args)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer or not isAdmin(xPlayer) then return end
    TriggerClientEvent('esx_Report:ManageReports', source, reports)
end)

RegisterCommand('ar', function(source, args)
	local xPlayer = ESX.GetPlayerFromId(source)
	if not reports[args[1]] then return end
	if isAdmin(xPlayer) then
		if xPlayer.get('aduty') then

			if not args[1] then
				TriggerClientEvent('chatMessage', source, "[ Report ] : ", {255, 0, 0}, "Shoma Dar Ghesmat ID Chizi Vared Nakardid!")
				return
			end

			if not tonumber(args[1]) then
				TriggerClientEvent('chatMessage', source, "[ Report ] : ", {255, 0, 0}, "Shoma Dar Ghesmat ID Faghat Adad Mitavanid Vared Konid!")
				return
			end

			local identifier = GetPlayerIdentifier(source)

			if not canRespond(identifier) then
				TriggerClientEvent('chatMessage', source, "[ Report ] : ", {255, 0, 0}, "Shoma Nemitavanid Be Report Digari Javab Dahid Aval Report Ghablie Khod Ra Bebandid!")
				return
			end
			local Targetid = tonumber(reports[args[1]].owner.id)
			local Target = ESX.GetPlayerFromId(Targetid)
			if Target then 
				TriggerClientEvent('chatMessage', source, "[ Report ] : ", {255, 0, 0}, "Shoma Bayad Spect Bashid Ta Betavanid Accept Konid!")
			end
	
			if reports[args[1]] then
				if reports[args[1]].status == "open" then
					local report = reports[args[1]]
					local ridentifier = report.owner.identifier
					local name = GetPlayerName(source)
					report.status = "pending"
					report.respond.name = name
					report.respond.identifier = identifier 
					chats[identifier] = ridentifier
					chats[ridentifier] = identifier
					TriggerClientEvent('chatMessage', source, "[ Report ] : ", {255, 0, 0}, " ^0Report [ ^3" .. args[1] .. "^0 ] Tavasot  ^2Shoma ^0  Ghabol Shod Jahat Takmil Kardan Report /cr^2 "..args[1])
					TriggerClientEvent('chatMessage', Target.source, "[SYSTEM]", {255, 0, 0}, "Jahat Chat Kardan Ba Admin Marbote Az ^3/rd ^0Estefade Konid")
					local xPlayers = ESX.GetPlayers()
					for i=1, #xPlayers do
						xPlayer = ESX.GetPlayerFromId(xPlayers[i])
						if isAdmin(xPlayer) and xPlayer.get('aduty') and xPlayer.source ~= source then
							TriggerClientEvent('chatMessage', xPlayer.source, "[ Report ] : ", {255, 0, 0}, " ^0Report [ ^3" .. args[1] .. "^0 ] Tavasot [ ^2" .. name .. "^0 ] Ghabol Shod!")
							TriggerEvent('DiscordBot:ToDiscord', 'acreports', xPlayer.name, "```cs\n Report : [" .. args[1] .. "]\n Tavasot : [" .. name .. "] Ghabol Shod!\n```",'user', true, _source, false)
						end
					end
				else
					TriggerClientEvent('chatMessage', source, "[ Report ] : ", {255, 0, 0}, "In Report Ghablan Tavasot Kasi Javab Dade Shode Ast!")
				end
			else
				TriggerClientEvent('chatMessage', source, "[ Report ] : ", {255, 0, 0}, "Report Mored Nazar Vojod Nadarad!")
			end
		else
			TriggerClientEvent('chatMessage', source, "[ Report ] : ", {255, 0, 0}, " ^0Shoma Nemitavanid Dar Halat ^1OffDuty ^0Az Command Haye adutyi Estefade Konid!")
		end
	else
		TriggerClientEvent('chatMessage', source, "[ Report ] : ", {255, 0, 0}, " ^0Shoma Dastresi Kafi Baraye Estefade Az In Dastor Ra Nadarid")
	end
end, false)

RegisterCommand('rd', function(source, args)
	local identifier = GetPlayerIdentifier(source)
	if chats[identifier] then
		if not args[1] then
			TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma Nemitvanid Peygham Khali Befrestid")
			return
		end
		local message = table.concat(args, " ")
		local name = GetPlayerName(source)
		local xPlayer = ESX.GetPlayerFromIdentifier(chats[identifier])
		if xPlayer then
			TriggerClientEvent('chatMessage', source, "[REPORT]", {255, 0, 0}, "^2" .. name .. ":^0 " .. message)
			TriggerEvent('DiscordBot:ToDiscord', 'report', source, "Direct Chat :" .. name .. ": " .. message,'user', true, _source, false)
			TriggerClientEvent('chatMessage', xPlayer.source, "[REPORT]", {255, 0, 0}, "^2" .. name .. ":^0 " .. message)
			TriggerEvent('DiscordBot:ToDiscord', 'report', xPlayer.source, "Direct Chat :" .. name .. ": " .. message ,'user', true, _source, false)
		else
			TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Player Mored Nazar Online Nist")
		end
	else
		TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma Hich Report Activi Nadarid")
	end
end, false)

RegisterCommand('cr', function(source, args)
	local xPlayer = ESX.GetPlayerFromId(source)

	if isAdmin(xPlayer) then
		if xPlayer.get('aduty') then
			if not args[1] then
				TriggerClientEvent('chatMessage', source, "[ Report ] : ", {255, 0, 0}, "Shoma Dar Ghesmat ID Chizi Vared Nakardid!")
				return
			end
			if not tonumber(args[1]) then
				TriggerClientEvent('chatMessage', source, "[ Report ] : ", {255, 0, 0}, "Shoma Dar Ghesmat ID Faghat Adad Mitavanid Vared Konid")
				return
			end
			if reports[args[1]] then
				local report = reports[args[1]] 
				local identifier = GetPlayerIdentifier(source)
				local ridentifier = report.owner.identifier
				local closer = GetPlayerName(source)
				chats[identifier] = nil
				chats[ridentifier] = nil
				if reports[args[1]].status == "pending" or isSuperAdmin(xPlayer) then 
					TriggerClientEvent('chatMessage', xPlayer.source, "[ Report ] : ", {255, 0, 0}, "Shoma Report ^2" .. report.owner.name .. "^0 [^3" .. report.owner.id .. "^0] Ra Bastid!")
							
					xPlayer = report.owner.id
					if xPlayer then
						TriggerClientEvent('chatMessage', xPlayer, "[ Report ] : ", {255, 0, 0}, "Report Shoma Tavasot [ ^2" .. closer .. "^0 ] Baste Shod!")
					end
					reports[args[1]] = nil
				else
					TriggerClientEvent('chatMessage', source, "[ Report ] : ", {255, 0, 0}, "Shoma Aval Bayad Report Ra Ba^1 /ar ^0bebandid!")
				end
			else
				TriggerClientEvent('chatMessage', source, "[ Report ] : ", {255, 0, 0}, "Report Mored Nazar Vojod Nadarad!")
			end
		else
			TriggerClientEvent('chatMessage', source, "[ Report ] : ", {255, 0, 0}, " ^0Shoma Nemitavanid Dar Halat ^1OffDuty ^0Az Command Haye adutyi Estefade Konid!")
		end
	else
		TriggerClientEvent('chatMessage', source, "[ Report ] : ", {255, 0, 0}, " ^0Shoma Dastresi Kafi Baraye Estefade Az In Dastor Ra Nadarid")
	end
end, false)

RegisterServerEvent('esx_Report:Pending', function(v, ped)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer or not isAdmin(xPlayer) then
        TriggerClientEvent('esx_Report:closemenu', source)
        return
    end
    if not xPlayer.get('aduty') then
        TriggerClientEvent('chatMessage', source, "[ Report ] : ", {255, 0, 0}, " ^0Shoma Nemitavanid Dar Halat ^1OffDuty ^0Az Command Haye adutyi Estefade Konid!")
        TriggerClientEvent('esx_Report:closemenu', source)
        return
    end

    local report = reports[v]
    if not report then
        TriggerClientEvent('esx_Report:closemenu', source)
        return
    end

    local name = GetPlayerName(source)

    if report.owner.id == source then
        TriggerClientEvent('chatMessage', source, "[ Report ] : ", {255, 0, 0}, "Shoma Nemitavanid Be Report Khod Javab Dahid")
        TriggerClientEvent('esx_Report:closemenu', source)
        return
    end

    report.status = "pending"
    report.respond.name = name
    report.respond.identifier = GetPlayerIdentifier(source)

    TriggerClientEvent('chatMessage', xPlayer.source, "[ Report ] : ", {255, 0, 0}, "Shoma Report ^2" .. report.owner.name .. "^0 [^3" .. report.owner.id .. "^0] Ra Ghabol Kardid!")

    local owner = ESX.GetPlayerFromId(report.owner.id)
    if owner then
        TriggerClientEvent('chatMessage', owner.source, "[ Report ] : ", {255, 0, 0}, "Report Shoma Tavasot [ ^2" .. name .. "^0 ] Ghabol Shod!")
    end

    TriggerClientEvent('esx_Report:spectate', source, report.owner.id)

    local xPlayers = ESX.GetPlayers()
    for i = 1, #xPlayers do
        local p = ESX.GetPlayerFromId(xPlayers[i])
        if p and isAdmin(p) and p.get('aduty') and p.source ~= source then
            TriggerClientEvent('chatMessage', p.source, "[ Report ] : ", {255, 0, 0}, " ^0Report [ ^3" .. v .. "^0 ] Tavasot [ ^2" .. name .. "^0 ] Ghabol Shod!")
        end
    end
end)

RegisterServerEvent('esx_Report:CreateReport', function(typee, text)
    local id = source
    local name = GetPlayerName(id)
    local xPlayer = ESX.GetPlayerFromId(id)
    if not xPlayer or not xPlayer.identifier then return end

    text = type(text) == "string" and string.sub(text, 1, 200) or ""
    typee = type(typee) == "string" and string.sub(typee, 1, 60) or "More"

    rcount = source
    reports[tostring(rcount)] = {
        owner = {
            identifier = xPlayer.identifier,
            name = name,
            id = source,
        },
        respond = {
            name = "none",
            identifier = "none"
        },
        category = typee,
        ID = source,
        Detail = text,
        status = "open",
        time = os.time()
    }
    Cowldown[id] = os.time() + 300

    local xPlayers = ESX.GetPlayers()
    for i = 1, #xPlayers do
        local admin = ESX.GetPlayerFromId(xPlayers[i])
        if isAdmin(admin) then
            if typee ~= 'More' then
                TriggerClientEvent('chat:addMessage', admin.source, {
                    args = {"^1[System]: ^0New Report: ^2" .. name .. "^0(^3" .. id .. "^0) : ^0(^1" .. typee .. "^0)"}
                })
            else
                TriggerClientEvent('chat:addMessage', admin.source, {
                    args = {"^1[System]: ^0New Report: ^2 " .. name .. "^0(^3" .. id .. "^0) : ^0(^1" .. text .. "^0)"}
                })
            end
        end
    end
end)
