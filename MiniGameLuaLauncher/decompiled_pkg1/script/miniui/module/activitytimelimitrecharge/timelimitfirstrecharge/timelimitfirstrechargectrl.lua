local TimeLimitFirstRechargeCtrl = Class("TimeLimitFirstRechargeCtrl", ClassList.UIBaseCtrl)

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function TimeLimitFirstRechargeCtrl:Create(param)
  return ClassList.TimeLimitFirstRechargeCtrl.new(param)
end

function TimeLimitFirstRechargeCtrl:Init(param)
  self.ActivityTimeLimitRechargeManager = GetInst("ActivityTimeLimitRechargeManager")
  self.NewMapCommonControl = GetInst("NewMapCommonControl")
  self.activityEndTime = 0
end

function TimeLimitFirstRechargeCtrl:Start()
  DebugRechargeActivityPrint("TimeLimitFirstRechargeCtrl:Start", self.model.define ~= nil)
  self.model = self.model
  self.view = self.view
  self.rootNode = self.view.root
  local param = self.model:GetIncomingParam()
  self.define = self.model.define
  self.settingConfigTabDataList = {}
  self.model:Start()
  self.view:Start()
end

function TimeLimitFirstRechargeCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  local activityCfg = param.activityCfg
  local index = param.index
  local itemConfig = activityCfg.itemConfig
  self.model:SetTaskConfig(itemConfig)
  self.activityEndTime = activityCfg.basicConfig.basicCondition.timestampEnd
  self:UpdateRemainTime()
  self:UpdateAdImage()
  self:UpdateMainButton()
  self:UpDateWatchAdBtn()
end

function TimeLimitFirstRechargeCtrl:UpdateRemainTime()
  local playTimeStr = self.model.CommonModel:GetRemainTime()
  self.view:SetRemainTime(playTimeStr)
end

function TimeLimitFirstRechargeCtrl:OnUpdate(dt)
  if self.view.componentList then
    for key, component in pairs(self.view.componentList) do
      if component.OnUpdate then
        component:OnUpdate(dt)
      end
    end
  end
  self:UpdateRemainTime()
end

function TimeLimitFirstRechargeCtrl:StopBaseUpdate()
  if self.baseUpdate then
    GetInst("MiniUIScheduler"):unreg(self.baseUpdate)
  end
end

function TimeLimitFirstRechargeCtrl:onRemove()
  self:StopBaseUpdate()
end

function TimeLimitFirstRechargeCtrl:RelationDisplayArea(displayArea)
  self.view:RelationDisplayArea(displayArea)
end

function TimeLimitFirstRechargeCtrl:onAdImageClick(obj, context)
  local conditionTypeId = self.model:GetTaskGroupMainTargetID()
  local param = self.model:GetIncomingParam()
  local activityCfg = param.activityCfg
  local linkCode, linkUrl = self.ActivityTimeLimitRechargeManager:GetLinkCodeByActivityCfg(activityCfg)
  if conditionTypeId == UserTaskReportType.UserTaskReportType_WatchADNow then
    local relateId = self.model:GetTaskGroupMainRelateId()
    WatchAbByCanViewTask(relateId, true)
    return
  end
  if tonumber(linkCode) then
    self.ActivityTimeLimitRechargeManager:JumpToUIAndCloseActivityPanel(linkCode, linkUrl)
  else
    DebugRechargeActivityPrint("error, \228\187\187\229\138\161\231\155\174\230\160\135\233\148\153\232\175\175 conditionTypeId", conditionTypeId, " linkCode:", linkCode)
  end
end

