local mgr = Class("activityWholeCreateMgr")
local saveImgKey = "WholeCreateBGImage"
local activityName = "quanming_creation_festival"
local instance, lastReqTime

function mgr:GetInst()
  if instance == nil then
    instance = ClassList.activityWholeCreateMgr.instance()
  end
  return instance
end

function mgr:Init()
  self:RegisterEvent()
end

function mgr:OpenVoteView(mapId)
  if lastReqTime and os.time() - lastReqTime < 1 then
    return
  end
  lastReqTime = os.time()
  activity_whole_create_cfg.tipMapId = mapId
  if activity_whole_create_cfg.seasonId == "" then
    activity_whole_create_service:ReqCurrentSeasonId()
    activity_whole_create_service:ReqCfg()
  end
  local miniUIManager = GetInst("MiniUIManager")
  miniUIManager:OpenUI("voteView", "miniui/miniworld/activity_whole_people_create", "activityWholeCreateVoteAutoGen", {})
end

function mgr:CloseVoteView()
  local miniUIManager = GetInst("MiniUIManager")
  miniUIManager:CloseUI("activityWholeCreateVoteAutoGen")
  GetInst("eventMgr"):dispatch(GameEnum.eEvent.ePageClose, {
    pageName = "WholeCreateMainView"
  })
end

function mgr:OpenShareView()
  local miniUIManager = GetInst("MiniUIManager")
  miniUIManager:OpenUI("share", "miniui/miniworld/activity_whole_people_create", "activityWholeCreateShareAutoGen", {})
end

function mgr:CloseShareView()
  local miniUIManager = GetInst("MiniUIManager")
  miniUIManager:CloseUI("activityWholeCreateShareAutoGen")
end

function mgr:OpenRankView()
  local miniUIManager = GetInst("MiniUIManager")
  miniUIManager:OpenUI("rankView", "miniui/miniworld/activity_whole_people_create", "activityWholeCreateRankAutoGen", {})
end

function mgr:CloseRankView()
  local miniUIManager = GetInst("MiniUIManager")
  miniUIManager:CloseUI("activityWholeCreateRankAutoGen")
end

function mgr:OnGetCfg(cfgData)
  if not cfgData or #cfgData == 0 then
    return
  end
  if 1 < #cfgData then
    table.sort(cfgData, function(cfg1, cfg2)
      return cfg1.id > cfg2.id
    end)
    for i = #cfgData, 1, -1 do
      local tempCfg = cfgData[i]
      for i, v in ipairs(tempCfg.langConfig) do
        if tonumber(v.langId) == get_game_lang() then
          activity_whole_create_cfg.langCfg = v
          activity_whole_create_cfg.showCfg = tempCfg
          return
        end
      end
    end
  else
    activity_whole_create_cfg.showCfg = cfgData[1]
    for i, v in ipairs(activity_whole_create_cfg.showCfg.langConfig) do
      if tonumber(v.langId) == tonumber(get_game_lang()) then
        activity_whole_create_cfg.langCfg = v
        return
      end
    end
  end
end

function mgr:DownLoadImg(img)
  img = activity_whole_create_cfg.showCfg.backgroundImage
  if img == "" then
    self:OnDownLoadBgImgSuccess(nil, "")
  else
    local cache_file_path = "data/http/thumbs/wholeCreateActivityBg.png"
    
    local function downLoadImg()
      print("start download img", img)
      ns_http.func.downloadPng(img, cache_file_path, nil, nil, function()
        self:OnDownLoadBgImgSuccess(img, cache_file_path)
      end)
    end
    
    if getkv(saveImgKey) == img and gFunc_isStdioFileExist(cache_file_path) then
      self:OnDownLoadBgImgSuccess(nil, cache_file_path)
    else
      if gFunc_isStdioFileExist(cache_file_path) then
        gFunc_deleteStdioFile(cache_file_path)
      end
      downLoadImg()
    end
  end
end

