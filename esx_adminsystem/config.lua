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
-- Canonical ESX groups, ordered from lowest to highest staff rank.
-- The numeric order corresponds to the requested rank list: verify1 = 1,
-- verify2 = 2, ... founder = 22. Keep `user` as the non-staff baseline.
local AdminRanks = {
    "verify1", "verify2", "helper", "supporter", "admin", "headadmin",
    "moderator", "administrator", "director", "coordinator", "gangmanager",
    "factionmanager", "manager", "perm14", "perm15", "perm16", "perm17",
    "perm18", "perm19", "servermanager", "generalmanager", "founder"
}

Config.AllowAa = AdminRanks
Config.GroupHierarchy = { "user" }
Config.AllowedSetGroups = { "user" }
for _, group in ipairs(AdminRanks) do
    Config.GroupHierarchy[#Config.GroupHierarchy + 1] = group
    Config.AllowedSetGroups[#Config.AllowedSetGroups + 1] = group
end

-- OPTIONAL extra layer of security for /addadmin.
-- Add full identifiers here to restrict use to specific owners. Empty means
-- the founder rank is sufficient.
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
