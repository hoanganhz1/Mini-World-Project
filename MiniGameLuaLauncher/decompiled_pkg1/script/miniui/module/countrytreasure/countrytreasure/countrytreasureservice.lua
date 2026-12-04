local countryTreasureService = Class("countryTreasureService")
local instance

function countryTreasureService:GetInst()
  if instance == nil then
    instance = ClassList.countryTreasureService.instance()
  end
  return instance
end

function countryTreasureService:getRequireUrl(act, param, disable_param_key)
  local web = mapservice.getserver() .. "/miniw/mission"
  local url = string.format("%s?act=%s", web, act or "")
  local uin_ = AccountManager:getUin() or get_default_uin()
  local default_param = {uin = uin_}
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
  print("[countryTreasureService:getRequireUrl] url:", url)
  return url
end

function countryTreasureService:ReqMissionLuaConfig(call_back)
  local file_name_, download_ = getLuaConfigFileInfo("mission")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.mission, call_back, "cdn")
end
