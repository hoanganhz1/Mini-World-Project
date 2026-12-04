local ctrl = Class("CompetitionLotteryCtrl", ClassList.UIBaseCtrl)

function ctrl:Create(param)
  return ClassList[self.className].new(param)
end

function ctrl:Init(param)
  self.super.Init(self, param)
  self.define.ShowSkinSetting = {}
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
end

function ctrl:Start()
  self.view:OnStart()
end

function ctrl:Refresh()
  self.model:Refresh()
end

function ctrl:OnShow()
  local cfg = CanViewActivity:GetCfgById(1082)
  local url = CanViewActivity:GetCfgJumpUrl(cfg)
  standReportEvent("93", "Draw_page", "-", "view", {act_id = url})
  self:RegisterEvents()
  self:registerUIEvent()
  self:setStartInfo()
  self:ReqConvertItemRecord()
  self:ReqTaskItemInfo()
  self:onImgDownLoadSuccess()
end

function ctrl:OnRemove()
  self:UnRegisterEvents()
  self.view:OnRemove()
end

function ctrl:RegisterEvents()
  local eventMgr = GetInst("eventMgr")
  TaskApi:SetRegisterInfo(TaskType.worldCub, self)
  convertService:SetRegisterInfo(NoticeExchangeType.worldCub, self)
  eventMgr:register(EnumGameEvent.TreasureActivity_GetNoticeModeExchange, self.OnGetNoticeModeExchange, self)
  eventMgr:register(EnumGameEvent.Competition_OnLotteryImgDownSuccess, self.onImgDownLoadSuccess, self)
  convertService:RegisterEvent(EnumGameEvent.TreasureActivity_GetOptExchange, self.onGetOptExchange)
  TaskApi:RegisterEvent(EnumGameEvent.TaskService_GetTaskStatus, self.onGetTaskStatus)
  convertService:RegisterEvent(EnumGameEvent.ConvertService_GetItemCountRecord, self.onGetItemConvertCount)
  TaskApi:RegisterEvent(EnumGameEvent.TaskService_GetGiftState, self.onGetGifts)
  TaskApi:RegisterEvent(EnumGameEvent.TaskService_GetTaskCfg, self.onGetTaskCfg)
  TaskApi:RegisterEvent(EnumGameEvent.TaskService_GetReceiveGifts, self.OnGetReceiveGifts)
end

function ctrl:UnRegisterEvents()
  local eventMgr = GetInst("eventMgr")
  TaskApi:SetRegisterInfo(TaskType.worldCub, self)
  convertService:SetRegisterInfo(NoticeExchangeType.worldCub, self)
  eventMgr:unRegister(EnumGameEvent.TreasureActivity_GetNoticeModeExchange, nil, self)
  eventMgr:unRegister(EnumGameEvent.Competition_OnLotteryImgDownSuccess, self.onImgDownLoadSuccess, self)
  convertService:UnRegisterEvent(EnumGameEvent.TreasureActivity_GetOptExchange)
  TaskApi:UnRegisterEvent(EnumGameEvent.TaskService_GetTaskStatus)
  convertService:UnRegisterEvent(EnumGameEvent.ConvertService_GetItemCountRecord, self.onGetItemConvertCount)
  TaskApi:UnRegisterEvent(EnumGameEvent.TaskService_GetGiftState, self.onGetGifts)
  TaskApi:UnRegisterEvent(EnumGameEvent.TaskService_GetReceiveGifts)
  TaskApi:UnRegisterEvent(EnumGameEvent.TaskService_GetTaskCfg)
end

function ctrl:registerUIEvent()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  local MiniUIComponents = GetInst("MiniUIComponents")
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.convertList, UIEventType_ClickItem, self.convertItemOnClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.lottery1Btn, UIEventType_Click, self.lottery1, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.lottery10Btn, UIEventType_Click, self.lottery10, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.probabilityBtn, UIEventType_Click, self.probabilityBtnOnClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.helpBtn, UIEventType_Click, self.helpBtnOnClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.closeBtn, UIEventType_Click, self.OnClickBtn_close, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.ObjectLoader, UIEventType_TouchBegin, self.OnTouchBeginLoader3d_js, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.ObjectLoader, UIEventType_TouchMove, self.OnTouchMoveLoader3d_js, self)
  MiniUIComponents:setCallbackWithCaller(self.view.widgets.convertList, "GList.itemRenderer", self.convertItemRender, self)
  MiniUIComponents:setCallbackWithCaller(self.view.widgets.taskList, "GList.itemRenderer", self.taskItemRender, self)