function TimeLimitFirstRechargeCtrl:onGoRechargeButtonClick(obj, context)
  DebugRechargeActivityPrint("ActivityTimeLimitRechargeCtrl:onGoRechargeButtonClick")
  if not self.model.CommonModel:checkActivityOK() then
    ShowGameTips(GetS(55464))
    return
  end
  local button_state = gb_EnumActivityRecharge.Report.Button_state.Error
  if self.taskStatus == TaskStatueTreasureEnum.TaskCompleted then
    button_state = gb_EnumActivityRecharge.Report.Button_state.GetAward
    self.ActivityTimeLimitRechargeManager:FinishTaskAndReceiveGift(self.model:GetTaskID())
  elseif self.taskStatus == TaskStatueTreasureEnum.TaskReceived then
    button_state = gb_EnumActivityRecharge.Report.Button_state.DoTask
    local param = self.model:GetIncomingParam()
    local activityCfg = param.activityCfg
    local buttonCode, buttonUrl = self.ActivityTimeLimitRechargeManager:GetButtonCodeByActivityCfg(activityCfg)
    if tonumber(buttonCode) then
      self.ActivityTimeLimitRechargeManager:JumpToUIAndCloseActivityPanel(buttonCode, buttonUrl)
    else
      local conditionTypeId = self.model:GetTaskGroupMainTargetID()
      if conditionTypeId == UserTaskReportType.UserTaskReportType_RechargeNew or conditionTypeId == UserTaskReportType.UserTaskReportType_RechargeNew1 then
        local maxNeed = self.model.CommonModel:GetMaxNeedQuantity() or 0
        if 1 < maxNeed then
          self.ActivityTimeLimitRechargeManager:GoToRecharge()
        else
          self.ActivityTimeLimitRechargeManager:GoToRechargeMinimunCoin()
        end
      elseif conditionTypeId == UserTaskReportType.UserTaskReportType_CostCoin then
        self.ActivityTimeLimitRechargeManager:GoToShop()
      elseif conditionTypeId == UserTaskReportType.UserTaskReportType_WatchADNow then
        local relateId = self.model:GetTaskGroupMainRelateId()
        WatchAbByCanViewTask(relateId, true)
      else
        DebugRechargeActivityPrint("onGoRechargeButtonClick error, \228\187\187\229\138\161\231\155\174\230\160\135\233\148\153\232\175\175 conditionTypeId", conditionTypeId, " buttonCode:", buttonCode)
      end
    end
  else
    if self.taskStatus == TaskStatueTreasureEnum.TaskRewardReceived then
    else
    end
  end
  local activityID = self.model:GetActivityID()
  local index = self.model:GetIndexInPanel()
  standReportEvent(93, "ROADMAP_PAGE", "ToFinishOrGetAll", "click", {
    act_id = activityID,
    slot = index,
    extra_id = self.model:GetTaskID(),
    extra_id_type = "mission",
    button_state = button_state
  })
end

function TimeLimitFirstRechargeCtrl:UpdateAdImage()
  local param = self.model:GetIncomingParam()
  local activityCfg = param.activityCfg
  local langcfg = self.ActivityTimeLimitRechargeManager:GetLangConfigFromList(activityCfg.basicConfig.langConfig)
  local adImageUrl = langcfg.pics[1]
  if type(adImageUrl) == "table" then
    adImageUrl = adImageUrl.img
  end
  if type(adImageUrl) == "string" and not string.find(adImageUrl, "/.png") then
    local thumbnail_ = g_download_root .. ns_advert.func.trimUrlFile(adImageUrl)
    if getFileExt(thumbnail_) == "png" then
      thumbnail_ = thumbnail_ .. "_"
    end
    local gName = ns_advert.func.trimUrlFile(adImageUrl)
    DownloadThumbnail({adImageUrl}, thumbnail_, nil, nil, nil, {}, function(retCode, imgPath, callbackData)
      if retCode == 0 then
        self.view:UpdateADImage(imgPath)
      else
        self.view:UpdateADImage("ui/mobile/texture2/bigtex/img_noroom.png")
      end
    end)
  end
end

