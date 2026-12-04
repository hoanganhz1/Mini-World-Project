local CreationCenterHomeCtrl = Class("CreationCenterHomeCtrl", ClassList.UIBaseCtrl)

function CreationCenterHomeCtrl:Create(param)
  return ClassList.CreationCenterHomeCtrl.new(param)
end

function CreationCenterHomeCtrl:Init(param)
  self.super:Init(param)
  self.eventskey = {}
end

function CreationCenterHomeCtrl:ReportEventCallback(compId, eventName, cid, slot, standby1, standby2)
  local param = {}
  if cid then
    param.cid = tostring(cid)
  end
  if slot then
    param.slot = tostring(slot)
  end
  if standby1 then
    param.standby1 = tostring(standby1)
  end
  if standby2 then
    param.standby2 = tostring(standby2)
  end
  print("--wzlog--CreationCenterHomeCtrl--compId:", compId)
  print("--wzlog--CreationCenterHomeCtrl--eventName:", eventName)
  print("--wzlog--CreationCenterHomeCtrl--param:", param)
  standReportEvent("5", "MINI_CREATIONCENTER_SERVICE_1", compId, eventName, param)
end

function CreationCenterHomeCtrl:Start()
  self.super:Start()
  self.view:InitView()
  ReqGetMailList(true)
  threadpool:work(function()
    self:InitHeadInfo()
  end)
  threadpool:work(function()
    self:InitNoticeInfo()
  end)
  self:InitBannerInfo()
  threadpool:work(function()
    self:InitNewWorksInfo()
  end)
  threadpool:work(function()
    self:InitNewCommentsInfo()
  end)
  threadpool:work(function()
    self:InitCreatorInfo()
  end)
  threadpool:work(function()
    self:InitRankInfo()
  end)
  self:AddCardBtnEvent()
  self:ReportEventCallback("-", "view")
  self:InitInspiration()
  self:InitRctActivity()
end

function CreationCenterHomeCtrl:Refresh()
  self.super:Refresh()
end

function CreationCenterHomeCtrl:Reset()
  self.super:Reset()
end

function CreationCenterHomeCtrl:InitHeadInfo()
  local uin = AccountManager:getUin() or get_default_uin()
  t_exhibition:GetPlayerProfileByUin(uin, function(ret)
    if GetInst("CreationCenterInterface"):GetMainUIIsClose() then
      return
    end
    if tolua.isnull(self.view.root) then
      return
    end
    if ret and ret.ret then
      if ret.ret == 1 then
        return
      end
      t_exhibition.setRetToPoolByUin(ret, uin)
      local profile = ret.profile
      if profile then
        local playerInfo = {}
        if profile.RoleInfo then
          playerInfo.head_frame_id = profile.head_frame_id or 0
          playerInfo.NickName = profile.RoleInfo.NickName or ""
          playerInfo.attention_count = 0
          if profile.relation and profile.relation.friend_beattention then
            playerInfo.attention_count = profile.relation.friend_beattention
          end
          GetInst("CreationCenterInterface"):SetMyFrameId(playerInfo.head_frame_id)
          self.view:InitHeadInfo(uin, playerInfo)
        end
      end
    end
  end)
end

function CreationCenterHomeCtrl:InitNoticeInfo()
  self.view.widgets.noticeController:setSelectedIndex(1)
  local curIdx = 0
  self.isScrolling = false
  self.model:GetNoticeData(function(data)
    if GetInst("CreationCenterInterface"):GetMainUIIsClose() then
      return
    end
    if tolua.isnull(self.view.root) then
      return
    end
    if data == nil or next(data) == nil then
      self.view.widgets.noticeController:setSelectedIndex(0)
      self:ReportEventCallback("NoMessage", "view")
    else
      self.view.widgets.noticeController:setSelectedIndex(1)
      local noticeNum = #data
      self.view.widgets.noticeList:setNumItems(noticeNum)
      local pageNum = noticeNum / 2
      if 1 < pageNum then
        local function rollFun()
          if self.isScrolling then
            return
          end
          curIdx = curIdx + 1
          if curIdx > pageNum then
            curIdx = 0
          end
          self.view.widgets.rollController:setSelectedIndex(curIdx)
        end
        
        GetInst("MiniUIScheduler"):regPrivate(self.view.root, rollFun, 10)
      end
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.noticeList, UIEventType_DragStart, function(obj, context)
    self.isScrolling = true
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.noticeList, UIEventType_ScrollEnd, function(obj, context)
    self.isScrolling = false
    curIdx = self.view.widgets.rollController:getSelectedIndex()
  end)
