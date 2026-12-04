local ActivityBaseManager = Class("ActivityBaseManager")

function ActivityBaseManager:Init()
end

function ActivityBaseManager:GameBackToUI()
  if self.backUI_ID then
    global_jump_ui(self.backUI_ID)
    self.backUI_ID = nil
  end
end

function ActivityBaseManager:SetBackUI(UI_ID)
  self.backUI_ID = UI_ID
end

function ActivityBaseManager:OnEnterWorld()
end

function ActivityBaseManager:InitUI()
end

function ActivityBaseManager:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function ActivityBaseManager:ReqConfig(callback)
end

function ActivityBaseManager:ResConfig(ret, callback)
end

function GlobalCanlenrCallback(code, type)
  if code == 0 then
    ShowGameTips(GetS(102065))
    return
  end
end

function ActivityBaseManager:reqMission(act_type, mission_type, param, call_back)
  local s1 = http_getS1()
  local act = act_type or "share_exchange_status"
  local mission = mission_type or "douluodalu"
  local url = string.format("%sminiw/mission?act=%s&mission_type=%s&%s", g_http_root, act, mission, s1)
  if param then
    for key, value in pairs(param) do
      url = url .. "&" .. key .. "=" .. tostring(value)
    end
  end
  ns_http.func.rpc(url, call_back, nil, nil, true)
end

function ActivityBaseManager:ReqMissionLuaConfig(call_back)
  local file_name_, download_ = getLuaConfigFileInfo("mission")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.mission, call_back, "cdn")
end
