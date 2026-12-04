local ActivityTimeLimitRechargeCtrl = Class("ActivityTimeLimitRechargeCtrl", ClassList.UIBaseCtrl)

function ActivityTimeLimitRechargeCtrl:Create(param)
  return ClassList.ActivityTimeLimitRechargeCtrl.new(param)
end

function ActivityTimeLimitRechargeCtrl:Init(param)
  self.super:Init()
  self.ActivityTimeLimitRechargeManager = GetInst("ActivityTimeLimitRechargeManager")
end

function ActivityTimeLimitRechargeCtrl:Start()
  self.super:Start()
  self.view:Start()
  self.model = self.model
  self.view = self.view
  self.rootNode = self.view.root
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.rootNode:SetFrameStrata(FS_MEDIUM)
  self.rootNode:SetFrameLevel(4001)
  if not self.schedulerKey then
    self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function(dt)
      self.view:onUpdate(dt)
    end, 0.03333333333333333, nil, nil, false)
  end
  self.mGroupItemList = {}
  standReportEvent("93", "MAIN_PAGE", "-", "view", {
    act_id = self.ActivityTimeLimitRechargeManager:GetActivityMaxID()
  })
end

function ActivityTimeLimitRechargeCtrl:onRemove(obj, context)
  self.view:ModuleOnRemove()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
  GetInst("eventMgr"):dispatchDelay(GameEnum.eEvent.ePageClose, {
    pageName = "ActivityTimeLimitRecharge"
  })
end

function ActivityTimeLimitRechargeCtrl:addEventListener()
  if taskService and taskService.RegisterEvent then
    DebugRechargeActivityPrint("ActivityTimeLimitRechargeCtrl:addEventListener RegisterEvent", EnumGameEvent.TaskService_GetTaskStatus)
    TaskApi:SetRegisterInfo(TaskType.timeLimitRecharge, self)
    TaskApi:RegisterEvent(EnumGameEvent.TaskService_GetTaskStatus, self.onTaskStatueEvent)
  end
end

local type_recharge = 13013
local type_consume = 10

function ActivityTimeLimitRechargeCtrl:onTaskStatueEvent(eventName, msg)
  DebugRechargeActivityPrint("ActivityTimeLimitRechargeCtrl:onTaskStatueEvent eventName, msg = ", eventName, msg)
  local taskType = tostring(UserTaskReportType.UserTaskReportType_RechargeNew)
  self:UpdateCurrentModule()
end

function ActivityTimeLimitRechargeCtrl:Refresh()
  GetInst("ActivityTimeLimitRechargeManager"):GetTaskInfo()
  self.model:SortActivityByFinishStatus()
  self:RefreshActivityTitle()
  local param = self.model:GetIncomingParam()
  local showActivityIndex = 1
  if type(param.taskId) == "number" then
    showActivityIndex = self.model:GetActivityIdByTaskId(param.taskId)
  elseif type(param.taskId) == "table" then
    local smallIndex = 999
    for index, value in ipairs(param.taskId) do
      local idx = self.model:GetActivityIdByTaskId(value)
      if smallIndex > idx then
        smallIndex = idx
      end
    end
    showActivityIndex = smallIndex
  end
  self.view:SetActivityTitleSelect(showActivityIndex)
  self:AutoShowActivityByIndex(showActivityIndex)
end

function ActivityTimeLimitRechargeCtrl:Reset()
end

function ActivityTimeLimitRechargeCtrl:FGUIHandleEvent(eventName)
end

function ActivityTimeLimitRechargeCtrl:onCloseBtnClick(obj, context)
  DebugRechargeActivityPrint("ActivityTimeLimitRechargeCtrl:onCloseBtnClick")
  GetInst("MiniUIManager"):CloseUI("ActivityTimeLimitRechargeAutoGen", true)
end

function ActivityTimeLimitRechargeCtrl:AutoShowActivityByIndex(clickIndex)
  self:UpdateTabRedDot(clickIndex, true)
  self:ShowContentView(clickIndex)
  self:UpdateBigTitle(clickIndex)
end

function ActivityTimeLimitRechargeCtrl:onActivityTitleClick(obj, context)
  local itemNode = tolua.cast(context:getData(), "miniui.GButton")
  local clickIndex = itemNode:getCustomData()
  DebugRechargeActivityPrint("ActivityTimeLimitRechargeCtrl:onActivityTitleClick", clickIndex)
  standReportEvent(93, "MAIN_PAGE", "Nav", "click", {act_id = activityID, slot = clickIndex})
  self:UpdateTabRedDot(clickIndex, true)
  self:ShowContentView(clickIndex)
  self:UpdateBigTitle(clickIndex)
  GetInst("ActivityTimeLimitRechargeManager"):LoadMiniCoinList()
end

