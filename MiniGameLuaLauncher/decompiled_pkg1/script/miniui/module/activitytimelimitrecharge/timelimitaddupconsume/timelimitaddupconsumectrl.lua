local TimeLimitAddUpConsumeCtrl = Class("TimeLimitAddUpConsumeCtrl", ClassList.UIBaseCtrl)

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function TimeLimitAddUpConsumeCtrl:Create(param)
  return ClassList.TimeLimitAddUpConsumeCtrl.new(param)
end

function TimeLimitAddUpConsumeCtrl:Init(param)
  self.NewMapCommonControl = GetInst("NewMapCommonControl")
  self.ActivityTimeLimitRechargeManager = GetInst("ActivityTimeLimitRechargeManager")
end

function TimeLimitAddUpConsumeCtrl:Start()
  DebugRechargeActivityPrint("TimeLimitAddUpConsumeCtrl:Start", self.model.define ~= nil)
  self.model = self.model
  self.view = self.view
  self.rootNode = self.view.root
  local param = self.model:GetIncomingParam()
  self.define = self.model.define
  self.settingConfigTabDataList = {}
  self.model:Start()
  self.view:Start()
end

function TimeLimitAddUpConsumeCtrl:Refresh()
  self.view:Refresh(self.model)
  local param = self.model:GetIncomingParam()
  local activityCfg = param.activityCfg
  local index = param.index
  local itemConfig = activityCfg.itemConfig
  table.sort(itemConfig, function(configA, configB)
    return configA.displayOrder < configB.displayOrder
  end)
  self.model:SetTaskConfig(itemConfig)
  if itemConfig then
    local itemAmount = #itemConfig
    self.view:setTaskListNum(itemAmount)
    DebugRechargeActivityPrint("ConsumeCtrl:Refresh", itemAmount)
  end
  self:UpdateMainButtonStatus()
  self:SetAdGoBtnShow()
  self.activityEndTime = activityCfg.basicConfig.basicCondition.timestampEnd
  self:UpdateRemainTime()
end

function TimeLimitAddUpConsumeCtrl:CheckAdLoad()
  if self.checkAdTimer then
    GetInst("MiniUIScheduler"):unreg(self.checkAdTimer)
  end
  self.checkAdTimer = GetInst("MiniUIScheduler"):regPrivate(goBtn, function(dt)
    self:SetAdGoBtnShow()
  end, 1, 1, 2, false)
end

function TimeLimitAddUpConsumeCtrl:SetAdGoBtnShow()
  local conditionTypeId = self.model:GetTaskGroupMainTargetID()
  local goButton = self.view.widgets.getAllBtn
  if tolua.isnull(goButton) or not goButton then
    return
  end
  local taskStatus = self.model:GetTaskGroupStatus()
  if conditionTypeId ~= UserTaskReportType.UserTaskReportType_WatchADNow or taskStatus ~= TaskStatueTreasureEnum.TaskReceived then
    goButton:setGrayed(false)
    goButton:setTouchable(true)
    return
  end
  local relateId = self.model:GetTaskGroupMainRelateId()
  local ad_position = relateId
  if IsAdUseNewLogic(ad_position) then
    local function callback(result)
      if tolua.isnull(goButton) or not goButton then
        return
      end
      MiniLog("\229\185\191\229\145\138\229\138\160\232\189\189\231\138\182\230\128\129newLogic adPosition,result = ", ad_position, result)
      if not result then
        goButton:setTouchable(false)
        goButton:setGrayed(true)
        self:CheckAdLoad()
      elseif self.checkAdTimer then
        GetInst("MiniUIScheduler"):unreg(self.checkAdTimer)
      end
    end
    
    local ad_inso = ad_data_new.GetAdInfoByPosId(ad_position)
    if ad_inso then
      callback(ad_data_new.canShow(ad_position, ad_inso))
    else
      GetInst("AdService"):IsAdCanShow(ad_position, callback)
    end
  else
    local bAdLoadStatus = t_ad_data.getAdLoadStatus(ad_position)
    if tolua.isnull(goButton) or not goButton then
      return
    end
    MiniLog("\229\185\191\229\145\138\229\138\160\232\189\189\231\138\182\230\128\129oldLogic adPosition,status = ", ad_position, bAdLoadStatus)
    if not bAdLoadStatus then
      self:CheckAdLoad()
      goButton:setGrayed(true)
      goButton:setTouchable(false)
    else
      if self.checkAdTimer then
        GetInst("MiniUIScheduler"):unreg(self.checkAdTimer)
      end
      goButton:setGrayed(false)
      goButton:setTouchable(true)
    end
  end
