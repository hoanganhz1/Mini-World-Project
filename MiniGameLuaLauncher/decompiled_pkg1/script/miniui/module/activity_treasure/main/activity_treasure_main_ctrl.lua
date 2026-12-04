local activityTreasureMainCtrl = Class("activityTreasureMainCtrl", ClassList.UIBaseCtrl)
local currentCovertID
local isTouching = false

function activityTreasureMainCtrl:Create(param)
  return ClassList[self.className].new(param)
end

function activityTreasureMainCtrl:Init(param)
  self.super.Init(self, param)
  self.define.ShowSkinSetting = {}
  self.define.currentIndex = 1
  local skinSetting = self.define.ShowSkinSetting
  skinSetting.actorId = 4000
  skinSetting.actorAnimType = 3
  skinSetting.actorBodyType = 3
  skinSetting.actorDefaultSkin = {
    {partId = 2, partType = 1},
    {partId = 3, partType = 4},
    {partId = 4, partType = 6}
  }
  skinSetting.actorRotateAngle = -25
  skinSetting.actorAnimId = 100100
  skinSetting.actorScale = 1
  self.exchangeItemTable = {}
  self.MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
end

function activityTreasureMainCtrl:Start()
  self.model:OnStart()
  self.view:SetActivityTime(self.model:GetActivityTime())
  self.view:OnStart()
  self.view:SetExchangeCostItemNum(self.model:GetHaveExchangeItemNum())
  self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
    self:WeaponRotateBtnUpdate()
  end, nil, nil, nil, false)
end

function activityTreasureMainCtrl:OnShow()
  print("invoke on show")
  self:SetStartInfo()
  standReportEvent("9815", "TREASURE_MAINPAGE", "MiniTreasure", "view")
  self.view:Timer()
  self:RegisterEvents()
end

function activityTreasureMainCtrl:onRemove()
  self.view:OnRemove()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end

function activityTreasureMainCtrl:WeaponRotateBtnUpdate()
  if isTouching and tolua.isnull(self.view.exchange.loader3d_js) then
    return
  end
  if not GetInst("MiniUIManager"):IsShown("activityTreasureMain") then
    return
  end
  local actorView = self.view.exchange.loader3d_js:getOrInitModelView()
  actorView:setRotateAngle(actorView:getRotateAngle(0) - 1)
end

function activityTreasureMainCtrl:Reset()
  self.super.Reset(self)
  self:UnRegisterEvents()
end

function activityTreasureMainCtrl:SetStartInfo()
  self:StartSetConvert()
  self:StartSetTask()
  if activityTreasureMgr.BgImgPath then
    self:OnBgDownLoadSuccess()
  end
end

function activityTreasureMainCtrl:StartSetConvert()
  local activityTreasureService = GetInst("activityTreasureService")
  if not activityTreasureMgr.convertCountMsg then
    activityTreasureService:CreateConvertSendMsg()
    activityTreasureService:SetConvertCount()
    activityTreasureService:SendTreasureMsg()
  else
    self:OnGetExchangeCount(nil, activityTreasureMgr.convertCountMsg)
  end
  if not activityTreasureMgr.convertRecodeMsg then
    activityTreasureService:CreateConvertSendMsg()
    activityTreasureService:SetConvertCount()
    activityTreasureService:SendTreasureMsg()
  else
    self:OnGetRecord(nil, activityTreasureMgr.convertRecodeMsg)
  end
  if activityTreasureMgr.noticeModeExchangeInfo then
    self:OnGetNoticeModeExchange(nil, activityTreasureMgr.noticeModeExchangeInfo)
  else
    NoticeModeByExchange:ReqNoticeInfo()
  end
end

function activityTreasureMainCtrl:StartSetTask()
  local activityTreasureService = GetInst("activityTreasureService")
  if not activityTreasureMgr.taskStatusData then
    activityTreasureService:CreateTaskSendMsg()
    activityTreasureService:SetGetTaskCfg()
    activityTreasureService:SendTaskMsg()
  else
    self:OnGetTaskStatus(nil, activityTreasureMgr.taskStatusData)
  end
  if activityTreasureMgr.taskGiftData then
    self:OnGetGifts(nil, activityTreasureMgr.taskGiftData)
  end