function TimeLimitFirstRechargeCtrl:UpdateMainButton()
  local conditionTypeId = self.model:GetTaskGroupMainTargetID()
  self.taskStatus = self.model:GetTaskStatus()
  self.view:ShowMainButton(true)
  self.view:ShowCornerMark(false)
  self.view:ShowButtonEffect(false)
  if self.taskStatus == TaskStatueTreasureEnum.TaskCompleted then
    self.view:UpdateMainButtonRedDot(self.model:GetTaskID())
    self.view:SetMainButtonText(GetS(50511))
    self.view:ShowButtonEffect(true)
  elseif self.taskStatus == TaskStatueTreasureEnum.TaskReceived then
    if conditionTypeId == UserTaskReportType.UserTaskReportType_RechargeNew or conditionTypeId == UserTaskReportType.UserTaskReportType_RechargeNew1 then
      self.view:SetMainButtonText(GetS(55471))
    elseif conditionTypeId == UserTaskReportType.UserTaskReportType_CostCoin then
      self.view:SetMainButtonText(GetS(55472))
    elseif conditionTypeId == UserTaskReportType.UserTaskReportType_WatchADNow then
      self.view:SetMainButtonText(GetS(30122))
    else
      local param = self.model:GetIncomingParam()
      local activityCfg = param.activityCfg
      local langcfg = self.ActivityTimeLimitRechargeManager:GetLangConfigFromList(activityCfg.basicConfig.langConfig)
      self.view:SetMainButtonText(langcfg.buttonName)
      local buttonCode = self.ActivityTimeLimitRechargeManager:GetButtonCodeByActivityCfg(activityCfg)
      if tonumber(buttonCode) then
        DebugRechargeActivityPrint("UpdateMainButton conditionTypeId", conditionTypeId, " buttonCode:", buttonCode)
      else
        DebugRechargeActivityPrint("onGoRechargeButtonClick error, \228\187\187\229\138\161\231\155\174\230\160\135\233\148\153\232\175\175 conditionTypeId", conditionTypeId, " buttonCode:", buttonCode)
      end
    end
  elseif self.taskStatus == TaskStatueTreasureEnum.TaskRewardReceived then
    self.view:ShowMainButton(false)
    self.view:ShowCornerMark(true)
  else
    self.view:ShowMainButton(false)
    DebugRechargeActivityPrint("error, \228\187\187\229\138\161\231\155\174\230\160\135\233\148\153\232\175\175 taskStatus", self.taskStatus)
  end
end

function TimeLimitFirstRechargeCtrl:UpDateWatchAdBtn()
  local goButton = self.view.widgets.gotoRechargeBtn
  if self.taskStatus == TaskStatueTreasureEnum.TaskReceived then
    local conditionTypeId = self.model:GetTaskGroupMainTargetID()
    local relateId = self.model:GetTaskGroupMainRelateId()
    if conditionTypeId == UserTaskReportType.UserTaskReportType_WatchADNow then
      local bAdLoadStatus = t_ad_data.getAdLoadStatus(relateId)
      if tolua.isnull(goButton) or not goButton then
        return
      end
      MiniLog("\229\185\191\229\145\138\229\138\160\232\189\189\231\138\182\230\128\129oldLogic adPosition,status = ", ad_position, bAdLoadStatus)
      if not bAdLoadStatus then
        self:CheckAdLoad(goButton, relateId)
        goButton:setGrayed(true)
        goButton:setTouchable(false)
      else
        if self.checkAdTimer then
          GetInst("MiniUIScheduler"):unreg(self.checkAdTimer)
        end
        goButton:setGrayed(false)
        goButton:setTouchable(true)
      end
      return
    end
  end
  goButton:setGrayed(false)
  goButton:setTouchable(true)
end

function TimeLimitFirstRechargeCtrl:CheckAdLoad(goBtn, _ad_position)
  if self.checkAdTimer then
    GetInst("MiniUIScheduler"):unreg(self.checkAdTimer)
  end
  self.checkAdTimer = GetInst("MiniUIScheduler"):regPrivate(goBtn, function(dt)
    self:UpDateWatchAdBtn()
  end, 1, 1, 2, false)
end