end

function TimeLimitAddUpConsumeCtrl:OnUpdate(dt)
  if self.view.cellComponentList then
    for index, componentList in pairs(self.view.cellComponentList) do
      for key, component in pairs(componentList) do
        if component.OnUpdate then
          component:OnUpdate(dt)
        end
      end
    end
  end
  self:UpdateRemainTime()
end

function TimeLimitAddUpConsumeCtrl:StartBaseUpdate()
  self.baseUpdate = GetInst("MiniUIScheduler"):regPrivate(self.view.rootNode, handler(self, self.OnUpdate), 0.03333333333333333, -1, 0, false)
end

function TimeLimitAddUpConsumeCtrl:StopBaseUpdate()
  if self.baseUpdate then
    GetInst("MiniUIScheduler"):unreg(self.baseUpdate)
  end
end

function TimeLimitAddUpConsumeCtrl:onRemove()
  NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.Recharge)
  self:StopBaseUpdate()
end

function TimeLimitAddUpConsumeCtrl:RelationDisplayArea(displayArea)
  self.view:RelationDisplayArea(displayArea)
end

function TimeLimitAddUpConsumeCtrl:onMainButtonClick(obj, context)
  DebugRechargeActivityPrint("TimeLimitAddUpConsumeCtrl:onMainButtonClick")
  if not self.model.CommonModel:checkActivityOK() then
    ShowGameTips(GetS(55464))
    return
  end
  local taskStatus = self.model:GetTaskGroupStatus()
  local button_state = gb_EnumActivityRecharge.Report.Button_state.Error
  if taskStatus == TaskStatueTreasureEnum.TaskCompleted then
    button_state = gb_EnumActivityRecharge.Report.Button_state.GetAward
    self:GetAllTaskGift()
  elseif taskStatus == TaskStatueTreasureEnum.TaskReceived then
    button_state = gb_EnumActivityRecharge.Report.Button_state.DoTask
    local jumpCfg = self.model:GetTaskGroupMainJumpPositionCfg()
    local param = self.model:GetIncomingParam()
    local activityCfg = param.activityCfg
    local buttonCode, buttonUrl = self.ActivityTimeLimitRechargeManager:GetButtonCodeByActivityCfg(activityCfg)
    if tonumber(buttonCode) then
      self.ActivityTimeLimitRechargeManager:JumpToUIAndCloseActivityPanel(buttonCode, buttonUrl)
    elseif jumpCfg.jumpPosition then
      self.ActivityTimeLimitRechargeManager:JumpToUIAndCloseActivityPanel(jumpCfg.jumpPosition, jumpCfg.jumpPositionId)
    else
      local conditionTypeId = self.model:GetTaskGroupMainTargetID()
      local relateId = self.model:GetTaskGroupMainRelateId()
      if conditionTypeId == UserTaskReportType.UserTaskReportType_RechargeNew or conditionTypeId == UserTaskReportType.UserTaskReportType_RechargeNew1 then
        local maxNeed = self.model.CommonModel:GetMaxNeedQuantity() or 0
        if 1 < maxNeed then
          self.ActivityTimeLimitRechargeManager:GoToRecharge()
        else
          self.ActivityTimeLimitRechargeManager:GoToRechargeMinimunCoin()
        end
      elseif conditionTypeId == UserTaskReportType.UserTaskReportType_CostCoin then
        self.ActivityTimeLimitRechargeManager:GoToShop()
      else
        if conditionTypeId == UserTaskReportType.UserTaskReportType_WatchADNow then
          WatchAbByCanViewTask(relateId, true)
        else
        end
      end
    end
  elseif taskStatus == TaskStatueTreasureEnum.TaskRewardReceived then
  end
  local activityID = self.model:GetActivityID()
  local index = self.model:GetIndexInPanel()
  standReportEvent(93, "ROADMAP_PAGE", "ToFinishOrGetAll", "click", {
    act_id = activityID,
    slot = index,
    extra_id = self.model:GetTaskString(),
    extra_id_type = "mission",
    button_state = button_state
  })
