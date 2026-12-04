local ctrl = Class("activityWholeCreateVoteCtrl", ClassList.UIBaseCtrl)
local mapIds = {
  "28197470716337",
  "74780704970994",
  "17597595822079",
  "33274122619962",
  "7216554358816",
  "53207121059141",
  "33402985191858"
}
local FindTime

function ctrl:Create(param)
  return ClassList[self.className].new(param)
end

function ctrl:RegisterUIEvents()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  local MiniUIComponents = GetInst("MiniUIComponents")
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.share_btn, UIEventType_Click, self.shareBtnOnClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.goto_btn, UIEventType_Click, self.gotoBtnOnClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.rule_btn, UIEventType_Click, self.ruleBtnOnClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.close_btn, UIEventType_Click, self.closeBtnOnClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.find_input, UIEventType_LostFocus, self.findInputLostFocus, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.find_input, UIEventType_GainFocus, self.findInputGetFocus, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.search_btn, UIEventType_Click, self.clickSearch, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.rank_btn, UIEventType_Click, self.rankBtnOnClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.goto_btn_lock, UIEventType_Click, self.gotoBtnOnLockClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.reward_list, UIEventType_ClickItem, self.RewardItemClick, self)
  MiniUIComponents:setCallbackWithCaller(self.view.widgets.map_list, "GList.itemRenderer", self.mapListRender, self)
  MiniUIComponents:setCallbackWithCaller(self.view.widgets.reward_list, "GList.itemRenderer", self.rewardListRender, self)
end

function ctrl:OnShow()
  self:RegisterEvents()
  self.view:OnShow()
  self:RefreshTask()
end

function ctrl:RefreshTask()
  self:RefreshCfg()
  self:RefreshStatus()
  local mgr = ClassList.activityWholeCreateMgr:GetInst()
  mgr:ReqCfg()
  self:OnGetMapIdInfo()
  self:OnGetVoteRank()
  self:OnGetRewardCfg()
  self:OnGetVoteCfg()
  self:onBgImgDownLoadSuccess()
end

function ctrl:RefreshCfg(eventName, msg)
  local mgr = ClassList.activityWholeCreateMgr:GetInst()
  if eventName then
    mgr:OnGetTaskCfg(eventName, msg)
  end
  local cfgData = mgr.taskCfgData
  print("refresh cfg ", cfgData)
  if cfgData then
    for _, v in ipairs(cfgData) do
      local typeTask = v.conditions[tostring(UserTaskReportType.UserTaskReportType_WholeCreateVote)]
      if typeTask and typeTask["-1"] then
        local taskInfo = tonumber(typeTask["-1"].condition_value)
        if taskInfo then
          self:SetVoteLimit(taskInfo)
        end
      end
    end
  end
end

function ctrl:RefreshStatus(eventName, msg)
  local mgr = ClassList.activityWholeCreateMgr:GetInst()
  if eventName then
    mgr:OnGetTaskStatue(eventName, msg)
  end
  local statusData = mgr.taskStatusData
  print("RefreshStatus ", statusData)
  if statusData then
    for _, conditions in ipairs(statusData) do
      local typeTask = conditions.progress[tostring(UserTaskReportType.UserTaskReportType_WholeCreateVote)]
      if typeTask then
        local taskProcess = tonumber(typeTask["-1"])
        if taskProcess then
          self:SetVoteProcess(taskProcess)
        end
      end
      self.model:SetTaskId(conditions.task_id)
      self.view:SetTaskCanReceive(conditions.task_status == TaskStatueTreasureEnum.TaskCompleted)
    end
  end
end

function ctrl:SetCfgView(cfgData)
end

function ctrl:SetVoteLimit(limitNum)
  self.model:SetVoteLimit(limitNum)
  self.view:SetVoteLimit(limitNum)
end

function ctrl:SetVoteProcess(process)
  self.model:SetVoteProcess(process)
  self.view:SetVoteLast(self.model:GetLastNum())
  self.define.lastVote = self.model:GetLastNum()
end

function ctrl:Start()
  self:RegisterUIEvents()
  self.view:OnStart()
end

function ctrl:OnRemove()
  self:UnRegisterEvent()
end

