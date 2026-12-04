local CJson = require("cjson")

local function initConstData()
  if type(LuaInterface.get_lua_const) == "function" then
    if LuaConstants and LuaConstants.load then
      LuaConstants:load()
      return
    end
    local t = loadwwwcache("res.const")
    local c = LuaInterface:get_lua_const()
    if t and c then
      for k, v in pairs(t) do
        if type(v) ~= "table" and c[k] ~= nil then
          c[k] = v
        end
      end
      gFunc_SLOG("cloudServerHost initConstData success ")
    else
      gFunc_SLOG("cloudServerHost initConstData failed, no t or c")
    end
  else
    gFunc_SLOG("cloudServerHost initConstData failed, not get_lua_const")
  end
end

local NeedWWWConfigBeforeLoad
tbServerGlobalData = {mapserver = nil}

function IsServerConfigOk()
  if not NeedWWWConfigBeforeLoad then
    NeedWWWConfigBeforeLoad = {trigger_config = 1}
    if get_game_env() >= 10 then
      NeedWWWConfigBeforeLoad.trigger_config_ex = 1
    end
  end
  for k, v in pairs(NeedWWWConfigBeforeLoad) do
    if not WWWConfigLoaded[k] then
      return false
    end
  end
  return true
end

function CheckCanServerCmd(uin)
  for i, value in ipairs(ServerGMUin) do
    if value == uin then
      return true
    end
  end
  return false
end

local function GetConfigInfoData()
  threadpool:work(function()
    WWW_get_cf_info_first()
    local count = 0
    while true do
      threadpool:wait(0.5)
      count = count + 0.5
      if 5 < count or ns_data.info_update_finished then
        break
      end
    end
    WWW_miniui_trigger_config()
    WWW_file_rent_advert_config()
    WWW_file_business_weapon_config()
    WWW_file_business_weapon_config()
    WWW_file_version_server()
    WWW_file_cloud_server()
  end)
end

function WWW_file_version_callback_server(ret)
  WWWConfigLoaded.version = true
  if type(ret) == "table" then
    ns_version = ret or {}
  end
end

function WWW_file_version_server()
  local file_name_, download_ = getLuaConfigFileInfo("version")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.version, WWW_file_version_callback_server, "cdn")
end

local function GetPassportInformation()
  local worldDesc = AccountManager:getCurWorldDesc()
  Log("GetPassportInformation")
  if worldDesc then
    Log("GetPassportInformation worldname, owneruin, realowneruin\239\188\140passportflag" .. worldDesc.worldname .. worldDesc.owneruin .. worldDesc.realowneruin .. worldDesc.passportflag)
    CheckPassPortInfo(worldDesc)
  end
end

local function cloudServerHostLoad()
  initConstData()
  InitServerUrls()
  GetConfigInfoData()
  GetPassportInformation()
end

function getServerToken(cmd_)
  local time_ = os.time()
  local token_ = gFunc_getmd5("1000#LY1006#" .. time_ .. "#" .. cmd_ .. "#")
  local full_auth = "&uin=1000" .. "&time=" .. time_ .. "&token=" .. token_
  return full_auth
end

local account_def = loadwwwcache("account_def")

function cloudServerReloadAccountDef()
  account_def = loadwwwcache("account_def", true)
end

function urlEncode(s)
  s = string.gsub(s, "([^%w%.%- _])", function(c)
    return string.format("%%%02X", string.byte(c))
  end)
  return string.gsub(s, " ", "+")
end

function getCloudMapServerAddr()
  if tbServerGlobalData.mapserver then
    return tbServerGlobalData.mapserver
  end
  if zmqMgr_ and zmqMgr_.GetServiceAddr then
    local ip1_ = ""
    local port1_ = 100
    local ret_, ip_, port_ = zmqMgr_:GetServiceAddr("mapserver.tcp.miniw.env" + get_game_env(), ip1_, port1_)
    print("mapserver.tcp.miniw.env", ret_, ip_, port_)
    if ret_ == 0 then
      tbServerGlobalData.mapserver = "http://" .. ip_ .. ":" .. port_
    end
  end
  return tbServerGlobalData.mapserver
end

function uploadModInfos(mapid, mod_info_str)
  if mapid and mod_info_str then
    local mapserverUrl = getCloudMapServerAddr()
    print("mapserver addr", tostring(mapserverUrl))
    if mapserverUrl then
      local url = mapserverUrl .. "/v1/map/set_mod_info"
      local bodydata = "aid=" .. mapid .. "&mod_info=" .. urlEncode(mod_info_str)
      ns_http.func.rpc_do_http_post(url, nil, nil, bodydata)
    end
  end
end

function cloudServerGetSkincostdef()
  return account_def.SkinCostDef
end

function OnChangeNumOfPlayers(playerNum)
end

function ReqCurUseAchieveByUin(uin)
end

function BattleCountDown(code, isrocket)
end

return cloudServerHostLoad