end

function TimeLimitAddUpConsumeCtrl:GetAllTaskGift()
  local cfg = self.model:GetTaskConfig()
  local taskIds = self.ActivityTimeLimitRechargeManager:CheckWhichTaskIsCompletedByTaskCfg(cfg)
  DebugRechargeActivityPrint("TimeLimitAddUpConsumeCtrl:GetAllTaskGift taskIds = ", unpack(taskIds))
  self.ActivityTimeLimitRechargeManager:GetAllAwardByTaskID(taskIds)
end

function TimeLimitAddUpConsumeCtrl:RefreshSingleLineTask(comp, index, obj)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  index = index + 1
  DebugRechargeActivityPrint("TimeLimitAddUpConsumeCtrl:RefreshSingleLineTask", index, itemObj)
  local itemData = self.model:MakeSingleLineTaskData(index)
  self.view:UpdateSingleLineTask(index, itemObj, itemData)
end

function TimeLimitAddUpConsumeCtrl:UpdateMainButtonStatus()
  local conditionTypeId = self.model:GetTaskGroupMainTargetID()
  local taskStatus = self.model:GetTaskGroupStatus()
  self.view:ShowMainButton(true)
  self.view:ShowButtonEffect(false)
  self.view:SetMainButtonRedDot(taskStatus == TaskStatueTreasureEnum.TaskCompleted)
  if taskStatus == TaskStatueTreasureEnum.TaskCompleted then
    self.view:SetMainButtonText(GetS(70419))
    self.view:ShowButtonEffect(true)
  elseif taskStatus == TaskStatueTreasureEnum.TaskReceived then
    if conditionTypeId == UserTaskReportType.UserTaskReportType_RechargeNew or conditionTypeId == UserTaskReportType.UserTaskReportType_RechargeNew1 then
      self.view:SetMainButtonText(GetS(55471))
    elseif conditionTypeId == UserTaskReportType.UserTaskReportType_CostCoin then
      self.view:SetMainButtonText(GetS(55472))
    elseif conditionTypeId == UserTaskReportType.UserTaskReportType_WatchADNow then
      self.view:SetMainButtonText(GetS(30122))
    else
      local param = self.model:GetIncomingParam()
      local activityCfg = param.activityCfg
      self.view:SetMainButtonText(GetS(50254))
      local buttonCode = self.ActivityTimeLimitRechargeManager:GetButtonCodeByActivityCfg(activityCfg)
      if tonumber(buttonCode) then
      else
        DebugRechargeActivityPrint("error, \228\187\187\229\138\161\231\155\174\230\160\135\233\148\153\232\175\175 conditionTypeId", conditionTypeId, " buttonCode:", buttonCode)
      end
    end
  elseif taskStatus == TaskStatueTreasureEnum.TaskRewardReceived then
    self.view:ShowMainButton(false)
  end
end

function TimeLimitAddUpConsumeCtrl:UpdateRemainTime()
  local playTimeStr = self.model.CommonModel:GetRemainTime()
  self.view:SetRemainTime(playTimeStr)
end