end

function ctrl:UnRegisterUIEvents()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  local MiniUIComponents = GetInst("MiniUIComponents")
  MiniUIEventDispatcher:removeEventListener(self.view.widgets.convertList, UIEventType_ClickItem)
  MiniUIEventDispatcher:removeEventListener(self.view.widgets.closeBtn, UIEventType_Click)
  MiniUIEventDispatcher:removeEventListener(self.view.widgets.lottery1Btn, UIEventType_Click)
  MiniUIEventDispatcher:removeEventListener(self.view.widgets.lottery10Btn, UIEventType_Click)
  MiniUIEventDispatcher:removeEventListener(self.view.widgets.probabilityBtn, UIEventType_Click)
  MiniUIEventDispatcher:removeEventListener(self.view.widgets.helpBtn, UIEventType_Click)
  MiniUIEventDispatcher:removeEventListener(self.view.widgets.ObjectLoader, UIEventType_TouchBegin)
  MiniUIEventDispatcher:removeEventListener(self.view.widgets.ObjectLoader, UIEventType_TouchMove)
  MiniUIComponents:clearCallback(self.view.widgets.convertList, "GList.itemRenderer")
  MiniUIComponents:clearCallback(self.view.widgets.taskList, "GList.itemRenderer")
end

function ctrl:setStartInfo()
  self:setCfgInfo()
  if CompetitionLotteryMgr.taskGiftData then
    self:onGetGifts(nil, CompetitionLotteryMgr.taskGiftData)
  end
  self:InitView()
end

function ctrl:setCfgInfo()
  if CompetitionLotteryMgr.noticeModeExchangeInfo then
    MiniLog("set convert CfgInfo has Exchange Info")
    self:OnGetNoticeModeExchange()
  else
    NoticeModeByExchange:ReqNoticeInfo()
  end
end

