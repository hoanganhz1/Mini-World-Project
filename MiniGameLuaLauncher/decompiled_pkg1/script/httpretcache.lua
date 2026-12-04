HttpRetCache = {}
HttpRetCacheisObject = {
  __tostring = function()
    return "JSON object"
  end
}
HttpRetCacheisObject.__index = HttpRetCacheisObject
HttpRetCache.func = {
  newArray = function(tbl)
    return setmetatable(tbl or {}, HttpRetCacheisObject)
  end,
  initServiceAct = function(service_, act_)
    local service_act = HttpRetCache.func.service_act
    if service_act[service_] and service_act[service_][act_] then
      return service_act[service_]
    end
    return nil
  end,
  onGetHttpResult = function(ret, userdata)
    print("jackdebug: onGetHttpResult")
    if not userdata then
      return
    end
    local t_ = userdata.httpretcache
    if not (t_ and t_[1]) or not t_[2] then
      return
    end
    print("jackdebug: onGetHttpResult:" .. t_[2])
    if not HttpRetCache[t_[1]] then
      HttpRetCache[t_[1]] = {}
    end
    HttpRetCache[t_[1]][t_[2]] = ret
    if t_[3] then
      userdata.httpretcache = nil
      t_[3](ret, userdata)
    end
  end,
  queryHttpResultCache = function(service, act)
    if HttpRetCache[service] and HttpRetCache[service][act] then
      return HttpRetCache[service][act]
    end
    return nil
  end,
  rpc = function(service, act, url_, callback_, user_data_, pri_, sec_, bNoAddParam)
    print("jackdebug: httpRetCache.lua: url = " .. url_)
    if HttpRetCache[service] and HttpRetCache[service][act] then
      local ret_ = HttpRetCache[service][act]
      callback_(ret_, userdata)
    end
    user_data_ = user_data_ or {}
    user_data_.httpretcache = {
      service,
      act,
      callback_
    }
    ns_http.func.rpc(url_, HttpRetCache.func.onGetHttpResult, user_data_, pri_, sec_, bNoAddParam)
  end,
  onPostHttpResult = function(ret, userdata)
    if not userdata then
      print("jackdebug: onPostHttpResult no userdata")
      return
    end
    if not ret then
      print("jackdebug: onPostHttpResult no ret")
      return
    end
    print("jackdebug: onPostHttpResult, ret = " .. ret)
    local ret_table = JSON:decode(ret)
    if not HttpRetCache[userdata.ori_service] then
      HttpRetCache[userdata.ori_service] = {}
    end
    if ret_table and ret_table.code == 0 and ret_table.data then
      for k, v in pairs(ret_table.data) do
        HttpRetCache[userdata.ori_service][k] = v
        print("jackdebug: onPostHttpResult, save cache " .. userdata.ori_service .. ", act = " .. k)
      end
    end
    local ori_act = userdata.ori_act
    local ori_callback = userdata.ori_callback
    local ori_service = userdata.ori_service
    local ori_userdata = userdata.ori_userdata
    local ori_ret_ = HttpRetCache[ori_service][ori_act]
    if ori_ret_ and ori_callback then
      ori_callback(ori_ret_, ori_userdata)
    end
    if HttpRetCache.func.service_hold_callback[service] then
      local t_ = HttpRetCache.func.service_hold_callback[service]
      if t_.hold_callback then
        for _, v in ipairs(t_.hold_callback) do
          print("jackdebug: cache hit, call hold callback " .. v.act)
          v.callback(v.user_data)
        end
      end
      t_ = {}
    end
  end,
  add_common_post_data = function(post_)
    local s2, s2t, pure_s2t = get_login_sign()
    local now_ = getServerTime()
    local uin_ = AccountManager:getUin() or get_default_uin()
    local md5_ = gFunc_getmd5(now_ .. s2 .. uin_)
    local apiid_ = GetClientInfo():getApiId() or "nil"
    local ver_ = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) or "nil"
    local lang_ = get_game_lang() or "nil"
    local cnty_ = get_game_country() or "nil"
    local channel_id = isEducationalVersion and (GetClientInfo():getChannelId() or 0) or 0
    local production_id = isEducationalVersion and (GetClientInfo():getProductionId() or 0) or 0
    local createTime_ = AccountFBData:getInstance():getAccountCreateTime()
    post_.common_param = {
      uin = uin_,
      createTime = createTime_,
      apiid = apiid_,
      ver = ver_,
      lang = lang_,
      country = cnty_,
      time = now_,
      md5 = md5_,
      s2t = pure_s2t,
      channel_id = channel_id,
      production_id = production_id,
      auth = md5_
    }
  end,
  rpc_do_http_post = function(service, act_, url_, callback_, user_data_, post_, header_, setHttps_, addcomm_callback_)
    if HttpRetCache[service] and HttpRetCache[service][act_] then
      local ret_ = HttpRetCache[service][act_]
      print("jackdebug, rpc_do_http_post, cache hit:" .. service .. " : " .. act_)
      if callback_ then
        callback_(ret_, userdata)
      end
      return
    end
    if not ifNetworkStateOK() then
      if callback_ then
        callback_()
      end
      return
    end
    if not HttpRetCache.func.service_hold_callback[service] then
      HttpRetCache.func.service_hold_callback[service] = {}
    end
    local t_ = HttpRetCache.func.service_hold_callback[service]
    local now_ = os.time()
    if t_.start_time and now_ - t_.start_time < 10 then
      if not t_.hold_callback then
        t_.hold_callback = {}
      end
      table.insert(t_.hold_callback, {
        act = act_,
        callback = callback,
        user_data = user_data_
      })
      return
    end
    t_.start_time = now_
    if type(pri_) ~= "number" then
      pri_ = pri_ and 1 or 0
    end
    post_ = post_ or {}
    HttpRetCache.func.add_common_post_data(post_)
    if addcomm_callback_ then
      addcomm_callback_(post_)
    end
    local post_json_ = table2json(post_)
    print("jackdebug: rpc_do_http_post service = " .. service .. ", act = " .. act_ .. ", post = " .. post_json_)
    local post_userdata = {
      ori_callback = callback_,
      ori_act = act_,
      ori_service = service,
      ori_userdata = user_data_
    }
    local task_ = {
      url = url_,
      time = os.time(),
      user_data = post_userdata,
      id = 0,
      ret_type = "string",
      callback = HttpRetCache.func.onPostHttpResult
    }
    task_.id = HttpDownloader:httpPost(url_, post_json_, nil, nil, header_, setHttps_)
    if 0 < task_.id then
      ns_http.lua_task[task_.id] = task_
    end
  end
}
HttpRetCache.func.service_hold_callback = {}
HttpRetCache.func.service_act = {
  mission = {
    hw_mission_status = HttpRetCache.func.newArray(),
    nationalday_get_task_status = HttpRetCache.func.newArray(),
    hw_twoback_get_task_status = HttpRetCache.func.newArray(),
    baoku_main = HttpRetCache.func.newArray()
  },
  map = {
    get_map_config = HttpRetCache.func.newArray(),
    getCollectList = HttpRetCache.func.newArray(),
    search_user_maps = HttpRetCache.func.newArray(),
    get_black_map_list = HttpRetCache.func.newArray()
  },
  battlepass = {
    get_task_statusinfo = HttpRetCache.func.newArray(),
    get_season_info = HttpRetCache.func.newArray()
  },
  skin = {
    get_cus_motion_file_list = HttpRetCache.func.newArray(),
    get_custom_motion_seat_config = HttpRetCache.func.newArray(),
    get_custom_motion_list = HttpRetCache.func.newArray(),
    get_custom_motion_seat = HttpRetCache.func.newArray()
  },
  php_cmd = {
    get_abtest_hit = HttpRetCache.func.newArray(),
    get_user_biaoqian = HttpRetCache.func.newArray()
  },
  group = {
    query_user_groups = HttpRetCache.func.newArray(),
    query_user_groups_apply_list = HttpRetCache.func.newArray(),
    query_user_groups_quit_list = HttpRetCache.func.newArray()
  }
}
