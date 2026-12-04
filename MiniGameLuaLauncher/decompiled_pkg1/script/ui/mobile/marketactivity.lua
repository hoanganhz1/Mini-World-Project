ns_ma = {
  CELL_HEIGHT = 182,
  _GOTO_BTN_TYPE_ = 0,
  _GET_BTN_TASK_ID_ = 1,
  open_cell_id = 1,
  server_config = {},
  ext_gift = false,
  reward_list = {},
  server_config_start_game_out = {},
  reward_random = {},
  reward_map = {},
  activity_has_gift = false,
  server_qq_blue = {},
  server_qq_yellow = {},
  server_qq_member = {},
  server_7k7k = {},
  server_ma_apiid1 = {},
  need_press_action_task_id = {},
  share_ma_task = 0,
  share_ma_task_max = 2,
  server_task_events = {},
  welfare_config = {},
  remember_get_btn_clicked = false,
  remember_notify_server_receive_award = false,
  fuli_tab_max = 20,
  content_list_max = 50,
  firstRechargeId = 40000,
  firstRechargeTaskId = 20200910,
  developer_welfare_id = 30294,
  ad_positon_call_pool = {}
}

function ns_ma.clear_data()
  ns_ma.ext_gift = {}
  ns_ma.server_config_start_game_out = {}
  ns_ma.reward_random = {}
  ns_ma.reward_map = {}
  ns_ma.activity_has_gift = false
  ns_ma.need_press_action_task_id = {}
  ns_ma.server_task_events = {}
  ns_ma.welfare_config = {}
  ns_ma.ad_positon_call_pool = {}
end

function MarketActivityFrame_OnLoad()
  Log("call MarketActivityFrame_OnLoad")
  ActivityRegisterServiceListeners()
end

function ActivityRegisterServiceListeners()
  if AccountManager and type(AccountManager.service) == "table" then
    AccountManager.service:listento("ma.update", OnMaUpdate)
    AccountManager.service:listento("avatar.update", OnAvatarUpdateListeners)
  end
end

local refreshTime, refreshTimer

function OnAvatarUpdateListeners(msg_)
  local function refreshFunc()
    GetInst("ShopDataManager"):UpdateSkinPartOwnedFlag(msg_)
    
    if GetInst("ShopService") then
      GetInst("ShopService"):ReqOwnedPartInfo()
    end
    refreshTime = nil
  end
  
  if not refreshTime then
    refreshTime = os.time()
  end
  if refreshTimer then
    GetInst("MiniUIScheduler"):unreg(refreshTimer)
    refreshTimer = nil
  end
  if os.time() - refreshTime <= 1 then
    local refreshTimer = GetInst("MiniUIScheduler"):regGloabel(function(dt)
      if refreshTime and os.time() - refreshTime >= 1 then
        refreshFunc()
      end
    end, 1, 1, 1, false)
  else
    refreshFunc()
  end
end

g_switch_uin = 0

function WWW_file_get_qq_vip()
  local appid_ = GetClientInfo():getApiId()
  if isQQGame() then
    local file_name_, download_ = getLuaConfigFileInfo("qq_blue")
    ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.qq_blue, WWW_file_get_qq_blue_callback, "cdn")
  elseif appid_ == 109 then
    local file_name_, download_ = getLuaConfigFileInfo("qq_yellow")
    ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.qq_yellow, WWW_file_get_qq_yellow_callback, "cdn")
  elseif IsShouQChannel(appid_) then
    local file_name_, download_ = getLuaConfigFileInfo("qq_member")
    ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.qq_member, WWW_file_get_qq_member_callback, "cdn")
  elseif appid_ == 122 then
    local file_name_, download_ = getLuaConfigFileInfo("7k7k")
    ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s["7k7k"], WWW_file_get_7k7k_callback, "cdn")
  else
    if isMaApiid1() then
      local file_name_, download_ = getLuaConfigFileInfo("ma_apiid1")
      ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.ma_apiid1, WWW_file_get_ma_apiid1_callback, "cdn")
    else
    end
  end
end

function WWW_file_get_qq_blue_callback(server_data_)
  Log("call WWW_file_get_qq_blue_callback")
  ns_ma.server_qq_blue = server_data_
end

function WWW_file_get_qq_yellow_callback(server_data_)
  Log("call WWW_file_get_qq_yellow_callback")
  ns_ma.server_qq_yellow = server_data_
end

function WWW_file_get_qq_member_callback(server_data_)
  Log("call WWW_file_get_qq_member_callback")
  ns_ma.server_qq_member = server_data_
end

function WWW_file_get_7k7k_callback(server_data_)
  Log("call WWW_file_get_7k7k_callback")
  ns_ma.server_7k7k = server_data_
end

function WWW_file_get_ma_apiid1_callback(server_data_)
  Log("call WWW_file_get_ma_apiid1_callback")
  ns_ma.server_ma_apiid1 = server_data_
end

function WWW_ma_water()
  local taskMgr = ClassList.UserTaskTriggerManager:GetInst()
  taskMgr:TriggerUserTask(UserTaskReportType.UserTaskReportType_HomeWater, nil, 1)
end

function WWW_ma_multigame()
  local taskMgr = ClassList.UserTaskTriggerManager:GetInst()
  taskMgr:TriggerUserTask(UserTaskReportType.UserTaskReportType_MulGamePlay, nil, 1)
end

function WWW_ma_start_game_out(out)
  print("WWW_ma_start_game_out(): ns_ma.start_game_out = ", ns_ma.start_game_out)
  if ns_ma.start_game_out then
    return
  end
  ns_ma.start_game_out = true
  local uin_ = AccountManager:getUin()
  if uin_ and 1000 <= uin_ then
    local reward_list_url_ = g_http_root .. "miniw/php_cmd?act=set_ma_task&user_action=start_game_out&out=" .. out .. "&" .. http_getS1()
    Log(reward_list_url_)
    print("WWW_ma_start_game_out(): rpc_string")
    ns_http.func.rpc_string(reward_list_url_, ns_ma.func.download_callback_empty, nil, nil, true)
  else
    print("start_game_out can not get uin_=" .. (uin_ or "nil"))
  end
end

function WWW_ma_multigame()
  local taskMgr = ClassList.UserTaskTriggerManager:GetInst()
  taskMgr:TriggerUserTask(UserTaskReportType.UserTaskReportType_MulGamePlay, nil, 1)
end

function WWW_ma_press_share()
  local treasureMgr = activityTreasureMgr
  g_ASLog(" WWW_ma_press_share invoke share task", treasureMgr:GetUseMiniLobbyTreasure())
  local taskMgr = ClassList.UserTaskTriggerManager:GetInst()
  taskMgr:TriggerUserTask(UserTaskReportType.UserTaskReportType_Share, nil, 1)
end

function WWW_ma_online_time()
  Log("call WWW_ma_online_time")
  if ns_ma.server_task_events.online_time then
  else
    return
  end
  local now_ = getServerNow()
  local time_start_ = getkv("online_time_start", "online_count") or g_client_start
  local time_count_ = getkv("online_time_count", "online_count") or 0
  if now_ - time_start_ < 86400 then
    time_count_ = time_count_ + (now_ - time_start_)
  else
    time_count_ = now_ - g_client_start
  end
  setkv("online_time_start", now_, "online_count")
  if time_count_ < ns_ma.server_task_events.online_time then
    Log("unfinish online_time:" .. time_count_ .. "/" .. ns_ma.server_task_events.online_time)
    setkv("online_time_count", time_count_, "online_count")
    return
  end
  setkv("online_time_start", nil, "online_count")
  setkv("online_time_count", nil, "online_count")
  local uin_ = AccountManager:getUin()
  if uin_ and 1000 <= uin_ then
    local reward_list_url_ = g_http_root .. "miniw/php_cmd?act=set_ma_task&user_action=online_time&online_time=" .. time_count_ .. "&" .. http_getS1()
    Log(reward_list_url_)
    ns_http.func.rpc_string(reward_list_url_, ns_ma.func.download_callback_empty, nil, nil, true)
  else
    Log("multigame can not get uin_=" .. (uin_ or "nil"))
  end
end

function WWW_ma_play_map(from_wid_)
  local treasureMgr = activityTreasureMgr
  if not treasureMgr then
    return
  end
  local ret_, wid_ = check_wid(from_wid_)
  if not ret_ then
    return
  end
  local taskMgr = ClassList.UserTaskTriggerManager:GetInst()
  if tonumber(from_wid_) then
    from_wid_ = tonumber(from_wid_)
  end
  taskMgr:TriggerUserTask(UserTaskReportType.UserTaskReportType_PlayMap, from_wid_, 1)
end

function WWW_ma_qq_member_action(open_id, k, v, call_back)
  local uin_ = AccountManager:getUin() or get_default_uin()
  if uin_ and 1000 <= uin_ then
    local openIdA = gFunc_getmd5(open_id .. "#ou#" .. uin_)
    local reward_list_url_ = g_http_root .. "miniw/php_cmd?act=set_ma_task&user_action=qq_member&openId=" .. open_id .. "&" .. k .. "=" .. v .. "&openIdA=" .. openIdA .. "&" .. http_getS1()
    Log(reward_list_url_)
    if k == "is_qq_member_vip" then
      ns_http.func.rpc(reward_list_url_, call_back, nil, nil, true)
    else
      ns_http.func.rpc_string(reward_list_url_, call_back, nil, nil, true)
    end
  else
    Log("multigame can not get uin_=" .. (uin_ or "nil"))
  end
end

function sort_table_gift()
  if ns_ma.server_config and ns_ma.reward_list then
    function sort_gift(a, b)
      local aa = 1
      
      local bb = 1
      if ns_ma.reward_list[a.id] and ns_ma.reward_list[a.id].stat then
        if ns_ma.reward_list[a.id].stat == 2 then
          aa = 0
        elseif ns_ma.reward_list[a.id].stat == 1 then
          aa = 2
        else
          aa = 1
        end
      end
      if ns_ma.reward_list[b.id] and ns_ma.reward_list[b.id].stat then
        if ns_ma.reward_list[b.id].stat == 2 then
          bb = 0
        elseif ns_ma.reward_list[b.id].stat == 1 then
          bb = 2
        else
          bb = 1
        end
      end
      if aa == bb then
        return a.id < b.id
      else
        return aa > bb
      end
    end
    
    for page = 1, #ns_ma.server_config do
      table.sort(ns_ma.server_config[page], sort_gift)
    end
  end
end

