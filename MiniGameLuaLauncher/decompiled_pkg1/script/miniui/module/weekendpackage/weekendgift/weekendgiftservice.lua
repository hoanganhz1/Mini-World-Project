local WeekendGiftService = Class("WeekendGiftService")
local instance

function WeekendGiftService:GetInst()
  if instance == nil then
    instance = ClassList.WeekendGiftService.instance()
  end
  return instance
end

function WeekendGiftService:getRequireUrl(act, param, disable_param_key)
  DebugWeekendGiftPrint("universe [WeekendGiftService:getRequireUrl] url:", url)
  local web = mapservice.getserver() .. "/miniw/mission"
  local url = string.format("%s?act=%s", web, act or "")
  local uin_ = AccountManager:getUin() or get_default_uin()
  local default_param = {
    uin = uin_,
    lang = get_game_lang(),
    timezone = GetInst("WeekendPackagev2DataManager"):GetTimeZone()
  }
  if activity_Time_limited_gift_time then
    default_param.servertime = activity_Time_limited_gift_time
  end
  if activity_Time_limited_gift_zone then
    default_param.timezone = activity_Time_limited_gift_zone
  end
  DebugWeekendGiftPrint("getRequireUrl uin ", default_param.uin)
  DebugWeekendGiftPrint("getRequireUrl lang ", default_param.lang)
  DebugWeekendGiftPrint("getRequireUrl timezone ", default_param.timezone)
  for k, v in pairs(default_param) do
    if not disable_param_key or not disable_param_key[k] then
      url = url .. "&" .. k .. "=" .. v
    end
  end
  if param then
    for key, value in pairs(param) do
      url = url .. "&" .. key .. "=" .. ns_http.func.url_encode(value)
    end
  end
  url = url .. "&" .. http_getS1(true)
  DebugWeekendGiftPrint("[WeekendGiftService:getRequireUrl] url:", url)
  return url
end

function WeekendGiftService:ReqWeekendConfig(param, call_back)
  local file_name_, download_ = getLuaConfigFileInfo("mission")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.mission, call_back, "cdn")
end
