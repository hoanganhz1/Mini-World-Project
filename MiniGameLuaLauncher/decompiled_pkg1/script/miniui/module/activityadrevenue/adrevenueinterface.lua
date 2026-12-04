function IsAdRevenueActivityOpen()
  if not business_advert_config then
    return
  end
  local config = business_advert_config.Mode_accumulate
  local now_time = getServerTime()
  if config and check_apiid_ver_conditions(config) and config.starttime < config.endtime and now_time >= config.starttime and now_time <= config.endtime then
    return true
  end
  return false
end

function GetAdRevenueActivityTime()
  if not business_advert_config then
    return
  end
  local config = business_advert_config.Mode_accumulate
  if config and config.starttime and config.endtime then
    return config.starttime, config.endtime
  end
  return nil, nil
end

function GetAdRevenueRedPointState()
  if not IsAdRevenueActivityOpen() then
    return
  end
  local url = g_http_root .. "/miniw/welfare?"
  local reqParams = {
    act = "check_accumulate_point"
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  ns_http.func.rpc(url, function(ret)
    print("GetAdRevenueRedPointState Callback ret = ", ret)
    if ret and ret.ret == 0 and ret.data then
      setkv("ShowRedPoint_Advert", ret.data[1] and ret.data[1] == 1 and true or nil)
      if GetInst("ShopConfig"):CommonCheckRedPointCanShow(true) then
        getglobal("MiniLobbyFrameBottomShopRedTag"):Show()
      else
        getglobal("MiniLobbyFrameBottomShopRedTag"):Hide()
      end
    end
  end, nil, nil, true, true)
end

function GetAdRevenuePopWindowState(tag, call_back)
  if not IsAdRevenueActivityOpen() then
    return
  end
  if not tag then
    return
  end
  local url = g_http_root .. "/miniw/welfare?"
  local reqParams = {
    act = "check_accumulate_tags",
    tag = tag
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  local call_back = call_back
  ns_http.func.rpc(url, function(ret)
    print("GetAdRevenuePopWindowState Callback ret = ", ret)
    if call_back and type(call_back) == "function" then
      call_back(ret)
    end
  end, nil, nil, true, true)
end

function GetAdRevenueReward(tag, reward_type, isclick, call_back)
  if not IsAdRevenueActivityOpen() then
    return
  end
  if not tag or not reward_type then
    return
  end
  print("GetAdRevenueReward tag = ", tag, ", reward_type = ", reward_type, ", isclick = ", isclick)
  local url = g_http_root .. "/miniw/welfare?"
  local reqParams = {
    act = "get_accumulate_reward",
    tag = tag,
    reward_type = reward_type
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  url = url .. paramStr .. "&md5=" .. md5
  local call_back = call_back
  local isclick = isclick
  ns_http.func.rpc(url, function(ret)
    if isclick then
      ShowLoadLoopFrame(false)
    end
    print("GetAdRevenueReward Callback ret = ", ret)
    if ret and ret.ret == 0 and ret.data then
      if ret.data and next(ret.data) then
        local list = {}
        for k, v in pairs(ret.data) do
          if v and type(v) == "table" then
            table.insert(list, {
              id = k,
              num = v.total_num
            })
          end
        end
        if list and next(list) then
          UpdateMiniPointWithTip(list)
        end
      end
      if call_back and type(call_back) == "function" then
        call_back(ret)
      end
    end
  end, nil, nil, true, true)
  if isclick then
    ShowLoadLoopFrame(true, "GetAdRevenuePopWindowState get_accumulate_reward tag=" .. tag .. " reward_type=" .. reward_type)
  end
end