end

function CreationCenterHomeCtrl:InitBannerInfo()
  local bannerData = GetInst("CreationCenterDataMgr"):GetBannerData()
  if bannerData then
    local num = #bannerData
    self.view.widgets.bannerList:setNumItems(num)
    self.view.widgets.bnrBtnList:setNumItems(num)
  end
end

function CreationCenterHomeCtrl:InitNewWorksInfo()
  self.model:GetNewWorkData(function(newWorkInfo)
    if GetInst("CreationCenterInterface"):GetMainUIIsClose() then
      return
    end
    if tolua.isnull(self.view.root) then
      return
    end
    if newWorkInfo == nil or next(newWorkInfo) == nil then
      self.view.widgets.workController:setSelectedIndex(1)
    else
      self.view.widgets.workController:setSelectedIndex(2)
      if newWorkInfo.id and GetInst("InspireDataService"):GetInspireIsOpen() then
        local changData = newWorkInfo
        local changVarName = {
          {"play_count", "play_count"},
          {"play_time", "play_time"},
          {
            "play_avg_time",
            "play_avg_time"
          }
        }
        
        local function callback(data)
          if GetInst("CreationCenterInterface"):GetMainUIIsClose() then
            return
          end
          if tolua.isnull(self.view.root) then
            return
          end
          self.view:InitNewWorkInfo(data)
        end
        
        local userData = {
          isPureInspire = false,
          mapId = newWorkInfo.id,
          staticType = 0,
          changData = changData,
          changVarName = changVarName
        }
        GetInst("InspireDataService"):GetInspireData(callback, userData)
      else
        self.view:InitNewWorkInfo(newWorkInfo)
      end
      GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.newWorkItem:getChild("item_btn"), UIEventType_Click, function(obj, context)
        GetInst("MiniUIManager"):OpenUI("DataCenterWorkDetail", "miniui/miniworld/CreationCenter", "DataCenterWorkDetailAutoGen", {
          mapId = newWorkInfo.id,
          mapState = GetInst("CreationCenterInterface"):GetMapState(newWorkInfo.id)
        })
      end)
      self:ReportEventCallback("NewestWork", "view")
    end
  end)
end

function CreationCenterHomeCtrl:InitNewCommentsInfo()
  self.model:GetCommentPanelData(function(ret, data)
    if GetInst("CreationCenterInterface"):GetMainUIIsClose() then
      return
    end
    if tolua.isnull(self.view.root) then
      return
    end
    if ret ~= 0 then
      print("---wzlog---CreationCenterHomeCtrl InitCommentPanel ret:", ret)
      self.view.widgets.commentCtrl:setSelectedIndex(0)
      return
    end
    self.view.widgets.commentCtrl:setSelectedIndex(1)
    local commentItem1 = self.view.widgets.commentList:getChildAt(0)
    local commentItem2 = self.view.widgets.commentList:getChildAt(1)
    commentItem1:setVisible(false)
    commentItem2:setVisible(false)
    if data then
      if data[1] then
        self.view:InitCommentItem(commentItem1, data[1])
        self:AddCommentItemEvt(commentItem1, data[1])
      end
      if data[2] then
        self.view:InitCommentItem(commentItem2, data[2])
        self:AddCommentItemEvt(commentItem2, data[2])
      end
      self:ReportEventCallback("NewComment", "view")
    end
  end)
end

function CreationCenterHomeCtrl:BannerListItemRenderer(comp, idx, obj)
  local data
  local bannerData = GetInst("CreationCenterDataMgr"):GetBannerData()
  idx = idx + 1
  if bannerData then
    data = bannerData[idx]
  end
  if not data then
    return
  end
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  if data.imgUrl then
    GetInst("CreationCenterInterface"):DownImgAndSet(itemObj:getChild("banner_img"), data.imgUrl)
  end
end