function MarketActivityFrame_OnShow()
  print("MarketActivityFrame_OnShow(): ")
  local ns_ma = _G.ns_ma
  repeat
    do break end -- pseudo-goto
    if GetClientInfo():getApiId() == 999 and HttpDownloader and HttpDownloader.downloadHttpFileHttps then
      Log("call downloadHttpFileHttps")
      
      local function cb_(ret)
        Log("downloadHttpFileHttps cb=" .. (ret or "nil"))
      end
      
      local https_header = "Content-Type: application/json; charset=utf-8"
      local t_needTranslate_data = {}
      t_needTranslate_data.q = "qq" .. math.random(1000000, 2000000)
      t_needTranslate_data.target = "zh-cn"
      local postData = JSON:encode(t_needTranslate_data)
      ns_http.func.rpc_string_raw_https("https://www.sogou.com/", cb_, nil, true, postData, https_header)
    end
  until true
  if SetSlidingFrameState then
    SetSlidingFrameState(false)
  end
  local start_pos = 16
  local cell_height = 100
  local minTab = #ns_ma.server_config < ns_ma.fuli_tab_max and #ns_ma.server_config or ns_ma.fuli_tab_max
  for i = 1, minTab do
    getglobal("MarketActivityFrameFuli" .. i):SetPoint("topleft", "MarketActivityFrameFuliSliderBoxPlaneFuli", "topleft", 9, start_pos + (i - 1) * cell_height)
  end
  if ClientCurGame:isInGame() and not getglobal("MarketActivityFrame"):IsReshow() then
    ClientCurGame:setOperateUI(true)
  end
  local page = ns_ma.open_cell_id or 1
  local server_config = ns_ma.server_config
  local server_config_page = server_config[page]
  print("MarketActivityFrame_OnShow(): page = ", page)
  print("MarketActivityFrame_OnShow(): server_config = ", server_config)
  print("MarketActivityFrame_OnShow(): server_config_page = ", server_config_page)
  if server_config_page then
    local id_
    if server_config_page.id then
      id_ = server_config_page.id
    elseif server_config_page[1] and server_config_page[1].id then
      id_ = server_config_page[1].id
    end
    print("MarketActivityFrame_OnShow(): id_ = ", id_)
    if id_ then
      print("MarketActivityFrame_OnShow(): ns_td_exposure_click = ", ns_td_exposure_click)
      ns_td_exposure_click.add(1601, id_)
    end
  end
  press_btn("MarketActivityFrameFuli1Btn")
end