function mgr:OnDownLoadBgImgSuccess(fileName, filePath, userdatas)
  print("invoke down load bg success")
  if gFunc_isStdioFileExist(filePath) then
    print("start set image", filePath)
    self.BgImgPath = filePath
    local eventMgr = GetInst("eventMgr")
    eventMgr:dispatch(EnumGameEvent.WholeCreate_BGDownLoadSuccess)
    setkv(saveImgKey, fileName)
  end
end

function mgr:JumpWholeCreateView(viewType)
  self:OpenVoteView()
  if tostring(viewType) == 1 then
    self:OpenRankView()
  end
end

function mgr:MiniLobbyWholeCreateBtn_OnClick()
  self:OpenVoteView()
end

function mgr:RegisterEvent()
  self:RegisterWholeCreateEvent(EnumGameEvent.TaskService_GetTaskStatus, self.OnGetTaskStatue, self)
  self:RegisterWholeCreateEvent(EnumGameEvent.TaskService_GetTaskCfg, self.OnGetTaskCfg, self)
  self:RegisterWholeCreateEvent(EnumGameEvent.TaskService_GetReceiveGifts, self.OnGetReceiveGifts, self)
end

function mgr:RegisterWholeCreateEvent(eventName, callback)
  local eventMgr = GetInst("eventMgr")
  local registerName = eventName .. "_" .. TaskType.wholeCreate
  eventMgr:register(registerName, callback, self)
end

function mgr:ReqCfg()
  taskService:CreateTaskSendMsg(TaskType.wholeCreate)
  taskService:SetGetTaskCfg()
  taskService:SendTaskMsg()
end

function mgr:OnGetTaskStatue(eventName, msg)
  self.taskStatusData = msg.data
  print("Whole create mgt get status :OnGetTaskStatue", self.taskStatusData)
end

function mgr:OnGetTaskCfg(eventName, msg)
  self.taskCfgData = msg.data
end

function mgr:ReqGetGift(taskId)
  taskService:CreateTaskSendMsg(TaskType.wholeCreate)
  taskService:SetReceiveGift(taskId)
  taskService:SendTaskMsg()
end

function mgr:OnGetReceiveGifts()
  taskService:RefreshTaskStatus(TaskType.wholeCreate)
end

function mgr:GetShareUrl(shareParam)
  if shareParam == nil then
    ShowGameTips("Error: not have set share param!")
    return
  end
  local socal_param = {
    campaign = "createevent_share",
    map_id = shareParam.mapId,
    share_uin = AccountManager:getUin() or 0,
    source = shareParam.sourceType
  }
  t_share_data.socialParams = socal_param
  local url = ClientUrl:GetUrlString("MapShareLink")
  local extParam = {
    campaign = "createevent_share",
    source = shareParam.sourceType,
    share_uin = AccountManager:getUin() or get_default_uin(),
    referrer = self:getReferrer(shareParam.sourceType)
  }
  local param = {
    lang = get_game_lang(),
    country = get_game_country_format(),
    uin = AccountManager:getUin() or get_default_uin(),
    nickname = AccountManager:getNickName(),
    param = table2json(extParam),
    deeplink_param = self:GetDeepLink(shareParam),
    title = GetS(55240)
  }
  url = url .. "?" .. httpServer:GetParamStrEncode(param)
  return url
end

function mgr:GetDeepLink(shareParam)
  local deeplinkValueUrl = "i-miniworld-creata://homepage/wholeCreateActivity"
  local deeplinkValueParam = {
    content_id = shareParam.mapId,
    is_pop = 1,
    referrer = httpServer:GetParamStrEncode(self:getReferrer(shareParam.sourceType))
  }
  local deeplinkValue = deeplinkValueUrl .. "?" .. httpServer:GetParamStrEncode(deeplinkValueParam)
  local deeplink_param = {
    url = "https://i-miniworld-creata.onelink.me/j3G1",
    pid = "client_feature",
    c = "createevent_share",
    af_web_dp = "https://www.miniworldgame.com/",
    af_dp = "i-miniworld-creata://home",
    deep_link_value = deeplinkValue,
    af_force_deeplink = "true"
  }
  return table2json(deeplink_param)
end

function mgr:getReferrer(source)
  return {
    channel = "activity",
    medium = "social_share",
    source = source,
    campaign = "createevent_share"
  }
end