function ctrl:RegisterEvents()
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(EnumGameEvent.WholeCreate_OnGetMapListId, self.OnGetMapIdInfo, self)
  eventMgr:register(EnumGameEvent.WholeCreate_OnGetRewardCfg, self.OnGetRewardCfg, self)
  eventMgr:register(EnumGameEvent.WholeCreate_OnGetVoteRank, self.OnGetVoteRank, self)
  eventMgr:register(EnumGameEvent.WholeCreate_OnGetVoteCfg, self.OnGetVoteCfg, self)
  eventMgr:register(EnumGameEvent.WholeCreate_BGDownLoadSuccess, self.onBgImgDownLoadSuccess, self)
  eventMgr:register(EnumGameEvent.EnterRoom_OnQuickEnterRoom, self.OnQuickEnterRoom, self)
  eventMgr:register(EnumGameEvent.EnterRoom_OnNormalEnterRoom, self.OnNormalEnterRoom, self)
  eventMgr:register(EnumGameEvent.WholeCreate_VoteSuccess, self.OnVoteSuccess, self)
  self:RegisterWholeCreateEvent(EnumGameEvent.TaskService_GetTaskCfg, self.RefreshCfg, self)
  self:RegisterWholeCreateEvent(EnumGameEvent.TaskService_GetTaskStatus, self.RefreshStatus, self)
  self:RegisterWholeCreateEvent(EnumGameEvent.TaskService_GetReceiveGifts, self.OnGetReceiveGifts, self)
end

function ctrl:UnRegisterEvents()
  local eventMgr = GetInst("eventMgr")
  eventMgr:unRegister(EnumGameEvent.WholeCreate_OnGetMapListId, self.OnGetMapIdInfo, self)
  eventMgr:unRegister(EnumGameEvent.WholeCreate_OnGetRewardCfg, self.OnGetRewardCfg, self)
  eventMgr:unRegister(EnumGameEvent.WholeCreate_OnGetVoteCfg, self.OnGetVoteCfg, self)
  eventMgr:unRegister(EnumGameEvent.WholeCreate_BGDownLoadSuccess, self.onBgImgDownLoadSuccess, self)
  eventMgr:unRegister(EnumGameEvent.EnterRoom_OnQuickEnterRoom, self.OnQuickEnterRoom, self)
  eventMgr:unRegister(EnumGameEvent.EnterRoom_OnNormalEnterRoom, self.OnNormalEnterRoom, self)
  eventMgr:unRegister(EnumGameEvent.WholeCreate_VoteSuccess, self.OnVoteSuccess, self)
  self:unRegisterWholeCreateEvent(EnumGameEvent.TaskService_GetTaskCfg, self.RefreshCfg, self)
  self:unRegisterWholeCreateEvent(EnumGameEvent.TaskService_GetTaskStatus, self.RefreshStatus, self)
  self:unRegisterWholeCreateEvent(EnumGameEvent.TaskService_GetReceiveGifts, self.OnGetReceiveGifts, self)
end

local activityName = "quanming_creation_festival"

function ctrl:RegisterWholeCreateEvent(eventName, callback)
  local eventMgr = GetInst("eventMgr")
  local registerName = eventName .. "_" .. activityName
  eventMgr:register(registerName, callback, self)
end

function ctrl:unRegisterWholeCreateEvent(eventName, callback)
  local eventMgr = GetInst("eventMgr")
  local registerName = eventName .. "_" .. activityName
  eventMgr:unRegister(registerName, callback, self)
end

function ctrl:OnGetReceiveGifts(eventName, msg)
  print("we get gift task data is", msg.data)
  if msg.code == ErrorCode.OK then
    if msg.data == nil then
      return
    end
    local giftsId = {}
    for giftId, v in pairs(msg.data) do
      local giftInfo = {
        id = v.id,
        num = v.num
      }
      table.insert(giftsId, giftInfo)
    end
    SetGameRewardFrameInfo(GetS(3403), giftsId, GetS(4891))
  end
end

function ctrl:OnGetMapIdInfo()
  mapIds = {}
  for i, mapIdInfo in ipairs(activity_whole_create_cfg.mapIdInfo) do
    table.insert(mapIds, mapIdInfo.mapId)
  end
  CommonFunction_GetBaseMapInfo(mapIds, function(ret)
    self:OnGetData(ret)
  end)
end