function ctrl:OnGetNoticeModeTask()
  local taskData = self.model:GetWorldCupTask()
  if taskData then
    self.view:SetTaskListNum(#taskData)
  end
end

function ctrl:OnGetNoticeModeExchange(eventName, param)
  if not CompetitionLotteryMgr.noticeModeExchangeInfo then
    NoticeModeByExchange:ReqNoticeInfo()
    return
  end
  local convertItem1 = CompetitionLotteryMgr.noticeModeExchangeInfo[1]
  if not convertItem1 then
    MiniLog("not have cfg convertItem1")
    return
  end
  self.view:SetConvertListNum(#convertItem1.awards)
  self:showSelectItem(self.model:GetConvertSelectIndex())
  self.view:SetLotteryCost(convertItem1)
  self:ReqConvertItemRecord()
end

function ctrl:lottery1()
  local cfg = CanViewActivity:GetCfgById(1082)
  local actId = CanViewActivity:GetCfgJumpUrl(cfg)
  standReportEvent("93", "Draw_page", "Draw", "click", {act_id = actId, standby1 = 1})
  local costCfg = CompetitionLotteryMgr.noticeModeExchangeInfo[1]
  CompetitionLotteryService:CreateConvertMsg()
  CompetitionLotteryService:SetReqConvert(costCfg.itemId, 1)
  CompetitionLotteryService:SendConvertMsg()
end

function ctrl:lottery10()
  local cfg = CanViewActivity:GetCfgById(1082)
  local actId = CanViewActivity:GetCfgJumpUrl(cfg)
  standReportEvent("93", "Draw_page", "Draw", "click", {act_id = actId, standby1 = 10})
  local costCfg = CompetitionLotteryMgr.noticeModeExchangeInfo[1]
  CompetitionLotteryService:CreateConvertMsg()
  CompetitionLotteryService:SetReqConvert(costCfg.itemId, 10)
  CompetitionLotteryService:SendConvertMsg()
end

function ctrl:probabilityBtnOnClick()
  local cfg = CanViewActivity:GetCfgById(1082)
  local actId = CanViewActivity:GetCfgJumpUrl(cfg)
  standReportEvent("93", "Draw_page", "Rule", "click", {act_id = actId})
  local costCfg = CompetitionLotteryMgr.noticeModeExchangeInfo[1]
  if not costCfg.langsDesc then
    return
  end
  local title = "not have title config "
  local content = "not have content config"
  for i, v in ipairs(costCfg.langsDesc) do
    if v.languageId == get_game_lang() then
      title = v.title
      content = v.desc
    end
  end
  CompetitionLotteryMgr:ShowPopMsg(title, content)
end

function ctrl:onGetOptExchange(eventName, msg)
  print("CompetitionLotteryCtrl:onGetOptExchange get reward ", msg)
  if msg.code == ErrorCode.OK then
    self:dealExchangeOK(eventName, msg)
    self:ReqConvertItemRecord()
  end
  CompetitionLotteryService:CreateTaskMsg()
  CompetitionLotteryService:SetGetGiftInfo()
  CompetitionLotteryService:SendTaskMsg()
end

function ctrl:dealExchangeOK(eventName, param)
  local data = param.data
  local items = string.split(data.items, "|")
  local giftIds = {}
  for i, v in ipairs(items) do
    local itemData = string.split(v, ",")
    local num = itemData[3]
    local itemId = itemData[2]
    local quality = CompetitionLotteryMgr:GetItemQuality(itemId)
    if not quality then
      break
    end
    local giftsId = {
      id = itemId,
      num = num,
      quality = quality
    }
    table.insert(giftIds, giftsId)
  end
  if #giftIds == 0 then
    ShowGameTips("\230\138\189\229\136\176\228\186\134\232\176\162\232\176\162\230\131\160\233\161\190", 3)
    return
  end
  local taskMgr = GetInst("UserTaskTriggerManager")
  taskMgr:TriggerUserTask(UserTaskReportType.UserTaskReportType_WorldCupLottery, -1, #giftIds, nil, nil, true)
  CompetitionLotteryMgr:OpenRewardView(giftIds)
end

function ctrl:convertItemOnClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local idx = item:getCustomData()
  self:SetConvertSelectBg(idx)
  self.model:SetConvertSelectIndex(idx)
  self:showSelectItem(idx)
  local cfg = CompetitionLotteryMgr.noticeModeExchangeInfo[1]
  local award = cfg.awards[idx]
  SetMTipsInfo(-1, "", false, award.rewardId)
  UpdateMTipsPosForMiniUINode_left(item)
end

function ctrl:showSelectItem(selectIdx)
  local cfg = CompetitionLotteryMgr.noticeModeExchangeInfo[1]
  local award = cfg.awards[selectIdx]
  local itemType = DefMgr:getItemDef(award.rewardId).ShowType
  if itemType == NoticeModeByExchange.ItemType.avatarType then
    self.view:SetAvatar(award)
  elseif itemType == NoticeModeByExchange.ItemType.skinPart or itemType == NoticeModeByExchange.ItemType.skinPart1 then
    self.view:ShowSkin(award)
  elseif itemType == NoticeModeByExchange.ItemType.rider or itemType == NoticeModeByExchange.ItemType.riderType1 then
    self.view:SetHorse(award)
  else
    self.view:ShowSelectItemIcon(award)
  end
end

function ctrl:SetConvertSelectBg(idx)
  if not self.model.itemBgTable then
    return
  end
  for i, v in ipairs(self.model.itemBgTable) do
    if not tolua.isnull(v) then
      v:setVisible(false)
    end
  end
  local selectBg = self.model:GetConvertItemBg(idx)
  if selectBg and not tolua.isnull(selectBg) then
    selectBg:setVisible(true)
  end
end

function ctrl:convertItemRender(comp, idx, obj)
  idx = idx + 1
  local cfg = CompetitionLotteryMgr.noticeModeExchangeInfo[1]
  local award = cfg.awards[idx]
  local item = tolua.cast(obj, "miniui.GComponent")
  local selectIndex = self.model:GetConvertSelectIndex()
  local selectImg = self.view:RenderConvertItem(item, award, idx)
  selectImg:setVisible(selectIndex == idx)
  self.model:SaveConvertItemBg(selectImg, idx)
end

function ctrl:taskItemRender(comp, idx, obj)
  idx = idx + 1
  local taskList = self.model:GetWorldCupTask()
  local taskCfg = taskList[idx]
  print("set task cfg is", taskCfg)
  local taskStatus = CompetitionLotteryMgr:getTaskStatueById(taskCfg.task_id)
  local item = tolua.cast(obj, "miniui.GComponent")
  self.view:RenderTaskItem(item, idx, taskCfg, taskStatus, idx == #taskList)
  item:setName(idx)
end

function ctrl:OnClickBtn_close()
  CompetitionLotteryMgr:CloseLotteryView()
end

function ctrl:onGetTaskCfg(eventName, msg)
  CompetitionLotteryMgr.taskCfg = msg
end

function ctrl:onGetTaskStatus(eventName, msg)
  CompetitionLotteryMgr.taskStatusData = msg
  self:dealProcessData()
  self:setTaskProcess()
  local taskCfg = self.model:GetWorldCupTask()
  self.view:SetTaskListNum(#taskCfg)
  self.view:ShowFinalReward(taskCfg[#taskCfg])
end

function ctrl:dealProcessData()
  local taskCfgs = CompetitionLotteryMgr.taskCfg.data
  local progressTale = {}
  for i, taskCfg in ipairs(taskCfgs) do
    local typeTask = taskCfg.conditions[tostring(UserTaskReportType.UserTaskReportType_WorldCupLottery)]
    if typeTask and typeTask["-1"] then
      local taskNeedLength = tonumber(typeTask["-1"].condition_value)
      table.insert(progressTale, taskNeedLength)
    end
  end
  table.sort(progressTale)
  self.taskProgressTable = progressTale
end

function ctrl:setTaskProcess()
  local statusData = CompetitionLotteryMgr.taskStatusData.data
  local hasCompleteMaxValue = 0
  local hasSet = false
  local taskProcess = 0
  local maxProcess = 0
  if #self.taskProgressTable >= 1 then
    maxProcess = self.taskProgressTable[#self.taskProgressTable]
  end
  for _, statue in ipairs(statusData) do
    local typeTask = statue.progress[tostring(UserTaskReportType.UserTaskReportType_WorldCupLottery)]
    if typeTask then
      if statue.task_status == TaskStatueTreasureEnum.TaskReceived then
        taskProcess = tonumber(typeTask["-1"])
        if taskProcess then
          hasSet = true
          break
        end
      end
      if statue.task_status == TaskStatueTreasureEnum.TaskCompleted or statue.task_status == TaskStatueTreasureEnum.TaskRewardReceived then
        local taskProcess = tonumber(typeTask["-1"]) or 0
        hasCompleteMaxValue = hasCompleteMaxValue > taskProcess and hasCompleteMaxValue or taskProcess
      end
    end
  end
  print("testWorldCup \228\184\150\231\149\140\230\157\175\228\187\187\229\138\161\232\191\155\229\186\166\239\188\154", hasCompleteMaxValue)
  local allTaskNumList = self.model:GetTaskNumList()
  if not hasSet then
    self.view:SetTaskProcess(hasCompleteMaxValue, maxProcess, allTaskNumList)
  else
    self.view:SetTaskProcess(taskProcess, maxProcess, allTaskNumList)
  end
end

function ctrl:setTaskInfo()
  self.view:SetTaskNum(#self.taskProgressTable)
end

function ctrl:OnTouchBeginLoader3d_js(obj, context)
  local actorView = self.view.widgets.ObjectLoader:getOrInitModelView()
  self.curRotateAngle = actorView:getRotateAngle()
  self.start_pos = context:getInput():getPosition()
  context:captureTouch()
end

function ctrl:OnTouchMoveLoader3d_js(obj, context)
  local actorView = self.view.widgets.ObjectLoader:getOrInitModelView()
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
end

function ctrl:ReqConvertItemRecord()
  if not CompetitionLotteryMgr.noticeModeExchangeInfo then
    return
  end
  local costCfg = CompetitionLotteryMgr.noticeModeExchangeInfo[1]
  if not costCfg then
    return
  end
  local preIds = {}
  table.insert(preIds, costCfg.itemId)
  CompetitionLotteryService:CreateConvertMsg()
  CompetitionLotteryService:SetConvertItemRecord(preIds)
  CompetitionLotteryService:SendConvertMsg()
end

function ctrl:ReqTaskItemInfo()
  if not CompetitionLotteryMgr.noticeModeExchangeInfo then
    return
  end
  CompetitionLotteryService:CreateTaskMsg()
  CompetitionLotteryService:SetGetGiftInfo()
  CompetitionLotteryService:SendTaskMsg()
end

function ctrl:onGetItemConvertCount(eventName, msg)
  self:saveItemsConvertNumMaps(msg)
  self:setConvertItemStatus()
end

function ctrl:saveItemsConvertNumMaps(msg)
  local costCfg = CompetitionLotteryMgr.noticeModeExchangeInfo[1]
  local preId = costCfg.itemId
  local preIdConvertInfo = msg.data[tostring(preId)]
  if not preIdConvertInfo then
    print("Convert count info is", msg.data)
    return
  end
  local items = preIdConvertInfo["1"]
  if not items then
    print("Convert count info is", msg.data)
    return
  end
  self.itemsConvertNumMap = items.items_map
end

function ctrl:setConvertItemStatus()
  local costCfg = CompetitionLotteryMgr.noticeModeExchangeInfo[1]
  local canConvertItem = {}
  local canNotConvertItem = {}
  for i, v in ipairs(costCfg.awards) do
    local itemId = v.rewardId
    if not self.itemsConvertNumMap then
      v.otherInfo = {canConvert = true}
      table.insert(canConvertItem, v)
    else
      local itemConvertCount = self.itemsConvertNumMap[tostring(itemId)]
      local limitTimes = v.times
      if itemConvertCount then
        local canConvert = tonumber(limitTimes) > tonumber(itemConvertCount)
        v.otherInfo = {canConvert = canConvert}
        if canConvert then
          table.insert(canConvertItem, v)
        else
          table.insert(canNotConvertItem, v)
        end
      else
        v.otherInfo = {canConvert = true}
        table.insert(canConvertItem, v)
      end
    end
  end
  for i, v in ipairs(canNotConvertItem) do
    table.insert(canConvertItem, v)
  end
  costCfg.awards = canConvertItem
  self.view:SetConvertListNum(#costCfg.awards)
  self:showSelectItem(self.model:GetConvertSelectIndex())
end

function ctrl:onGetGifts(eventName, param)
  print("activityTreasureMainCtrl:OnGetGifts", param)
  local treasureMgr = GetInst("CompetitionLotteryMgr")
  local num = treasureMgr:onGetTaskGift(nil, param)
  self.view:setHaveConvertItemNum(num)
end

function ctrl:InitView()
  local titleStr = self.model:GetLotteryTitleAndDesc()
  local lotteryTime = self.model:GetLotteryTime()
  self.view:SetTitle(titleStr)
  self.view:SetTime(lotteryTime)
end

function ctrl:helpBtnOnClick()
  local titleStr, contentStr = self.model:GetLotteryTitleAndDesc()
  titleStr = GetS(41072)
  CompetitionLotteryMgr:ShowPopMsg(titleStr, contentStr)
end

function ctrl:OnGetReceiveGifts(eventName, msg, actId)
  if msg.code == ErrorCode.OK then
    if msg.data == nil then
      return
    end
    local giftsId = {}
    for giftId, v in pairs(msg.data) do
      local giftInfo = {
        id = v.id,
        num = v.num,
        quality = 0
      }
      table.insert(giftsId, giftInfo)
    end
    CompetitionLotteryMgr:OpenRewardView(giftsId)
  end
end

function ctrl:onImgDownLoadSuccess()
  if CompetitionLotteryMgr.BgImgPath and gFunc_isStdioFileExist(CompetitionLotteryMgr.BgImgPath) and gFunc_getStdioFileSize(CompetitionLotteryMgr.BgImgPath) > 0 then
    self.view:SetBgImg(CompetitionLotteryMgr.BgImgPath)
  end
end