function MarketActivityFrame_OnHide()
  if SetSlidingFrameState then
    SetSlidingFrameState(true)
  end
  if ClientCurGame:isInGame() and not getglobal("MarketActivityFrame"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
end

function MarketActivityFrame_OnEvent()
end

function MarketActivityFrame_OnUpdate()
  for k, v in pairs(ns_ma.ad_positon_call_pool) do
    if v and v() then
      ns_ma.ad_positon_call_pool[k] = nil
    end
  end
end

function MAFFuli_OnClick(secondLable)
  local id = secondLable or this:GetParentFrame():GetClientID()
  local t = #CanViewMarketActivityMgr.taskCfg
  if id > #CanViewMarketActivityMgr.taskCfg then
    id = 1
  end
  local selectCfg = CanViewMarketActivityMgr.taskCfg[id]
  local taskCfg = CanViewMarketActivityMgr.taskCfg[id][1]
  if selectCfg == nil then
    return
  end
  Log("call MAFFuli_OnClick, id=" .. id)
  ns_ma.func.resetMAUI(id)
  getglobal("MItemTipsFrame"):Hide()
  ActivityMainCtrl:CheckRedTagForWelfare(true)
  
  local function ReportClickEvent()
    local act_id = taskCfg.task_group_s2c.task_group_id
    standReportEvent("21", "BONUS_CONTENT", "ActivityPit", "click", {act_id = act_id})
  end
  
  ReportClickEvent()
  if selectCfg then
    local id_ = taskCfg.task_group_s2c.task_group_id
    if id_ then
      ns_td_exposure_click.add(1601, id_)
    end
  end
end

function jump_MAFFuli_OnClick(id_)
  if CanViewMarketActivityMgr.taskCfg and id_ > #CanViewMarketActivityMgr.taskCfg then
    id_ = 1
  end
  ns_ma.func.resetMAUI(id_)
  ActivityMainCtrl:CheckRedTagForWelfare(true)
  local slide_ = getglobal("MarketActivityFrameContentSliderBox")
  slide_:resetOffsetPos()
end

local function GetTaskById(task_id_)
  for _, page in pairs(ns_ma.server_config) do
    for _, task in pairs(page) do
      if type(task) == "table" and task.id == task_id_ then
        return task
      end
    end
  end
end

function MAFBtnGoto_OnClick()
  MiniLog("MAFBtnGoto_OnClick")
  local btn_goto_type = this:GetClientUserData(ns_ma._GOTO_BTN_TYPE_)
  local task_id_ = this:GetClientID()
  local taskCfg = CanViewMarketActivityMgr:GetTaskCfgById(task_id_)
  local id = ""
  local needWait = false
  local task = GetTaskById(task_id_)
  if task then
    needWait = task.needWait
  end
  ActivityMainCtrl:AntiActive()
  if taskCfg.action.action_go and taskCfg.action.action_go == 1081 and setReportParamsCache then
    setReportParamsCache("21", "BONUS_CONTENT", "ActivityButton" .. this:GetParentFrame():GetClientID())
  end
  global_jump_ui(taskCfg.action.action_go, taskCfg.action.action_value)
  welfare_jump_report(btn_goto_type, task_id_)
  
  local function ReportClickEvent()
    local act_id = taskCfg.task_group_s2c.task_group_id
    local extra_id = task_id_
    local extra_id_type = "mission"
    standReportEvent("21", "BONUS_CONTENT", "ActivityButton1", "click", {
      act_id = act_id,
      extra_id = extra_id,
      extra_id_type = extra_id_type
    })
  end
  
  ReportClickEvent()
  local taskMgr = GetInst("UserTaskTriggerManager")
  taskMgr:TriggerUserTask(UserTaskReportType.UserTaskReportType_Jump, taskCfg.action.action_go, 1)
end

function MAFB_finish_buy()
  if ns_ma.server_task_events and ns_ma.server_task_events.buy then
    ActivityMainCtrl:RequestWelfareRewardData()
  end
end

function OldMAFBtnGet_OnClickFunc(page_index, extend)
  print("MAFBtnGet_OnClick===")
  local this = this
  local ad_show
  if extend and extend.task_id then
    ad_show = extend.task_id
  end
  GameRewardFrameSetMafBtnExtend(nil)
  GameRewardFrameSetMafBtnExtend2(nil)
  local pageId = 0
  local cellId = 0
  local task_id = 0
  if page_index ~= nil then
    if page_index == 51 then
      task_id = ns_ma.firstRechargeTaskId
    end
    pageId = page_index
    cellId = 1
  else
    task_id = this:GetClientUserData(ns_ma._GET_BTN_TASK_ID_)
    pageId = ns_ma.open_cell_id
    cellId = this:GetParentFrame():GetClientID()
  end
  if extend and extend.ADTaskId then
    task_id = extend.ADTaskId
  end
  if extend and extend.pageId and extend.cellId then
    pageId = extend.pageId
    cellId = extend.cellId
  end
  local server_config_ = ns_ma.server_config[pageId][cellId]
  if type(server_config_) ~= "table" then
    return
  end
  GameRewardFrameSetMafBtnExtend({pageId = pageId, cellId = cellId})
  GameRewardFrameSetMafBtnExtendTaskId(ad_show)
  GameRewardFrameSetMafBtnExtendADTaskId(task_id)
  standReportEvent("21", "BONUS_CONTENT", "ActivityButton2", "click", {
    cid = server_config_.id or "",
    ctype = 2
  })
  local gift_ = {}
  if ns_ma.reward_random[task_id] and 0 < ns_ma.reward_random[task_id] and server_config_.gift_random then
    gift_ = server_config_.gift_random[ns_ma.reward_random[task_id]]
  else
    gift_ = server_config_.gift
  end
  if ns_ma.reward_list[task_id] and ns_ma.reward_list[task_id].gift then
    gift_ = ns_ma.reward_list[task_id].gift
  end
  print("MAFBtnGet_OnClick(): ns_ma.reward_list[task_id] = ", ns_ma.reward_list[task_id])
  local t_reward_id = {}
  if gift_ then
    for i = 1, #gift_ do
      table.insert(t_reward_id, gift_[i].id)
    end
  end
  if AccountManager.itemlist_can_add and not AccountManager:itemlist_can_add(t_reward_id) then
    StashIsFullTips()
    return
  end
  
  local function closeAndrefreshUI(isSetChecked)
    this:SetChecked(isSetChecked)
    ActivityMainCtrl:CheckRedTagForWelfare(true)
    if ns_ma.reward_list[task_id].static and ns_ma.reward_list[task_id].static.continued then
      ActivityMainCtrl:RequestWelfareRewardData("continued=1")
    end
  end
  
  local function cb_requestAward(isSetChecked)
    local red_record = getkv(tostring(task_id), "red_repeat")
    if red_record then
      red_record.current_count = red_record.current_count or 0
      red_record.current_count = red_record.current_count + 1
      setkv(tostring(task_id), red_record, "red_repeat")
    end
    local bUse = false
    local MafBtnExtend = GameRewardFrameGetMafBtnExtend()
    if MafBtnExtend and MafBtnExtend.task_id and (MafBtnExtend.task_id == "showad27" or MafBtnExtend.task_id == "showad9") then
      bUse = true
    end
    ns_ma.func.requestAward(task_id, ns_ma.open_cell_id, this:GetParentFrame():GetClientID(), bUse)
    if not (ns_ma.reward_list[task_id] and ns_ma.reward_list[task_id].stat) or server_config_.task_conditions and server_config_.task_conditions.ad_press_cb then
    else
      ns_ma.reward_list[task_id].stat = 2
    end
    closeAndrefreshUI(isSetChecked)
  end
  
  local function cb_requestAward_ad_got()
    Log("call cb_requestAward_ad_got")
    local position_id = 9
    if IsAdUseNewLogic(position_id) then
      GetInst("AdService"):Ad_Finish(position_id, function(ad_info)
        ad_data_new.SetAdInfoByPosId(position_id, ad_info)
        StatisticsADNew(ad_show == "showad9" and "againfinish" or "finish", position_id, ad_info)
        local _, id = GetInst("AdService"):GetAdTypeByAdId(position_id)
        AccountManager:ad_finish(position_id, {platform_id = id})
        local uin_ = AccountManager:getUin()
        if uin_ and 1000 <= uin_ then
          local reward_list_url_ = g_http_root .. "miniw/php_cmd?act=set_ma_task&user_action=ad_press_cb&ad_event=end&task_id=" .. task_id .. "&" .. http_getS1()
          print(reward_list_url_)
          ns_http.func.rpc_string(reward_list_url_, ns_ma.func.download_callback_empty, nil, nil, true)
        else
          print("cb_requestAward_ad_got can not get uin_=", uin_)
        end
        GameRewardFrameSetMafBtnExtendTaskId("showad9")
        GameRewardFrameSetMafBtnExtendADTaskId(task_id)
        cb_requestAward(ad_data_new.canShow(position_id, ad_info, nil, true))
        ActivityMainCtrl:RequestWelfareRewardData("continued=1")
      end)
    else
      if ad_show == "showad9" then
        StatisticsAD("againfinish", 9)
      else
        StatisticsAD("finish", 9)
      end
      local _, id = t_ad_data.getWatchADIDAndType(9)
      local adPlatform = {platform_id = id}
      AccountManager:ad_finish(9, adPlatform)
      local uin_ = AccountManager:getUin()
      if uin_ and 1000 <= uin_ then
        local reward_list_url_ = g_http_root .. "miniw/php_cmd?act=set_ma_task&user_action=ad_press_cb&ad_event=end&task_id=" .. task_id .. "&" .. http_getS1()
        print(reward_list_url_)
        ns_http.func.rpc_string(reward_list_url_, ns_ma.func.download_callback_empty, nil, nil, true)
      else
        print("cb_requestAward_ad_got can not get uin_=", uin_)
      end
      GameRewardFrameSetMafBtnExtendTaskId("showad9")
      GameRewardFrameSetMafBtnExtendADTaskId(task_id)
      cb_requestAward(t_ad_data.canShow(9, nil, true))
      ActivityMainCtrl:RequestWelfareRewardData("continued=1")
    end
  end
  
  local function cb_requestAward_ad_got27()
    Log("call cb_requestAward_ad_got")
    local position_id = 27
    if IsAdUseNewLogic(position_id) then
      GetInst("AdService"):Ad_Finish(position_id, function(ad_info)
        StatisticsADNew(ad_show == "showad27" and "againfinish" or "finish", position_id, ad_info)
        ad_data_new.SetAdInfoByPosId(position_id, ad_info)
        local _, id = GetInst("AdService"):GetAdTypeByAdId(position_id)
        local code, result = AccountManager:ad_finish(position_id, {platform_id = id})
        local list = {}
        local index = 1
        if result then
          for i, v in ipairs(result) do
            list[index] = {
              id = v[1],
              num = v[2]
            }
            index = index + 1
          end
        end
        ns_ma.reward_map[task_id] = list
        local uin_ = AccountManager:getUin()
        if uin_ and 1000 <= uin_ then
          local reward_list_url_ = g_http_root .. "miniw/php_cmd?act=set_ma_task&user_action=ad_press_cb&ad_event=end&task_id=" .. task_id .. "&" .. http_getS1()
          print(reward_list_url_)
          ns_http.func.rpc_string(reward_list_url_, ns_ma.func.download_callback_empty, nil, nil, true)
        else
          print("cb_requestAward_ad_got can not get uin_=", uin_)
        end
        GameRewardFrameSetMafBtnExtendTaskId("showad27")
        GameRewardFrameSetMafBtnExtendADTaskId(task_id)
        cb_requestAward(ad_data_new.canShow(position_id, ad_info, nil, true))
        ActivityMainCtrl:RequestWelfareRewardData("continued=1")
      end)
    else
      if ad_show == "showad27" then
        StatisticsAD("againfinish", 27)
      else
        StatisticsAD("finish", 27)
      end
      local _, id = t_ad_data.getWatchADIDAndType(27)
      local adPlatform = {platform_id = id}
      local code, result = AccountManager:ad_finish(27, adPlatform)
      local list = {}
      local index = 1
      if result then
        for i, v in ipairs(result) do
          list[index] = {
            id = v[1],
            num = v[2]
          }
          index = index + 1
        end
      end
      ns_ma.reward_map[task_id] = list
      local uin_ = AccountManager:getUin()
      if uin_ and 1000 <= uin_ then
        local reward_list_url_ = g_http_root .. "miniw/php_cmd?act=set_ma_task&user_action=ad_press_cb&ad_event=end&task_id=" .. task_id .. "&" .. http_getS1()
        print(reward_list_url_)
        ns_http.func.rpc_string(reward_list_url_, ns_ma.func.download_callback_empty, nil, nil, true)
      else
        print("cb_requestAward_ad_got can not get uin_=", uin_)
      end
      GameRewardFrameSetMafBtnExtendTaskId("showad27")
      GameRewardFrameSetMafBtnExtendADTaskId(task_id)
      cb_requestAward(t_ad_data.canShow(27, nil, true))
      ActivityMainCtrl:RequestWelfareRewardData("continued=1")
    end
  end
  
  print(ns_ma.reward_list[task_id])
  if ns_ma.reward_list[task_id].has_ad or ad_show == "showad9" then
    Log("has_ad pressed")
    local position_id = 9
    if IsAdUseNewLogic(position_id) then
      local curWatchADType, id = GetInst("AdService"):GetAdTypeByAdId(position_id)
      if curWatchADType then
        StatisticsADNew(ad_show == "showad9" and "againonclick" or "onclick", position_id)
        local uin_ = AccountManager:getUin()
        if uin_ and 1000 <= uin_ then
          local reward_list_url_ = g_http_root .. "miniw/php_cmd?act=set_ma_task&user_action=ad_press_cb&ad_event=begin&task_id=" .. task_id .. "&" .. http_getS1()
          print(reward_list_url_)
          ns_http.func.rpc_string(reward_list_url_, ns_ma.func.download_callback_empty, nil, nil, true)
        else
          print("requestAward can not get uin_=", uin_)
        end
        ad_data_new.curADCallBack = cb_requestAward_ad_got
        GetInst("AdService"):Ad_StartPlay(position_id, function()
          Advertisement:request(curWatchADType, id, position_id)
        end)
      else
        Log("no curWatchADType")
        print("9\229\143\183\229\185\191\229\145\138curWatchADType === false-\230\151\160\229\185\191\229\145\138")
      end
    else
      local curWatchADType, id = t_ad_data.getWatchADIDAndType(9)
      if curWatchADType then
        Log("curWatchADType=" .. curWatchADType .. ", id=" .. id)
        print("9\229\143\183\229\185\191\229\145\138curWatchADType === " .. curWatchADType .. ", id=" .. id)
        t_ad_data.curADCallBack = cb_requestAward_ad_got
        if ad_show == "showad9" then
          StatisticsAD("againonclick", 9)
        else
          StatisticsAD("onclick", 9)
        end
        local uin_ = AccountManager:getUin()
        if uin_ and 1000 <= uin_ then
          local reward_list_url_ = g_http_root .. "miniw/php_cmd?act=set_ma_task&user_action=ad_press_cb&ad_event=begin&task_id=" .. task_id .. "&" .. http_getS1()
          print(reward_list_url_)
          ns_http.func.rpc_string(reward_list_url_, ns_ma.func.download_callback_empty, nil, nil, true)
        else
          print("requestAward can not get uin_=", uin_)
        end
        Advertisement:request(curWatchADType, id, 9)
      else
        Log("no curWatchADType")
        print("9\229\143\183\229\185\191\229\145\138curWatchADType === false-\230\151\160\229\185\191\229\145\138")
      end
    end
  elseif ns_ma.reward_list[task_id].has_ad27 or ad_show == "showad27" then
    Log("has_ad27 pressed")
    local position_id = 27
    if IsAdUseNewLogic(position_id) then
      local curWatchADType, id = GetInst("AdService"):GetAdTypeByAdId(position_id)
      if curWatchADType then
        StatisticsADNew(ad_show == "showad27" and "againonclick" or "onclick", position_id)
        local uin_ = AccountManager:getUin()
        if uin_ and 1000 <= uin_ then
          local reward_list_url_ = g_http_root .. "miniw/php_cmd?act=set_ma_task&user_action=ad_press_cb&ad_event=begin&task_id=" .. task_id .. "&" .. http_getS1()
          print(reward_list_url_)
          ns_http.func.rpc_string(reward_list_url_, ns_ma.func.download_callback_empty, nil, nil, true)
        else
          print("requestAward27 can not get uin_=", uin_)
        end
        ad_data_new.curADCallBack = cb_requestAward_ad_got27
        GetInst("AdService"):Ad_StartPlay(position_id, function()
          Advertisement:request(curWatchADType, id, position_id)
        end)
      else
        Log("no curWatchADType")
        print("9\229\143\183\229\185\191\229\145\138curWatchADType === false-\230\151\160\229\185\191\229\145\138")
      end
    else
      local curWatchADType, id = t_ad_data.getWatchADIDAndType(27)
      if curWatchADType then
        Log("curWatchADType=" .. curWatchADType .. ", id=" .. id)
        print("27\229\143\183\229\185\191\229\145\138curWatchADType === " .. curWatchADType .. ", id=" .. id)
        t_ad_data.curADCallBack = cb_requestAward_ad_got27
        if ad_show == "showad27" then
          StatisticsAD("againonclick", 27)
        else
          StatisticsAD("onclick", 27)
        end
        local uin_ = AccountManager:getUin()
        if uin_ and 1000 <= uin_ then
          local reward_list_url_ = g_http_root .. "miniw/php_cmd?act=set_ma_task&user_action=ad_press_cb&ad_event=begin&task_id=" .. task_id .. "&" .. http_getS1()
          print(reward_list_url_)
          ns_http.func.rpc_string(reward_list_url_, ns_ma.func.download_callback_empty, nil, nil, true)
        else
          print("requestAward27 can not get uin_=", uin_)
        end
        Advertisement:request(curWatchADType, id, 27)
      else
        Log("no curWatchADType")
        print("27\229\143\183\229\185\191\229\145\138curWatchADType === false-\230\151\160\229\185\191\229\145\138")
      end
    end
  elseif ns_ma.reward_list[task_id].has_ad15 then
    Log("has_ad15 pressed Get")
    cb_requestAward(false)
  else
    Log("has_ad false")
    if ns_ma.remember_get_btn_clicked then
      ShowGameTipsWithoutFilter(GetS(3306), 3)
      return
    else
      ns_ma.remember_get_btn_clicked = true
      threadpool:work(function()
        threadpool:wait(1)
        ns_ma.remember_get_btn_clicked = false
      end)
      if ns_ma.remember_notify_server_receive_award then
        ShowGameTips(GetS(3402), 3)
        threadpool:work(function()
          threadpool:wait(5)
          ns_ma.remember_notify_server_receive_award = false
        end)
        return
      end
    end
    cb_requestAward(false)
  end
end

function MAFBtnGet_OnClick(page_index, extend)
  print("MAFBtnGet_OnClick===")
  local this = this
  local ad_show
  if extend and extend.task_id then
    ad_show = extend.task_id
  end
  GameRewardFrameSetMafBtnExtend(nil)
  GameRewardFrameSetMafBtnExtend2(nil)
  local pageId = 0
  local cellId = 0
  local task_id = 0
  if page_index ~= nil then
    if page_index == 51 then
      task_id = ns_ma.firstRechargeTaskId
    end
    pageId = page_index
    cellId = 1
  else
    task_id = this:GetClientUserData(ns_ma._GET_BTN_TASK_ID_)
    pageId = ns_ma.open_cell_id
    cellId = this:GetParentFrame():GetClientID()
  end
  if extend and extend.ADTaskId then
    task_id = extend.ADTaskId
  end
  if extend and extend.pageId and extend.cellId then
    pageId = extend.pageId
    cellId = extend.cellId
  end
  local server_config_ = CanViewMarketActivityMgr.taskCfg[pageId][cellId]
  local taskCondition = server_config_.conditions
  local taskStatue = TaskApi:GetTasksStatus(server_config_.task_id, CanViewMarketActivityMgr.taskStatus)
  for key, v in pairs(taskCondition) do
    if tonumber(key) == UserTaskReportType.UserTaskReportType_WatchADNow and taskStatue.task_status == TaskStatueTreasureEnum.TaskReceived then
      for adPos, value in pairs(v) do
        print("test ConfigAdPosition MAFBtnGet_OnClick adPos = ", adPos)
        if adPos ~= -1 then
          WatchAdByPositionTask(adPos, true)
          break
        end
      end
      return
    end
  end
  CanViewMarketActivityMgr:RequestReward(server_config_.task_id)
  local getBtnName = getglobal("MAFSlideCell" .. cellId .. "GetText")
  local getBtnNormal = getglobal("MAFSlideCell" .. cellId .. "GetNormal")
  getglobal("MAFSlideCell" .. cellId .. "Get"):SetChecked(true)
  getglobal("MAFSlideCell" .. cellId .. "Get"):Disable()
  getBtnName:SetText(StringDefCsv:get(3411))
  getBtnNormal:SetGray(true)
  
  local function ReportClickEvent()
    local act_id = server_config_.task_group_s2c.task_group_id
    local extra_id = server_config_.task_id
    local extra_id_type = "mission"
    local standby1 = {}
    for i, v in ipairs(server_config_.gifts) do
      table.insert(standby1, v.id)
    end
    standby1 = table.concat(standby1, ",")
    standReportEvent("21", "BONUS_CONTENT", "ActivityButton2", "click", {
      act_id = act_id,
      extra_id = extra_id,
      extra_id_type = extra_id_type,
      standby1 = standby1
    })
  end
  
  ReportClickEvent()
end

function MAFRewardsGet(taskId, serverConfig)
  local task_id = taskId
  local server_config_ = serverConfig
  local gift_ = {}
  if ns_ma.reward_random[task_id] and ns_ma.reward_random[task_id] > 0 and server_config_.gift_random then
    gift_ = server_config_.gift_random[ns_ma.reward_random[task_id]]
  else
    gift_ = server_config_.gift
  end
  if ns_ma.reward_list[task_id] and ns_ma.reward_list[task_id].gift then
    gift_ = ns_ma.reward_list[task_id].gift
  end
  print("MAFRewardsGet: ns_ma.reward_list[task_id] = ", ns_ma.reward_list[task_id])
  local t_reward_id = {}
  if gift_ then
    for i = 1, #gift_ do
      table.insert(t_reward_id, gift_[i].id)
    end
  end
  if AccountManager.itemlist_can_add and not AccountManager:itemlist_can_add(t_reward_id) then
    StashIsFullTips()
    return
  end
  
  local function cb_requestAward()
    local bUse = false
    local MafBtnExtend = GameRewardFrameGetMafBtnExtend()
    if MafBtnExtend and MafBtnExtend.task_id and (MafBtnExtend.task_id == "showad27" or MafBtnExtend.task_id == "showad9") then
      bUse = true
    end
    ns_ma.func.requestAward(task_id, ns_ma.open_cell_id, nil, bUse)
    if ns_ma.reward_list[task_id] and ns_ma.reward_list[task_id].stat then
      ns_ma.reward_list[task_id].stat = 2
    end
    ActivityMainCtrl:CheckRedTagForWelfare(true)
    if ns_ma.reward_list[task_id] and ns_ma.reward_list[task_id].static and ns_ma.reward_list[task_id].static.continued then
      ActivityMainCtrl:RequestWelfareRewardData("continued=1")
    end
  end
  
  cb_requestAward()
end

function add_miniTreasures_score(rewardList)
  if ns_ma and ns_ma.baoku then
    for i = 1, #ns_ma.baoku do
      local coin = ns_ma.baoku[i].coin
      if tostring(coin) == rewardList.id then
        ns_ma.baoku[i].user_data.trade_score[coin].score = ns_ma.baoku[i].user_data.trade_score[coin].score + rewardList.num
      end
    end
  end
end

local function CheckTaskCanReport(maTaskParam)
  if not ns_ma.server_config then
    return true
  end
  for i, item in pairs(ns_ma.server_config) do
    for i, v in ipairs(item) do
      if tonumber(v.config_Id) == maTaskParam.task_id then
        return true
      end
    end
  end
  return false
end

local regList = {}
local regStr = "ActivityMainCtrl"

function RegShaMoTask()
  local taskMgr = ClassList.UserTaskTriggerManager:GetInst()
  for regKey, regKeys in pairs(regList) do
    for regId, regTaskInfo in pairs(regKeys) do
      local upLoadParam = regTaskInfo.MATaskParam
      print("reg  RegShaMoTask task ", regKey, regId)
      
      local function callback(taskInfo, taskValue)
        local condition_type, condition_id, condition_id_value, condition_sub_id_value = taskInfo.condition_type, taskInfo.condition_id, taskValue.condition_id_value, taskValue.condition_sub_id_value
        OnTriggerShaMoTask(condition_type, condition_id, condition_id_value, condition_sub_id_value, upLoadParam)
      end
      
      local taskContent = {}
      taskContent.taskId = regTaskInfo.MATaskParam.task_id or ""
      taskContent.callback = callback
      taskContent.regStr = regStr
      taskMgr:RegUserTask(regKey, regId, taskContent)
    end
  end
end

function ShaMoTaskInit()
  ShaMoTaskUnReg()
  for _, item in pairs(ns_ma.server_config) do
    for _, taskCfg in ipairs(item) do
      if taskCfg.task_conditions then
        for taskKey, RegIDTable in pairs(taskCfg.task_conditions) do
          local enumTask = EnumMATasks[taskKey]
          if enumTask and enumTask.trigType == EnumMATaskTriggerType.UserTaskMangerTrig then
            for regId, taskValue in pairs(RegIDTable) do
              local regTaskInfo = deep_copy_table(EnumMATasks[taskKey])
              regTaskInfo.RegID = regId
              regTaskInfo.MATaskParam.task_id = taskCfg.config_Id
              regList[regTaskInfo.RegType] = regList[regTaskInfo.RegType] or {}
              regList[regTaskInfo.RegType][regId] = regTaskInfo
            end
          end
        end
      end
    end
  end
  RegShaMoTask()
end

function MATaskInit()
  for _, item in pairs(ns_ma.server_config) do
    for _, taskCfg in ipairs(item) do
      if taskCfg.task_conditions then
        for taskKey, regInfo in pairs(taskCfg.task_conditions) do
          local enumTask = EnumMATasks[taskKey]
          if enumTask and enumTask.trigType == EnumMATaskTriggerType.ScripTrig then
            enumTask.MATaskParam.task_id = taskCfg.config_Id
          end
        end
      end
    end
  end
end

function ShaMoTaskUnReg()
  local taskMgr = ClassList.UserTaskTriggerManager:GetInst()
  for regKey, regKeys in pairs(regList) do
    for regId, regTaskInfo in pairs(regKeys) do
      local content = {}
      content.regStr = regStr
      content.taskId = regTaskInfo.MATaskParam.task_id or ""
      taskMgr:UnRegUserTask(regKey, regId, content)
    end
  end
  regList = {}
end

local function GetShaMoGameInfoToUp(taskType, taskID, taskValue, taskSubValue, upLoadParam)
  local date = {}
  if upLoadParam.dateKey == EnumMATaskParam.ExploreArea.dateKey then
    local moveTime = taskSubValue
    if tonumber(taskSubValue) == -1 then
      moveTime = ExploreTaskUpLoadTime
    end
    date[upLoadParam.dateKey] = {
      [tostring(taskID)] = {move_number = taskValue, move_time = moveTime}
    }
  elseif upLoadParam.dateKey == EnumMATaskParam.MerchantBuy.dateKey then
    date[upLoadParam.dateKey] = {
      [tostring(taskID)] = 1
    }
  else
    date[upLoadParam.dateKey] = {
      [tostring(taskID)] = taskValue
    }
  end
  return table2json(date)
end

function OnTriggerShaMoTask(taskType, taskID, taskValue, subValue, upLoadParam)
  print("OnTriggerShaMoTask", upLoadParam.dateKey, taskType)
  local mode = 0
  if not CurWorld then
    return
  end
  if CurWorld:isSurviveMode() and not CurWorld:isFreeMode() then
    mode = 1
  elseif CurWorld:isExtremityMode() then
    mode = 2
  end
  if mode == 0 then
    return
  end
  local extParam = {
    data = GetShaMoGameInfoToUp(taskType, taskID, taskValue, subValue, upLoadParam),
    game_mode = mode
  }
  MAReportTask(upLoadParam, extParam)
end

function MAReportTask(maTaskParam, extParamTable, callback)
  if maTaskParam.sendType then
    local taskMgr = ClassList.UserTaskTriggerManager:GetInst()
    taskMgr:TriggerUserTask(maTaskParam.sendType, nil, 1)
  end
end

local playCheckStartTime

function MACheckPlayInMap(mapId, playStartTime)
  if playCheckStartTime == nil or playStartTime > playCheckStartTime then
    playCheckStartTime = playStartTime
    return
  end
  if os.time() - playCheckStartTime > (ActivityMainCtrl.GamePlayTime or 0) then
    local mapIdStr = tostring(mapId)
    for i, v in ipairs(ActivityMainCtrl.GamePlayList) do
      if v == mapIdStr then
        MAReportTask(EnumMATaskParam.MulGameTime, {
          num = os.time() - playCheckStartTime
        })
      end
    end
    playCheckStartTime = os.time()
  end
end

local function SetAd27GetBtn(i, ad_position)
  print("SetAd27GetBtn ad_position = ", ad_position)
  local adId = ad_position or 27
  local getBtnNormal = getglobal("MAFSlideCell" .. i .. "GetNormal")
  if adId then
    if IsAdUseNewLogic(adId) then
      local function callback(result)
        if not result then
          getglobal("MAFSlideCell" .. i .. "Get"):Disable()
          
          getBtnNormal:SetGray(true)
          if not ad_data_new.getAdLoadStatus(adId) then
            ns_ma.ad_positon_call_pool[adId] = function()
              if ad_data_new.getAdLoadStatus(adId) then
                getglobal("MAFSlideCell" .. i .. "Get"):SetChecked(false)
                getglobal("MAFSlideCell" .. i .. "Get"):Enable()
                return true
              end
              return false
            end
          end
        end
      end
      
      local ad_info = ad_data_new.GetAdInfoByPosId(adId)
      if ad_info then
        callback(ad_data_new.canShow(adId, ad_info))
      else
        GetInst("AdService"):IsAdCanShow(adId, callback)
      end
    else
      local bAdLoadStatus = t_ad_data.getAdLoadStatus(adId)
      if not bAdLoadStatus then
        getglobal("MAFSlideCell" .. i .. "Get"):Disable()
        getBtnNormal:SetGray(true)
        ns_ma.ad_positon_call_pool[adId] = function()
          if t_ad_data.getAdLoadStatus(adId) then
            getglobal("MAFSlideCell" .. i .. "Get"):SetChecked(false)
            getglobal("MAFSlideCell" .. i .. "Get"):Enable()
            return true
          end
          return false
        end
      end
    end
  end
end

function UpdateMarketActivityRightBtnState()
  local ns_ma = _G.ns_ma
  local page = ns_ma.open_cell_id
  if CanViewMarketActivityMgr.taskCfg and #CanViewMarketActivityMgr.taskCfg > 0 and CanViewMarketActivityMgr.taskCfg[page] and #CanViewMarketActivityMgr.taskCfg[page] > 0 then
    for i = 1, ns_ma.content_list_max do
      if i <= #CanViewMarketActivityMgr.taskCfg[page] then
        local taskCfg = CanViewMarketActivityMgr.taskCfg[page][i]
        local taskStatue = TaskApi:GetTasksStatus(taskCfg.task_id, CanViewMarketActivityMgr.taskStatus)
        local getBtnName = getglobal("MAFSlideCell" .. i .. "GetText")
        local getBtnNormal = getglobal("MAFSlideCell" .. i .. "GetNormal")
        getglobal("MAFSlideCell" .. i .. "Get"):SetChecked(true)
        getglobal("MAFSlideCell" .. i .. "Get"):Disable()
        getBtnNormal:SetGray(true)
        getBtnName:SetText(StringDefCsv:get(3028))
        if taskStatue.task_status == TaskStatueTreasureEnum.TaskReceived then
          getBtnNormal:SetGray(true)
        end
        if taskStatue.task_status == TaskStatueTreasureEnum.TaskCompleted then
          getglobal("MAFSlideCell" .. i .. "Get"):SetChecked(false)
          getglobal("MAFSlideCell" .. i .. "Get"):Enable()
          getBtnNormal:SetGray(false)
        end
        if taskStatue.task_status == TaskStatueTreasureEnum.TaskRewardReceived then
          getBtnName:SetText(StringDefCsv:get(3411))
          getBtnNormal:SetGray(true)
        end
        getglobal("MAFSlideCell" .. i .. "Title"):SetText(CanViewMarketActivityMgr.taskCfg[page][i].task_title)
        local in_game
        local taskCondition = taskCfg.conditions
        for key, v in pairs(taskCondition) do
          if tonumber(key) == UserTaskReportType.UserTaskReportType_WatchADNow and taskStatue.task_status == TaskStatueTreasureEnum.TaskReceived then
            getglobal("MAFSlideCell" .. i .. "Get"):SetChecked(false)
            getglobal("MAFSlideCell" .. i .. "Get"):Enable()
            getBtnName:SetText(GetS(70452))
            getBtnNormal:SetGray(false)
            for adPos, _ in pairs(v) do
              if adPos ~= -1 then
                SetAd27GetBtn(i, adPos)
                break
              end
            end
          end
        end
      end
    end
  end
end

function if_showOppoVivoRedTag()
  if ns_ma.server_config_start_game_out and ns_ma.server_config_start_game_out.id then
    local id_ = ns_ma.server_config_start_game_out.id
    if ns_ma.reward_list and ns_ma.reward_list[id_] and ns_ma.reward_list[id_].stat == 1 then
      return true
    end
  end
  return false
end

function ns_ma.ma_play_map_set_enter(info_)
  ns_ma.play_map_info = info_
end

function ns_ma.play_map_report()
  local fromowid, gameLabel = 0, 0
  local worldDesc = AccountManager:getCurWorldDesc() or getReportRoomDescCache()
  if worldDesc then
    fromowid, gameLabel = worldDesc.fromowid, worldDesc.gameLabel
  elseif ns_ma.play_map_info then
    if ns_ma.play_map_info.fromowid then
      fromowid = ns_ma.play_map_info.fromowid
    end
    if ns_ma.play_map_info.gamelabel then
      gameLabel = ns_ma.play_map_info.gamelabel
    end
  end
  if not fromowid or tonumber(fromowid) == 0 then
    fromowid = CurWorld:getOWID()
  end
  WWW_ma_play_map(fromowid)
  if AccountManager:getMultiPlayer() ~= 0 then
    NotifyServerWhenEnterMap(fromowid, gameLabel, ns_ma.play_map_info or {where = "unknow"})
  end
end

local function requestRewardFunc(taskId, randomIndex)
  local extParam = {
    country = get_game_country(),
    lang = get_game_lang()
  }
  local code, itemmap, avatar_skin_to_minibean = AccountManager:getAccountData():remote_call("shopsvr", "task_reward", taskId, randomIndex or -1, extParam)
  if code == ErrorCode.OK then
    return 0, avatar_skin_to_minibean, itemmap
  else
    return -1
  end
end

ns_ma.func = {
  requestAward = function(task_id, open_cell_id, item_id, bUseOverSeasTemp)
    local ns_ma = _G.ns_ma
    print("requestAward(): task_id = ", task_id)
    print("requestAward(): open_cell_id = ", open_cell_id)
    print("requestAward(): item_id = ", item_id)
    local reward_random = ns_ma.reward_random
    local reward_map = ns_ma.reward_map
    if task_id and 0 < task_id then
      ns_ma.remember_notify_server_receive_award = true
      local result, avatorList, itemmap = requestRewardFunc(task_id, reward_random[task_id] or -1)
      ns_ma.remember_notify_server_receive_award = false
      print("requestAward(): reward_random[task_id] = ", reward_random[task_id])
      if reward_random[task_id] then
        reward_random[task_id] = -1
      end
      if result == 0 then
        print("requestAward(): award unlocked!")
        GetMusicManager():PlaySound2D("sounds/ui/info/book_seriesunlock.ogg", 1)
        if reward_map[task_id] and #reward_map[task_id] == 0 and reward_map[task_id .. "temp"] and 0 < #reward_map[task_id .. "temp"] then
          reward_map[task_id] = copy_table(reward_map[task_id .. "temp"])
        end
        if itemmap then
          reward_map[task_id] = {}
          for key, value in pairs(itemmap) do
            local pair = {id = key, num = value}
            table.insert(reward_map[task_id], pair)
          end
        end
        local reward_list = reward_map[task_id] or {}
        if avatorList then
          Log("award, avatorList:")
          for i = 1, #avatorList do
            for j = 1, #reward_list do
              if reward_list[j].id == avatorList[i][1] then
                reward_list[j].id = 10000
                reward_list[j].num = avatorList[i][2]
              end
            end
          end
        end
        for j = 1, #reward_list do
          if reward_list[j].id == "10003" or reward_list[j].id == "10004" then
            print("requestAward(): reward_list[j].id = ", reward_list[j].id)
            add_miniTreasures_score(reward_list[j])
          end
        end
        SetGameRewardFrameInfo(GetS(3403), reward_list, "", nil, nil, bUseOverSeasTemp)
        print("requestAward(): SetGameRewardFrameInfo")
        ArchievementGetInstance().func:checkReward(task_id)
        print("requestAward(): checkReward")
      else
        Log("unlock award failed! ret=" .. (result or "nil"))
      end
    end
  end,
  getTimeFormat = function(config_)
    if config_.start_time and config_.end_time then
      if get_game_lang() > 0 then
        local end_time_ = uu.get_time_stamp(config_.end_time)
        local end_int_ = end_time_ - getServerNow()
        if get_game_lang() == gb_enumLang.LANGUAGE_JPN then
          return uu.formatLeftTimeJP(end_int_)
        else
          return uu.formatLeftTime(end_int_)
        end
      else
        return string.sub(config_.start_time, 6, 7) .. "." .. string.sub(config_.start_time, 9, 10) .. " ~ " .. string.sub(config_.end_time, 6, 7) .. "." .. string.sub(config_.end_time, 9, 10)
      end
    end
    return ""
  end,
  resetMAUI = function(page)
    local cfg = CanViewMarketActivityMgr.taskCfg
    if cfg and 0 < #cfg then
      ns_ma.open_cell_id = page
      print("resetMAUI(): page = ", page)
      page = page or 1
      if page and cfg[page] and 0 < #cfg[page] then
        local server_config_page = cfg[page]
        print("resetMAUI(): #server_config_page = ", #server_config_page)
        local high_ = 150 + #server_config_page * ns_ma.CELL_HEIGHT
        if high_ < 482 then
          high_ = 482
        end
        getglobal("MarketActivityFrameContentSliderBoxPlane"):SetSize(752, high_)
        for i = 1, ns_ma.content_list_max do
          if i <= #server_config_page then
            local btn_name = "MAFSlideCell" .. i
            getglobal(btn_name):Show()
            local itemCfg = server_config_page[i]
            getglobal(btn_name .. "Title"):SetText(itemCfg.task_title)
            print("resetMAUI(): server_config_page[i] = ", itemCfg)
            local gotoAction = itemCfg.action.action_go
            if gotoAction and 0 < gotoAction then
              getglobal(btn_name .. "Goto"):Show()
              getglobal(btn_name .. "Goto"):SetClientUserData(ns_ma._GOTO_BTN_TYPE_, gotoAction)
              getglobal(btn_name .. "Goto"):SetClientID(itemCfg.task_id)
            else
              getglobal(btn_name .. "Goto"):Hide()
            end
            if server_config_page[i].action_txt then
              getglobal(btn_name .. "GotoText"):SetText(GetS(4084))
            end
            if server_config_page[i].get_txt then
              getglobal(btn_name .. "GetText"):SetText(GetS(4083))
            end
            local gift_ = itemCfg.gifts or {}
            for cc = 1, 5 do
              local reword_node_ = getglobal(btn_name .. "Reward" .. cc)
              reword_node_:SetPoint("topleft", btn_name, "topleft", (cc - 1) * 104 + 19, 56)
              reword_node_:Hide()
              getglobal(btn_name .. "GiftTxt"):SetPoint("topleft", btn_name, "topleft", 40, 45)
              getglobal(btn_name .. "Reward1Name"):Hide()
              getglobal(btn_name .. "PressAD"):Hide()
              getglobal(btn_name .. "GiftTxt"):Hide()
            end
            getglobal("MAFSlideCell" .. i .. "Get"):Show()
            getglobal(btn_name .. "Get"):SetClientUserData(ns_ma._GET_BTN_TASK_ID_, itemCfg.task_id)
            local reward_list = itemCfg.gifts
            for j = 1, 5 do
              local rewardInfo = reward_list[j]
              if rewardInfo then
                getglobal(btn_name .. "Reward" .. j):Show()
                local id_ = rewardInfo.id
                local num_ = rewardInfo.num
                local name_ = getglobal(btn_name .. "Reward" .. j .. "Name")
                local numf_ = getglobal(btn_name .. "Reward" .. j .. "Num")
                local icon_ = getglobal(btn_name .. "Reward" .. j .. "Icon")
                local chip_ = getglobal(btn_name .. "Reward" .. j .. "IconChip")
                local itemDef = ItemDefCsv:get(id_)
                if itemDef then
                  name_:SetText(itemDef.Name)
                  numf_:SetText(num_)
                  if num_ == 0 then
                    numf_:SetText("")
                  end
                end
                if itemDef and itemDef.Chip == 1 then
                  chip_:Show()
                else
                  chip_:Hide()
                end
                g_SetItemTexture(icon_, id_)
                getglobal(btn_name .. "Reward" .. j):SetClientUserData(1, id_)
              end
            end
            getglobal("MAFSlideCell" .. i .. "Date"):SetText(CanViewMarketActivityMgr:GetTimeRange(itemCfg))
          else
            local btn_name = "MAFSlideCell" .. i
            getglobal(btn_name):Show()
          end
        end
      end
    end
    ns_ma.func.updateTabBtns()
    print("resetMAUI(): \230\155\180\230\150\176\228\189\141\231\189\174")
    ns_ma.func.updateCellPos(page)
  end,
  updateTabBtns = function()
    if not CanViewMarketActivityMgr.taskCfg then
      return
    end
    local server_config = CanViewMarketActivityMgr.taskCfg
    local tabMaxCount = ns_ma.fuli_tab_max
    local curSelectIdx = ns_ma.open_cell_id
    local titleDefaultColor = {
      55,
      54,
      48
    }
    local minHeight = 540
    local maxHeight = tabMaxCount * 100 + 31
    local realHeight = #server_config * 100 + 31
    realHeight = minHeight > realHeight and minHeight or realHeight
    realHeight = maxHeight < realHeight and maxHeight or realHeight
    getglobal("MarketActivityFrameFuliSliderBoxPlaneFuli"):SetSize(246, realHeight)
    for i = 1, tabMaxCount do
      local idx_frame = getglobal("MarketActivityFrameFuli" .. i)
      idx_frame:Hide()
      local cfg = server_config[i]
      if cfg then
        local idx_frame_title = getglobal("MarketActivityFrameFuli" .. i .. "BtnTitle")
        local titleName = CanViewMarketActivityMgr:GetTakGroupName(cfg[1].task_group_s2c)
        idx_frame_title:SetText(titleName)
        local useColor = titleDefaultColor
        idx_frame_title:SetTextColor(useColor[1], useColor[2], useColor[3])
        idx_frame:Show()
        local idx_frame_checked = getglobal("MarketActivityFrameFuli" .. i .. "BtnCheckedBG")
        if curSelectIdx == i then
          idx_frame_checked:Show()
        else
          idx_frame_checked:Hide()
        end
      end
    end
  end,
  updateCellPos = function(page)
    getglobal("MarketActivityFrame")
    local start_pos = 0
    local ns_ma = _G.ns_ma
    local server_config = CanViewMarketActivityMgr.taskCfg
    for i = 1, ns_ma.content_list_max do
      local btn_name = "MAFSlideCell" .. i
      if server_config and 0 < #server_config and server_config[page] and server_config[page][i] then
        getglobal(btn_name):SetPoint("top", "MarketActivityFrameContentSliderBoxPlane", "top", 0, start_pos + (i - 1) * ns_ma.CELL_HEIGHT)
        getglobal(btn_name):Show()
      else
        getglobal(btn_name):Hide()
      end
    end
    local height = 0
    for i = 1, ns_ma.fuli_tab_max do
      local btn_name = "MarketActivityFrameFuli" .. i
      getglobal(btn_name):SetPoint("topleft", "MarketActivityFrameFuliSliderBoxPlaneFuli", "topleft", 9, height)
      height = height + 91
    end
  end,
  download_callback_empty = function(ret)
    Log("call download_callback_empty")
    if ret then
      Log("msg=" .. ret)
    end
  end,
  check_can_show = function(task_data)
    local ret_ = ns_ma.func.__check_can_show(task_data)
    if not ret_ then
      Log("======ma_check_show_conditions_false=====ma====" .. (task_data.id or "no_id") .. " / " .. (task_data.title or "no_title"))
    end
    return ret_
  end
}

function ns_ma.func.requestAward(task_id, open_cell_id, item_id, bUseOverSeasTemp)
  local ns_ma = _G.ns_ma
  print("requestAward(): task_id = ", task_id)
  print("requestAward(): open_cell_id = ", open_cell_id)
  print("requestAward(): item_id = ", item_id)
  local reward_random = ns_ma.reward_random
  local reward_map = ns_ma.reward_map
  if task_id and 0 < task_id then
    ns_ma.remember_notify_server_receive_award = true
    local result, avatorList, itemmap = requestRewardFunc(task_id, reward_random[task_id] or -1)
    ns_ma.remember_notify_server_receive_award = false
    print("requestAward(): reward_random[task_id] = ", reward_random[task_id])
    if reward_random[task_id] then
      reward_random[task_id] = -1
    end
    if result == 0 then
      print("requestAward(): award unlocked!")
      GetMusicManager():PlaySound2D("sounds/ui/info/book_seriesunlock.ogg", 1)
      if reward_map[task_id] and #reward_map[task_id] == 0 and reward_map[task_id .. "temp"] and 0 < #reward_map[task_id .. "temp"] then
        reward_map[task_id] = copy_table(reward_map[task_id .. "temp"])
      end
      if itemmap then
        reward_map[task_id] = {}
        for key, value in pairs(itemmap) do
          local pair = {id = key, num = value}
          table.insert(reward_map[task_id], pair)
        end
      end
      local reward_list = reward_map[task_id] or {}
      if avatorList then
        Log("award, avatorList:")
        for i = 1, #avatorList do
          for j = 1, #reward_list do
            if reward_list[j].id == avatorList[i][1] then
              reward_list[j].id = 10000
              reward_list[j].num = avatorList[i][2]
            end
          end
        end
      end
      for j = 1, #reward_list do
        if reward_list[j].id == "10003" or reward_list[j].id == "10004" then
          print("requestAward(): reward_list[j].id = ", reward_list[j].id)
          add_miniTreasures_score(reward_list[j])
        end
      end
      SetGameRewardFrameInfo(GetS(3403), reward_list, "", nil, nil, bUseOverSeasTemp)
      print("requestAward(): SetGameRewardFrameInfo")
      ArchievementGetInstance().func:checkReward(task_id)
      print("requestAward(): checkReward")
    else
      Log("unlock award failed! ret=" .. (result or "nil"))
    end
  end
end

function ns_ma.func.__check_can_show(task_data)
  local ns_ma = _G.ns_ma
  if task_data then
    if task_data.id then
    else
      Log("call check_can_show ========task_no_id============= ")
    end
    if task_data.show_time then
      local show_time_ = uu.get_time_stamp(task_data.show_time)
      if show_time_ > os.time() then
        Log("show_time_=" .. show_time_ .. " / " .. os.time())
        return false
      end
    elseif task_data.start_time then
      local start_time_ = uu.get_time_stamp(task_data.start_time)
      if start_time_ > os.time() then
        Log("__check_can_show(): start_time=" .. start_time_ .. " / " .. os.time())
        return false
      end
    end
    if task_data.close_time then
      local close_time_ = uu.get_time_stamp(task_data.close_time)
      if close_time_ < os.time() then
        Log("__check_can_show():close_time=" .. close_time_ .. " / " .. os.time())
        return false
      end
    end
    local reward_list_task = ns_ma.reward_list[task_data.id]
    if type(reward_list_task) == "table" and reward_list_task.hide == 4 then
      Log("hide==4")
      return false
    end
    if task_data.hide == 1 then
      if reward_list_task and reward_list_task.stat == 2 then
        Log("hide cell task_id=" .. task_data.id .. ", v.stat=2")
        return false
      end
    elseif task_data.hide == 2 then
      if reward_list_task and reward_list_task.stat == 1 then
      else
        Log("hide cell task_id=" .. task_data.id .. ", v.stat~=1")
        return false
      end
    elseif task_data.hide ~= 3 or reward_list_task and reward_list_task.stat and 1 <= reward_list_task.stat then
    else
      repeat
        Log("hide cell task_id=" .. task_data.id .. ", v.stat<1")
        do return false end
        break -- pseudo-goto
      until true
    end
    if task_data.pos and task_data.pos ~= 1 then
      return false
    end
    if task_data.get_btn_action then
      Log(" find get_btn_action=" .. task_data.get_btn_action)
      if task_data.get_btn_action == "ad" then
        if t_ad_data.canShow(9) then
          Log("get_btn_action ad9, t_ad_data.canShow true")
          if not reward_list_task then
            ns_ma.reward_list[task_data.id] = {}
            reward_list_task = ns_ma.reward_list[task_data.id]
          end
          reward_list_task.has_ad = 1
        elseif get_game_env() == 1 and GetClientInfo():getApiId() == 999 then
          if not reward_list_task then
            ns_ma.reward_list[task_data.id] = {}
            reward_list_task = ns_ma.reward_list[task_data.id]
          end
          reward_list_task.has_ad = 1
          task_data.title = task_data.id .. "-\230\181\139\232\175\149\231\169\186\229\185\191\229\145\138ad9"
          task_data.iconUrl = "http://imgwsdl.vivo.com.cn/appstore/developer/icon/20180807/20180807121104553016.png"
          local txt_ad15_ = "\229\185\191\229\145\138\228\189\1419\230\181\139\232\175\149\230\149\176\230\141\174\230\141\162\232\161\1401\230\141\162\232\161\1402\230\141\162\232\161\1403\230\141\162\232\161\1404\230\141\162\232\161\1405\230\141\162\232\161\1406\230\141\162\232\161\1407\230\141\162\232\161\1408vivo15"
          task_data.gift = task_data.gift or {}
          task_data.gift.txt = Utf8StringSub(txt_ad15_, 27)
          task_data.gift.txt = Utf8StringInsert(task_data.gift.txt, 14, "\n")
        else
          Log("get_btn_action ad9, t_ad_data.canShow false")
          return false
        end
      elseif task_data.get_btn_action == "ad15" then
        if t_ad_data.canShow(15) then
          Log("get_btn_action ad15, t_ad_data.canShow true")
          if not reward_list_task then
            ns_ma.reward_list[task_data.id] = {}
            reward_list_task = ns_ma.reward_list[task_data.id]
          end
          reward_list_task.has_ad15 = 1
          local info_ = getSdkAdInfo()
          Log("call getSdkAdInfo=[" .. (info_ or "nil") .. "]")
          if info_ and 10 < #info_ then
            local ret = JSON:decode(info_)
            if ret and type(ret) == "table" then
              if not task_data.title or not (#task_data.title > 0) then
                task_data.title = Utf8StringSub(ret.title or "", 22)
              end
              task_data.iconUrl = ret.iconUrl or ""
              task_data.gift = task_data.gift or {}
              if not task_data.gift.txt or not (#task_data.gift.txt > 0) then
                task_data.gift.txt = Utf8StringSub(ret.desc or "", 27)
                task_data.gift.txt = Utf8StringInsert(task_data.gift.txt, 14, "\n")
              end
            end
          end
          if task_data.iconUrl and #task_data.iconUrl > 5 then
          else
            Log("get_btn_action ad15, t_ad_data.canShow true, but iconUrl is nil")
            return false
          end
        elseif get_game_env() == 1 and GetClientInfo():getApiId() == 999 then
          if not reward_list_task then
            ns_ma.reward_list[task_data.id] = {}
            reward_list_task = ns_ma.reward_list[task_data.id]
          end
          reward_list_task.has_ad15 = 1
          task_data.title = task_data.id .. "-\230\181\139\232\175\149\231\169\186\229\185\191\229\145\138ad15"
          task_data.iconUrl = "http://imgwsdl.vivo.com.cn/appstore/developer/icon/20180807/20180807121104553016.png"
          local txt_ad15_ = "\229\185\191\229\145\138\228\189\141\229\141\129\228\186\148\230\181\139\232\175\149\230\149\176\230\141\174\230\141\162\232\161\1401\230\141\162\232\161\1402\230\141\162\232\161\1403\230\141\162\232\161\1404\230\141\162\232\161\1405\230\141\162\232\161\1406\230\141\162\232\161\1407\230\141\162\232\161\1408vivo15"
          task_data.gift = task_data.gift or {}
          task_data.gift.txt = Utf8StringSub(txt_ad15_, 27)
          task_data.gift.txt = Utf8StringInsert(task_data.gift.txt, 14, "\n")
        else
          Log("get_btn_action ad15, t_ad_data.canShow false")
          return false
        end
      elseif task_data.get_btn_action == "ad27" then
        if t_ad_data.canShow(27) then
          Log("get_btn_action 27, t_ad_data.canShow true")
          if not reward_list_task then
            Log("get_btn_action 27, not reward_list_task")
            ns_ma.reward_list[task_data.id] = {10000}
            reward_list_task = ns_ma.reward_list[task_data.id]
          else
            Log("get_btn_action 27, reward_list_task")
            ns_ma.reward_list[task_data.id] = {10000}
            reward_list_task = ns_ma.reward_list[task_data.id]
          end
          reward_list_task.has_ad27 = 1
        elseif get_game_env() == 1 and GetClientInfo():getApiId() == 999 then
          if not reward_list_task then
            ns_ma.reward_list[task_data.id] = {}
            reward_list_task = ns_ma.reward_list[task_data.id]
          end
          reward_list_task.has_ad = 1
          task_data.title = task_data.id .. "-\230\181\139\232\175\149\231\169\186\229\185\191\229\145\138ad27"
          task_data.iconUrl = "http://imgwsdl.vivo.com.cn/appstore/developer/icon/20180807/20180807121104553016.png"
          local txt_ad27_ = "\229\185\191\229\145\138\228\189\14127\230\181\139\232\175\149\230\149\176\230\141\174\230\141\162\232\161\1401\230\141\162\232\161\1402\230\141\162\232\161\1403\230\141\162\232\161\1404\230\141\162\232\161\1405\230\141\162\232\161\1406\230\141\162\232\161\1407\230\141\162\232\161\1408vivo15"
          task_data.gift = task_data.gift or {}
          task_data.gift.txt = Utf8StringSub(txt_ad27_, 27)
          task_data.gift.txt = Utf8StringInsert(task_data.gift.txt, 14, "\n")
        else
          Log("get_btn_action ad27, t_ad_data.canShow false")
          return false
        end
      elseif task_data.get_btn_action == "ad26" then
        if t_ad_data.canShow(26) then
          Log("get_btn_action 26, t_ad_data.canShow true")
          if not reward_list_task then
            Log("get_btn_action 26, not reward_list_task")
            ns_ma.reward_list[task_data.id] = {10000}
            reward_list_task = ns_ma.reward_list[task_data.id]
          else
            Log("get_btn_action 26, reward_list_task")
            ns_ma.reward_list[task_data.id] = {10000}
            reward_list_task = ns_ma.reward_list[task_data.id]
          end
          reward_list_task.has_ad26 = 1
        elseif get_game_env() == 1 and GetClientInfo():getApiId() == 999 then
          if not reward_list_task then
            ns_ma.reward_list[task_data.id] = {}
            reward_list_task = ns_ma.reward_list[task_data.id]
          end
          reward_list_task.has_ad26 = 1
          task_data.title = task_data.id .. "-\230\181\139\232\175\149\231\169\186\229\185\191\229\145\138ad26"
          task_data.iconUrl = "http://imgwsdl.vivo.com.cn/appstore/developer/icon/20180807/20180807121104553016.png"
          local txt_ad26_ = "\229\185\191\229\145\138\228\189\14127\230\181\139\232\175\149\230\149\176\230\141\174\230\141\162\232\161\1401\230\141\162\232\161\1402\230\141\162\232\161\1403\230\141\162\232\161\1404\230\141\162\232\161\1405\230\141\162\232\161\1406\230\141\162\232\161\1407\230\141\162\232\161\1408vivo15"
          task_data.gift = task_data.gift or {}
          task_data.gift.txt = Utf8StringSub(txt_ad26_, 26)
          task_data.gift.txt = Utf8StringInsert(task_data.gift.txt, 14, "\n")
        else
          Log("get_btn_action ad26, t_ad_data.canShow false")
          return false
        end
      end
    end
    if not ma_check_show_conditions(task_data, "ma") then
      return false
    end
    local apiid_ = GetClientInfo():getApiId()
    local task_conditions = task_data.task_conditions
    if task_conditions and task_conditions.start_game_out and (apiid_ == 13 or apiid_ == 36 or apiid_ == 21 or apiid_ == 12 or apiid_ == 54) then
      Log("hide start_game_out 13 or 36 ==" .. task_conditions.start_game_out)
      if type(task_conditions.start_game_out) == "number" and task_conditions.start_game_out == apiid_ then
        ns_ma.server_config_start_game_out = task_data
        ns_ma.reward_map[task_data.id] = task_data.gift or {}
        ChannelRewardPresenter:requestSaveRewardTask(task_data)
      end
      return false
    end
    if task_data.start_game_out_extra and (apiid_ == 13 or apiid_ == 54) and (task_data.start_game_out_extra == 13 or task_data.start_game_out_extra == 54) then
      Log("start_game_out_extra 13 or 54 ==" .. task_data.start_game_out_extra)
      ns_ma.reward_map[task_data.id] = task_data.gift or {}
      ChannelRewardPresenter:requestSaveExtraRewardTask(task_data)
      return false
    end
    Log("can show:" .. task_data.id)
    return true
  end
  Log("call ma check_can_show no task_data")
  return false
end

function ns_ma.func.getTimeFormat(config_)
  if config_.start_time and config_.end_time then
    if get_game_lang() > 0 then
      local end_time_ = uu.get_time_stamp(config_.end_time)
      local end_int_ = end_time_ - getServerNow()
      if get_game_lang() == gb_enumLang.LANGUAGE_JPN then
        return uu.formatLeftTimeJP(end_int_)
      else
        return uu.formatLeftTime(end_int_)
      end
    else
      return string.sub(config_.start_time, 6, 7) .. "." .. string.sub(config_.start_time, 9, 10) .. " ~ " .. string.sub(config_.end_time, 6, 7) .. "." .. string.sub(config_.end_time, 9, 10)
    end
  end
  return ""
end

function OnMaUpdate(msg_)
  Log("call OnMaUpdate")
  if type(msg_) == "table" then
    if msg_.mtype == "get_reward_list" then
      ActivityMainCtrl:RequestWelfareRewardData()
    elseif msg_.mtype == "welfare_love_total_num" then
      Charity201903:UpLoveHeartInfo(true)
    elseif msg_.mtype == "real_authed" then
      ActivityMainCtrl:RequestWelfareRewardData()
      if IdentityNameAuthClass.IsAutoAward then
        MAFRewardsGet(IdentityNameAuthClass.maid, IDGetMarketActivity(IdentityNameAuthClass.maid))
      end
    elseif msg_.mtype == "new_real_auth" then
      print("new_real_auth")
    elseif msg_.mtype == "phone_binding" then
      ActivityMainCtrl:RequestWelfareRewardData()
      if PhtoneBindingAwardClass and PhtoneBindingAwardClass.IsAutoAward then
        MAFRewardsGet(PhtoneBindingAwardClass.maid, IDGetMarketActivity(PhtoneBindingAwardClass.maid))
      end
    elseif msg_.mtype == "bind_email" then
      ActivityMainCtrl:RequestWelfareRewardData()
      if EmailBindingAwardClass and EmailBindingAwardClass.IsAutoAward then
        MAFRewardsGet(EmailBindingAwardClass.maid, IDGetMarketActivity(EmailBindingAwardClass.maid))
      end
    else
      Log("ERROR: OnMaUpdate unkown mtype")
    end
  else
    Log("ERROR: OnMaUpdate msg not table")
  end
end

function ma_check_show_conditions(task_data_, type_)
  local data_
  if task_data_.conditions then
    data_ = task_data_.conditions
  else
    data_ = task_data_
  end
  if data_ then
    if data_.super_uin_list then
      local uin = AccountManager:getUin()
      local pos_ = string.find("," .. data_.super_uin_list .. ",", "," .. uin .. ",")
      if pos_ then
        Log("in slist")
        return true
      end
    end
    if data_.uin_list then
      local uin = AccountManager:getUin()
      local pos_ = string.find("," .. data_.uin_list .. ",", "," .. uin .. ",")
      if pos_ then
      else
        Log("not in uin_list")
        return false
      end
    end
    if data_.uin_min then
      local uin = AccountManager:getUin()
      if uin and uin >= data_.uin_min then
      else
        Log("uin_min")
        return false
      end
    end
    if data_.uin_max then
      local uin = AccountManager:getUin()
      if uin and uin <= data_.uin_max then
      else
        Log("uin_max")
        return false
      end
    end
    if data_.lang then
      local lang_ = get_game_lang()
      if data_.lang == lang_ then
      else
        Log("lang not match= " .. data_.lang .. " / " .. lang_)
        return false
      end
    end
    if data_.langs then
      local lang_ = get_game_lang()
      local finder_ = "," .. lang_ .. ","
      local ret = string.find("," .. data_.langs .. ",", finder_)
      Log(finder_ .. " | " .. data_.langs .. " | " .. (ret or "nil"))
      if ret then
      else
        Log("langs=" .. data_.langs .. " / " .. lang_)
        return false
      end
    end
    if not (data_.apiid and type(data_.apiid) == "number" and data_.apiid > 0) or data_.apiid == GetClientInfo():getApiId() then
    else
      Log("apiid")
      return false
    end
    if data_.apiids and type(data_.apiids) == "string" then
      local finder_ = "," .. GetClientInfo():getApiId() .. ","
      local ret = string.find("," .. data_.apiids .. ",", finder_)
      Log(finder_ .. " | " .. data_.apiids .. " | " .. (ret or "nil"))
      if ret then
      else
        Log("apiids")
        return false
      end
    end
    if data_.apiids_no and type(data_.apiids_no) == "string" then
      local finder_ = "," .. GetClientInfo():getApiId() .. ","
      local ret = string.find("," .. data_.apiids_no .. ",", finder_)
      Log("appids= " .. finder_ .. " | " .. data_.apiids_no .. " | " .. (ret or "nil"))
      if ret then
        Log("apiids_no")
        return false
      end
    end
    if data_.version_min then
      local version_min_ = GetClientInfo():clientVersionFromStr(data_.version_min)
      local version_now_ = GetClientInfo():GetClientVersion()
      if version_min_ > version_now_ then
        Log("version_min_=" .. version_min_ .. "/" .. version_now_)
        return false
      end
    end
    if data_.version_max then
      local version_max_ = GetClientInfo():clientVersionFromStr(data_.version_max)
      local version_now_ = GetClientInfo():GetClientVersion()
      if version_max_ < version_now_ then
        Log("version_max_=" .. version_max_ .. "/" .. version_now_)
        return false
      end
    end
    if data_.reg_day_min then
      if AccountManager.get_account_create_time then
        local time_ = AccountManager:get_account_create_time() or 0
        if 0 < time_ then
          local day_ = math.floor((getServerNow() - time_) / 86400)
          if day_ >= data_.reg_day_min then
          else
            Log("reg_day_min check fail: " .. day_ .. "/" .. data_.reg_day_min)
            return false
          end
        end
      else
        Log("reg_day_min check fail: not get_account_create_time")
        return false
      end
    end
    if data_.reg_day_max then
      if AccountManager.get_account_create_time then
        local time_ = AccountManager:get_account_create_time() or 0
        if 0 < time_ then
          local day_ = math.floor((getServerNow() - time_) / 86400)
          if day_ <= data_.reg_day_max then
          else
            Log("reg_day_max check fail: " .. day_ .. "/" .. data_.reg_day_max)
            return false
          end
        end
      else
        Log("reg_day_max check fail: not get_account_create_time")
        return false
      end
    end
    if data_.afk_day_min then
      if ns_ma.reward_list and ns_ma.reward_list.afk_time then
        if ns_ma.reward_list.afk_time >= data_.afk_day_min * 86400 then
        else
          Log("afk_day_min: afk_time check fail:" .. data_.afk_day_min)
          return false
        end
      else
        Log("afk_day_min: no afk_time")
        return false
      end
    end
    if not (data_.afk_day_max and ns_ma.reward_list and ns_ma.reward_list.afk_time) or ns_ma.reward_list.afk_time <= data_.afk_day_max * 86400 then
    else
      Log("afk_day_max: afk_time check fail:" .. data_.afk_day_max)
      return false
    end
    if data_.recharge_total_min then
      if AccountManager.recharge_minicoin_total then
        local minicoin_ = AccountManager:recharge_minicoin_total() or 0
        if minicoin_ >= data_.recharge_total_min then
        else
          Log("recharge_total_min check fail: " .. minicoin_ .. "/" .. data_.recharge_total_min)
          return false
        end
      else
        Log("recharge_total_min check fail: not recharge_minicoin_total")
        return false
      end
    end
    if data_.recharge_total_max then
      if AccountManager.recharge_minicoin_total then
        local minicoin_ = AccountManager:recharge_minicoin_total() or 0
        if minicoin_ <= data_.recharge_total_max then
        else
          local bShow = false
          if task_data_ and task_data_.id then
            local reward_list_task = ns_ma.reward_list[task_data_.id]
            if reward_list_task and reward_list_task.stat == 1 then
              bShow = true
            end
          end
          Log("recharge_total_max check fail: " .. minicoin_ .. "/" .. data_.recharge_total_max)
          if not bShow then
            return false
          end
        end
      else
        Log("recharge_total_max check fail: not recharge_minicoin_total")
        return false
      end
    end
    if data_.tag_area then
      if AccountManager.account and AccountManager.account.svrinfo then
        local area
        if isAbroadEvn() == false and AccountManager.account.svrinfo.city then
          area = AccountManager.account.svrinfo.city
        elseif isAbroadEvn() and AccountManager.account.svrinfo.country then
          area = AccountManager.account.svrinfo.country
        else
          return false
        end
        local ret = string.find(data_.tag_area, area)
        if ret then
        else
          return false
        end
      else
        return false
      end
    end
    if data_.tag_create_time then
      if AccountManager.get_account_create_time then
        local time_ = AccountManager:get_account_create_time() or 0
        if 0 < time_ then
          local _, _, y, m, d, y1, m1, d1 = string.find(data_.tag_create_time, "(%d+)/(%d+)/(%d+)-(%d+)/(%d+)/(%d+)")
          local min_time = os.time({
            year = y,
            month = m,
            day = d
          })
          local max_time = os.time({
            year = y1,
            month = m1,
            day = d1
          })
          if not (min_time and max_time) or time_ >= min_time and time_ <= max_time then
          else
            return false
          end
        end
      else
        return false
      end
    end
    if data_.tag_recur_user then
      if ns_advert.user_tag then
        if ns_advert.user_tag.active_7days ~= nil and ns_advert.user_tag.active_7days ~= 0 then
          return false
        end
      else
        return false
      end
    end
    if data_.tag_pay_money then
      if ns_advert.user_tag then
        if data_.tag_pay_money == 1 then
          if ns_advert.user_tag.pay_money == nil or ns_advert.user_tag.pay_money == 0 then
            return false
          end
        elseif data_.tag_pay_money == 2 and ns_advert.user_tag.pay_money ~= nil then
          return false
        end
      else
        return false
      end
    end
    if data_.tag_active_day then
      if ns_advert.user_tag and ns_advert.user_tag.active_7days and 0 < ns_advert.user_tag.active_7days then
        local _, _, d1, d2 = string.find(data_.tag_active_day, "(%d+)-(%d+)")
        d1 = tonumber(d1)
        d2 = tonumber(d2)
        if d1 and d2 and d1 <= ns_advert.user_tag.active_7days and d2 >= ns_advert.user_tag.active_7days then
        else
          return false
        end
      else
        return false
      end
    end
    if data_.tag_age and isAbroadEvn() == false then
      if ns_advert.user_tag and ns_advert.user_tag.birthday then
        local _, _, age1, age2 = string.find(data_.tag_age, "(%d+)-(%d+)")
        local min_time = os.time({
          year = os.date("%Y") - age2,
          month = 1,
          day = 1
        })
        local max_time = os.time({
          year = os.date("%Y") - age1,
          month = 12,
          day = 31
        })
        local _, _, y, m, d = string.find(ns_advert.user_tag.birthday, "(%d+)-(%d+)-(%d+)")
        local birth_time = os.time({
          year = y,
          month = m,
          day = d
        })
        if min_time and max_time and birth_time and min_time <= birth_time and max_time >= birth_time then
        else
          return false
        end
      else
        return false
      end
    end
    if not data_.tag_sex or isAbroadEvn() ~= false or ns_advert.user_tag and ns_advert.user_tag.sex and ns_advert.user_tag.sex == data_.tag_sex then
    else
      return false
    end
    if type_ == "ma" then
      if isAbroadEvn() and not task_data_.title then
        Log("no_title")
        return false
      end
    else
      if type_ == "ad" then
      else
      end
    end
  end
  return true
end

local reqMAInfo = {
  Config = {},
  Award = {}
}

function requestMaketActivityAward(id)
  while not ns_http do
    threadpool:wait(0)
  end
  local timeout = timeout or config and config.timeout or 30
  local seq = gen_gid()
  local url_ = g_http_root_map .. "/miniw/php_cmd?act=get_reward_list&target=" .. id .. "&" .. http_getS1() .. "&" .. addWWWGrlc()
  threadpool:work(function()
    local function ma_callback(ret)
      threadpool:notify(seq, ErrorCode.OK, ret)
    end
    
    threadpool:wait(0.2)
    ns_http.func.rpc(url_, ma_callback, nil, nil, true)
  end)
  return threadpool:wait(seq, timeout)
end

function requestMaketActivityConfig(id)
  while not ns_http do
    threadpool:wait(0)
  end
  local timeout = timeout or config and config.timeout or 30
  local seq = gen_gid()
  local url_ = g_http_root_map .. "/miniw/php_cmd?act=get_reward_list&target=" .. id .. "&" .. http_getS1() .. "&" .. addWWWGrlc()
  threadpool:work(function()
    local function ma_callback(ret)
      threadpool:notify(seq, ErrorCode.OK, ret)
    end
    
    threadpool:wait(0.2)
    ns_http.func.rpc(url_, ma_callback, nil, nil, true)
  end)
  return threadpool:wait(seq, timeout)
end

function IDGetMarketActivity(id)
  local num = 0
  while true do
    num = num + 1
    threadpool:wait(1)
    if ns_ma and ns_ma.server_config and 0 < #ns_ma.server_config then
      for k, v in pairs(ns_ma.server_config) do
        if type(v) == "table" then
          for p, q in pairs(v) do
            if type(q) == "table" and tonumber(q.id) == id then
              return q
            end
          end
        end
      end
      return nil
    end
    if 60 < num then
      return nil
    end
  end
end

function IDGetAllMarketActivity(id)
  local num = 0
  while true do
    num = num + 1
    threadpool:wait(1)
    if ns_ma and ns_ma.welfare_config then
      for k, v in pairs(ns_ma.welfare_config) do
        if type(v) == "table" then
          for p, q in pairs(v) do
            if type(q) == "table" and tonumber(q.id) == id then
              return q
            end
          end
        end
      end
      return nil
    end
    if 60 < num then
      return nil
    end
  end
end

function MARewardBtnTemplate_OnClick()
  Log("MARewardBtnTemplate_OnClick:")
  local server_config_ = CanViewMarketActivityMgr.taskCfg[ns_ma.open_cell_id][this:GetParentFrame():GetClientID()]
  if not server_config_ then
    return
  end
  local index = this:GetClientID()
  MiniLog("gifts is", table2json(server_config_.gifts))
  local gift_ = server_config_.gifts[index]
  SetMTipsInfo(-1, this:GetName(), true, gift_.id)
end

function MAFBtnPressAD_OnClick()
  local task_id_ = this:GetClientUserData(ns_ma._GET_BTN_TASK_ID_)
  Log("press MAFBtnPressAD_OnClick " .. (task_id_ or "nil"))
  StatisticsAD("onclick", 15)
  SdkAdOnClick()
end

function MARewardBtnTemplate_OnMouseEnter_PC()
  Log("MARewardBtnTemplate_OnMouseEnter_PC:")
  MARewardBtnTemplate_OnClick()
end

function MARewardBtnTemplate_OnMouseLeave_PC()
  HideMTipsInfo()
end

function UpdateActivityRewardListByItemid(id)
  if id == 10003 or id == 10004 then
    ActivityMainCtrl:RequestWelfareRewardData()
  end
end