function ctrl:OnGetRewardCfg()
  local define = self.define
  define.rewardCfg = activity_whole_create_cfg.rewardCfg
  if tolua.isnull(self.view.widgets.time_txt) then
    return
  end
  self.view:setRewardNum(#define.rewardCfg)
end

function ctrl:OnGetVoteRank()
  local define = self.define
  define.voteRank = activity_whole_create_cfg.voteRank
  if tolua.isnull(self.view.widgets.time_txt) then
    return
  end
  self.view:SetRankHeadItem()
end

function ctrl:OnGetVoteCfg()
  local langCfg = activity_whole_create_cfg.langCfg
  if tolua.isnull(self.view.widgets.time_txt) then
    return
  end
  self.view:SetTime(langCfg.voteTime)
  self.view:SetTitle(langCfg.votePageTitle)
  self.view:SetGotoTxt(langCfg.redeemButtonCopy)
end

function ctrl:OnGetData(ret)
  local SyncReqMapInfo = ret
  local define = self.define
  define.mapData = SyncReqMapInfo
  define.showMapData = SyncReqMapInfo
  self:RefreshMapView()
end

function ctrl:RefreshMapView()
  if tolua.isnull(self.view.widgets.time_txt) then
    return
  end
  self.view:SetShowMapNum(#self.define.showMapData)
end

function ctrl:shareBtnOnClick()
  local mgr = ClassList.activityWholeCreateMgr:GetInst()
  mgr:OpenShareView()
end

function ctrl:gotoBtnOnClick()
  local mgr = ClassList.activityWholeCreateMgr:GetInst()
  mgr:ReqGetGift(self.model:GetTaskId())
  activity_whole_create_cfg.tipMapId = nil
  self.view:SetShowMapNum(#self.define.showMapData)
end

function ctrl:closeBtnOnClick()
  local mgr = ClassList.activityWholeCreateMgr:GetInst()
  mgr:CloseVoteView()
end

function ctrl:ruleBtnOnClick()
  local title = "\230\138\149\231\165\168\232\167\132\229\136\153"
  local content = "\232\191\153\233\135\140\230\152\175\230\138\149\231\165\168\229\134\133\229\174\185"
  if activity_whole_create_cfg.langCfg then
    content = activity_whole_create_cfg.langCfg.voteRules
  end
  GetInst("UIManager"):Open("CommonHelp", {
    textTitle = "\230\138\149\231\165\168\232\167\132\229\136\153",
    textContent = content
  })
end

function ctrl:mapListRender(comp, idx, obj)
  idx = idx + 1
  local item = tolua.cast(obj, "miniui.GComponent")
  self.view:MapItemRender(item, idx)
  item:setName(idx)
end

function ctrl:rewardListRender(comp, idx, obj)
  idx = idx + 1
  local item = tolua.cast(obj, "miniui.GComponent")
  self.view:RewardItemRender(item, idx)
  item:setName(idx)
end

function ctrl:findInputKeyReturn(obj, context)
  print("invoke findInputKeyReturn")
  local inputContent = self.view:GetFindTxtInput()
  if self.model:GetCurrentFindContent() == inputContent then
    return
  end
  self.define.RefreshTime = os.time()
  self.model:SetCurrentFindContent(inputContent)
  self.define.showMapData = self.model:GetFindContent()
  self:RefreshMapView()
end

function ctrl:clickSearch()
  local inputContent = self.view:GetFindTxtInput()
  if self.model:GetCurrentFindContent() == inputContent then
    return
  end
  activity_whole_create_cfg.tipMapId = nil
  self.view:SetShowMapNum(#self.define.showMapData)
  self:findInputKeyReturn()
end

function ctrl:findInputLostFocus(obj, context)
  local inputContent = self.view:GetFindTxtInput()
  if not (inputContent ~= "" and inputContent) or inputContent == "\n" then
    self.view:SetInputTipShow(true)
    self:findInputKeyReturn()
  end
end

function ctrl:findInputGetFocus(obj, context)
  self.view:SetInputTipShow(false)
end

function ctrl:openShare(itemIndex)
  local mapIdInfo = activity_whole_create_cfg.mapIdInfo[itemIndex]
  SetShareScene("map|2")
  local mapId = tonumber(mapIdInfo.mapId)
  local worldDesc = AccountManager:findWorldDesc(mapId)
  local map = mapservice.mapInfoCache[mapId]
  local pic_name = map.download_thumb_md5 .. ".png_"
  if type(map.download_thumb_url) == "string" and #map.download_thumb_url >= 10 then
    pic_name = ns_advert.func.trimUrlFile(map.download_thumb_url) .. "_"
  end
  local imgPath = GetClientInfo():getDataDir() .. "data/http/thumbs/" .. pic_name
  local mapName = map.name or ""
  local myNickName = AccountManager:getNickName() or ""
  local title = GetS(50205, myNickName, mapName)
  local content = GetS(50209)
  local shareParam = {}
  shareParam.mapId = mapId
  shareParam.sourceType = "QRcode"
  local mgr = ClassList.activityWholeCreateMgr:GetInst()
  local url = mgr:GetShareUrl(shareParam)
  
  local function callback(tRet)
    if tRet.success and tRet.data and tRet.data.shortAddress then
      t_share_data.url = tRet.data.shortAddress
      if GetInst("MiniUIManager"):GetCtrl("MapDescShare") then
        GetInst("MiniUIManager"):GetCtrl("MapDescShare"):setQrCodeUrl(t_share_data.url)
      end
    end
  end
  
  ShareInterface.getShortLink(url, callback)
  local tShareParams = {}
  tShareParams.shareType = t_share_data.ShareType.MAP
  tShareParams.fromowid = MiniWorksMapShare_CurrentWid
  t_share_data:SetMiniShareParameters(tShareParams)
  if worldDesc == nil then
    worldDesc = CreateWorldDescFromMap(map)
  end
  if ArchiveWorldDesc == nil and worldDesc then
    ArchiveWorldDesc = worldDesc
  end
  local para = self:getShareMapParam(map)
  content = para.wholeCreateParam.bottomDesc
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/c_miniwork",
    "miniui/miniworld/c_minilobby"
  })
  GetInst("MiniUIManager"):OpenUI("MapDescShare", "miniui/miniworld/share", "MapDescShareAutoGen", para)
  ShareToDynamic:SetActionParameter(25, map.owid)
  SetShareData(imgPath, url, title, content)
  t_share_data.longurl = url
  t_share_data.shareScene = ShareScene.MapDesc
  standReportEvent("48", "MINI_MAP_DETAIL_1", "ShareButton", "click")
  NewBattlePassEventOnTrigger("share")
  WWW_ma_press_share(content)
end

function ctrl:getShareMapParam(map)
  local para = {}
  para.BackIco = ""
  para.mapid = map.name
  para.author = map.author_name
  para.authorid = getShortUin(map.author_uin)
  para.map = map
  para.wholeCreateParam = {
    bottomDesc = string.format(GetS(55245), map.name, map.author_name),
    title = string.format(GetS(55241), map.author_name)
  }
  return para
end

function ctrl:onBgImgDownLoadSuccess()
  local mgr = ClassList.activityWholeCreateMgr:GetInst()
  if mgr.BgImgPath then
    self.view:SetBg(mgr.BgImgPath)
  end
end

function ctrl:rankBtnOnClick()
  local mgr = ClassList.activityWholeCreateMgr:GetInst()
  mgr:OpenRankView()
  activity_whole_create_cfg.tipMapId = nil
  self.view:SetShowMapNum(#self.define.showMapData)
end

function ctrl:gotoBtnOnLockClick()
  local mgr = ClassList.activityWholeCreateMgr:GetInst()
  local statusData = mgr.taskStatusData
  if statusData then
    for _, conditions in ipairs(statusData) do
      if conditions.task_status == TaskStatueTreasureEnum.TaskRewardReceived then
        ShowGameTips(GetS(55250))
        return
      end
    end
  end
  ShowGameTips(GetS(55249))
end

function ctrl:OnQuickEnterRoom()
  self:closeBtnOnClick()
end

function ctrl:OnNormalEnterRoom()
  self:closeBtnOnClick()
end

function ctrl:OnVoteSuccess()
  self.model:OnVoteSuccess()
  self.define.lastVote = self.model:GetLastNum()
end

function ctrl:RewardItemClick(obj, context)
  print("click item ")
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local idx = tonumber(item:getName())
  self.view:RewardItemClick(item, idx)
end