end

function activityTreasureMainCtrl:RegisterUIEvents()
  local MiniUIEventDispatcher = self.MiniUIEventDispatcher
  local MiniUIComponents = GetInst("MiniUIComponents")
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.taskListPageBtn, UIEventType_Click, self.OnClickTaskListPageBtn, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.recordPageBtn, UIEventType_Click, self.OnClickRecordPageBtn, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.exchangePageBtn, UIEventType_Click, self.OnClickExchangePageBtn, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_close, UIEventType_Click, self.OnClickBtn_close, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_help, UIEventType_Click, self.OnClickBtn_help, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.exchange.loader3d_js, UIEventType_TouchBegin, self.OnTouchBeginLoader3d_js, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.exchange.loader3d_js, UIEventType_TouchMove, self.OnTouchMoveLoader3d_js, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.exchange.loader3d_js, UIEventType_TouchEnd, self.OnTouchEndLoader3d_js, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.exchange.btn_reduce, UIEventType_Click, self.OnClickBtn_reduce, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.exchange.input_exchange_value, UIEventType_LostFocus, self.OnValueChangeEndInput_exchange_value, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.exchange.btn_add, UIEventType_Click, self.OnClickBtn_add, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.exchange.btn_duihuan, UIEventType_Click, self.OnClickBtn_duihuan, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.exchange.list_02, UIEventType_ClickItem, self.ItemClickList_02, self)
  MiniUIComponents:setCallbackWithCaller(self.view.exchange.list_02, "GList.itemRenderer", self.ItemRenderList_02, self)
  MiniUIComponents:setCallbackWithCaller(self.view.record.list_03, "GList.itemRenderer", self.ItemRenderList_03, self)
  MiniUIComponents:setCallbackWithCaller(self.view.task.list_01, "GList.itemRenderer", self.ItemRenderList_01, self)
end

function activityTreasureMainCtrl:UnRegisterUIEvents()
  local MiniUIEventDispatcher = self.MiniUIEventDispatcher
  local MiniUIComponents = GetInst("MiniUIComponents")
  MiniUIEventDispatcher:removeEventListener(self.view.widgets.taskListPageBtn, UIEventType_Click)
  MiniUIEventDispatcher:removeEventListener(self.view.widgets.recordPageBtn, UIEventType_Click)
  MiniUIEventDispatcher:removeEventListener(self.view.widgets.exchangePageBtn, UIEventType_Click)
  MiniUIEventDispatcher:removeEventListener(self.view.widgets.btn_close, UIEventType_Click)
  MiniUIEventDispatcher:removeEventListener(self.view.widgets.btn_help, UIEventType_Click)
  MiniUIEventDispatcher:removeEventListener(self.view.exchange.loader3d_js, UIEventType_TouchBegin)
  MiniUIEventDispatcher:removeEventListener(self.view.exchange.loader3d_js, UIEventType_TouchMove)
  MiniUIEventDispatcher:removeEventListener(self.view.exchange.btn_reduce, UIEventType_Click)
  MiniUIEventDispatcher:removeEventListener(self.view.exchange.input_exchange_value, UIEventType_LostFocus)
  MiniUIEventDispatcher:removeEventListener(self.view.exchange.btn_add, UIEventType_Click)
  MiniUIEventDispatcher:removeEventListener(self.view.exchange.btn_duihuan, UIEventType_Click)
  MiniUIEventDispatcher:removeEventListener(self.view.exchange.list_02, UIEventType_ClickItem)
  MiniUIComponents:clearCallback(self.view.exchange.list_02, "GList.itemRenderer")
  MiniUIComponents:clearCallback(self.view.record.list_03, "GList.itemRenderer")
  MiniUIComponents:clearCallback(self.view.record.list_01, "GList.itemRenderer")
end

function activityTreasureMainCtrl:OnClickTaskListPageBtn(obj, context)
  standReportEvent("9815", "LEFT_BUTTON", "MissionList", "click")
  self.view:ShowTaskView()
