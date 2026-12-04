local mnw = _G.mnw_my_global
local Config = {}
Config.bLogOpen = true
Config.logPreStr = "[my_print]:"
if GetClientInfo():GetAppId() ~= 999 then
  Config.bLogOpen = false
end
Config.ScriptEventId = {OnClick = 4}
mnw:SetG("CONFIG", Config)
