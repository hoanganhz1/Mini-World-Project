local ComeBackSysConfig = Class("ComeBackSysConfig")
local instance

function ComeBackSysConfig:GetInst()
  if instance == nil then
    instance = ClassList.ComeBackSysConfig.instance()
  end
  return instance
end

function ComeBackSysConfig:Init()
  self.serverCfg = {}
  self.EventDef = {
    "comeback_status",
    "comeback_active",
    "forbid_task",
    "task_sign",
    "task_login",
    "task_relogin",
    "forbid_online_report",
    "forbid_waterfriend_report",
    "forbid_inviteonline_report"
  }
end

function ComeBackSysConfig:ResetCfg()
  self.serverCfg = {}
end

function ComeBackSysConfig:GetCfgByKey(key)
  return self.serverCfg[key]
end

function ComeBackSysConfig:SetCfgByKey(key, value)
  self.serverCfg[key] = value
end

function ComeBackSysConfig:InitComeBackStatus(status)
  local def = self.EventDef
  local num, temp = 1, 0
  for i = 1, #def do
    temp = LuaInterface:band(status, num)
    DebugMissionLog("\229\155\158\230\181\129-\230\151\167\229\155\158\230\181\129\228\189\141\230\147\141\228\189\156:", def[i], temp, num)
    self:SetCfgByKey(def[i], temp == num)
    num = LuaInterface:lshift(num, 1)
  end
  local oldcomeback_status = self:GetCfgByKey("comeback_status")
  DebugMissionLog("\229\155\158\230\181\129-\230\151\167\229\155\158\230\181\129\232\142\183\229\143\150\231\138\182\230\128\129[ComeBackSysConfig:InitComeBackStatus]status:" .. status .. ",oldcomeback_status:", oldcomeback_status)
end

function ComeBackSysConfig:InitComeBackLeaveDays(interval)
  self:SetCfgByKey("leavedays", interval)
end

function ComeBackSysConfig:InitComeBackShowDays(interval)
  self:SetCfgByKey("showdays", interval)
  GetInst("UIManager"):GetCtrl("ComeBackEntrance"):RefreshPanelTimer()
end

function ComeBackSysConfig:SetAdventurePanelRefreshState(status)
  self:SetCfgByKey("adventurepanel_refresh", status)
end

function ComeBackSysConfig:SetRecordPanelRefreshState(status)
  self:SetCfgByKey("recordpanel_refresh", status)
end

function ComeBackSysConfig:RequestEvent(event)
  local function back_event_callback(ret)
    if ret and ret.ret == 0 then
      self:InitComeBackStatus(ret.msg.status)
      
      self:SetAdventurePanelRefreshState(true)
    end
  end
  
  local platform = GetClientInfo():getPlatform()
  local ver = GetClientInfo():GetClientVersionStr()
  local apiid = GetClientInfo():GetAppId()
  local country = get_game_country() or "nil"
  local s1 = http_getS1()
  local param = string.format("%s&p=%s&a=%s&v=%s&c=%s", s1, platform, apiid, ver, country)
  local cf_url = string.format("%sminiw/mission?act=back_event&event=%d&%s", g_http_root, event, param)
  ns_http.func.rpc(cf_url, back_event_callback, nil, nil, true)
end

function ComeBackSysConfig:IsNeedReportEvent(event)
  local def = self.EventDef
  if not self:GetCfgByKey(def[1]) or self:GetCfgByKey(def[3]) or self:GetCfgByKey(def[event + 3]) then
    return false
  end
  return true
end

function ComeBackSysConfig:SetSwitchAccountStatus(status)
  self:SetCfgByKey("switchaccount", status)
end