end

function activityTreasureMainCtrl:OnClickRecordPageBtn(obj, context)
  standReportEvent("9815", "LEFT_BUTTON", "RedeemList", "click")
  print("invoke show RecordPageBtn")
  self.view:ShowRecordView()
end

function activityTreasureMainCtrl:OnClickExchangePageBtn(obj, context)
  standReportEvent("9815", "LEFT_BUTTON", "RedeemReward", "click")
  self.view:ShowExchangeView()
end

function activityTreasureMainCtrl:OnClickBtn_close(obj, context)
  activityTreasureMgr:CloseTreasureView()
end

function activityTreasureMainCtrl:OnClickBtn_help(obj, context)
  local miniUIManager = GetInst("MiniUIManager")
  miniUIManager:OpenUI("main_help", "miniui/miniworld/common_mini_treasure", "activityTreasureHelpAutoGen", {})
end

function activityTreasureMainCtrl:OnTouchBeginLoader3d_js(obj, context)
  local actorView = self.view.exchange.loader3d_js:getOrInitModelView()
  self.curRotateAngle = actorView:getRotateAngle()
  self.start_pos = context:getInput():getPosition()
  context:captureTouch()
  isTouching = true
end

function activityTreasureMainCtrl:OnTouchEndLoader3d_js(obj, context)
  isTouching = false
end

function activityTreasureMainCtrl:OnTouchMoveLoader3d_js(obj, context)
  local actorView = self.view.exchange.loader3d_js:getOrInitModelView()
  local cur_pos = context:getInput():getPosition()
  local deltaX = cur_pos.x - self.start_pos.x
  if 360 < deltaX then
    deltaX = deltaX - 360
  end
  if deltaX < -360 then
    deltaX = deltaX + 360
  end
  local angle = self.curRotateAngle - deltaX
  actorView:setRotateAngle(angle)
  isTouching = true
end

function activityTreasureMainCtrl:OnClickBtn_reduce(obj, context)
  local currentExchangeNum = self.model:GetCurrentExchangeNum()
  self:setExchangeNum(currentExchangeNum - 1)
end

function activityTreasureMainCtrl:OnValueChangeEndInput_exchange_value(obj, context)
  local changeTxt = self.view.exchange.input_exchange_value:getText()
  self:setExchangeNum(changeTxt)
end

function activityTreasureMainCtrl:OnClickBtn_add(obj, context)
  local currentExchangeNum = self.model:GetCurrentExchangeNum()
  self:setExchangeNum(currentExchangeNum + 1)
end

function activityTreasureMainCtrl:OnClickBtn_duihuan(obj, context)
  local currentExchangeNum = self.model:GetExchangeCostNum()
  standReportEvent("9815", "TREASURE_REDEEM_REWARD", "ItemExchange", "click", {
    standby1 = self.model:GetExchangeRewardId()
  })
  if currentExchangeNum > self.model:GetHaveExchangeItemNum() then
    activityTreasureMgr:OpenRemindView()
  else
    local service = ClassList.activityTreasureService:GetInst()
    service:CreateConvertSendMsg()
    currentCovertID = self.model:GetExchangeRewardId()
    service:SetConvertReq(self.model:GetExchangePreId(), self.model:GetCurrentExchangeNum())
    service:SendTreasureMsg()
  end
end

function activityTreasureMainCtrl:ItemRenderList_02(comp, idx, obj)
  idx = idx + 1
  local item = tolua.cast(obj, "miniui.GComponent")
  local data = activityTreasureMgr.noticeModeExchangeInfo
  local exchangeCount = activityTreasureMgr.convertCountMsg
  local selectIndex = self.model:getExchangeCurrentSelectIndex()
  self.model:SetExchangeItemInfo(item, idx)
  self.view:RenderExchangeItem(item, idx, data, exchangeCount, selectIndex)
end

