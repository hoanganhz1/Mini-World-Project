g_HttpMergeData = {}
local header = "Content-Type: application/json;charset=utf-8"
local httpMergeType = {
  Mission = {
    {
      Key = "hw_mission_status",
      Param = {}
    },
    {
      Key = "nationalday_get_task_status",
      Param = {}
    },
    {
      Key = "hw_twoback_get_task_status",
      Param = {}
    },
    {
      Key = "baoku_main",
      Param = {}
    }
  },
  Skin = {
    {
      Key = "get_cus_motion_file_list",
      Param = {}
    },
    {
      Key = "get_custom_motion_seat_config",
      Param = {}
    },
    {
      Key = "get_custom_motion_list",
      Param = {}
    },
    {
      Key = "get_custom_motion_seat",
      Param = {}
    }
  },
  Group = {
    {
      Key = "query_user_groups",
      Param = {}
    },
    {
      Key = "query_user_groups_apply_list",
      Param = {}
    },
    {
      Key = "query_user_groups_quit_list",
      Param = {}
    }
  },
  Map = {
    {
      Key = "get_map_config",
      Param = {}
    },
    {
      Key = "getCollectList",
      Param = {"uin"}
    },
    {
      Key = "search_user_maps",
      Param = {"uin"}
    },
    {
      Key = "get_archive_info",
      Param = {}
    },
    {
      Key = "get_black_map_list",
      Param = {}
    }
  },
  BattlePass = {
    {
      Key = "get_task_statusinfo",
      Param = {}
    },
    {
      Key = "get_season_info",
      Param = {}
    }
  },
  PhpCmd = {
    {
      Key = "get_abtest_hit",
      Param = {}
    },
    {
      Key = "get_user_biaoqian",
      Param = {}
    },
    {
      Key = "get_fruit_noti_1",
      Param = {}
    },
    {
      Key = "get_fruit_noti_2",
      Param = {}
    }
  }
}

function GetMergeCommonParam()
  local common_param = {}
  local country = get_game_country() or "CN"
  local uin = AccountManager:getUin() or get_default_uin()
  local s2, s2t, s2tpure = get_login_sign2()
  local now_ = os.time()
  local md5 = gFunc_getmd5(now_ .. s2 .. uin)
  common_param.uin = uin
  common_param.country = country
  common_param.lang = get_game_lang()
  common_param.ver = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion())
  common_param.time = now_
  common_param.apiid = GetClientInfo():getApiId()
  common_param.utc_offset = GameZoneCsv:getTimeZone(string.upper(country))
  common_param.auth = md5
  common_param.s2t = s2t
  return common_param
end

function ReqPhpCmd()
  local url = mapservice.getserver() .. "/miniw/php_cmd?proxy=ma_init"
  local postdata = {}
  postdata.common_param = GetMergeCommonParam()
  postdata.actions = {}
  postdata.actions.get_abtest_hit = {}
  postdata.actions.get_user_biaoqian = {}
  postdata.actions.get_fruit_noti_1 = {pos = 1}
  postdata.actions.get_fruit_noti_2 = {pos = 2}
  
  local function callback(retstr)
    local ret = JSON:decode(retstr)
    if ret and ret.code == 0 then
      local curtime = os.time()
      if ret.data and next(ret.data) then
        for k, v in ipairs(httpMergeType.PhpCmd) do
          if ret.data[v.Key] then
            g_HttpMergeData[v.Key] = {}
            g_HttpMergeData[v.Key].data = ret.data[v.Key]
            g_HttpMergeData[v.Key].time = curtime
          end
        end
      end
    end
  end
  
  local jsonstr = JSON:encode(postdata)
  ns_http.func.rpc_do_http_post(url, callback, nil, jsonstr, header)
end

function ReqGroup()
  local _server = friendservice.getgroupserver()
  local url = _server .. "/miniw/group?proxy=group_init"
  local postdata = {}
  postdata.common_param = GetMergeCommonParam()
  postdata.common_param.log = "null"
  postdata.common_param.json = 1
  postdata.actions = {}
  postdata.actions.query_user_groups = {}
  postdata.actions.query_user_groups_apply_list = {}
  postdata.actions.query_user_groups_quit_list = {}
  
  local function callback(retstr)
    local ret = JSON:decode(retstr)
    if ret and ret.code == 0 and ret.data and next(ret.data) then
      local curtime = os.time()
      for k, v in ipairs(httpMergeType.Group) do
        if ret.data[v.Key] then
          g_HttpMergeData[v.Key] = {}
          g_HttpMergeData[v.Key].data = ret.data[v.Key]
          g_HttpMergeData[v.Key].time = curtime
        end
      end
    end
  end
  
  local header = "Content-Type: application/json;charset=utf-8"
  local jsonstr = JSON:encode(postdata)
  ns_http.func.rpc_do_http_post(url, callback, nil, jsonstr, header)
end

