Config = {}
Config.Locale = "en"
Config.AdminLogging = true

-- ============================================================
-- DISCORD WEBHOOK — webhook دیسکوردت را همین‌جا بگذار:
-- (برای لاگ تمام اکشن‌های ادمین + جزئیات کامل: استیم، رنک، گروپ، هدف)
Config.DiscordWebhook = "https://discord.com/api/webhooks/1524451517141352458/pHZOuXYSYpMYaGIdNbf-Q7OKtj5njEn-AP1nD1WZk_kizvdINgwaxEejyaF0e09Igweq"
-- ============================================================
-- (legacy) still used as fallback when Config.DiscordWebhook is empty:
Config.AdminLogWebhook = "https://discord.com/api/webhooks/1524451517141352458/pHZOuXYSYpMYaGIdNbf-Q7OKtj5njEn-AP1nD1WZk_kizvdINgwaxEejyaF0e09Igweq"

-- OPTIONAL: separate Discord webhook per command.
-- Every admin command is logged with its own detailed embed. By default all
-- commands go to Config.AdminLogWebhook above. To send a specific command to
-- its own channel, add it here with its own webhook URL. Example:
Config.CommandLogs = {
     ["goto"]    = "https://discord.com/api/webhooks/1537577494981386270/2yxVwDpO_z3FWSIq3TYXIZsKrX8QmRp_9dsMG_o0CCZgYAQ5JJH27yxCjyfD-GvtQTVf",
     ["bring"]   = "https://discord.com/api/webhooks/1537577491810754570/I8tZTgZ8ih0QHMic2hcXo23mPIdDXX0BPuiEgNDBjINO_ihH-sPxTGwYcRU7YuedkZQc",
--     ["kick"]    = "https://discord.com/api/webhooks/...",
--     ["setjob"]  = "https://discord.com/api/webhooks/...",
--     ["setmoney"] = "https://discord.com/api/webhooks/...",
 }

-- Console + database logging (on top of the Discord webhook above).
-- DB rows go into the shared `prp_admin_logs` table (created automatically).
Config.AdminLogConsole = true
Config.AdminLogDB = true
Config.RequireAdminDuty = true

-- How far (in game meters) a player can be from an on-duty admin in order
-- to see their overhead tag ("GROUP | Firstname Lastname").
Config.TagVisibleDistance = 30.0
Config.AllowAa = {
    "helper",
    "seniorhelper",
    "headhelper",
    "admin",
    "senioradmin",
    "headadmin",
    "developer",
    "management",
    "gamemaster"
}

-- Linear group hierarchy (lowest -> highest).
-- Used for server-side permission checks. A player can use any command whose
-- lowest required rank is at or below their own rank, so giving someone a rank
-- with /setgroup immediately unlocks that rank's commands (no license in
-- server.cfg needed).
Config.GroupHierarchy = {
    "user",
    "helper",
    "seniorhelper",
    "headhelper",
    "admin",
    "senioradmin",
    "headadmin",
    "developer",
    "management",
    "gamemaster"
}

-- Groups that /setgroup is allowed to assign.
-- Whitelisting here blocks privilege escalation to unknown groups (superadmin, etc.).
Config.AllowedSetGroups = {
    "user",
    "helper",
    "seniorhelper",
    "headhelper",
    "admin",
    "senioradmin",
    "headadmin",
    "developer",
    "management",
    "gamemaster"
}

-- OPTIONAL extra layer of security for /setgroup.
-- If you fill this with FULL identifiers (e.g. "license:xxxx", "steam:xxxx",
-- "discord:xxxx"), only those players can run /setgroup, even if their ESX
-- group is the top rank ("gamemaster"). Leave it empty ({}) to rely on the
-- top rank only.
Config.OwnerIdentifiers = {}

Config_RPS = {
    ReportCats = {
        {"REPORT_COMBAT_LOGOUT", "Combat Logout"},
        {"REPORT_KOS", "K.O.S"},
        {"REPORT_NCZ_SAFEZONE", "N.C.Z & Safe Zone"},
        {"REPORT_POWER_GAMING", "Power Gaming"},
        {"REPORT_COP_BAITING", "Cop Baiting"},
        {"REPORT_HARASSMENT", "Harassment"},
        {"REPORT_OOC_INSULT", "OOC Insult"},
        {"REPORT_MERCY_KILLING", "Mercy Killing"},
        {"REPORT_VDM", "VDM"},
        {"REPORT_ROBBERY_RULES", "Ghavanin Serghat"},
        {"REPORT_FEAR_RP", "Fear Rp"},
        {"REPORT_SEARCH", "Search"},
        {"REPORT_META_GAMING", "Meta Gaming"},
        {"REPORT_MIX_IC_OOC", "MIX IC OOC"},
        {"REPORT_FAHASHI", "Fahashi"},
        {"REPORT_BUG_GLITCH", "Bug & Glitch"},
        {"REPORT_MORE", "More"},
    }
}