function activityTreasureMainCtrl:ItemClickList_02(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local idx = self.model:GetExchangeItemIndex(item)
  local itemCfg = activityTreasureMgr.noticeModeExchangeInfo[idx]
  local award = itemCfg.awards[1]
  self.model:SetExchangeCurrentSelectIndex(idx)
  self:setExchangeNum(1)
  for i, item in pairs(self.model:GetExchangeItemTable()) do
    self.view:HideSelectItem(item)
  end
  self.view:ClickExchangeItem(item)
  self.view:ExchangeShowItemInfo(itemCfg, nil)
end

function activityTreasureMainCtrl:ItemRollOverList_02(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local idx = self.model:GetExchangeItemIndex(item)
  local itemCfg = activityTreasureMgr.noticeModeExchangeInfo.rewardConfigs[idx]
  SetMTipsInfo(-1, item:getName(), false, itemCfg.rewardId)
  UpdateMTipsPosForMiniUINode(item)
end

function activityTreasureMainCtrl:ItemRollOutList_02(obj, context)
  HideMTipsInfo()
end

function activityTreasureMainCtrl:setExchangeNum(exchangeNum)
  self.model:SetCurrentExchangeNum(exchangeNum)
  self.view:SetExchangeNum(self.model:GetCurrentExchangeNum())
  self.view:SetExchangeCostNum(self.model:GetExchangeCostNum())
  self.view:SetCanConvert(self.model:GetCurrentExchangeNum() ~= 0)
end

function activityTreasureMainCtrl:ItemRenderList_03(comp, idx, obj)
  idx = idx + 1
  if not activityTreasureMgr.convertRecodeMsg then
    return
  end
  local itemInfo = activityTreasureMgr.convertRecodeMsg.data[idx]
  local item = tolua.cast(obj, "miniui.GComponent")
  item:setName(idx)
  self.view:RenderRecordItem(item, itemInfo, idx)
end

function activityTreasureMainCtrl:ItemRenderList_01(comp, idx, obj)
  idx = idx + 1
  local taskCfg = activityTreasureMgr.taskCfgData.data[idx]
  print("set task cfg is", taskCfg)
  local taskStatus = activityTreasureMgr:GetTaskStatueById(taskCfg.task_id)
  local item = tolua.cast(obj, "miniui.GComponent")
  self.view:RenderTaskItem(item, idx, taskCfg, taskStatus)
  item:setName(idx)
end

function activityTreasureMainCtrl:RegisterEvents()
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(EnumGameEvent.TreasureActivity_GetNoticeModeExchange, self.OnGetNoticeModeExchange, self)
  eventMgr:register(EnumGameEvent.TreasureActivity_JumpToTask, self.OnGetJumpGift, self)
  eventMgr:register(EnumGameEvent.TreasureActivity_BGDownLoadSuccess, self.OnBgDownLoadSuccess, self)
  TaskApi:SetRegisterInfo(TaskType.baoku, self)
  convertService:SetRegisterInfo(NoticeExchangeType.baoKu, self)
  TaskApi:RegisterEvent(EnumGameEvent.TaskService_GetReceiveGifts, self.OnGetReceiveGifts)
  TaskApi:RegisterEvent(EnumGameEvent.TaskService_GetGiftState, self.OnGetGifts)
  convertService:RegisterEvent(EnumGameEvent.TreasureActivity_GetOptExchange, self.OnGetOptExchange)
  convertService:RegisterEvent(EnumGameEvent.TreasureActivity_GetExchangeCount, self.OnGetExchangeCount)
end

function activityTreasureMainCtrl:UnRegisterEvents()
  local eventMgr = GetInst("eventMgr")
  eventMgr:unRegister(EnumGameEvent.TreasureActivity_GetNoticeModeExchange, nil, self)
  eventMgr:unRegister(EnumGameEvent.TreasureActivity_JumpToTask, self.OnGetJumpGift, self)
  eventMgr:unRegister(EnumGameEvent.TreasureActivity_BGDownLoadSuccess, self.OnBgDownLoadSuccess, self)
  TaskApi:SetRegisterInfo(TaskType.baoku, self)
  TaskApi:UnRegisterEvent(EnumGameEvent.TaskService_GetReceiveGifts)
  TaskApi:UnRegisterEvent(EnumGameEvent.TaskService_GetGiftState)
  convertService:SetRegisterInfo(NoticeExchangeType.baoKu, self)
  convertService:UnRegisterEvent(EnumGameEvent.TreasureActivity_GetOptExchange)
  convertService:UnRegisterEvent(EnumGameEvent.TreasureActivity_GetExchangeCount)
  self.view:UnRegTimer()
end

function activityTreasureMainCtrl:registerBaokuEvent(eventName, callback)
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(eventName .. "_" .. TaskType.baoku, callback, self)
end

function activityTreasureMainCtrl:registerConvertEvent(eventName, callback)
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(eventName .. "_" .. NoticeExchangeType.baoKu, callback, self)
end

function activityTreasureMainCtrl:unRegisterBaokuEvent(eventName)
  local eventMgr = GetInst("eventMgr")
  eventMgr:unRegister(eventName .. "_" .. TaskType.baoku, nil, self)
end

function activityTreasureMainCtrl:unRegisterConvertEvent(eventName)
  local eventMgr = GetInst("eventMgr")
  eventMgr:unRegister(eventName .. "_" .. NoticeExchangeType.baoKu, nil, self)
end

function activityTreasureMainCtrl:OnGetExchangeCount(eventName, param)
  activityTreasureMgr:OnGetConvertCount(param)
  HideNoTransparentLoadLoop()
  if tolua.isnull(self.view.exchange.list_02) then
    return
  end
  if activityTreasureMgr.noticeModeExchangeInfo and #activityTreasureMgr.noticeModeExchangeInfo > 0 then
    self.view:SetExchangeTypeCount(#activityTreasureMgr.noticeModeExchangeInfo)
    standReportEvent("9815", "TREASURE_MAINPAGE", "ItemIcon", "view", self:GetConvertReportInfo())
    local config = activityTreasureMgr.noticeModeExchangeInfo[self.model.getExchangeCurrentSelectIndex()]
    if config then
      self.view:ExchangeShowItemInfo(config, nil)
    end
    self:setExchangeNum(1)
  end
  print("get exchange count ", param)
end

function activityTreasureMainCtrl:GetConvertReportInfo()
  local reportItem = {}
  local itemType = {}
  for i, v in ipairs(activityTreasureMgr.noticeModeExchangeInfo) do
    local award = v.awards[1]
    table.insert(reportItem, award.rewardId)
    local propType = 2
    if award.propSecondType == 1 then
      propType = 4
    end
    if award.propSecondType == 2 then
      propType = 3
    end
    table.insert(itemType, propType)
  end
  local standby1 = table.concat(reportItem, ",")
  local standby2 = table.concat(itemType, ",")
  return {standby1 = standby1, standby2 = standby2}
end

function activityTreasureMainCtrl:OnGetRecord(eventName, param)
  if tolua.isnull(self.view.root) then
    return
  end
  self.view:RefreshRecordView(activityTreasureMgr.convertRecodeMsg.data)
end

function activityTreasureMainCtrl:OnGetOptExchange(eventName, msg)
  print("get reward ", msg)
  if msg.code == ErrorCode.OK then
    local uploadParam = {
      standby1 = currentCovertID,
      standby2 = msg.data.items
    }
    standReportEvent("9815", "TREASURE_REDEEM_REWARD", "ItemExchange", "success", uploadParam)
    self:dealExchangeOK(eventName, msg)
  else
    local uploadParam = {
      standby1 = currentCovertID,
      standby2 = msg.msg,
      standby2 = msg.code
    }
    standReportEvent("9815", "TREASURE_REDEEM_REWARD", "ItemExchange", "failed", uploadParam)
  end
end

function activityTreasureMainCtrl:dealExchangeOK(eventName, param)
  if tolua.isnull(self.view.root) then
    return
  end
  local data = param.data
  local itemDataStr = string.split(data.items, "|")
  local num = 0
  local itemId
  for i, itemInfo in ipairs(itemDataStr) do
    local itemNumInfo = string.split(itemInfo, ",")
    num = num + itemNumInfo[3]
    itemId = itemNumInfo[2]
  end
  local giftsId = {
    {id = itemId, num = num}
  }
  SetGameRewardFrameInfo(GetS(3403), giftsId, GetS(4891))
  local service = ClassList.activityTreasureService:GetInst()
  service:CreateTaskSendMsg()
  service:SetGetGiftInfo()
  service:SendTaskMsg()
  local treasureMgr = activityTreasureMgr
  service:CreateConvertSendMsg()
  service:SetRecordReq()
  service:SetConvertCount()
  service:SendTreasureMsg()
  print("get opt exchange  ", param)
end

function activityTreasureMainCtrl:OnGetTaskStatus(eventName, ret)
  if tolua.isnull(self.view.root) then
    return
  end
  standReportEvent("9815", "TREASURE_MAINPAGE", "MissionBar", "view", self:GetReportTaskInfo())
  self.view:SetTaskCount(#activityTreasureMgr.taskCfgData.data)
end

function activityTreasureMainCtrl:GetReportTaskInfo()
  local treasureMgr = activityTreasureMgr
  local taskCfg = treasureMgr.taskCfgData.data
  local taskIdTable = {}
  for i, v in ipairs(taskCfg) do
    table.insert(taskIdTable, v.task_id)
  end
  local reportStr = table.concat(taskIdTable, ",")
  return {standby1 = reportStr}
end

function activityTreasureMainCtrl:OnGetNoticeModeExchange()
  if not activityTreasureMgr.noticeModeExchangeInfo then
    return
  end
  local convertItem1 = activityTreasureMgr.noticeModeExchangeInfo[1]
  if not convertItem1 or not convertItem1.langsDesc[1] then
    print("error: not have cfg convertItem1.langsDesc[1]")
    return
  end
  local langDesc = convertItem1.langsDesc[1]
  for i, v in ipairs(convertItem1.langsDesc) do
    if v.languageId == get_game_lang() then
      langDesc = v
    end
  end
  self.view:SetExchangeCostItem(activityTreasureMgr.costId)
  self.view:SetTitle(langDesc.title)
end

function activityTreasureMainCtrl:OnGetReceiveGifts(eventName, msg, actId)
  local treasureMgr = activityTreasureMgr
  print("we get gift task data is", msg.data)
  if msg.code == ErrorCode.OK then
    if msg.data == nil then
      return
    end
    if tolua.isnull(self.view.root) then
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
    local uploadParam = {
      standby1 = self.define.currentTaskId,
      standby2 = table2json(msg.data)
    }
    standReportEvent("9815", "TREASURE_MAINPAGE", "MissionReward", "success", uploadParam)
  else
    local uploadParam = {
      standby1 = self.define.currentTaskId,
      standby2 = msg.msg,
      standby3 = msg.code
    }
    standReportEvent("9815", "TREASURE_MAINPAGE", "MissionReward", "failed", uploadParam)
    if tolua.isnull(self.view.root) then
      return
    end
    taskService:RefreshTaskStatus(TaskType.baoku)
  end
end

function activityTreasureMainCtrl:OnGetGifts(eventName, param)
  print("activityTreasureMainCtrl:OnGetGifts", param)
  if tolua.isnull(self.view.root) then
    return
  end
  if param.data then
    local num = 0
    for i, info in pairs(param.data) do
      local giftInfo = TaskGiftIds[TaskType.baoku]
      if tonumber(i) == giftInfo[1] then
        for _, v in pairs(info) do
          num = num + v.num
        end
      end
    end
    self.model:SetHaveExchangeItemNum(num)
  else
    self.model:SetHaveExchangeItemNum(0)
  end
  self.view:SetExchangeCostItemNum(self.model:GetHaveExchangeItemNum())
end

function activityTreasureMainCtrl:OnGetJumpGift(eventName)
  self.view:ShowTaskView()
end

function activityTreasureMainCtrl:OnBgDownLoadSuccess(eventName)
  self.view:SetBg(activityTreasureMgr.BgImgPath)
end