function ReqBattlePass()
  local url = g_http_common .. "/miniw/battlepass/?proxy=battlepass_init"
  local postdata = {}
  postdata.common_param = GetMergeCommonParam()
  postdata.actions = {}
  postdata.actions.get_task_statusinfo = {}
  postdata.actions.get_season_info = {}
  
  local function callback(retstr)
    local ret = JSON:decode(retstr)
    if ret and ret.code == 0 and ret.data and next(ret.data) then
      local curtime = os.time()
      for k, v in ipairs(httpMergeType.BattlePass) do
        if ret.data[v.Key] then
          g_HttpMergeData[v.Key] = {}
          g_HttpMergeData[v.Key].data = ret.data[v.Key]
          g_HttpMergeData[v.Key].time = curtime
        end
      end
    end
  end
  
  local header = "Content-Type: application/json;charset=utf-8"
  local jsonstr = JSON:encode(postdata)
  ns_http.func.rpc_do_http_post(url, callback, nil, jsonstr, header)
end

function ReqMap()
  local _server = mapservice.getserver()
  local url = _server .. "/miniw/map/?proxy=map_init"
  local postdata = {}
  local uin = AccountManager:getUin() or get_default_uin()
  postdata.common_param = GetMergeCommonParam()
  postdata.actions = {}
  postdata.actions.get_map_config = {}
  postdata.actions.getCollectList = {op_uin = uin}
  postdata.actions.search_user_maps = {op_uin = uin}
  postdata.actions.get_archive_info = {}
  postdata.actions.get_black_map_list = {}
  
  local function callback(retstr)
    local ret = JSON:decode(retstr)
    if ret and ret.code == 0 and ret.data and next(ret.data) then
      local curtime = os.time()
      for k, v in ipairs(httpMergeType.Map) do
        if ret.data[v.Key] then
          g_HttpMergeData[v.Key] = {}
          if next(v.Param) then
            g_HttpMergeData[v.Key][uin] = {}
            g_HttpMergeData[v.Key][uin].data = ret.data[v.Key]
            g_HttpMergeData[v.Key][uin].time = curtime
          else
            g_HttpMergeData[v.Key].data = ret.data[v.Key]
            g_HttpMergeData[v.Key].time = curtime
          end
        end
      end
    end
  end
  
  local jsonstr = JSON:encode(postdata)
  ns_http.func.rpc_do_http_post(url, callback, nil, jsonstr, header)
end

function ReqMission()
  local url = mapservice.getserver() .. "/miniw/mission?proxy=mission_init"
  local postdata = {}
  postdata.common_param = GetMergeCommonParam()
  postdata.actions = {}
  postdata.actions.hw_mission_status = {}
  postdata.actions.nationalday_get_task_status = {}
  postdata.actions.hw_twoback_get_task_status = {}
  postdata.actions.baoku_main = {}
  
  local function callback(retstr)
    local ret = JSON:decode(retstr)
    if ret and ret.code == 0 then
      if ret.data and next(ret.data) then
        local curtime = os.time()
        for k, v in ipairs(httpMergeType.Mission) do
          if ret.data[v.Key] then
            g_HttpMergeData[v.Key] = {}
            g_HttpMergeData[v.Key].data = ret.data[v.Key]
            g_HttpMergeData[v.Key].time = curtime
            DebugMissionLog("\229\144\136\229\185\182http ReqMission\232\175\183\230\177\130 key=", v.Key, ",data is not nil")
          else
            DebugMissionLog("\229\144\136\229\185\182http ReqMission\232\175\183\230\177\130 key=", v.Key, ",data is nil")
          end
        end
      else
        DebugMissionLog("\229\144\136\229\185\182http ReqMission\232\175\183\230\177\130 ret.data\230\149\176\230\141\174\230\156\137\232\175\175")
      end
    end
  end
  
  local jsonstr = JSON:encode(postdata)
  DebugMissionLog("\229\144\136\229\185\182http ReqMission\232\175\183\230\177\130 url=", url, ",postdata=", postdata)
  ns_http.func.rpc_do_http_post(url, callback, nil, jsonstr, header)
end

function ReqSkin()
  local url = g_http_root_map .. "/miniw/skin/?proxy=skin_init"
  local postdata = {}
  postdata.common_param = GetMergeCommonParam()
  postdata.actions = {}
  postdata.actions.get_cus_motion_file_list = {}
  postdata.actions.get_custom_motion_seat_config = {}
  postdata.actions.get_custom_motion_list = {}
  postdata.actions.get_custom_motion_seat = {}
  
  local function callback(retstr)
    local ret = JSON:decode(retstr)
    if ret and ret.code == 0 and ret.data and next(ret.data) then
      local curtime = os.time()
      for k, v in ipairs(httpMergeType.Skin) do
        if ret.data[v.Key] then
          g_HttpMergeData[v.Key] = {}
          g_HttpMergeData[v.Key].data = ret.data[v.Key]
          g_HttpMergeData[v.Key].time = curtime
        end
      end
    end
  end
  
  local jsonstr = JSON:encode(postdata)
  ns_http.func.rpc_do_http_post(url, callback, nil, jsonstr, header)
end

function ReqAllMergeHttp()
  ReqMission()
  ReqGroup()
  ReqSkin()
  ReqMap()
  ReqBattlePass()
  ReqPhpCmd()
end

function CheckTbTimeOut(tb, time)
  if type(tb) == "table" then
    if tb.time then
      local distime = time - tb.time
      if 300 <= distime then
        tb = {}
      end
    else
      for key, value in pairs(tb) do
        CheckTbTimeOut(value, time)
      end
    end
  end
end

function CheckMergeHttpTimeOut()
  local curtime = os.time()
  for key, value in pairs(g_HttpMergeData) do
    CheckTbTimeOut(value, curtime)
  end
end