function CreationCenterHomeCtrl:BannerListClickItem(obj, context)
  local index = self.view.widgets.bannerList:getSelectedIndex()
  if index == -1 then
    return
  end
  local idx = index + 1
  local data
  local bannerData = GetInst("CreationCenterDataMgr"):GetBannerData()
  if bannerData then
    data = bannerData[idx]
  end
  if not data then
    return
  end
  local jumpStr = data.jumpTo
  if self:isJumpH5(jumpStr) then
    GetInst("CreationCenterInterface"):OpenH5(jumpStr)
  elseif tonumber(jumpStr) then
    local jpId = tonumber(jumpStr)
    if jpId and g_jump_ui_switch[jpId] then
      g_jump_ui_switch[jpId](data.jumpParam)
    end
  end
  self:ReportEventCallback("Banner", "click", nil, idx, data.reportString)
end

function CreationCenterHomeCtrl:NoticeListItemRenderer(comp, idx, obj)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  local index = idx + 1
  local data = self.model:GetNoticeDataByIdx(index)
  if data then
    itemObj:setText(data.content)
  end
end

function CreationCenterHomeCtrl:NoticeListClickItem(obj, context)
  if self.isScrolling then
    return
  end
  local idx = self.view.widgets.noticeList:getSelectedIndex()
  local index = idx + 1
  local data = self.model:GetNoticeDataByIdx(index)
  local jumpTo = data.jump_to
  jumpTo = url_decode(jumpTo)
  if self:isJumpH5(jumpTo) then
    GetInst("CreationCenterInterface"):OpenH5(jumpTo)
  elseif string.find(jumpTo, "mail") then
    local mailId = utils.split(jumpTo, "_")[2]
    if mailId then
      if self:isExistMail(mailId) then
        JumpToMailFrame()
      else
        ShowGameTips(GetS(6660445))
      end
    end
  elseif string.find(jumpTo, "mapdetail") then
    local mapId = utils.split(jumpTo, "_")[2]
    local mapOwid = tonumber(mapId)
    if mapOwid then
      local worldInfo = AccountManager:findWorldDesc(mapOwid)
      if not worldInfo then
        ShowGameTips(GetS(6660444))
        return
      end
      ShowMiniWorksMapDetailByMapID(mapOwid)
    end
  elseif string.find(jumpTo, "comment") then
    local commentSvrInt = GetInst("CommentSystemInterface")
    if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer) then
      commentSvrInt = GetInst("CommentSystemInterfaceNew")
    end
    commentSvrInt:MailJump(jumpTo, true)
  end
  self:ReportEventCallback("NewMessageItem", "click")
end

function CreationCenterHomeCtrl:isJumpH5(jumpTo)
  if not jumpTo or jumpTo == "" then
    return false
  end
  local isH5 = string.find(jumpTo, "http://") or string.find(jumpTo, "https://") or string.find(jumpTo, "s4_http://") or string.find(jumpTo, "s4_https://")
  return isH5
end

function CreationCenterHomeCtrl:isExistMail(mailId)
  if mailservice.mails then
    for _, mail in ipairs(mailservice.mails) do
      if mail.id == mailId then
        return true
      end
    end
  end
  return false
end

function CreationCenterHomeCtrl:AddCommentItemEvt(item, data)
  GetInst("MiniUIEventDispatcher"):addEventListener(item:getChild("headBtn"), UIEventType_Click, function(obj, context)
    local commentSvrInt = GetInst("CommentSystemInterface")
    if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer) then
      commentSvrInt = GetInst("CommentSystemInterfaceNew")
    end
    commentSvrInt:OpenPlayerCenter(tonumber(data.uin))
    self:ReportEventCallback("NewCommentUser", "click", data.uin)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(item:getChild("detailBtn"), UIEventType_Click, function(obj, context)
    local jumpTo = string.format("comment_%s_%s", data.id1, data.id2)
    local commentSvrInt = GetInst("CommentSystemInterface")
    if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer) then
      commentSvrInt = GetInst("CommentSystemInterfaceNew")
    end
    commentSvrInt:MailJump(jumpTo, true)
    threadpool:delay(1, function()
      ShowLoadLoopFrame(false)
      ShowLoadLoopFrame2(false)
    end)
    self:ReportEventCallback("NewCommentItem", "click", data.id1)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(item:getChild("replaybtn"), UIEventType_Click, function(obj, context)
    local WorldDesc = AccountManager:findWorldDesc(tonumber(data.id1))
    if WorldDesc then
      GetInst("MiniUIManager"):OpenUI("CommentReply", "miniui/miniworld/CreationCenter", "CommentReplyAutoGen", {ArchiveWorldDesc = WorldDesc, InfoData = data})
    end
    self:ReportEventCallback("NewCommentReply", "click", data.id1)
  end)