function ActivityTimeLimitRechargeCtrl:UpdateTabRedDot(clickIdx, isRead)
  local oneActivityCfg = self.model.sortViewConfig[clickIdx]
  local groupId = oneActivityCfg.basicConfig and oneActivityCfg.basicConfig.id
  if isRead then
    GetInst("ActivityTimeLimitRechargeManager"):SetNativeGroupRead(groupId)
    NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.RechargeGroupNew, groupId)
    NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.RechargeGroupNew)
  end
  local redDotNum = 0
  local redDotType = NewRedDotConst.E_RedDotType.RedDot
  for _, itemConf in pairs(oneActivityCfg.itemConfig) do
    local redDotData = NewRedDotMgr:GetRedDotItemData(NewRedDotConst.E_DataType.Recharge, itemConf.itemId)
    redDotNum = redDotNum + redDotData.redDotNum
    redDotType = redDotData.redDotType
  end
  local groupRedDotData = NewRedDotMgr:GetRedDotItemData(NewRedDotConst.E_DataType.RechargeGroupNew, groupId)
  if groupRedDotData and 0 < groupRedDotData.redDotNum and redDotType < groupRedDotData.redDotType then
    redDotType = groupRedDotData.redDotType
    redDotNum = groupRedDotData.redDotNum
  end
  local itemNode = self.mGroupItemList[groupId]
  if itemNode then
    NewRedDotMgr:UpdateUI(itemNode, redDotType, redDotNum)
  else
  end
end

function ActivityTimeLimitRechargeCtrl:RefreshActivityTitleButton(index, obj)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  index = index + 1
  local btn = tolua.cast(obj, "miniui.GButton")
  btn:setCustomData(index)
  local itemData = self.model:getSmallTitleData(index)
  local cfg = self.model.sortViewConfig[index]
  itemData.groupId = cfg.basicConfig and cfg.basicConfig.id or 0
  self.mGroupItemList[itemData.groupId] = itemObj
  self:UpdateTabRedDot(index)
  self.view:UpdateTitleItem(index, itemObj, itemData)
end

function ActivityTimeLimitRechargeCtrl:ShowContentView(index)
  self.model:SetCurrentTabIndex(index)
  local oneActivityCfg = self.model.sortViewConfig[index]
  if oneActivityCfg then
    DebugRechargeActivityPrint("ShowContentView", oneActivityCfg.basicConfig and oneActivityCfg.basicConfig.taskName, oneActivityCfg.basicConfig and oneActivityCfg.basicConfig.id)
    self.view:RefreshContentView(index, oneActivityCfg)
  else
    DebugRechargeActivityPrint("ShowContentView no oneActivityCfg")
  end
end

function ActivityTimeLimitRechargeCtrl:RefreshActivityTitle()
  if not self.model.sortViewConfig then
    return
  end
  local totalActivityNum = #self.model.sortViewConfig
  self.view:SetActivityNum(totalActivityNum)
end

function ActivityTimeLimitRechargeCtrl:UpdateBigTitle(index)
  local oneActivityCfg = self.model.sortViewConfig[index]
  if oneActivityCfg then
    local langcfg = GetInst("ActivityTimeLimitRechargeManager"):GetLangConfigFromList(oneActivityCfg.basicConfig and oneActivityCfg.basicConfig.langConfig)
    self.view:UpdateBigTitle(langcfg.title)
    local startTime = oneActivityCfg.basicConfig.basicCondition.timestampStart
    local endTime = oneActivityCfg.basicConfig.basicCondition.timestampEnd
    local t = os.time()
    local ut = os.date("!*t", t)
    local lt = os.date("*t", t)
    local systemTimeZone = os.time(lt) - os.time(ut)
    if oneActivityCfg.basicConfig.basicCondition.localTimeSwitch == 1 then
      endTime = endTime - GameZoneCsv:getTimeZone(get_game_country()) * 60
      startTime = startTime - GameZoneCsv:getTimeZone(get_game_country()) * 60
    end
    endTime = endTime - systemTimeZone + GameZoneCsv:getTimeZone(get_game_country()) * 60
    startTime = startTime - systemTimeZone + GameZoneCsv:getTimeZone(get_game_country()) * 60
    local startStr = TimerApi.getLocalTime("%Y.%m.%d", startTime)
    local endStr = TimerApi.getLocalTime("%Y.%m.%d", endTime)
    self.view:UpdateActivityKeepTime(startStr .. "-" .. endStr)
  end
end

function ActivityTimeLimitRechargeCtrl:UpdateCurrentModule()
  local index = self.model:GetCurrentTabIndex()
  DebugRechargeActivityPrint("ActivityTimeLimitRechargeCtrl:UpdateCurrentModule", index)
  self:UpdateTabRedDot(index, true)
  self:ShowContentView(index)
end