end

function CreationCenterHomeCtrl:BnrLeftBtnClick()
  local curIdx = self.view.widgets.bnrCtrl:getSelectedIndex()
  local bannerData = GetInst("CreationCenterDataMgr"):GetBannerData()
  if 0 < curIdx then
    self.view.widgets.bnrCtrl:setSelectedIndex(curIdx - 1)
  else
    self.view.widgets.bnrCtrl:setSelectedIndex(#bannerData - 1)
  end
end

function CreationCenterHomeCtrl:BnrRgtBtnClick()
  local curIdx = self.view.widgets.bnrCtrl:getSelectedIndex()
  local bannerData = GetInst("CreationCenterDataMgr"):GetBannerData()
  if curIdx < #bannerData - 1 then
    self.view.widgets.bnrCtrl:setSelectedIndex(curIdx + 1)
  else
    self.view.widgets.bnrCtrl:setSelectedIndex(0)
  end
end

function CreationCenterHomeCtrl:InitInspiration()
  local inspData = GetInst("CreationCenterDataMgr"):GetInspirationCfg()
  if not inspData or not next(inspData) then
    return
  end
  local hotLbls = inspData.hotLabels.list
  if hotLbls then
    self.tagData = nil
    local tagList = {}
    for _, value in ipairs(hotLbls) do
      table.insert(tagList, value.lblId)
    end
    GetInst("MapBindTagsInterface"):ReqContentByTagIds(tagList, nil, function(ret)
      if 0 == ret.code then
        self.tagData = ret.data
        self.view.widgets.inspLblList:setNumItems(#self.tagData)
      end
    end)
  end
  local futEvts = inspData.futureEvts.list
  if futEvts then
    self.view.widgets.inspEvtList:setNumItems(#futEvts)
  end
end

function CreationCenterHomeCtrl:InspLblListItemRenderer(comp, idx, obj)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  local index = idx + 1
  if not self.tagData then
    return
  end
  local data = self.tagData[index]
  if data then
    itemObj:setText(data.content)
  end
end

function CreationCenterHomeCtrl:InspLblListClickItem(obj, context)
  local idx = self.view.widgets.inspLblList:getSelectedIndex()
  local index = idx + 1
  if not self.tagData then
    return
  end
  local data = self.tagData[index]
  if data then
    local interface = GetInst("MapBindTagsInterface")
    interface:AsyncOpenTagMapsUI(data)
    self:ReportEventCallback("HotTags", "click", nil, nil, data.content, data.id)
  end
end

function CreationCenterHomeCtrl:InspEvtListItemRenderer(comp, idx, obj)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  local index = idx + 1
  local inspData = GetInst("CreationCenterDataMgr"):GetInspirationCfg()
  if not inspData then
    return
  end
  local futEvts = inspData.futureEvts.list
  if futEvts then
    local data = futEvts[index]
    if data then
      self.view:RenderInspEvtItem(itemObj, data, index)
    end
  end
end

function CreationCenterHomeCtrl:InspGoCreateBtnClick()
  if not CreateWorldData then
    CreateWorldFrameReset()
  end
  if GetcreatingWorldModInfo() == nil and ModEditorMgr:requestCreateTempMapMod() == true then
    local creatingWorldModInfo = {}
    local uuid = ModEditorMgr:getCurrentEditModUuid()
    creatingWorldModInfo.defaultMapModUuid = uuid
    creatingWorldModInfo.componentCount = 0
    creatingWorldModInfo.modCount = 0
    SetcreatingWorldModInfo(creatingWorldModInfo)
  end
  CreateWorldFrameAdvancedSetBtn_OnClick()
  getglobal("CreateWorldRuleFrameBgMask"):Show()
  getglobal("CreateWorldRuleFrameClickIntercept"):Show()
  self:ReportEventCallback("GoToCreate", "click")
end

function CreationCenterHomeCtrl:InitRctActivity()
  local rctActData = GetInst("CreationCenterDataMgr"):GetRctActivityCfg()
  if not rctActData or not next(rctActData) then
    return
  end
  local actlist = rctActData.actlist
  if actlist then
    self.view.widgets.recentActList:setNumItems(#actlist)
  end
end

function CreationCenterHomeCtrl:RecentActListItemRenderer(comp, idx, obj)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  local index = idx + 1
  local inspData = GetInst("CreationCenterDataMgr"):GetInspirationCfg()
  if not inspData then
    return
  end
  local rctActData = GetInst("CreationCenterDataMgr"):GetRctActivityCfg()
  if not rctActData or not next(rctActData) then
    return
  end
  local actlist = rctActData.actlist
  if actlist then
    local data = actlist[index]
    if data then
      self.view:RenderRctActItem(itemObj, data, index)
      self:AddRctActClickEvt(itemObj, data, index)
      self:ReportEventCallback("RencentEvent", "view", nil, nil, data.report)
    end
  end
end

function CreationCenterHomeCtrl:AddRctActClickEvt(itemObj, data, index)
  local titleBtn = itemObj:getChild("title_btn")
  local descBtn = itemObj:getChild("desc_btn")
  local button1 = itemObj:getChild("button1")
  local button2 = itemObj:getChild("button2")
  GetInst("MiniUIEventDispatcher"):addEventListener(titleBtn, UIEventType_Click, function(obj, context)
    if data.actUrl then
      open_http_link(data.actUrl, "posting")
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(descBtn, UIEventType_Click, function(obj, context)
    if data.url then
      open_http_link(data.url, "posting")
      self:ReportEventCallback("RencentEvent", "click", nil, nil, data.report)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(button1, UIEventType_Click, function(obj, context)
    local btnData = data.btnList[1]
    if btnData and btnData.url then
      open_http_link(btnData.url, "posting")
      self:ReportEventCallback("RencentEventSub1", "click", nil, 1, data.report)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(button2, UIEventType_Click, function(obj, context)
    local btnData = data.btnList[2]
    if btnData and btnData.url then
      open_http_link(btnData.url, "posting")
      self:ReportEventCallback("RencentEventSub2", "click", nil, 2, data.report)
    end
  end)
end

function CreationCenterHomeCtrl:MoreWorksBtnClick()
  GetInst("CreationCenterInterface"):GotoMainTabPage(TabIndexEnum.DATA_CENTRE)
  local mCtrl = GetInst("MiniUIManager"):GetCtrl("CreationCenterMain")
  if mCtrl and mCtrl.view then
    local dcCtrl = mCtrl.view:GetPageCodeCtrl(TabIndexEnum.DATA_CENTRE)
    if dcCtrl then
      dcCtrl:ChangeTab(2)
    end
  end
  self:ReportEventCallback("NewsestMore", "click")
end

function CreationCenterHomeCtrl:GoUploadBtnClick()
  GetInst("CreationCenterInterface"):GotoMainTabPage(TabIndexEnum.CREATIVE_MANAGE)
  self:ReportEventCallback("NewsestSubmit", "click")
end

function CreationCenterHomeCtrl:MoreComtsBtnClick()
  GetInst("MiniUIManager"):OpenUI("CreatorComments", "miniui/miniworld/CreationCenter", "CreatorCommentsAutoGen")
end

function CreationCenterHomeCtrl:InitCreatorInfo()
  self.view:ShowCreatorTask(false)
  if not isEnableCreatorTask() then
    return
  end
  
  local function cb(creatorInfo, taskInfo)
    if GetInst("CreationCenterInterface"):GetMainUIIsClose() then
      return
    end
    if tolua.isnull(self.view.root) then
      return
    end
    if creatorInfo and taskInfo then
      self.view:ShowCreatorTask(true)
      self.view:InitCreatorInfo(creatorInfo)
      self:InitTaskPanel(taskInfo)
      self:ReportEventCallback("CreatorInfo", "view", nil, nil, creatorInfo.curLvl)
    end
  end
  
  ShowLoadLoopFrame(true, "CreationCenterHomeCtrl-InitCreatorInfo-1")
  self.model:GetCreatorData(function(cInfo)
    self.model:GetCreatorTaskData(function(tInfo)
      ShowLoadLoopFrame(false, "CreationCenterHomeCtrl-InitCreatorInfo-2")
      cb(cInfo, tInfo)
    end)
  end)
end

function CreationCenterHomeCtrl:InitTaskPanel(taskInfo)
  local itemCnt1 = self.view.widgets.newTaskList:getNumItems()
  for index = 1, itemCnt1 do
    local itemObj = self.view.widgets.newTaskList:getChildAt(index - 1)
    itemObj:setVisible(false)
  end
  local itemCnt2 = self.view.widgets.creatorTaskList:getNumItems()
  for index = 1, itemCnt2 do
    local itemObj = self.view.widgets.creatorTaskList:getChildAt(index - 1)
    itemObj:setVisible(false)
  end
  local taskInfoData = {}
  local taskLib = GetInst("CreatorTasksService"):GetTaskLibData()
  if taskInfo and taskLib then
    for _, task in pairs(taskInfo.tasks) do
      local taskdata = taskLib[task.id]
      if taskdata then
        table.insert(taskInfoData, {info = task, data = taskdata})
      end
    end
    local data = self.model:SetTaskInfoData(taskInfoData, taskInfo.award_num, taskInfo.exchange_num)
    self:InitAllTaskInfo(data)
  end
end

function CreationCenterHomeCtrl:InitAllTaskInfo(taskInfoData)
  local isFinishNewTask = true
  local isCertify = false
  local isGetNewAward = false
  local isNewTask = false
  for _, infoData in ipairs(taskInfoData) do
    if infoData.info.event == 51 then
      if infoData.info.status == 1 then
        isCertify = true
      elseif infoData.info.status == 2 then
        isGetNewAward = true
      end
      taskInfoData.newAwardInfo = infoData.data
      isNewTask = true
    elseif infoData.info.status == 0 then
      isFinishNewTask = false
    end
  end
  self.view.widgets.certifyController:setSelectedIndex(0)
  if isNewTask and isFinishNewTask then
    self.view.widgets.certifyController:setSelectedIndex(1)
  end
  if isNewTask and isCertify then
    self.view.widgets.certifyController:setSelectedIndex(2)
  end
  taskInfoData.isFinish = isFinishNewTask
  local creatorInfo = self.model:GetCreatorInfo()
  if not creatorInfo.isCreator then
    self.view.widgets.taskController:setSelectedIndex(0)
    self:InitNewTaskList(taskInfoData)
  elseif isNewTask and not isGetNewAward then
    self.view.widgets.certifyController:setSelectedIndex(2)
    self.view.widgets.taskController:setSelectedIndex(0)
    self:InitNewTaskList(taskInfoData)
  else
    self.view.widgets.certifyController:setSelectedIndex(3)
    self.view.widgets.taskController:setSelectedIndex(1)
    self:InitCreatorTaskList(taskInfoData)
    self:InitAwardPush(taskInfoData)
  end
  local cIdx = self.view.widgets.certifyController:getSelectedIndex()
  if cIdx == 0 then
    self:ReportEventCallback("RookieInfoToComplete", "view")
  elseif cIdx == 1 then
    self:ReportEventCallback("RookieInfoCertification", "view")
  elseif cIdx == 2 then
    self:ReportEventCallback("RookieInfoReward", "view")
  end
  local dIdx = self.view.widgets.dvpAwardCtrl:getSelectedIndex()
  if dIdx then
    self:ReportEventCallback("CreatorInfoRewardPush", "view")
  end
  self:RefreshTaskPage(creatorInfo, taskInfoData)
end

function CreationCenterHomeCtrl:InitAwardPush(taskInfoData)
  self.view.widgets.dvpAwardCtrl:setSelectedIndex(0)
  local wkGiftData = self.model:GetWKTaskGift()
  if wkGiftData.exchange_num and 0 < wkGiftData.exchange_num then
    if wkGiftData[1] and wkGiftData[1].data and wkGiftData[1].info then
      local target1 = wkGiftData[1].data.target or 0
      if 0 < target1 and target1 <= wkGiftData.exchange_num and wkGiftData[1].info.status == 1 then
        self.view.widgets.dvpAwardCtrl:setSelectedIndex(1)
      end
    end
    if wkGiftData[2] and wkGiftData[2].data and wkGiftData[2].info then
      local target2 = wkGiftData[2].data.target or 0
      if 0 < target2 and target2 <= wkGiftData.exchange_num and wkGiftData[2].info.status == 1 then
        self.view.widgets.dvpAwardCtrl:setSelectedIndex(1)
      end
    end
  end
  if taskInfoData and next(taskInfoData) then
    for index, value in ipairs(taskInfoData) do
      if value.info.status == 1 then
        self.view.widgets.dvpAwardCtrl:setSelectedIndex(1)
        return
      end
    end
  end
end

function CreationCenterHomeCtrl:InitNewTaskList(taskInfoData)
  for _, value in ipairs(self.eventskey) do
    GetInst("MiniUIEventDispatcher"):removeEventListener(value[1], value[2])
  end
  self.eventskey = {}
  local itemCnt = self.view.widgets.newTaskList:getNumItems()
  for index, data in ipairs(taskInfoData) do
    if index > itemCnt then
      return
    end
    local itemObj = self.view.widgets.newTaskList:getChildAt(index - 1)
    itemObj:setVisible(true)
    self.view:InitNewTaskItem(itemObj, data, taskInfoData.isFinish)
    self:AddNewTaskEvt(itemObj, data)
  end
end

function CreationCenterHomeCtrl:AddNewTaskEvt(itemObj, data)
  local obj1 = itemObj:getChild("btn_dotask")
  local key1 = GetInst("MiniUIEventDispatcher"):addEventListener(obj1, UIEventType_Click, function(obj, context)
    if data.info.event == 51 then
      self:CertifyCreatorClick()
      self:ReportEventCallback("RookieTaskCertification", "click")
    else
      local jpId = data.data.jumpId
      if jpId and g_jump_ui_switch[jpId] then
        g_jump_ui_switch[jpId]()
      end
      self:ReportEventCallback("RookieTaskToComplete", "click")
    end
  end)
  table.insert(self.eventskey, {obj1, key1})
  local obj2 = itemObj:getChild("btn_getaward")
  local key2 = GetInst("MiniUIEventDispatcher"):addEventListener(obj2, UIEventType_Click, function(obj, context)
    if data.info.event == 51 then
      self:GetAwarldClick()
    end
  end)
  table.insert(self.eventskey, {obj2, key2})
  local obj3 = itemObj:getChild("btn_lock")
  local key3 = GetInst("MiniUIEventDispatcher"):addEventListener(obj3, UIEventType_Click, function(obj, context)
    ShowGameTips(GetS(6660245))
  end)
  table.insert(self.eventskey, {obj3, key3})
end

function CreationCenterHomeCtrl:InitCreatorTaskList(taskInfoData)
  for _, value in ipairs(self.eventskey) do
    GetInst("MiniUIEventDispatcher"):removeEventListener(value[1], value[2])
  end
  self.eventskey = {}
  local itemCnt = self.view.widgets.creatorTaskList:getNumItems()
  for index, data in ipairs(taskInfoData) do
    if index > itemCnt then
      return
    end
    local itemObj = self.view.widgets.creatorTaskList:getChildAt(index - 1)
    itemObj:setVisible(true)
    self.view:InitCreatorTaskItem(itemObj, data)
    self:AddCreatorTaskEvt(itemObj, data)
  end
end

function CreationCenterHomeCtrl:AddCreatorTaskEvt(itemObj, data)
  local obj1 = itemObj:getChild("btn_dotask")
  local key1 = GetInst("MiniUIEventDispatcher"):addEventListener(obj1, UIEventType_Click, function(obj, context)
    local jpId = data.data.jumpId
    if jpId and g_jump_ui_switch[jpId] then
      g_jump_ui_switch[jpId]()
    end
    self:ReportEventCallback("GrowthTaskToComplete", "click")
  end)
  table.insert(self.eventskey, {obj1, key1})
  local obj2 = itemObj:getChild("btn_getaward")
  local key2 = GetInst("MiniUIEventDispatcher"):addEventListener(obj2, UIEventType_Click, function(obj, context)
    local isOpenUI = data.data.bonus and next(data.data.bonus) ~= nil
    if data.info.status == 1 then
      GetInst("CreationCenterInterface"):OpenTaskAward(data.data, true, isOpenUI, function()
        if not isOpenUI then
          ShowGameTips(GetS(758))
        end
      end)
    end
  end)
  table.insert(self.eventskey, {obj2, key2})
end

function CreationCenterHomeCtrl:RefreshTaskPage(creatorInfo, taskInfoData)
  threadpool:work(function()
    local mCtrl = GetInst("MiniUIManager"):GetCtrl("CreatorTasks")
    if mCtrl and mCtrl.model then
      local wkGiftData = self.model:GetWKTaskGift()
      local param = {
        info = creatorInfo,
        taskData = taskInfoData,
        wkGiftData = wkGiftData
      }
      mCtrl.model:SetIncomingParam(param)
      mCtrl:InitInfoPanel()
    end
  end)
end

function CreationCenterHomeCtrl:AddCardBtnEvent()
  local creatInfoBtn = self.view.root:getChildByPath("user_panel.creatorPanel.CreatorBtn")
  GetInst("MiniUIEventDispatcher"):addEventListener(creatInfoBtn, UIEventType_Click, function(obj, context)
    local creatorInfo = self.model:GetCreatorInfo()
    if not creatorInfo.isCreator then
      local btnIdx = self.view.widgets.certifyController:getSelectedIndex()
      if btnIdx == 0 then
        self:GotoNewTaskClick()
      elseif btnIdx == 1 then
        self:CertifyCreatorClick()
      elseif btnIdx == 2 then
        self:GetAwarldClick()
      end
    else
      self:MoreTaskBtnClick(obj, context, true)
    end
  end)
end

function CreationCenterHomeCtrl:CertifyCreatorClick()
  OpenDeveloperLink(1)
  self:ReportEventCallback("RookieInfoCertification", "click")
end

function CreationCenterHomeCtrl:GotoNewTaskClick()
  local creatorInfo = self.model:GetCreatorInfo()
  local taskData = self.model:GetTaskInfoData()
  GetInst("MiniUIManager"):OpenUI("CreatorTasks", "miniui/miniworld/CreationCenter", "CreatorTasksAutoGen", {info = creatorInfo, taskData = taskData})
  self:ReportEventCallback("RookieInfoToComplete", "click")
end

function CreationCenterHomeCtrl:GetAwarldClick(obj, context)
  local taskData = self.model:GetTaskInfoData()
  taskData.newAwardInfo.isNew = true
  GetInst("CreationCenterInterface"):OpenTaskAward(taskData.newAwardInfo, true, true)
  self:ReportEventCallback("RookieInfoReward", "click")
end

function CreationCenterHomeCtrl:MoreTaskBtnClick(obj, context, isCardClick)
  local creatorInfo = self.model:GetCreatorInfo()
  local taskData = self.model:GetTaskInfoData()
  local wkGiftData = self.model:GetWKTaskGift()
  GetInst("MiniUIManager"):OpenUI("CreatorTasks", "miniui/miniworld/CreationCenter", "CreatorTasksAutoGen", {
    info = creatorInfo,
    taskData = taskData,
    wkGiftData = wkGiftData
  })
  if isCardClick then
    self:ReportEventCallback("CreatorInfo", "click", nil, nil, creatorInfo.curLvl)
  end
end

function CreationCenterHomeCtrl:TaskHelpBtnClick()
  local creatorInfo = self.model:GetCreatorInfo()
  GetInst("MiniUIManager"):OpenUI("TaskHelp", "miniui/miniworld/CreationCenter", "TaskHelpAutoGen", {info = creatorInfo, modeType = 0})
end

function CreationCenterHomeCtrl:InitRankInfo()
  self.view:ShowRankInfo(false)
  local isCreator = false
  if isEnableCreatorTask() then
    isCreator = GetInst("CreationCenterInterface"):GetIsCreator()
  else
    local devInfo = AccountManager and AccountManager:dev_developer_info(AccountManager:getUin()) or ErrorCode.FAILED
    isCreator = devInfo == ErrorCode.OK
  end
  if not isCreator then
    return
  end
  
  local function cb(data)
    if GetInst("CreationCenterInterface"):GetMainUIIsClose() then
      return
    end
    if tolua.isnull(self.view.root) then
      return
    end
    if data then
      self.view:InitRankInfo(data)
    end
  end
  
  self.model:GetRankData(function(cInfo)
    cb(cInfo)
  end)
end

function CreationCenterHomeCtrl:HelpBtnClick(obj, context)
  if not self.view.widgets.tipLayer:isVisible() then
    self.view.widgets.tipLayer:setVisible(true)
    self.view.widgets.hideHelpBtn:setVisible(true)
  end
end

function CreationCenterHomeCtrl:HideHelpBtnClick(obj, context)
  self.view.widgets.tipLayer:setVisible(false)
  self.view.widgets.hideHelpBtn:setVisible(false)
end
